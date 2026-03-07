--[[
    SpawnService.lua — Hexflow
    Manages NPC enemy and ambient monster spawning on islands.
    Ambient monsters patrol islands and are optional combat targets.
    Monsters give gold, XP, and loot on defeat — but combat is optional.
    Sea monster spawns in dangerous ocean zones.
]]

local IslandData      = require(game.ReplicatedStorage.Modules.IslandData)
local GameConfig      = require(game.ReplicatedStorage.Modules.GameConfig)
local RaritySystem    = require(game.ReplicatedStorage.Modules.RaritySystem)

local SpawnService    = {}

local DataService, CurrencyService, ProgressionService, QuestService, Remotes

-- Track spawned monsters: [instanceId] = { monsterId, islandId, hp, maxHp }
local spawnedMonsters = {}
local nextInstanceId  = 1

-- ─── DIFFICULTY STATS ─────────────────────────────────────────────────────────
local DIFFICULTY_STATS = {
    Easy   = { hp = 200,   damage = 10, goldMin = 50,  goldMax = 200  },
    Medium = { hp = 800,   damage = 25, goldMin = 200, goldMax = 600  },
    Hard   = { hp = 2500,  damage = 60, goldMin = 500, goldMax = 1500 },
}

-- ─── SPAWN AMBIENT MONSTER ────────────────────────────────────────────────────
function SpawnService.SpawnAmbientMonster(islandId, monsterDef)
    local stats = DIFFICULTY_STATS[monsterDef.difficulty] or DIFFICULTY_STATS.Easy
    local instanceId = nextInstanceId
    nextInstanceId   = nextInstanceId + 1

    spawnedMonsters[instanceId] = {
        monsterId  = monsterDef.monsterId,
        islandId   = islandId,
        hp         = stats.hp,
        maxHp      = stats.hp,
        difficulty = monsterDef.difficulty,
        stats      = stats,
    }

    -- In a real game this would also create a Model in workspace.
    -- Here we register the data and the EventService triggers respawns.
    return instanceId
end

-- ─── PLAYER ATTACKS MONSTER ───────────────────────────────────────────────────
-- Client fires "AttackMonster" with instanceId, spellId
function SpawnService.OnAttackRequest(player, instanceId, spellId)
    local monster = spawnedMonsters[instanceId]
    if not monster then
        Remotes.CombatResult:FireClient(player, { success = false, message = "Monster not found." })
        return
    end

    local data = DataService.Get(player)
    if not data then return end

    -- Calculate spell damage (simplified; full combat uses SpellData)
    local SpellData = require(game.ReplicatedStorage.Modules.SpellData)
    local spell     = SpellData.FindById(spellId)

    local damage = 10  -- base unarmed
    if spell then
        damage = spell.damage or 10
        -- Apply Magic skill bonus
        local magicBonus = ProgressionService.GetSkillBonus(player, "Magic", "spell_power")
        damage           = math.floor(damage * (1 + magicBonus))
    end

    -- Apply damage
    monster.hp = math.max(0, monster.hp - damage)

    -- Broadcast health update to all players on the island
    Remotes.MonsterHealthUpdate:FireAllClients(instanceId, monster.hp, monster.maxHp)

    if monster.hp <= 0 then
        -- Monster defeated
        SpawnService._onMonsterDefeated(player, instanceId, monster)
    else
        Remotes.CombatResult:FireClient(player, {
            success   = true,
            damage    = damage,
            monsterHp = monster.hp,
        })
    end
end

-- ─── MONSTER DEFEATED ─────────────────────────────────────────────────────────
function SpawnService._onMonsterDefeated(player, instanceId, monster)
    spawnedMonsters[instanceId] = nil

    local data = DataService.Get(player)
    if not data then return end

    -- Gold reward
    local stats    = monster.stats
    local gold     = math.random(stats.goldMin, stats.goldMax)
    CurrencyService.AddGoldWithBoosts(player, gold)

    -- XP reward
    local xp = GameConfig.XP_SOURCES.MONSTER_KILL or 200
    ProgressionService.AddXP(player, xp)
    ProgressionService.AddSkillXP(player, "Combat", xp)

    -- Stats
    data.stats.totalBossesDefeated = (data.stats.totalBossesDefeated or 0) + 1

    -- Quest progress (ambient monsters count as general kills)
    if QuestService then
        QuestService.OnObjectiveProgress(player, "kill", monster.monsterId, 1)
    end

    Remotes.CombatResult:FireClient(player, {
        success     = true,
        defeated    = true,
        goldEarned  = gold,
        xpEarned    = xp,
        monsterId   = monster.monsterId,
    })

    -- Schedule respawn (3–5 minutes)
    task.delay(math.random(180, 300), function()
        local island = IslandData.FindById(monster.islandId)
        if island then
            for _, def in ipairs(island.ambientMonsters or {}) do
                if def.monsterId == monster.monsterId then
                    SpawnService.SpawnAmbientMonster(monster.islandId, def)
                    break
                end
            end
        end
    end)
end

-- ─── POPULATE ALL ISLANDS ─────────────────────────────────────────────────────
function SpawnService.PopulateAllIslands()
    for _, island in ipairs(IslandData.ISLANDS) do
        for _, monsterDef in ipairs(island.ambientMonsters or {}) do
            -- Spawn 2-4 of each monster type per island
            local count = math.random(2, 4)
            for _ = 1, count do
                SpawnService.SpawnAmbientMonster(island.id, monsterDef)
            end
        end
    end
end

-- ─── SEA MONSTER ENCOUNTER ────────────────────────────────────────────────────
-- Triggered by EventService when players are in ocean danger zones
function SpawnService.TriggerSeaMonsterEncounter(player, difficulty)
    local diff   = difficulty or "Medium"
    local stats  = DIFFICULTY_STATS[diff] or DIFFICULTY_STATS.Medium
    local instanceId = nextInstanceId
    nextInstanceId   = nextInstanceId + 1

    spawnedMonsters[instanceId] = {
        monsterId  = "sea_monster",
        islandId   = "ocean",
        hp         = stats.hp * 2,
        maxHp      = stats.hp * 2,
        difficulty = diff,
        stats      = { goldMin = stats.goldMin * 2, goldMax = stats.goldMax * 2 },
    }

    Remotes.SeaMonsterEncounter:FireClient(player, {
        instanceId = instanceId,
        difficulty = diff,
        hp         = spawnedMonsters[instanceId].hp,
    })
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function SpawnService.Init(deps)
    DataService        = deps.DataService
    CurrencyService    = deps.CurrencyService
    ProgressionService = deps.ProgressionService
    QuestService       = deps.QuestService
    Remotes            = deps.Remotes

    Remotes.AttackMonster:Connect(function(player, instanceId, spellId)
        SpawnService.OnAttackRequest(player, tonumber(instanceId), tostring(spellId))
    end)

    -- Populate world after brief wait
    task.delay(3, SpawnService.PopulateAllIslands)
end

return SpawnService
