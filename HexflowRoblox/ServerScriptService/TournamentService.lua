--[[
    TournamentService.lua — Hexflow
    Manages PvP spell tournaments:
      • Players register and place a bet (gold, NEVER negative)
      • 1v1 matchmaking bracket
      • Winner earns 1.8× their bet; loser loses their bet
      • Stats tracked for leaderboards
      • Scheduled every hour; also on-demand casual duels
]]

local GameConfig      = require(game.ReplicatedStorage.Modules.GameConfig)

local TournamentService = {}

local DataService, CurrencyService, ProgressionService, QuestService, Remotes

-- State
local registeredPlayers = {}  -- list of { player, bet }
local activeMatches     = {}  -- [matchId] = { player1, player2, bet, state }
local nextMatchId       = 1
local tournamentOpen    = false

-- ─── OPEN REGISTRATION ────────────────────────────────────────────────────────
local function openRegistration()
    registeredPlayers = {}
    tournamentOpen    = true
    Remotes.TournamentOpen:FireAllClients({ registrationTime = 60 })

    task.delay(60, function()
        tournamentOpen = false
        TournamentService._startMatches()
    end)
end

-- ─── REGISTER FOR TOURNAMENT ──────────────────────────────────────────────────
function TournamentService.OnRegisterRequest(player, bet)
    if not tournamentOpen then
        Remotes.TournamentResult:FireClient(player, {
            success = false,
            message = "Tournament registration is not open right now.",
        })
        return
    end

    local data = DataService.Get(player)
    if not data then return end

    -- Already registered?
    for _, reg in ipairs(registeredPlayers) do
        if reg.player == player then
            Remotes.TournamentResult:FireClient(player, { success = false, message = "Already registered." })
            return
        end
    end

    -- Validate bet amount
    bet = math.floor(tonumber(bet) or 0)
    if bet < GameConfig.TOURNAMENT_MIN_BET then
        Remotes.TournamentResult:FireClient(player, {
            success = false,
            message = "Minimum bet is " .. GameConfig.TOURNAMENT_MIN_BET .. " gold.",
        })
        return
    end
    if bet > GameConfig.TOURNAMENT_MAX_BET then
        Remotes.TournamentResult:FireClient(player, {
            success = false,
            message = "Maximum bet is " .. GameConfig.TOURNAMENT_MAX_BET .. " gold.",
        })
        return
    end

    -- CURRENCY CHECK — never allow negative balance
    local ok, msg = CurrencyService.SpendGold(player, bet)
    if not ok then
        Remotes.TournamentResult:FireClient(player, {
            success = false,
            message = "Insufficient funds. You need " .. bet .. " gold to enter.",
        })
        return
    end

    table.insert(registeredPlayers, { player = player, bet = bet })

    Remotes.TournamentResult:FireClient(player, {
        success = true,
        registered = true,
        bet     = bet,
        message = "Registered! Tournament starts in 60 seconds.",
    })
end

-- ─── START MATCHES ────────────────────────────────────────────────────────────
function TournamentService._startMatches()
    if #registeredPlayers < 2 then
        -- Refund everyone
        for _, reg in ipairs(registeredPlayers) do
            CurrencyService.AddGold(reg.player, reg.bet)
            Remotes.TournamentResult:FireClient(reg.player, {
                success = false,
                message = "Not enough players registered. Your bet has been refunded.",
            })
        end
        registeredPlayers = {}
        return
    end

    -- Shuffle
    for i = #registeredPlayers, 2, -1 do
        local j = math.random(1, i)
        registeredPlayers[i], registeredPlayers[j] = registeredPlayers[j], registeredPlayers[i]
    end

    -- Pair them up
    local i = 1
    while i + 1 <= #registeredPlayers do
        local reg1 = registeredPlayers[i]
        local reg2 = registeredPlayers[i + 1]
        local matchBet = math.min(reg1.bet, reg2.bet)

        -- Refund difference if bets were unequal
        if reg1.bet > matchBet then CurrencyService.AddGold(reg1.player, reg1.bet - matchBet) end
        if reg2.bet > matchBet then CurrencyService.AddGold(reg2.player, reg2.bet - matchBet) end

        local matchId = nextMatchId
        nextMatchId   = nextMatchId + 1

        activeMatches[matchId] = {
            player1 = reg1.player,
            player2 = reg2.player,
            bet     = matchBet,
            state   = "active",
        }

        -- Notify both players
        Remotes.MatchStart:FireClient(reg1.player, { matchId = matchId, opponent = reg2.player.Name, bet = matchBet })
        Remotes.MatchStart:FireClient(reg2.player, { matchId = matchId, opponent = reg1.player.Name, bet = matchBet })

        -- Auto-resolve after 120 seconds if no winner reported
        task.delay(120, function()
            if activeMatches[matchId] and activeMatches[matchId].state == "active" then
                -- Coin flip auto-resolve
                local winner = math.random() > 0.5 and reg1.player or reg2.player
                TournamentService._resolveMatch(matchId, winner)
            end
        end)

        i = i + 2
    end

    -- Odd player out: refund
    if #registeredPlayers % 2 == 1 then
        local odd = registeredPlayers[#registeredPlayers]
        CurrencyService.AddGold(odd.player, odd.bet)
        Remotes.TournamentResult:FireClient(odd.player, {
            success = false,
            message = "Odd number of players — you've been refunded. Try next tournament!",
        })
    end

    registeredPlayers = {}
end

-- ─── RESOLVE MATCH ────────────────────────────────────────────────────────────
-- winnerId is the player's UserId
function TournamentService.OnMatchResult(player, matchId, winnerId)
    local match = activeMatches[tonumber(matchId)]
    if not match or match.state ~= "active" then return end

    -- Only the server should call this; clients report from the combat remote
    local winner
    if match.player1.UserId == tonumber(winnerId) then
        winner = match.player1
    elseif match.player2.UserId == tonumber(winnerId) then
        winner = match.player2
    else
        return
    end

    TournamentService._resolveMatch(tonumber(matchId), winner)
end

function TournamentService._resolveMatch(matchId, winner)
    local match = activeMatches[matchId]
    if not match then return end

    match.state = "done"
    activeMatches[matchId] = nil

    local loser = (winner == match.player1) and match.player2 or match.player1
    local prize = math.floor(match.bet * GameConfig.TOURNAMENT_WIN_MULT)

    -- Award winner
    CurrencyService.AddGold(winner, prize)

    -- XP for both
    ProgressionService.AddXP(winner, GameConfig.XP_SOURCES.TOURNAMENT_WIN)
    ProgressionService.AddXP(loser,  GameConfig.XP_SOURCES.TOURNAMENT_LOSS)
    ProgressionService.AddSkillXP(winner, "Combat", 300)
    ProgressionService.AddSkillXP(loser,  "Combat", 100)

    -- Stats
    local winnerData = DataService.Get(winner)
    if winnerData then
        winnerData.tournamentWins = (winnerData.tournamentWins or 0) + 1
        winnerData.stats.totalTournamentWins = (winnerData.stats.totalTournamentWins or 0) + 1
    end

    -- Quest progress
    if QuestService then
        QuestService.OnObjectiveProgress(winner, "tournament_win", "any", 1)
    end

    Remotes.MatchEnd:FireClient(winner, {
        won        = true,
        prize      = prize,
        xpEarned   = GameConfig.XP_SOURCES.TOURNAMENT_WIN,
    })
    Remotes.MatchEnd:FireClient(loser, {
        won        = false,
        betLost    = match.bet,
        xpEarned   = GameConfig.XP_SOURCES.TOURNAMENT_LOSS,
    })
end

-- ─── SCHEDULED TOURNAMENT LOOP ────────────────────────────────────────────────
local function tournamentLoop()
    while true do
        task.wait(GameConfig.TOURNAMENT_SCHEDULE)
        openRegistration()
        Remotes.ServerAnnouncement:FireAllClients(
            "🏆 Tournament registration is now open! Min bet: " .. GameConfig.TOURNAMENT_MIN_BET ..
            " gold. Max: " .. GameConfig.TOURNAMENT_MAX_BET .. ". Closes in 60 seconds!"
        )
    end
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function TournamentService.Init(deps)
    DataService        = deps.DataService
    CurrencyService    = deps.CurrencyService
    ProgressionService = deps.ProgressionService
    QuestService       = deps.QuestService
    Remotes            = deps.Remotes

    Remotes.TournamentRegister:Connect(function(player, bet)
        TournamentService.OnRegisterRequest(player, bet)
    end)
    Remotes.MatchResult:Connect(function(player, matchId, winnerId)
        TournamentService.OnMatchResult(player, matchId, winnerId)
    end)

    task.spawn(tournamentLoop)
end

return TournamentService
