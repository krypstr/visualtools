--[[
    HousingService.lua — Hexflow
    Manages player housing:
      • House tier upgrades (gold cost, never negative)
      • Furniture placement and removal
      • Garden herb planting and harvesting
      • House perks applied to the player
]]

local GameConfig      = require(game.ReplicatedStorage.Modules.GameConfig)
local HerbData        = require(game.ReplicatedStorage.Modules.HerbData)

local HousingService  = {}

local DataService, CurrencyService, ProgressionService, QuestService, Remotes

-- ─── UPGRADE HOUSE ────────────────────────────────────────────────────────────
function HousingService.OnUpgradeRequest(player)
    local data = DataService.Get(player)
    if not data then return end

    local currentTier = data.houseTier or 1
    local nextTier    = currentTier + 1
    local tiers       = GameConfig.HOUSE_TIERS

    if nextTier > #tiers then
        Remotes.HouseResult:FireClient(player, { success = false, message = "Your house is already at maximum tier." })
        return
    end

    local tierDef = tiers[nextTier]
    local cost    = tierDef.price

    if cost > 0 then
        local ok, msg = CurrencyService.SpendGold(player, cost)
        if not ok then
            Remotes.HouseResult:FireClient(player, {
                success = false,
                message = "Insufficient funds. Need " .. cost .. " gold. Current: " .. data.gold,
            })
            return
        end
    end

    data.houseTier = nextTier

    Remotes.HouseResult:FireClient(player, {
        success    = true,
        action     = "upgrade",
        newTier    = nextTier,
        tierName   = tierDef.name,
        perk       = tierDef.perk,
        goldSpent  = cost,
    })
end

-- ─── PLACE FURNITURE ──────────────────────────────────────────────────────────
function HousingService.OnPlaceFurniture(player, furnitureId, x, y, z, rotation)
    local data = DataService.Get(player)
    if not data then return end

    -- Check player owns the furniture
    local hasItem = false
    for _, slot in ipairs(data.inventory) do
        if slot.id == furnitureId then hasItem = true break end
    end
    if not hasItem then
        Remotes.HouseResult:FireClient(player, { success = false, message = "You don't own that furniture." })
        return
    end

    -- Check house tier allows enough furniture (tier × 10 items)
    local maxFurniture = (data.houseTier or 1) * 10
    if #(data.furniturePlaced or {}) >= maxFurniture then
        Remotes.HouseResult:FireClient(player, {
            success = false,
            message = "House full. Upgrade your house to place more furniture.",
        })
        return
    end

    table.insert(data.furniturePlaced, {
        furnitureId = furnitureId,
        x = x, y = y, z = z,
        rotation = rotation or 0,
    })

    Remotes.HouseResult:FireClient(player, {
        success     = true,
        action      = "place_furniture",
        furnitureId = furnitureId,
    })
end

-- ─── REMOVE FURNITURE ─────────────────────────────────────────────────────────
function HousingService.OnRemoveFurniture(player, furnitureIndex)
    local data = DataService.Get(player)
    if not data then return end

    if not data.furniturePlaced[furnitureIndex] then
        Remotes.HouseResult:FireClient(player, { success = false, message = "Invalid furniture slot." })
        return
    end

    table.remove(data.furniturePlaced, furnitureIndex)
    Remotes.HouseResult:FireClient(player, { success = true, action = "remove_furniture" })
end

-- ─── PLANT HERB IN GARDEN ─────────────────────────────────────────────────────
function HousingService.OnPlantHerb(player, herbId)
    local data = DataService.Get(player)
    if not data then return end

    local maxGardenSlots = (data.houseTier or 1) * 3
    if #(data.gardenSlots or {}) >= maxGardenSlots then
        Remotes.HouseResult:FireClient(player, {
            success = false,
            message = "Garden full. Upgrade your house for more garden slots.",
        })
        return
    end

    -- Check herb seed in inventory
    local seedId = herbId .. "_seed"
    local hasSeed = false
    for i, slot in ipairs(data.inventory) do
        if slot.id == seedId then
            hasSeed = true
            slot.quantity = slot.quantity - 1
            if slot.quantity <= 0 then table.remove(data.inventory, i) end
            break
        end
    end
    if not hasSeed then
        Remotes.HouseResult:FireClient(player, { success = false, message = "You don't have a " .. herbId .. " seed." })
        return
    end

    local herbDef = nil
    for _, h in ipairs(HerbData.HERBS) do if h.id == herbId then herbDef = h break end end
    if not herbDef then
        Remotes.HouseResult:FireClient(player, { success = false, message = "Unknown herb." })
        return
    end

    -- Grow time based on herb rarity
    local growTimes = { Common=120, Uncommon=300, Rare=600, Epic=1800, Legendary=3600, Mythical=7200 }
    local growTime  = growTimes[herbDef.rarity] or 300

    table.insert(data.gardenSlots, {
        herbId      = herbId,
        plantedAt   = os.time(),
        growTime    = growTime,
        growthStage = 0,  -- 0=seedling, 1=growing, 2=ready
    })

    Remotes.HouseResult:FireClient(player, {
        success   = true,
        action    = "plant_herb",
        herbId    = herbId,
        growTime  = growTime,
    })
end

-- ─── HARVEST HERB ─────────────────────────────────────────────────────────────
function HousingService.OnHarvestHerb(player, slotIndex)
    local data = DataService.Get(player)
    if not data then return end

    local gardenSlot = data.gardenSlots and data.gardenSlots[slotIndex]
    if not gardenSlot then
        Remotes.HouseResult:FireClient(player, { success = false, message = "Invalid garden slot." })
        return
    end

    local elapsed = os.time() - gardenSlot.plantedAt
    if elapsed < gardenSlot.growTime then
        local remaining = gardenSlot.growTime - elapsed
        Remotes.HouseResult:FireClient(player, {
            success = false,
            message = "Herb not ready. Ready in " .. math.ceil(remaining / 60) .. " minutes.",
        })
        return
    end

    local herbId  = gardenSlot.herbId
    local herbDef = nil
    for _, h in ipairs(HerbData.HERBS) do if h.id == herbId then herbDef = h break end end

    -- Herbalism skill gives bonus yield
    local skillBonus = ProgressionService.GetSkillBonus(player, "Herbalism", "yield_bonus")
    local quantity   = math.random(1, 2) + (math.random() < skillBonus and 1 or 0)

    -- Remove garden slot
    table.remove(data.gardenSlots, slotIndex)

    -- Add herb to inventory
    local found = false
    for _, slot in ipairs(data.inventory) do
        if slot.id == herbId then slot.quantity = slot.quantity + quantity found = true break end
    end
    if not found then
        table.insert(data.inventory, {
            id = herbId, quantity = quantity, rarity = herbDef and herbDef.rarity or "Common"
        })
    end

    ProgressionService.AddSkillXP(player, "Herbalism", (herbDef and herbDef.xp or 8) * quantity)

    Remotes.HouseResult:FireClient(player, {
        success  = true,
        action   = "harvest_herb",
        herbId   = herbId,
        quantity = quantity,
    })
end

-- ─── GET HOUSE PERK BONUSES ───────────────────────────────────────────────────
-- Called by other services to check housing bonuses
function HousingService.GetHousePerkBonus(player, bonusType)
    local data = DataService.Get(player)
    if not data then return 0 end

    local tier    = data.houseTier or 1
    local bonuses = {
        [2] = { herb_yield = 0.10 },
        [3] = { craft_speed = 0.15 },
        [4] = { fish_gold = 0.20 },
        [5] = { xp_gain = 0.25 },
        [6] = { all_bonus = 0.10 },
        [7] = { all_bonus = 0.20, teleport = true },
    }

    for t = tier, 2, -1 do
        local perk = bonuses[t]
        if perk and perk[bonusType] then
            return perk[bonusType]
        end
    end
    return 0
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function HousingService.Init(deps)
    DataService        = deps.DataService
    CurrencyService    = deps.CurrencyService
    ProgressionService = deps.ProgressionService
    QuestService       = deps.QuestService
    Remotes            = deps.Remotes

    Remotes.HouseUpgrade:Connect(function(player)
        HousingService.OnUpgradeRequest(player)
    end)
    Remotes.PlaceFurniture:Connect(function(player, furnitureId, x, y, z, rotation)
        HousingService.OnPlaceFurniture(player, tostring(furnitureId), x, y, z, rotation)
    end)
    Remotes.RemoveFurniture:Connect(function(player, index)
        HousingService.OnRemoveFurniture(player, tonumber(index))
    end)
    Remotes.PlantHerb:Connect(function(player, herbId)
        HousingService.OnPlantHerb(player, tostring(herbId))
    end)
    Remotes.HarvestHerb:Connect(function(player, index)
        HousingService.OnHarvestHerb(player, tonumber(index))
    end)
end

return HousingService
