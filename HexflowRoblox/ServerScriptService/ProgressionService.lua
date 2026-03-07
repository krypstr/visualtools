--[[
    ProgressionService.lua — Hexflow
    Handles all XP and level-up logic for:
        • Player level (1–1000+)
        • Individual skill levels (each 1–100)
    Fires RemoteEvents to notify clients of level-ups and XP gains.
    Uses GameConfig for XP curves.
]]

local GameConfig = require(game.ReplicatedStorage.Modules.GameConfig)

local ProgressionService = {}

local DataService    -- set via Init
local Remotes        -- set via Init

-- ─── XP TO REACH LEVEL ────────────────────────────────────────────────────────
-- Cumulative XP required to be AT level N
local function xpForLevel(level)
    return GameConfig.XPToReachLevel(level)
end

local function skillXpForLevel(level)
    return GameConfig.SkillXPToReachLevel(level)
end

-- ─── PLAYER LEVEL ─────────────────────────────────────────────────────────────

-- Add XP to player and handle level-ups
function ProgressionService.AddXP(player, amount)
    if amount <= 0 then return end

    local data = DataService.Get(player)
    if not data then return end

    -- Apply XP boost if active
    local now = os.time()
    for _, boost in ipairs(data.activeBoosts or {}) do
        if boost.boostType == "XP_BOOST" and boost.expiresAt > now then
            amount = math.floor(amount * 2.0)
            break
        end
    end

    data.xp = data.xp + amount

    -- Check for level-ups (may gain multiple levels at once)
    local levelsGained = 0
    while data.xp >= xpForLevel(data.level + 1) do
        data.level = data.level + 1
        levelsGained = levelsGained + 1
        ProgressionService._applyLevelUpRewards(player, data.level)
    end

    -- Notify client
    if Remotes then
        Remotes.XPUpdate:FireClient(player, {
            xp          = data.xp,
            level       = data.level,
            xpToNext    = xpForLevel(data.level + 1),
            levelsGained= levelsGained,
            xpGained    = amount,
        })
    end
end

-- Level-up reward grants (gold bonus, title unlocks, etc.)
function ProgressionService._applyLevelUpRewards(player, newLevel)
    local CurrencyService = require(script.Parent.CurrencyService)

    -- Gold bonus on level-up (scales with level)
    local goldBonus = math.floor(newLevel * 10)
    CurrencyService.AddGold(player, goldBonus)

    -- Unlock level-gated titles
    local data = DataService.Get(player)
    local titles = {
        [10]  = "Apprentice Witch",
        [25]  = "Journeyman",
        [50]  = "Adept Witch",
        [80]  = "Sorceress",
        [120] = "Arcane Mistress",
        [200] = "Grand Witch",
        [350] = "Elder Sorceress",
        [500] = "Hex Empress",
        [750] = "Legendary",
        [1000]= "Hexflow Supreme",
    }
    if titles[newLevel] then
        data.unlockedTitles[titles[newLevel]] = true
        if Remotes then
            Remotes.TitleUnlocked:FireClient(player, titles[newLevel])
        end
    end

    -- Announce level milestones server-wide
    local milestones = {100, 250, 500, 750, 1000}
    for _, milestone in ipairs(milestones) do
        if newLevel == milestone then
            if Remotes then
                Remotes.ServerAnnouncement:FireAllClients(
                    player.Name .. " has reached Level " .. milestone .. "! 🔮"
                )
            end
        end
    end
end

-- ─── SKILL LEVELS ─────────────────────────────────────────────────────────────

-- Add XP to a specific skill; handles skill level-ups
function ProgressionService.AddSkillXP(player, skillName, amount)
    if amount <= 0 then return end

    local data = DataService.Get(player)
    if not data then return end

    local skillData = data.skills[skillName]
    if not skillData then
        warn("[ProgressionService] Unknown skill: " .. tostring(skillName))
        return
    end

    -- Cap at max level
    if skillData.level >= GameConfig.SKILL_MAX_LEVEL then return end

    skillData.xp = skillData.xp + amount

    local levelsGained = 0
    while skillData.level < GameConfig.SKILL_MAX_LEVEL
        and skillData.xp >= skillXpForLevel(skillData.level + 1) do
        skillData.level = skillData.level + 1
        levelsGained = levelsGained + 1
    end

    if Remotes then
        Remotes.SkillUpdate:FireClient(player, {
            skill       = skillName,
            level       = skillData.level,
            xp          = skillData.xp,
            xpToNext    = skillXpForLevel(skillData.level + 1),
            levelsGained= levelsGained,
        })
    end
end

-- Returns the effective bonus for a skill at its current level
-- bonus multiplied by (skillLevel / 10) segments
function ProgressionService.GetSkillBonus(player, skillName, bonusKey)
    local data = DataService.Get(player)
    if not data then return 0 end

    local skillData = data.skills[skillName]
    if not skillData then return 0 end

    local bonusConfig = GameConfig.SKILL_BONUSES[skillName]
    if not bonusConfig or not bonusConfig[bonusKey] then return 0 end

    local segments = math.floor(skillData.level / 10)
    return bonusConfig[bonusKey] * segments
end

-- Returns current skill level for a player
function ProgressionService.GetSkillLevel(player, skillName)
    local data = DataService.Get(player)
    if not data then return 1 end
    return data.skills[skillName] and data.skills[skillName].level or 1
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function ProgressionService.Init(dataService, remotes)
    DataService = dataService
    Remotes     = remotes
end

return ProgressionService
