--[[
    FishingService.lua — Hexflow
    Server-side fishing logic:
      • Validates cast requests from clients
      • Performs loot rolls (server-authoritative)
      • Applies skill bonuses and rod bonuses
      • Delivers fish to player inventory and grants XP + gold
      • Detects near-misses and tells client to show "Almost!" UI

    Anti-cheat: client only sends "cast" and "reel" timing signals.
    All loot determination and currency grants happen here.
]]

local FishData        = require(game.ReplicatedStorage.Modules.FishData)
local GameConfig      = require(game.ReplicatedStorage.Modules.GameConfig)
local RaritySystem    = require(game.ReplicatedStorage.Modules.RaritySystem)
local ItemData        = require(game.ReplicatedStorage.Modules.ItemData)

local FishingService  = {}

local DataService, CurrencyService, ProgressionService, InventoryService, QuestService, Remotes

-- Per-player fishing state (prevents duplicate casts)
local activeCasts = {}  -- [userId] = { islandId, castTime }

-- ─── LUCK CALCULATION ─────────────────────────────────────────────────────────
local function getLuckBonus(player, data)
    local fishingSkillLevel = (data.skills.Fishing and data.skills.Fishing.level) or 1

    -- Fishing skill contribution (up to +0.30 at level 100)
    local skillBonus = ProgressionService.GetSkillBonus(player, "Fishing", "rare_chance")

    -- Equipped rod contribution
    local rodId = data.equippedItems and data.equippedItems.rod
    local rodBonus = 0
    if rodId then
        for _, rod in ipairs(ItemData.FISHING_RODS) do
            if rod.id == rodId then
                rodBonus = rod.luckBonus or 0
                break
            end
        end
    end

    -- Equipped charm contribution
    local charmBonus = 0
    for _, slotKey in ipairs({ "charm1", "charm2" }) do
        local charmId = data.equippedItems and data.equippedItems[slotKey]
        if charmId then
            for _, charm in ipairs(ItemData.CHARMS) do
                if charm.id == charmId then
                    charmBonus = charmBonus + (charm.buff and charm.buff.fishLuck or 0)
                    break
                end
            end
        end
    end

    -- Active fishing luck boost
    local boostBonus = 0
    local now = os.time()
    for _, boost in ipairs(data.activeBoosts or {}) do
        if boost.boostType == "FISHING_LUCK" and boost.expiresAt > now then
            boostBonus = 0.30  -- flat +30% from boost
            break
        end
    end

    return skillBonus + rodBonus + charmBonus + boostBonus
end

-- ─── CAST REQUEST (client fires RemoteEvent "FishingCast") ────────────────────
function FishingService.OnCastRequest(player, islandId)
    local userId = tostring(player.UserId)
    if activeCasts[userId] then return end  -- already casting

    local data = DataService.Get(player)
    if not data then return end

    -- Validate player is on this island (IslandService would check this)
    -- For now we trust the islandId from client (validated in IslandService separately)

    activeCasts[userId] = { islandId = islandId, castTime = tick() }

    -- Tell client to start mini-game timer
    local fishingSkill = (data.skills.Fishing and data.skills.Fishing.level) or 1
    local windowTime   = math.max(0.8, GameConfig.FISHING_WINDOW_TIME - (fishingSkill * 0.01))
    Remotes.FishingStarted:FireClient(player, {
        castTime   = GameConfig.FISHING_CAST_TIME,
        windowTime = windowTime,
    })
end

-- ─── REEL REQUEST (client fires RemoteEvent "FishingReel") ───────────────────
-- success: bool (did client click within the timing window?)
function FishingService.OnReelRequest(player, success)
    local userId = tostring(player.UserId)
    local cast   = activeCasts[userId]
    if not cast then return end

    -- Clear cast state immediately to prevent spam
    activeCasts[userId] = nil

    local data = DataService.Get(player)
    if not data then return end

    if not success then
        -- Fish got away
        Remotes.FishingResult:FireClient(player, { success = false, message = "The fish got away!" })
        return
    end

    -- Get fish pool for this island
    local islandId  = cast.islandId
    local fishPool  = FishData.GetFishForIsland(islandId)
    if #fishPool == 0 then return end

    -- Roll for fish using luck
    local luckBonus = getLuckBonus(player, data)
    local fish, roll = RaritySystem.PickFromPool(fishPool, luckBonus)

    -- Calculate gold
    local baseGold  = fish.baseGold
    local rarityMult= RaritySystem.GetGoldMultiplier(fish.rarity)
    local goldEarned= math.floor(baseGold * rarityMult)

    -- Apply gold boosts
    _, goldEarned = CurrencyService.AddGoldWithBoosts(player, goldEarned)

    -- XP
    local xpKey     = "FISH_" .. string.upper(fish.rarity)
    local xpAmount  = GameConfig.XP_SOURCES[xpKey] or 5
    ProgressionService.AddXP(player, xpAmount)
    ProgressionService.AddSkillXP(player, "Fishing", xpAmount)

    -- Stats
    data.stats.totalFishCaught = (data.stats.totalFishCaught or 0) + 1

    -- Add fish to inventory
    local found = false
    for _, slot in ipairs(data.inventory) do
        if slot.id == fish.id then
            slot.quantity = slot.quantity + 1
            found = true
            break
        end
    end
    if not found then
        table.insert(data.inventory, { id = fish.id, quantity = 1, rarity = fish.rarity })
    end

    -- Quest progress
    if QuestService then
        QuestService.OnObjectiveProgress(player, "catch", fish.id, 1)
        QuestService.OnObjectiveProgress(player, "catch", "any", 1)
    end

    -- Near-miss detection (psychology: show "So close!" if roll almost Legendary)
    local nearMiss = RaritySystem.IsNearMiss(roll, luckBonus)

    -- Server-wide announcement for Mythical catches
    if fish.rarity == "Mythical" then
        Remotes.ServerAnnouncement:FireAllClients(
            "✨ " .. player.Name .. " just caught a " .. fish.name .. " — a Mythical fish! ✨"
        )
    end

    -- Tell client the result
    Remotes.FishingResult:FireClient(player, {
        success     = true,
        fish        = fish,
        goldEarned  = goldEarned,
        xpEarned    = xpAmount,
        nearMiss    = nearMiss,
    })
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function FishingService.Init(deps)
    DataService        = deps.DataService
    CurrencyService    = deps.CurrencyService
    ProgressionService = deps.ProgressionService
    QuestService       = deps.QuestService
    Remotes            = deps.Remotes

    Remotes.FishingCast:Connect(function(player, islandId)
        FishingService.OnCastRequest(player, islandId)
    end)
    Remotes.FishingReel:Connect(function(player, success)
        FishingService.OnReelRequest(player, success == true)
    end)
end

return FishingService
