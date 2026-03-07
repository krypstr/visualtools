--[[
    IslandService.lua — Hexflow
    Manages island discovery, access gating, and travel.
      • Validates player level before allowing island entry
      • Tracks which islands each player has discovered
      • Handles hidden island unlock via special key items
      • Fires RemoteEvent when a player discovers a new island
]]

local IslandData      = require(game.ReplicatedStorage.Modules.IslandData)
local GameConfig      = require(game.ReplicatedStorage.Modules.GameConfig)

local IslandService   = {}

local DataService, ProgressionService, QuestService, Remotes

-- ─── TRAVEL REQUEST ───────────────────────────────────────────────────────────
-- Client fires "TravelRequest" with targetIslandId
function IslandService.OnTravelRequest(player, islandId)
    local data = DataService.Get(player)
    if not data then return end

    local island = IslandData.FindById(islandId)
    if not island then
        Remotes.TravelResult:FireClient(player, { success = false, message = "Unknown island." })
        return
    end

    -- Level gate check
    local levelGate = GameConfig.ISLAND_LEVEL_GATES[islandId] or island.levelReq or 0
    if data.level < levelGate then
        Remotes.TravelResult:FireClient(player, {
            success = false,
            message = "You need to be Level " .. levelGate .. " to visit " .. island.name .. ".",
            requiredLevel = levelGate,
        })
        return
    end

    -- Hidden island: check for unlock item
    if island.hidden then
        local unlockItem = island.unlockItem
        local hasKey = false
        for _, slot in ipairs(data.inventory) do
            if slot.id == unlockItem then hasKey = true break end
        end
        if not hasKey then
            Remotes.TravelResult:FireClient(player, {
                success = false,
                message = island.name .. " is a hidden island. You need a special item to access it.",
            })
            return
        end
    end

    -- First-time discovery bonus
    local isNew = not (data.discoveredIslands and data.discoveredIslands[islandId])
    if isNew then
        data.discoveredIslands = data.discoveredIslands or {}
        data.discoveredIslands[islandId] = true
        data.stats.totalIslandsVisited = (data.stats.totalIslandsVisited or 0) + 1

        -- XP bonus for first discovery
        ProgressionService.AddXP(player, GameConfig.XP_SOURCES.ISLAND_DISCOVER)
        ProgressionService.AddSkillXP(player, "Exploration", 50)

        -- Quest progress
        if QuestService then
            QuestService.OnObjectiveProgress(player, "discover", islandId, 1)
            QuestService.OnObjectiveProgress(player, "discover", "any_new", 1)
        end

        -- Announce discovery for notable islands
        local notableIslands = { "void_rift", "celestial_archive", "astral_plane", "abyssal_trench" }
        for _, notable in ipairs(notableIslands) do
            if islandId == notable then
                Remotes.ServerAnnouncement:FireAllClients(
                    "🏝️ " .. player.Name .. " has discovered " .. island.name .. "!"
                )
                break
            end
        end
    end

    -- Allow travel
    Remotes.TravelResult:FireClient(player, {
        success   = true,
        islandId  = islandId,
        isNew     = isNew,
        island    = {
            name        = island.name,
            biome       = island.biome,
            description = island.description,
        },
    })
end

-- ─── GET MAP DATA ─────────────────────────────────────────────────────────────
-- Client requests the world map; returns all islands with lock status
function IslandService.OnMapRequest(player)
    local data = DataService.Get(player)
    if not data then return end

    local mapData = {}
    for _, island in ipairs(IslandData.ISLANDS) do
        local levelGate = GameConfig.ISLAND_LEVEL_GATES[island.id] or island.levelReq or 0
        local discovered = data.discoveredIslands and data.discoveredIslands[island.id] or false
        local locked = data.level < levelGate

        table.insert(mapData, {
            id          = island.id,
            name        = island.name,
            biome       = island.biome,
            levelReq    = levelGate,
            hidden      = island.hidden,
            discovered  = discovered,
            locked      = locked,
        })
    end

    Remotes.MapData:FireClient(player, mapData)
end

-- ─── CHECK ACCESS (for other services) ───────────────────────────────────────
function IslandService.CanAccess(player, islandId)
    local data = DataService.Get(player)
    if not data then return false end

    local island    = IslandData.FindById(islandId)
    if not island then return false end

    local levelGate = GameConfig.ISLAND_LEVEL_GATES[islandId] or island.levelReq or 0
    if data.level < levelGate then return false end

    if island.hidden then
        local hasKey = false
        for _, slot in ipairs(data.inventory) do
            if slot.id == island.unlockItem then hasKey = true break end
        end
        if not hasKey then return false end
    end

    return true
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function IslandService.Init(deps)
    DataService        = deps.DataService
    ProgressionService = deps.ProgressionService
    QuestService       = deps.QuestService
    Remotes            = deps.Remotes

    Remotes.TravelRequest:Connect(function(player, islandId)
        IslandService.OnTravelRequest(player, tostring(islandId))
    end)
    Remotes.MapRequest:Connect(function(player)
        IslandService.OnMapRequest(player)
    end)
end

return IslandService
