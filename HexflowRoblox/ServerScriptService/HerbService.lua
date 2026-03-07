--[[
    HerbService.lua — Hexflow
    Manages herb node spawning, collection, and respawn timers.
    Each island has a set of herb nodes represented as Part instances
    in the world. Collection is server-authoritative.
]]

local HerbData        = require(game.ReplicatedStorage.Modules.HerbData)
local GameConfig      = require(game.ReplicatedStorage.Modules.GameConfig)
local RaritySystem    = require(game.ReplicatedStorage.Modules.RaritySystem)

local HerbService     = {}

local DataService, CurrencyService, ProgressionService, QuestService, Remotes

-- Track respawn timers: [nodePartName] = osTime when it respawns
local nodeRespawnTimers = {}
-- Track which herbs are active per node: [nodePartName] = herbData
local activeNodes = {}

-- ─── REGISTER NODE ────────────────────────────────────────────────────────────
-- Called during world setup for each herb node Part in the workspace.
-- node: a Part/Model tagged with "HerbNode", with attributes:
--   IslandId (string), NodeId (string)
function HerbService.RegisterNode(node)
    local islandId = node:GetAttribute("IslandId")
    local nodeId   = node.Name

    if not islandId then
        warn("[HerbService] Node missing IslandId attribute: " .. node:GetFullName())
        return
    end

    local availableHerbs = HerbData.GetHerbsForIsland(islandId)
    if #availableHerbs == 0 then return end

    -- Pick a random herb for this node on spawn
    local herb = availableHerbs[math.random(1, #availableHerbs)]
    activeNodes[nodeId] = herb

    -- Apply visual (set colour based on rarity via Attributes)
    node:SetAttribute("HerbId",  herb.id)
    node:SetAttribute("Rarity",  herb.rarity)
    node:SetAttribute("Active",  true)
end

-- ─── COLLECT REQUEST ──────────────────────────────────────────────────────────
-- Client fires "HerbCollect" RemoteEvent with the nodeId (Part name)
function HerbService.OnCollectRequest(player, nodeId)
    local data = DataService.Get(player)
    if not data then return end

    -- Node must be active
    if not activeNodes[nodeId] then
        Remotes.HerbCollectResult:FireClient(player, { success = false, message = "Node already harvested." })
        return
    end

    -- Respawn guard
    if nodeRespawnTimers[nodeId] and os.time() < nodeRespawnTimers[nodeId] then
        Remotes.HerbCollectResult:FireClient(player, { success = false, message = "Node already harvested." })
        return
    end

    local herb = activeNodes[nodeId]

    -- Herbalism skill bonus → yield multiplier
    local skillBonus = ProgressionService.GetSkillBonus(player, "Herbalism", "yield_bonus")
    local quantity   = 1
    if math.random() < skillBonus then quantity = 2 end  -- chance to get double

    -- Gold value (herbs sell value calculated on sell; here grant small gold instantly)
    local goldEarned = math.floor(herb.baseGold * RaritySystem.GetGoldMultiplier(herb.rarity) * 0.5)
    CurrencyService.AddGoldWithBoosts(player, goldEarned)

    -- XP
    local xpAmount = herb.xp or 8
    ProgressionService.AddXP(player, xpAmount)
    ProgressionService.AddSkillXP(player, "Herbalism", xpAmount)

    -- Stats
    data.stats.totalHerbsCollected = (data.stats.totalHerbsCollected or 0) + quantity

    -- Add to inventory
    local found = false
    for _, slot in ipairs(data.inventory) do
        if slot.id == herb.id then
            slot.quantity = slot.quantity + quantity
            found = true
            break
        end
    end
    if not found then
        table.insert(data.inventory, { id = herb.id, quantity = quantity, rarity = herb.rarity })
    end

    -- Quest progress
    if QuestService then
        QuestService.OnObjectiveProgress(player, "collect", herb.id, quantity)
        QuestService.OnObjectiveProgress(player, "collect", "any", quantity)
    end

    -- Deactivate node and schedule respawn
    activeNodes[nodeId] = nil
    local herbSkillLevel = data.skills.Herbalism and data.skills.Herbalism.level or 1
    local respawnTime    = math.max(30, HerbData.RESPAWN_TIME - herbSkillLevel)
    nodeRespawnTimers[nodeId] = os.time() + respawnTime

    -- Schedule respawn (re-picks a random herb from the island)
    local nodeRef = game.Workspace:FindFirstChild(nodeId, true)
    if nodeRef then
        nodeRef:SetAttribute("Active", false)
        task.delay(respawnTime, function()
            if nodeRef and nodeRef.Parent then
                -- Re-pick a herb for this node
                local islandId = nodeRef:GetAttribute("IslandId")
                local pool     = HerbData.GetHerbsForIsland(islandId)
                if #pool > 0 then
                    local newHerb = pool[math.random(1, #pool)]
                    activeNodes[nodeId] = newHerb
                    nodeRef:SetAttribute("HerbId",  newHerb.id)
                    nodeRef:SetAttribute("Rarity",  newHerb.rarity)
                    nodeRef:SetAttribute("Active",  true)
                end
            end
        end)
    end

    -- Rare herb server announcement
    if herb.rarity == "Legendary" or herb.rarity == "Mythical" then
        Remotes.ServerAnnouncement:FireAllClients(
            "🌿 " .. player.Name .. " discovered a " .. herb.name .. " (" .. herb.rarity .. ")!"
        )
    end

    Remotes.HerbCollectResult:FireClient(player, {
        success    = true,
        herb       = herb,
        quantity   = quantity,
        goldEarned = goldEarned,
        xpEarned   = xpAmount,
    })
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function HerbService.Init(deps)
    DataService        = deps.DataService
    CurrencyService    = deps.CurrencyService
    ProgressionService = deps.ProgressionService
    QuestService       = deps.QuestService
    Remotes            = deps.Remotes

    Remotes.HerbCollect:Connect(function(player, nodeId)
        HerbService.OnCollectRequest(player, tostring(nodeId))
    end)

    -- Auto-register all existing herb nodes in workspace
    task.spawn(function()
        task.wait(2)  -- wait for world to load
        local tagged = game:GetService("CollectionService"):GetTagged("HerbNode")
        for _, node in ipairs(tagged) do
            HerbService.RegisterNode(node)
        end
    end)
end

return HerbService
