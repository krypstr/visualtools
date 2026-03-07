--[[
    RaritySystem.lua — Hexflow
    Shared utility for rarity rolls, near-miss detection,
    and rarity-based color/aura helpers.
    Works on both server and client.
]]

local GameConfig = require(script.Parent.GameConfig)

local RaritySystem = {}

local TIERS = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical" }

-- ─── WEIGHTED ROLL ────────────────────────────────────────────────────────────
-- luckBonus: additive bonus e.g. 0.20 = shift 20% of Common weight to rares
-- Returns rarity string
function RaritySystem.Roll(luckBonus)
    luckBonus = luckBonus or 0

    -- Build a working weight table, shifting weight upward based on luck
    local weights = {}
    for tier, w in pairs(GameConfig.RARITY_WEIGHTS) do
        weights[tier] = w
    end

    -- Each 0.01 luck shifts 10 weight from Common → proportionally to higher tiers
    if luckBonus > 0 then
        local shift = math.floor(luckBonus * 1000)
        shift = math.min(shift, weights.Common - 100)  -- never reduce Common below 100
        weights.Common    = weights.Common    - shift
        weights.Uncommon  = weights.Uncommon  + math.floor(shift * 0.40)
        weights.Rare      = weights.Rare      + math.floor(shift * 0.30)
        weights.Epic      = weights.Epic      + math.floor(shift * 0.18)
        weights.Legendary = weights.Legendary + math.floor(shift * 0.09)
        weights.Mythical  = weights.Mythical  + math.floor(shift * 0.03)
    end

    -- Sum total and roll
    local total = 0
    for _, w in pairs(weights) do total = total + w end

    local roll = math.random(1, total)
    local cumulative = 0

    for _, tier in ipairs(TIERS) do
        cumulative = cumulative + (weights[tier] or 0)
        if roll <= cumulative then
            return tier, roll
        end
    end
    return "Common", roll
end

-- ─── NEAR-MISS DETECTION ─────────────────────────────────────────────────────
-- Returns true if the roll "just missed" Legendary tier (psychology hook)
function RaritySystem.IsNearMiss(roll, luckBonus)
    luckBonus = luckBonus or 0
    local weights = {}
    for tier, w in pairs(GameConfig.RARITY_WEIGHTS) do
        weights[tier] = w
    end
    if luckBonus > 0 then
        local shift = math.min(math.floor(luckBonus * 1000), weights.Common - 100)
        weights.Common    = weights.Common    - shift
        weights.Uncommon  = weights.Uncommon  + math.floor(shift * 0.40)
        weights.Rare      = weights.Rare      + math.floor(shift * 0.30)
        weights.Epic      = weights.Epic      + math.floor(shift * 0.18)
        weights.Legendary = weights.Legendary + math.floor(shift * 0.09)
        weights.Mythical  = weights.Mythical  + math.floor(shift * 0.03)
    end

    local total = 0
    for _, w in pairs(weights) do total = total + w end
    local cumulativeToEpic = weights.Common + weights.Uncommon + weights.Rare + weights.Epic
    -- Near miss = roll lands just above the Epic threshold but below Legendary
    local nearMissTop = cumulativeToEpic + GameConfig.NEAR_MISS_THRESHOLD
    return roll > cumulativeToEpic and roll <= nearMissTop
end

-- ─── PICK FROM POOL ──────────────────────────────────────────────────────────
-- Given a list of items with .rarity and .weight fields,
-- pick one using a weighted random roll with optional luck bonus
function RaritySystem.PickFromPool(pool, luckBonus)
    if not pool or #pool == 0 then return nil end
    luckBonus = luckBonus or 0

    local total = 0
    for _, item in ipairs(pool) do
        local w = (item.weight or 100)
        -- Apply luck: reduce common weight, slightly boost rares
        if item.rarity == "Common" or item.rarity == "Uncommon" then
            w = math.max(10, w - math.floor(w * luckBonus * 0.5))
        else
            w = w + math.floor(w * luckBonus * 0.3)
        end
        total = total + w
    end

    local roll = math.random(1, math.max(1, total))
    local cumulative = 0
    for _, item in ipairs(pool) do
        local w = (item.weight or 100)
        if item.rarity == "Common" or item.rarity == "Uncommon" then
            w = math.max(10, w - math.floor(w * luckBonus * 0.5))
        else
            w = w + math.floor(w * luckBonus * 0.3)
        end
        cumulative = cumulative + w
        if roll <= cumulative then
            return item, roll
        end
    end
    return pool[#pool], total
end

-- ─── RARITY COLOUR ────────────────────────────────────────────────────────────
function RaritySystem.GetColor(rarity)
    return GameConfig.RARITY_COLORS[rarity] or Color3.fromRGB(180, 180, 180)
end

-- ─── RARITY INDEX (for comparisons) ──────────────────────────────────────────
function RaritySystem.GetIndex(rarity)
    for i, tier in ipairs(TIERS) do
        if tier == rarity then return i end
    end
    return 1
end

-- ─── GOLD MULTIPLIER ─────────────────────────────────────────────────────────
function RaritySystem.GetGoldMultiplier(rarity)
    return GameConfig.RARITY_GOLD_MULTIPLIERS[rarity] or 1.0
end

return RaritySystem
