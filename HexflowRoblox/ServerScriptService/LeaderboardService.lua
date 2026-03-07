--[[
    LeaderboardService.lua — Hexflow
    Maintains OrderedDataStores for live leaderboards.
    Categories: Gold Earned, Player Level, Fish Caught, Tournament Wins, Bosses Defeated.
    Updates every 5 minutes and on major milestones.
    Sends top-10 lists to clients on request.
]]

local DataStoreService = game:GetService("DataStoreService")
local Players          = game:GetService("Players")

local LeaderboardService = {}

local DataService, Remotes

local UPDATE_INTERVAL = 300  -- 5 minutes

-- OrderedDataStores for each leaderboard category
local LEADERBOARD_STORES = {
    gold_earned       = DataStoreService:GetOrderedDataStore("LB_GoldEarned_v1"),
    player_level      = DataStoreService:GetOrderedDataStore("LB_PlayerLevel_v1"),
    fish_caught       = DataStoreService:GetOrderedDataStore("LB_FishCaught_v1"),
    tournament_wins   = DataStoreService:GetOrderedDataStore("LB_TournamentWins_v1"),
    bosses_defeated   = DataStoreService:GetOrderedDataStore("LB_BossesDefeated_v1"),
    herbs_collected   = DataStoreService:GetOrderedDataStore("LB_HerbsCollected_v1"),
}

-- Cached top-10 lists: [category] = { { rank, name, value } }
local cachedLeaderboards = {}

-- ─── UPDATE A PLAYER'S SCORE ──────────────────────────────────────────────────
local function updateScore(store, userId, score)
    pcall(function()
        store:SetAsync(tostring(userId), math.floor(score))
    end)
end

-- ─── FETCH TOP 10 ─────────────────────────────────────────────────────────────
local function fetchTop10(store)
    local ok, pages = pcall(function()
        return store:GetSortedAsync(false, 10)
    end)
    if not ok then return {} end

    local result = {}
    local pageData = pages:GetCurrentPage()
    for rank, entry in ipairs(pageData) do
        -- Try to get display name (may fail if player not in server)
        local name = "Unknown"
        local player = Players:GetPlayerByUserId(tonumber(entry.key))
        if player then
            name = player.DisplayName
        end
        table.insert(result, { rank = rank, userId = entry.key, name = name, value = entry.value })
    end
    return result
end

-- ─── UPDATE ALL SCORES FOR ONLINE PLAYERS ─────────────────────────────────────
function LeaderboardService.UpdateAll()
    for _, player in ipairs(Players:GetPlayers()) do
        local data = DataService.Get(player)
        if data then
            local userId = player.UserId

            task.spawn(function()
                updateScore(LEADERBOARD_STORES.gold_earned,     userId, data.stats.totalGoldEarned or 0)
                updateScore(LEADERBOARD_STORES.player_level,    userId, data.level or 1)
                updateScore(LEADERBOARD_STORES.fish_caught,     userId, data.stats.totalFishCaught or 0)
                updateScore(LEADERBOARD_STORES.tournament_wins, userId, data.stats.totalTournamentWins or 0)
                updateScore(LEADERBOARD_STORES.bosses_defeated, userId, data.stats.totalBossesDefeated or 0)
                updateScore(LEADERBOARD_STORES.herbs_collected, userId, data.stats.totalHerbsCollected or 0)
            end)
        end
    end
end

-- ─── REFRESH CACHE ────────────────────────────────────────────────────────────
function LeaderboardService.RefreshCache()
    for category, store in pairs(LEADERBOARD_STORES) do
        task.spawn(function()
            cachedLeaderboards[category] = fetchTop10(store)
        end)
    end
end

-- ─── GET LEADERBOARD (client request) ────────────────────────────────────────
function LeaderboardService.OnLeaderboardRequest(player, category)
    local data = cachedLeaderboards[category] or {}
    Remotes.LeaderboardData:FireClient(player, {
        category = category,
        entries  = data,
    })
end

-- ─── MAIN LOOP ────────────────────────────────────────────────────────────────
local function leaderboardLoop()
    while true do
        task.wait(UPDATE_INTERVAL)
        LeaderboardService.UpdateAll()
        task.wait(10)  -- wait for writes to settle
        LeaderboardService.RefreshCache()
        -- Broadcast updated leaderboards to all clients
        task.wait(5)
        for _, player in ipairs(Players:GetPlayers()) do
            for category, data in pairs(cachedLeaderboards) do
                Remotes.LeaderboardData:FireClient(player, {
                    category = category,
                    entries  = data,
                })
            end
        end
    end
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function LeaderboardService.Init(deps)
    DataService = deps.DataService
    Remotes     = deps.Remotes

    Remotes.LeaderboardRequest:Connect(function(player, category)
        LeaderboardService.OnLeaderboardRequest(player, tostring(category))
    end)

    -- Initial population
    task.delay(10, function()
        LeaderboardService.UpdateAll()
        task.wait(5)
        LeaderboardService.RefreshCache()
    end)

    task.spawn(leaderboardLoop)
end

return LeaderboardService
