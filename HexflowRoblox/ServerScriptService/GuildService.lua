--[[
    GuildService.lua — Hexflow
    Player guilds (up to 20 members). Guilds share a house, goals, and
    a leaderboard. Social retention mechanic — players log in for guild goals.
]]

local GameConfig      = require(game.ReplicatedStorage.Modules.GameConfig)

local GuildService    = {}

local DataService, CurrencyService, Remotes

-- Server-side guild registry (persisted in a separate DataStore in production;
-- simplified here as in-memory with periodic save)
local guilds = {}  -- { [guildId] = { name, leaderId, members=[userId...], gold=0, xp=0 } }
local nextGuildId = 1

-- ─── CREATE GUILD ─────────────────────────────────────────────────────────────
function GuildService.OnCreateRequest(player, guildName)
    local data = DataService.Get(player)
    if not data then return end

    if data.guildId then
        Remotes.GuildResult:FireClient(player, { success = false, message = "You are already in a guild. Leave it first." })
        return
    end

    -- Gold cost to create a guild
    local CREATE_COST = 5000
    local ok, msg = CurrencyService.SpendGold(player, CREATE_COST)
    if not ok then
        Remotes.GuildResult:FireClient(player, {
            success = false,
            message = "Creating a guild costs " .. CREATE_COST .. " gold. " .. msg,
        })
        return
    end

    -- Sanitise name
    guildName = tostring(guildName):sub(1, 24)

    local guildId  = nextGuildId
    nextGuildId    = nextGuildId + 1

    guilds[guildId] = {
        id      = guildId,
        name    = guildName,
        leaderId= player.UserId,
        members = { player.UserId },
        gold    = 0,
        xp      = 0,
    }

    data.guildId   = guildId
    data.guildRole = "Leader"

    Remotes.GuildResult:FireClient(player, {
        success   = true,
        action    = "created",
        guildId   = guildId,
        guildName = guildName,
    })
end

-- ─── JOIN GUILD ───────────────────────────────────────────────────────────────
function GuildService.OnJoinRequest(player, guildId)
    guildId = tonumber(guildId)
    local data = DataService.Get(player)
    if not data then return end

    if data.guildId then
        Remotes.GuildResult:FireClient(player, { success = false, message = "Already in a guild." })
        return
    end

    local guild = guilds[guildId]
    if not guild then
        Remotes.GuildResult:FireClient(player, { success = false, message = "Guild not found." })
        return
    end

    if #guild.members >= GameConfig.GUILD_MAX_SIZE then
        Remotes.GuildResult:FireClient(player, { success = false, message = "Guild is full (" .. GameConfig.GUILD_MAX_SIZE .. " members max)." })
        return
    end

    table.insert(guild.members, player.UserId)
    data.guildId   = guildId
    data.guildRole = "Member"

    Remotes.GuildResult:FireClient(player, {
        success   = true,
        action    = "joined",
        guildId   = guildId,
        guildName = guild.name,
    })
end

-- ─── LEAVE GUILD ──────────────────────────────────────────────────────────────
function GuildService.OnLeaveRequest(player)
    local data = DataService.Get(player)
    if not data or not data.guildId then
        Remotes.GuildResult:FireClient(player, { success = false, message = "Not in a guild." })
        return
    end

    local guildId = data.guildId
    local guild   = guilds[guildId]

    if guild then
        for i, uid in ipairs(guild.members) do
            if uid == player.UserId then table.remove(guild.members, i) break end
        end
        -- Transfer leadership if leader leaves
        if guild.leaderId == player.UserId then
            if #guild.members > 0 then
                guild.leaderId = guild.members[1]
            else
                guilds[guildId] = nil  -- disband empty guild
            end
        end
    end

    data.guildId   = nil
    data.guildRole = nil

    Remotes.GuildResult:FireClient(player, { success = true, action = "left" })
end

-- ─── CONTRIBUTE GOLD TO GUILD ─────────────────────────────────────────────────
function GuildService.OnContributeRequest(player, amount)
    amount = math.max(1, math.floor(tonumber(amount) or 0))
    local data = DataService.Get(player)
    if not data or not data.guildId then
        Remotes.GuildResult:FireClient(player, { success = false, message = "Not in a guild." })
        return
    end

    local ok, msg = CurrencyService.SpendGold(player, amount)
    if not ok then
        Remotes.GuildResult:FireClient(player, {
            success = false,
            message = "Insufficient funds. " .. msg,
        })
        return
    end

    local guild = guilds[data.guildId]
    if guild then
        guild.gold = (guild.gold or 0) + amount
        guild.xp   = (guild.xp or 0) + math.floor(amount / 10)
    end

    Remotes.GuildResult:FireClient(player, {
        success     = true,
        action      = "contributed",
        amount      = amount,
        guildGold   = guild and guild.gold or 0,
    })
end

-- ─── GET GUILD INFO ───────────────────────────────────────────────────────────
function GuildService.OnInfoRequest(player)
    local data = DataService.Get(player)
    if not data or not data.guildId then
        Remotes.GuildInfo:FireClient(player, { inGuild = false })
        return
    end

    local guild = guilds[data.guildId]
    if not guild then
        Remotes.GuildInfo:FireClient(player, { inGuild = false })
        return
    end

    Remotes.GuildInfo:FireClient(player, {
        inGuild   = true,
        guildId   = guild.id,
        name      = guild.name,
        memberCount = #guild.members,
        maxMembers  = GameConfig.GUILD_MAX_SIZE,
        gold        = guild.gold,
        xp          = guild.xp,
        role        = data.guildRole,
        isLeader    = guild.leaderId == player.UserId,
    })
end

-- ─── LIST GUILDS ──────────────────────────────────────────────────────────────
function GuildService.OnListRequest(player)
    local list = {}
    for _, guild in pairs(guilds) do
        table.insert(list, {
            id          = guild.id,
            name        = guild.name,
            memberCount = #guild.members,
            gold        = guild.gold,
        })
    end
    -- Sort by guild gold (richest first)
    table.sort(list, function(a, b) return a.gold > b.gold end)
    Remotes.GuildList:FireClient(player, list)
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function GuildService.Init(deps)
    DataService     = deps.DataService
    CurrencyService = deps.CurrencyService
    Remotes         = deps.Remotes

    Remotes.GuildCreate:Connect(function(player, name) GuildService.OnCreateRequest(player, name) end)
    Remotes.GuildJoin:Connect(function(player, id)     GuildService.OnJoinRequest(player, id) end)
    Remotes.GuildLeave:Connect(function(player)        GuildService.OnLeaveRequest(player) end)
    Remotes.GuildContribute:Connect(function(player, amount) GuildService.OnContributeRequest(player, amount) end)
    Remotes.GuildInfoRequest:Connect(function(player)  GuildService.OnInfoRequest(player) end)
    Remotes.GuildListRequest:Connect(function(player)  GuildService.OnListRequest(player) end)
end

return GuildService
