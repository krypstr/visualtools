--[[
    GameConfig.lua — Hexflow
    Master constants file. All game balance numbers live here.
    Reference this from every service; never hardcode values elsewhere.
]]

local GameConfig = {}

-- ─── XP & LEVELLING ────────────────────────────────────────────────────────
-- XP required to reach level N uses: BASE * (N ^ EXPONENT)
GameConfig.XP_BASE   = 100
GameConfig.XP_EXPONENT = 1.6   -- ~steep enough to feel like progress per hour

function GameConfig.XPToReachLevel(level)
    if level <= 1 then return 0 end
    return math.floor(GameConfig.XP_BASE * (level ^ GameConfig.XP_EXPONENT))
end

-- ─── XP SOURCES ────────────────────────────────────────────────────────────
GameConfig.XP_SOURCES = {
    FISH_COMMON       = 5,
    FISH_UNCOMMON     = 15,
    FISH_RARE         = 35,
    FISH_EPIC         = 75,
    FISH_LEGENDARY    = 150,
    FISH_MYTHICAL     = 300,
    HERB_COLLECT      = 8,
    HERB_RARE         = 25,
    CRAFT_BASIC       = 20,
    CRAFT_ADVANCED    = 80,
    CRAFT_LEGENDARY   = 200,
    QUEST_EASY        = 75,
    QUEST_MEDIUM      = 250,
    QUEST_HARD        = 750,
    QUEST_LEGENDARY   = 3000,
    RITUAL_BASIC      = 150,
    RITUAL_ADVANCED   = 500,
    RITUAL_GRAND      = 1500,
    TOURNAMENT_WIN    = 2000,
    TOURNAMENT_LOSS   = 300,
    ISLAND_DISCOVER   = 500,
    BOSS_KILL         = 2500,
    BOSS_WORLD        = 8000,
    MONSTER_KILL      = 200,
}

-- ─── SKILL LEVELS ──────────────────────────────────────────────────────────
GameConfig.SKILL_MAX_LEVEL = 100
-- XP to reach skill level N: SKILL_BASE * N ^ SKILL_EXP
GameConfig.SKILL_XP_BASE = 50
GameConfig.SKILL_XP_EXPONENT = 1.4

function GameConfig.SkillXPToReachLevel(level)
    if level <= 1 then return 0 end
    return math.floor(GameConfig.SKILL_XP_BASE * (level ^ GameConfig.SKILL_XP_EXPONENT))
end

GameConfig.SKILLS = {
    "Fishing", "Herbalism", "Crafting", "Combat", "Magic", "Exploration", "Trading"
}

-- Bonus per 10 skill levels (shown as %)
GameConfig.SKILL_BONUSES = {
    Fishing     = { gold_bonus = 0.05, rare_chance = 0.02, xp_bonus = 0.03 },
    Herbalism   = { yield_bonus = 0.05, rare_chance = 0.03, xp_bonus = 0.02 },
    Crafting    = { speed_bonus = 0.05, quality_bonus = 0.03, xp_bonus = 0.02 },
    Combat      = { damage_bonus = 0.05, defense_bonus = 0.02, xp_bonus = 0.03 },
    Magic       = { spell_power = 0.06, cooldown_reduce = 0.02, xp_bonus = 0.03 },
    Exploration = { move_speed = 0.03, rare_island_chance = 0.01, xp_bonus = 0.02 },
    Trading     = { sell_bonus = 0.04, buy_discount = 0.02, xp_bonus = 0.02 },
}

-- ─── CURRENCY ──────────────────────────────────────────────────────────────
GameConfig.STARTING_GOLD          = 100
GameConfig.STARTING_MOON_CRYSTALS = 0

-- Ad rewards (per ad watch, max DAILY_AD_LIMIT per day)
GameConfig.AD_GOLD_REWARD          = 100
GameConfig.AD_MOON_CRYSTAL_REWARD  = 10
GameConfig.DAILY_AD_LIMIT          = 20  -- max watches per 24h

-- Ad boost durations (seconds)
GameConfig.AD_BOOSTS = {
    GOLD_BOOST      = { multiplier = 1.5, duration = 900  },  -- 15 min
    XP_BOOST        = { multiplier = 2.0, duration = 1200 },  -- 20 min
    FISHING_LUCK    = { multiplier = 1.8, duration = 600  },  -- 10 min
    CRAFT_SPEED     = { multiplier = 2.0, duration = 600  },
}

-- ─── RARITY SYSTEM ─────────────────────────────────────────────────────────
-- Weight out of 10000 for random rolls
GameConfig.RARITY_WEIGHTS = {
    Common    = 5500,
    Uncommon  = 2500,
    Rare      = 1200,
    Epic      = 500,
    Legendary = 200,
    Mythical  = 100,
}

GameConfig.RARITY_COLORS = {
    Common    = Color3.fromRGB(180, 180, 180),
    Uncommon  = Color3.fromRGB(80, 200, 80),
    Rare      = Color3.fromRGB(60, 120, 255),
    Epic      = Color3.fromRGB(163, 53, 238),
    Legendary = Color3.fromRGB(255, 170, 0),
    Mythical  = Color3.fromRGB(255, 50, 50),
}

GameConfig.RARITY_GOLD_MULTIPLIERS = {
    Common    = 1.0,
    Uncommon  = 2.0,
    Rare      = 4.0,
    Epic      = 8.0,
    Legendary = 20.0,
    Mythical  = 50.0,
}

-- ─── ISLAND LEVEL GATES ────────────────────────────────────────────────────
-- Keyed by island ID defined in IslandData
GameConfig.ISLAND_LEVEL_GATES = {
    starter_isle     = 0,
    coral_reef       = 10,
    whispering_mangrove = 20,
    storm_reaches    = 30,
    sunken_temple    = 45,
    ember_peak       = 60,
    crystal_caverns  = 80,
    obsidian_shore   = 110,
    void_rift        = 150,
    celestial_archive= 250,
    astral_plane     = 400,
    -- hidden islands (discovered, not level-gated, but require quest/key)
    phantom_atoll    = 0,   -- requires Phantom Map item
    witches_grotto   = 0,   -- requires Grotto Key
    sky_sanctuary    = 0,   -- requires Sky Crystal
    abyssal_trench   = 0,   -- requires Trident Key
    echo_island      = 0,   -- requires Echo Stone
}

-- ─── WORLD BOSS / MONSTER EVENTS ───────────────────────────────────────────
-- Random monster encounters that spawn on islands (optional combat)
GameConfig.WORLD_EVENT_INTERVAL_MIN  = 300   -- 5 min min between events on a server
GameConfig.WORLD_EVENT_INTERVAL_MAX  = 600   -- 10 min max
GameConfig.BOSS_SPAWN_CHANCE         = 0.30  -- 30% chance event is a roaming boss
GameConfig.MONSTER_GOLD_BASE         = 500
GameConfig.BOSS_GOLD_BASE            = 5000  -- scales with boss tier

-- Boss gold multiplier by tier
GameConfig.BOSS_TIER_MULTIPLIERS = {
    [1] = 1.0,   -- Minor boss   ~5,000 gold
    [2] = 2.5,   -- Major boss  ~12,500 gold
    [3] = 5.0,   -- Grand boss  ~25,000 gold
    [4] = 12.0,  -- World boss  ~60,000 gold
}

GameConfig.BOSS_ANNOUNCEMENT_RADIUS = 500  -- studs; all players in range get a notification

-- ─── FISHING ───────────────────────────────────────────────────────────────
GameConfig.FISHING_CAST_TIME       = 3    -- seconds before fish bites
GameConfig.FISHING_WINDOW_TIME     = 2.5  -- window to react (skill reduces needed timing)
GameConfig.FISHING_GOLD_BASE       = 25   -- multiplied by rarity multiplier

-- ─── CRAFTING ──────────────────────────────────────────────────────────────
GameConfig.CRAFT_TIMES = {
    Common    = 5,
    Uncommon  = 15,
    Rare      = 45,
    Epic      = 120,
    Legendary = 600,
    Mythical  = 1800,
}  -- in seconds; reduced by Crafting skill

-- ─── HOUSING ───────────────────────────────────────────────────────────────
GameConfig.HOUSE_TIERS = {
    { name = "Witch's Hut",       price = 0,       size = 1,  perk = "Basic storage"          },
    { name = "Cozy Cottage",      price = 1500,    size = 2,  perk = "+10% herb yield"        },
    { name = "Herbal Manor",      price = 8000,    size = 3,  perk = "+15% crafting speed"    },
    { name = "Enchanted Villa",   price = 30000,   size = 4,  perk = "+20% fishing gold"      },
    { name = "Arcane Estate",     price = 100000,  size = 5,  perk = "+25% XP gain"           },
    { name = "Floating Sanctum",  price = 350000,  size = 6,  perk = "Built-in portal (×3)"   },
    { name = "Mythical Castle",   price = 1000000, size = 7,  perk = "Teleport + World boss perk" },
}

-- ─── TOURNAMENT ────────────────────────────────────────────────────────────
GameConfig.TOURNAMENT_MIN_BET  = 50
GameConfig.TOURNAMENT_MAX_BET  = 5000
GameConfig.TOURNAMENT_WIN_MULT = 1.8   -- winner gets 1.8× their bet
GameConfig.TOURNAMENT_SCHEDULE = 3600  -- runs every hour (seconds)

-- ─── DAILY / STREAK REWARDS ────────────────────────────────────────────────
GameConfig.DAILY_STREAK_REWARDS = {
    [1]  = { gold = 100,   mc = 5   },
    [3]  = { gold = 300,   mc = 15  },
    [7]  = { gold = 1000,  mc = 50  },
    [14] = { gold = 3000,  mc = 100 },
    [21] = { gold = 7500,  mc = 250, bonus = "Rare Loot Box"  },
    [30] = { gold = 20000, mc = 500, bonus = "Legendary Loot Box" },
}

-- ─── PSYCHOLOGY / ENGAGEMENT ───────────────────────────────────────────────
-- Variable reward schedule windows (seconds between random loot drops in fishing)
GameConfig.VARIABLE_REWARD_MIN  = 3
GameConfig.VARIABLE_REWARD_MAX  = 12
-- Near-miss: if roll just misses Legendary (within 5 weight), show "Almost!" UI
GameConfig.NEAR_MISS_THRESHOLD  = 5

-- Number of daily quests shown to player (rotated each day at midnight UTC)
GameConfig.DAILY_QUEST_COUNT    = 5

-- Guild size
GameConfig.GUILD_MAX_SIZE       = 20

-- ─── TRANSPORT PRICES ──────────────────────────────────────────────────────
-- Prices in gold (defined more richly in ItemData.lua)
GameConfig.STARTER_BROOM        = "twig_broom"   -- free starting item

return GameConfig
