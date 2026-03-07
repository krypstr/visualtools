--[[
    EventService.lua — Hexflow
    Schedules and manages random world events:
      • Roaming Boss spawns on islands (optional combat, large gold rewards)
      • Blood Moon events (increased rare drops, special spawns)
      • Magical Ocean Storms (ocean danger zones)
      • Ancient Shipwreck (treasure event)
      • Sea Serpent Surge (multi-player ocean event)
      • World Boss spawns (server-wide, Tier 4, massive rewards)

    All boss encounters are OPTIONAL. Players are notified but
    can ignore events completely. Rewards are large to entice participation.
]]

local IslandData      = require(game.ReplicatedStorage.Modules.IslandData)
local GameConfig      = require(game.ReplicatedStorage.Modules.GameConfig)

local EventService    = {}

local DataService, CurrencyService, ProgressionService, QuestService, SpawnService, Remotes
local Players

-- ─── EVENT STATE ──────────────────────────────────────────────────────────────
local activeEvents      = {}  -- list of { type, islandId, bossInstanceId, endTime }
local nextEventTime     = 0
local bloodMoonActive   = false
local bloodMoonEndTime  = 0

-- ─── EVENT TYPES ──────────────────────────────────────────────────────────────
local EVENT_TYPES = {
    "ROAMING_BOSS",
    "BLOOD_MOON",
    "OCEAN_STORM",
    "SHIPWRECK",
    "SEA_SERPENT_SURGE",
    "WORLD_BOSS",
}

-- ─── HELPER: pick random island ───────────────────────────────────────────────
local function pickRandomIsland(minTier)
    local eligible = {}
    for _, island in ipairs(IslandData.ISLANDS) do
        if not island.hidden and (island.levelReq or 0) >= (minTier or 0) then
            table.insert(eligible, island)
        end
    end
    if #eligible == 0 then return IslandData.ISLANDS[1] end
    return eligible[math.random(1, #eligible)]
end

-- ─── ROAMING BOSS EVENT ───────────────────────────────────────────────────────
local function startRoamingBossEvent()
    local island = pickRandomIsland(0)
    if not island or not island.bosses or #island.bosses == 0 then return end

    -- Pick a random boss from that island (non-tier4 for roaming)
    local eligible = {}
    for _, b in ipairs(island.bosses) do
        if b.tier < 4 then table.insert(eligible, b) end
    end
    if #eligible == 0 then return end

    local bossDef = eligible[math.random(1, #eligible)]
    local bossData = IslandData.FindBossById(bossDef.bossId)
    if not bossData then return end

    -- Register a boss monster instance via SpawnService
    local instanceId = SpawnService.SpawnBoss(island.id, bossData)

    -- Announce to all players nearby (within island or server if notable)
    local msg = "⚠️ A " .. bossData.name .. " has appeared on " .. island.name .. "! Defeat it for "
        .. bossDef.goldReward .. " gold! (Optional)"
    Remotes.ServerAnnouncement:FireAllClients(msg)

    local event = {
        type         = "ROAMING_BOSS",
        islandId     = island.id,
        bossId       = bossDef.bossId,
        bossName     = bossData.name,
        instanceId   = instanceId,
        goldReward   = bossDef.goldReward,
        endTime      = os.time() + 600,  -- boss despawns after 10 min if not killed
    }
    table.insert(activeEvents, event)

    -- Auto-despawn if not killed
    task.delay(600, function()
        for i, e in ipairs(activeEvents) do
            if e.instanceId == instanceId then
                table.remove(activeEvents, i)
                Remotes.EventEnded:FireAllClients({ type = "ROAMING_BOSS", islandId = island.id })
                break
            end
        end
    end)
end

-- ─── WORLD BOSS EVENT ─────────────────────────────────────────────────────────
local function startWorldBossEvent()
    -- World bosses only spawn on high-level islands
    local highIslands = { "astral_plane", "void_rift", "abyssal_trench", "celestial_archive" }
    local islandId    = highIslands[math.random(1, #highIslands)]
    local island      = IslandData.FindById(islandId)
    if not island then return end

    -- Find a tier-4 boss for this island
    local bossDef
    for _, b in ipairs(island.bosses or {}) do
        if b.tier == 4 then bossDef = b break end
    end
    if not bossDef then return end

    local bossData = IslandData.FindBossById(bossDef.bossId)
    if not bossData then return end

    local instanceId = SpawnService.SpawnBoss(islandId, bossData)

    -- SERVER-WIDE announcement for world bosses
    local msg = "🌍 WORLD BOSS: " .. bossData.name .. " has appeared at " .. island.name
        .. "! Rewards: " .. bossDef.goldReward .. " gold + rare loot! (Optional)"
    Remotes.ServerAnnouncement:FireAllClients(msg)

    local event = {
        type       = "WORLD_BOSS",
        islandId   = islandId,
        bossId     = bossDef.bossId,
        bossName   = bossData.name,
        instanceId = instanceId,
        goldReward = bossDef.goldReward,
        endTime    = os.time() + 1800,  -- 30 min window
    }
    table.insert(activeEvents, event)

    -- Auto-despawn
    task.delay(1800, function()
        for i, e in ipairs(activeEvents) do
            if e.instanceId == instanceId then
                table.remove(activeEvents, i)
                Remotes.ServerAnnouncement:FireAllClients("The " .. bossData.name .. " has retreated.")
                Remotes.EventEnded:FireAllClients({ type = "WORLD_BOSS" })
                break
            end
        end
    end)
end

-- ─── BLOOD MOON EVENT ─────────────────────────────────────────────────────────
local function startBloodMoonEvent()
    if bloodMoonActive then return end

    bloodMoonActive  = true
    bloodMoonEndTime = os.time() + 600  -- 10 minutes

    Remotes.ServerAnnouncement:FireAllClients(
        "🌑 BLOOD MOON RISES! All rare drop rates doubled for 10 minutes! Phantom Atoll portal is open!"
    )
    Remotes.EventStarted:FireAllClients({ type = "BLOOD_MOON", duration = 600 })

    task.delay(600, function()
        bloodMoonActive = false
        Remotes.EventEnded:FireAllClients({ type = "BLOOD_MOON" })
        Remotes.ServerAnnouncement:FireAllClients("The Blood Moon has passed.")
    end)
end

-- ─── OCEAN STORM EVENT ────────────────────────────────────────────────────────
local function startOceanStormEvent()
    local stormZones = { "storm_reaches", "ocean_zone_2", "ocean_zone_4" }
    local zone       = stormZones[math.random(1, #stormZones)]
    local duration   = math.random(180, 360)

    Remotes.ServerAnnouncement:FireAllClients(
        "⛈️ A magical storm is raging near " .. zone .. "! Storm Resistance Potion recommended."
    )
    Remotes.EventStarted:FireAllClients({ type = "OCEAN_STORM", zone = zone, duration = duration })

    task.delay(duration, function()
        Remotes.EventEnded:FireAllClients({ type = "OCEAN_STORM", zone = zone })
    end)
end

-- ─── SHIPWRECK EVENT ──────────────────────────────────────────────────────────
local function startShipwreckEvent()
    local island = pickRandomIsland(0)
    local duration = 300  -- 5 min to loot

    Remotes.ServerAnnouncement:FireAllClients(
        "🚢 An Ancient Shipwreck has appeared near " .. island.name .. "! Find it for treasure! (5 minutes)"
    )
    Remotes.EventStarted:FireAllClients({
        type     = "SHIPWRECK",
        islandId = island.id,
        duration = duration,
    })

    task.delay(duration, function()
        Remotes.EventEnded:FireAllClients({ type = "SHIPWRECK" })
    end)
end

-- ─── SEA SERPENT SURGE ────────────────────────────────────────────────────────
local function startSeaSerpentSurge()
    local duration = 240

    Remotes.ServerAnnouncement:FireAllClients(
        "🐉 Sea Serpents are surging through the ocean! Defeat them for massive gold rewards! (Optional)"
    )
    Remotes.EventStarted:FireAllClients({ type = "SEA_SERPENT_SURGE", duration = duration })

    -- Trigger encounters for all currently-ocean players
    for _, player in ipairs(Players:GetPlayers()) do
        -- Only players who are traveling by boat/broom over ocean
        -- (In full implementation, check character position against ocean bounds)
        SpawnService.TriggerSeaMonsterEncounter(player, "Hard")
    end

    task.delay(duration, function()
        Remotes.EventEnded:FireAllClients({ type = "SEA_SERPENT_SURGE" })
    end)
end

-- ─── IS BLOOD MOON ACTIVE ─────────────────────────────────────────────────────
function EventService.IsBloodMoonActive()
    return bloodMoonActive and os.time() < bloodMoonEndTime
end

-- Returns 2.0 during Blood Moon (doubles rare drops), 1.0 otherwise
function EventService.GetDropRateMultiplier()
    return EventService.IsBloodMoonActive() and 2.0 or 1.0
end

-- ─── ON BOSS DEFEATED (called by SpawnService) ────────────────────────────────
function EventService.OnBossDefeated(player, instanceId, bossData)
    -- Find and remove the event
    for i, event in ipairs(activeEvents) do
        if event.instanceId == instanceId then
            -- Grant the event gold reward (on top of SpawnService base gold)
            local bonus = event.goldReward or 0
            if bonus > 0 then
                CurrencyService.AddGoldWithBoosts(player, bonus)
            end

            -- Quest progress for boss kill
            if QuestService then
                local boss = IslandData.FindBossById(event.bossId)
                if boss then
                    QuestService.OnObjectiveProgress(player, "kill", event.bossId, 1)
                    QuestService.OnObjectiveProgress(player, "kill", "tier" .. boss.tier .. "_boss", 1)
                end
            end

            table.remove(activeEvents, i)
            Remotes.EventEnded:FireAllClients({ type = event.type, bossName = event.bossName })
            Remotes.ServerAnnouncement:FireAllClients(
                "🏆 " .. player.Name .. " has defeated the " .. (event.bossName or "boss") .. "!"
            )
            break
        end
    end
end

-- ─── MAIN EVENT LOOP ──────────────────────────────────────────────────────────
local function eventLoop()
    while true do
        local waitTime = math.random(
            GameConfig.WORLD_EVENT_INTERVAL_MIN,
            GameConfig.WORLD_EVENT_INTERVAL_MAX
        )
        task.wait(waitTime)

        -- Randomly pick an event type
        local weights = {
            ROAMING_BOSS      = 35,
            BLOOD_MOON        = 10,
            OCEAN_STORM       = 20,
            SHIPWRECK         = 20,
            SEA_SERPENT_SURGE = 10,
            WORLD_BOSS        = 5,
        }
        local total = 0
        for _, w in pairs(weights) do total = total + w end

        local roll = math.random(1, total)
        local cumulative = 0
        local chosen

        for evType, w in pairs(weights) do
            cumulative = cumulative + w
            if roll <= cumulative then chosen = evType break end
        end

        if chosen == "ROAMING_BOSS"       then startRoamingBossEvent()
        elseif chosen == "BLOOD_MOON"     then startBloodMoonEvent()
        elseif chosen == "OCEAN_STORM"    then startOceanStormEvent()
        elseif chosen == "SHIPWRECK"      then startShipwreckEvent()
        elseif chosen == "SEA_SERPENT_SURGE" then startSeaSerpentSurge()
        elseif chosen == "WORLD_BOSS"     then startWorldBossEvent()
        end
    end
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function EventService.Init(deps)
    DataService        = deps.DataService
    CurrencyService    = deps.CurrencyService
    ProgressionService = deps.ProgressionService
    QuestService       = deps.QuestService
    SpawnService       = deps.SpawnService
    Remotes            = deps.Remotes
    Players            = game:GetService("Players")

    -- Expose OnBossDefeated to SpawnService
    SpawnService.SetEventCallback(EventService.OnBossDefeated)

    task.spawn(eventLoop)
end

return EventService
