--[[
    PlayerDataTemplate.lua — Hexflow
    Default data structure for a brand-new player.
    DataService clones this table when no saved data exists.
    Every key used anywhere in the game MUST exist here.
]]

local PlayerDataTemplate = {
    -- ─── IDENTITY ─────────────────────────────────────────────────────────
    version         = 1,         -- migration version
    playtimeSeconds = 0,
    firstJoinTime   = 0,
    lastJoinTime    = 0,

    -- ─── CURRENCY ─────────────────────────────────────────────────────────
    gold            = 100,       -- primary free currency
    moonCrystals    = 0,         -- premium currency

    -- ─── PROGRESSION ──────────────────────────────────────────────────────
    level           = 1,
    xp              = 0,

    skills = {
        Fishing     = { level = 1, xp = 0 },
        Herbalism   = { level = 1, xp = 0 },
        Crafting    = { level = 1, xp = 0 },
        Combat      = { level = 1, xp = 0 },
        Magic       = { level = 1, xp = 0 },
        Exploration = { level = 1, xp = 0 },
        Trading     = { level = 1, xp = 0 },
    },

    -- ─── STATS ────────────────────────────────────────────────────────────
    stats = {
        totalGoldEarned     = 0,
        totalFishCaught     = 0,
        totalHerbsCollected = 0,
        totalItemsCrafted   = 0,
        totalRitualsComplete= 0,
        totalBossesDefeated = 0,
        totalIslandsVisited = 0,
        totalQuestsComplete = 0,
        totalTournamentWins = 0,
        totalAdsWatched     = 0,
    },

    -- ─── INVENTORY ────────────────────────────────────────────────────────
    -- Each item: { id = string, quantity = number, rarity = string }
    inventory       = {},

    equippedItems = {
        broom   = "twig_broom",
        mount   = nil,
        rod     = "starter_rod",
        spellBook = nil,
        charm1  = nil,
        charm2  = nil,
        outfit  = "novice_robe",
    },

    -- ─── HOUSING ──────────────────────────────────────────────────────────
    houseTier       = 1,
    furniturePlaced = {},    -- list of { furnitureId, x, y, z, rotation }
    gardenSlots     = {},    -- list of { herbId, plantedAt (Unix), growthStage }

    -- ─── ISLANDS ──────────────────────────────────────────────────────────
    discoveredIslands = { starter_isle = true },
    islandProgress  = {},    -- { [islandId] = { questsComplete = {}, bossKilled = false } }

    -- ─── QUESTS ───────────────────────────────────────────────────────────
    activeQuests    = {},    -- list of { questId, progress = {} }
    completedQuests = {},    -- set: { [questId] = true }
    dailyQuests     = {},    -- refreshed daily: same shape as activeQuests
    lastDailyReset  = 0,     -- Unix timestamp

    -- ─── BOOSTS (active timed effects) ────────────────────────────────────
    activeBoosts    = {},    -- list of { boostType, expiresAt (Unix) }

    -- ─── ADS ──────────────────────────────────────────────────────────────
    adsWatchedToday = 0,
    lastAdReset     = 0,     -- Unix timestamp (reset at midnight UTC)

    -- ─── DAILY LOGIN STREAK ───────────────────────────────────────────────
    loginStreak     = 0,
    lastLoginDay    = 0,     -- os.time() // 86400

    -- ─── GUILD ────────────────────────────────────────────────────────────
    guildId         = nil,
    guildRole       = nil,   -- "Leader" | "Officer" | "Member"

    -- ─── TOURNAMENT ───────────────────────────────────────────────────────
    tournamentRank  = 0,
    tournamentWins  = 0,

    -- ─── TITLES / BADGES ──────────────────────────────────────────────────
    unlockedTitles  = {},
    activeTitle     = nil,
}

return PlayerDataTemplate
