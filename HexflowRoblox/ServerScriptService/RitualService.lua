--[[
    RitualService.lua — Hexflow
    Handles magical ritual activities:
      • Players perform rituals at ritual chambers on islands
      • Rituals cost items (sigils, herbs) and take time
      • Successful rituals grant XP, gold, and rare rewards
      • Grand rituals may require a full group
]]

local GameConfig      = require(game.ReplicatedStorage.Modules.GameConfig)
local RaritySystem    = require(game.ReplicatedStorage.Modules.RaritySystem)

local RitualService   = {}

local DataService, CurrencyService, ProgressionService, QuestService, Remotes

-- ─── RITUAL DEFINITIONS ───────────────────────────────────────────────────────
local RITUALS = {
    {
        id = "basic_moon_ritual",
        name = "Moon Ritual",
        island = "starter_isle",
        tier = "basic",
        levelReq = 5,
        duration = 30,
        cost = { ingredients = { {id="moonwort", qty=5}, {id="stargrass", qty=3} }, gold = 0 },
        rewards = { gold = 300, xp = 150, skillXp = { Magic = 50 }, itemPool = {
            { id = "healing_potion",      qty = 2, chance = 0.80 },
            { id = "charm_luck",          qty = 1, chance = 0.10 },
            { id = "mana_brew",           qty = 3, chance = 0.60 },
        }},
        description = "A basic moon ritual. Channels lunar energy for blessings.",
    },
    {
        id = "storm_channeling",
        name = "Storm Channeling Ritual",
        island = "storm_reaches",
        tier = "advanced",
        levelReq = 35,
        duration = 120,
        cost = { ingredients = { {id="storm_gem", qty=3}, {id="lightning_root", qty=5} }, gold = 500 },
        rewards = { gold = 3000, xp = 1500, skillXp = { Magic = 300, Herbalism = 100 }, itemPool = {
            { id = "storm_blossom",        qty = 2, chance = 0.50 },
            { id = "xp_potion",            qty = 1, chance = 0.40 },
            { id = "tome_storm",           qty = 1, chance = 0.05 },
        }},
        description = "Channel the power of storms into a magical sigil.",
    },
    {
        id = "void_awakening",
        name = "Void Awakening Ritual",
        island = "void_rift",
        tier = "grand",
        levelReq = 160,
        duration = 600,
        cost = { ingredients = { {id="void_sigil", qty=1}, {id="void_flower", qty=3}, {id="void_crystal", qty=5} }, gold = 5000 },
        rewards = { gold = 30000, xp = 10000, skillXp = { Magic = 2000, Combat = 500 }, itemPool = {
            { id = "void_broom",           qty = 1, chance = 0.03 },
            { id = "charm_combat",         qty = 1, chance = 0.15 },
            { id = "void_resist_potion",   qty = 3, chance = 0.70 },
            { id = "void_crystal",         qty = 5, chance = 0.80 },
        }},
        description = "A grand ritual that awakens void power within the caster. Extremely powerful.",
    },
    {
        id = "celestial_grand_ritual",
        name = "Celestial Grand Ritual",
        island = "celestial_archive",
        tier = "grand",
        levelReq = 300,
        duration = 1200,
        cost = { ingredients = { {id="celestial_sigil", qty=1}, {id="celestial_herb", qty=5}, {id="celestial_dust", qty=3} }, gold = 20000 },
        rewards = { gold = 100000, xp = 50000, skillXp = { Magic = 8000 }, itemPool = {
            { id = "celestial_broom",      qty = 1, chance = 0.05 },
            { id = "grand_hex_charm_recipe",qty=1, chance = 0.10 },
            { id = "tome_celestial",       qty = 1, chance = 0.20 },
            { id = "celestial_dust",       qty = 5, chance = 0.80 },
        }},
        description = "The most powerful ritual known to Hexflow. Channels the entire celestial plane.",
    },
}

local ritualMap = {}
for _, r in ipairs(RITUALS) do ritualMap[r.id] = r end

-- Active rituals per player: [userId] = { ritualId, finishAt }
local activeRituals = {}

-- ─── HELPERS ──────────────────────────────────────────────────────────────────
local function hasIngredients(inventory, ingredients)
    for _, req in ipairs(ingredients) do
        local count = 0
        for _, slot in ipairs(inventory) do
            if slot.id == req.id then count = slot.quantity break end
        end
        if count < req.qty then return false, "Missing " .. req.qty .. "x " .. req.id end
    end
    return true
end

local function consumeIngredients(inventory, ingredients)
    for _, req in ipairs(ingredients) do
        for _, slot in ipairs(inventory) do
            if slot.id == req.id then slot.quantity = slot.quantity - req.qty break end
        end
    end
    for i = #inventory, 1, -1 do
        if inventory[i].quantity <= 0 then table.remove(inventory, i) end
    end
end

-- ─── START RITUAL ─────────────────────────────────────────────────────────────
function RitualService.OnStartRequest(player, ritualId)
    local userId = tostring(player.UserId)

    if activeRituals[userId] then
        Remotes.RitualResult:FireClient(player, { success = false, message = "Already performing a ritual." })
        return
    end

    local ritual = ritualMap[ritualId]
    if not ritual then
        Remotes.RitualResult:FireClient(player, { success = false, message = "Unknown ritual." })
        return
    end

    local data = DataService.Get(player)
    if not data then return end

    if data.level < ritual.levelReq then
        Remotes.RitualResult:FireClient(player, { success = false, message = "Level " .. ritual.levelReq .. " required." })
        return
    end

    -- Gold cost
    if ritual.cost.gold and ritual.cost.gold > 0 then
        local ok, msg = CurrencyService.SpendGold(player, ritual.cost.gold)
        if not ok then
            Remotes.RitualResult:FireClient(player, { success = false, message = "Insufficient funds. Need " .. ritual.cost.gold .. " gold." })
            return
        end
    end

    -- Ingredient check
    local ok, msg = hasIngredients(data.inventory, ritual.cost.ingredients or {})
    if not ok then
        if ritual.cost.gold and ritual.cost.gold > 0 then
            CurrencyService.AddGold(player, ritual.cost.gold)
        end
        Remotes.RitualResult:FireClient(player, { success = false, message = msg })
        return
    end

    consumeIngredients(data.inventory, ritual.cost.ingredients or {})

    local finishAt = os.time() + ritual.duration
    activeRituals[userId] = { ritualId = ritualId, finishAt = finishAt }

    Remotes.RitualStarted:FireClient(player, { ritualId = ritualId, duration = ritual.duration, finishAt = finishAt })

    task.delay(ritual.duration, function()
        if not activeRituals[userId] or activeRituals[userId].ritualId ~= ritualId then return end
        activeRituals[userId] = nil

        local currentData = DataService.Get(player)
        if not currentData then return end

        -- Grant XP
        ProgressionService.AddXP(player, ritual.rewards.xp)
        for skill, xp in pairs(ritual.rewards.skillXp or {}) do
            ProgressionService.AddSkillXP(player, skill, xp)
        end

        -- Grant gold
        CurrencyService.AddGoldWithBoosts(player, ritual.rewards.gold)

        -- Roll for item rewards
        local itemsGranted = {}
        for _, pool in ipairs(ritual.rewards.itemPool or {}) do
            if math.random() <= pool.chance then
                for _, slot in ipairs(currentData.inventory) do
                    if slot.id == pool.id then slot.quantity = slot.quantity + pool.qty goto continue end
                end
                table.insert(currentData.inventory, { id = pool.id, quantity = pool.qty, rarity = "Common" })
                table.insert(itemsGranted, { id = pool.id, qty = pool.qty })
                ::continue::
            end
        end

        currentData.stats.totalRitualsComplete = (currentData.stats.totalRitualsComplete or 0) + 1

        -- Quest progress
        if QuestService then
            QuestService.OnObjectiveProgress(player, "complete_ritual", ritualId, 1)
            QuestService.OnObjectiveProgress(player, "complete_ritual", "any", 1)
        end

        Remotes.RitualComplete:FireClient(player, {
            success       = true,
            ritualId      = ritualId,
            goldEarned    = ritual.rewards.gold,
            xpEarned      = ritual.rewards.xp,
            itemsGranted  = itemsGranted,
        })
    end)
end

-- ─── GET AVAILABLE RITUALS ────────────────────────────────────────────────────
function RitualService.GetAvailable(player)
    local data = DataService.Get(player)
    if not data then return {} end

    local result = {}
    for _, ritual in ipairs(RITUALS) do
        if data.level >= ritual.levelReq then
            table.insert(result, ritual)
        end
    end
    return result
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function RitualService.Init(deps)
    DataService        = deps.DataService
    CurrencyService    = deps.CurrencyService
    ProgressionService = deps.ProgressionService
    QuestService       = deps.QuestService
    Remotes            = deps.Remotes

    Remotes.RitualStart:Connect(function(player, ritualId)
        RitualService.OnStartRequest(player, tostring(ritualId))
    end)
    Remotes.GetRitualsRequest:Connect(function(player)
        Remotes.GetRitualsResponse:FireClient(player, RitualService.GetAvailable(player))
    end)
end

return RitualService
