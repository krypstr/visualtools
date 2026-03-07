--[[
    IslandData.lua — Hexflow
    All island definitions: biome, level gate, resources, NPCs, quests,
    boss encounters, and world position hints.
]]

local IslandData = {}

--[[
    Each island:
        id          string
        name        string
        levelReq    number
        hidden      bool    (requires special key/item to discover)
        biome       string
        description string
        worldPos    Vector3 (approximate; real placement done in Roblox Studio)
        resources   table   { herbs=bool, fish=bool, minerals=bool }
        npcs        table   { { npcId, role } }
        shopItems   table   { item ids available at this island's shop }
        spells      table   { spell ids that can be learned here }
        bosses      table   { { bossId, tier, spawnChance, goldReward } }
        ambientMonsters table { { monsterId, difficulty="Easy"|"Medium"|"Hard" } }
        quests      table   { quest ids associated with this island }
        secrets     table   { description of hidden secrets on the island }
        music       string  (ambient music track id)
]]

IslandData.ISLANDS = {

    -- ── STARTER ISLE (Level 0+) ───────────────────────────────────────────────
    {
        id = "starter_isle",
        name = "Starter Isle",
        levelReq = 0,
        hidden = false,
        biome = "Lush Forest",
        description = "A peaceful island with calm waters. Where every witch begins their journey.",
        worldPos = Vector3.new(0, 0, 0),
        resources = { herbs=true, fish=true, minerals=false },
        npcs = {
            { npcId="elder_witch_maya",    role="Tutorial guide and quest giver" },
            { npcId="herb_vendor_lila",    role="Sells basic herbs and seeds" },
            { npcId="fishing_master_cork", role="Teaches fishing, sells starter rods" },
            { npcId="general_shop_starter",role="General goods vendor" },
        },
        shopItems = { "pine_broom","starter_rod","willow_rod","healing_potion","mana_brew","novice_robe","apprentice_cloak","charm_luck" },
        spells = {},
        bosses = {
            { bossId="forest_guardian",  tier=1, spawnChance=0.25, goldReward=1000, levelMin=0 },
        },
        ambientMonsters = {
            { monsterId="swamp_wisp",  difficulty="Easy" },
            { monsterId="forest_sprite",difficulty="Easy"},
        },
        quests = { "welcome_to_hexflow","first_fish","first_herb","meet_the_elder","first_broomstick_race" },
        secrets = { "A hidden cave behind the waterfall contains a Rare loot chest (respawns daily)." },
        music = "rbxassetid://00000001",
    },

    -- ── CORAL REEF ISLAND (Level 10+) ────────────────────────────────────────
    {
        id = "coral_reef",
        name = "Coral Reef Isle",
        levelReq = 10,
        hidden = false,
        biome = "Tropical Reef",
        description = "Vibrant coral formations tower above crystal-clear water. Rare fish abound.",
        worldPos = Vector3.new(800, 0, 300),
        resources = { herbs=true, fish=true, minerals=false },
        npcs = {
            { npcId="reef_witch_sera",    role="Sells coral gear and spells" },
            { npcId="fisherman_old_tide", role="Advanced fishing quests" },
            { npcId="coral_herbalist",    role="Sells coral herbs and seeds" },
        },
        shopItems = { "copper_broom","copper_rod","fishing_skiff","sea_turtle","charm_fish","fishing_luck_potion","coral_vestment" },
        spells = { "nature_heal","nature_vine_snare" },
        bosses = {
            { bossId="reef_leviathan",  tier=2, spawnChance=0.20, goldReward=8000,  levelMin=15 },
            { bossId="coral_hydra",     tier=1, spawnChance=0.30, goldReward=3000,  levelMin=10 },
        },
        ambientMonsters = {
            { monsterId="reef_crab",   difficulty="Easy"   },
            { monsterId="sea_wraith",  difficulty="Medium" },
        },
        quests = { "reef_explorer","coral_collector","sea_serpent_sighting","reef_race" },
        secrets = { "An underwater cave accessible only with a Sea Turtle mount holds an ancient chest." },
        music = "rbxassetid://00000002",
    },

    -- ── WHISPERING MANGROVE (Level 20+) ──────────────────────────────────────
    {
        id = "whispering_mangrove",
        name = "Whispering Mangrove",
        levelReq = 20,
        hidden = false,
        biome = "Mystical Swamp",
        description = "Ancient mangroves dripping with moss. Strange whispers fill the air. Nature magic thrives here.",
        worldPos = Vector3.new(-600, 0, 500),
        resources = { herbs=true, fish=true, minerals=false },
        npcs = {
            { npcId="swamp_witch_mora",   role="Ritual master, sells rare sigils" },
            { npcId="mangrove_herbalist", role="Best herb variety on the island" },
        },
        shopItems = { "enchanted_broom","moon_rabbit","witches_grotto","tome_nature","charm_xp","clarity_potion" },
        spells = { "nature_spore_cloud","nature_overgrowth","nature_lifebloom" },
        bosses = {
            { bossId="swamp_titan",    tier=2, spawnChance=0.20, goldReward=10000, levelMin=25 },
        },
        ambientMonsters = {
            { monsterId="bog_wraith",  difficulty="Medium" },
            { monsterId="mangrove_viper",difficulty="Easy" },
        },
        quests = { "whisper_mystery","ritual_of_the_swamp","rare_herb_hunt","mangrove_race" },
        secrets = { "A floating island can be reached via sky-blossom platform at sunset. Contains an Uncommon loot shrine." },
        music = "rbxassetid://00000003",
    },

    -- ── STORM REACHES (Level 30+) ─────────────────────────────────────────────
    {
        id = "storm_reaches",
        name = "Storm Reaches",
        levelReq = 30,
        hidden = false,
        biome = "Tempest Highlands",
        description = "A cluster of rocky islands perpetually battered by magical storms. Dangerous but incredibly rewarding.",
        worldPos = Vector3.new(1500, 0, -400),
        resources = { herbs=true, fish=true, minerals=true },
        npcs = {
            { npcId="storm_witch_zara",   role="Sells storm spells and gear" },
            { npcId="lightning_smith",    role="Crafts storm-infused weapons" },
        },
        shopItems = { "storm_broom","storm_rod","storm_clipper","tome_storm","charm_combat","storm_resist_potion","storm_mantle" },
        spells = { "storm_lightning_bolt","storm_thunder_step","storm_cyclone" },
        bosses = {
            { bossId="storm_colossus",  tier=2, spawnChance=0.25, goldReward=15000, levelMin=35 },
            { bossId="thunder_drake",   tier=3, spawnChance=0.10, goldReward=30000, levelMin=45 },
        },
        ambientMonsters = {
            { monsterId="storm_elemental", difficulty="Medium" },
            { monsterId="wind_harpy",      difficulty="Medium" },
            { monsterId="thunder_beast",   difficulty="Hard"   },
        },
        quests = { "storm_survivor","collect_storm_gems","thunder_drake_hunt","lightning_fishing_contest" },
        secrets = { "During a Blood Moon event, a hidden storm portal opens to a mini-dimension with doubled loot." },
        music = "rbxassetid://00000004",
    },

    -- ── SUNKEN TEMPLE (Level 45+) ─────────────────────────────────────────────
    {
        id = "sunken_temple",
        name = "Sunken Temple",
        levelReq = 45,
        hidden = false,
        biome = "Oceanic Ruins",
        description = "An ancient temple partially submerged beneath the waves. Rare artifacts and sea creatures lurk inside.",
        worldPos = Vector3.new(400, 0, -1200),
        resources = { herbs=false, fish=true, minerals=true },
        npcs = {
            { npcId="temple_guardian_nyx", role="Lore keeper and quest giver" },
            { npcId="artifact_dealer",     role="Buys and sells rare artifacts" },
        },
        shopItems = { "lunar_broom","lunar_rod","enchanted_galleon","sea_shard_charm","grand_luck_potion" },
        spells = { "nature_tidal_wave","storm_deep_current" },
        bosses = {
            { bossId="ancient_temple_guardian", tier=3, spawnChance=0.15, goldReward=25000, levelMin=50 },
            { bossId="deep_sea_colossus",       tier=2, spawnChance=0.25, goldReward=12000, levelMin=45 },
        },
        ambientMonsters = {
            { monsterId="temple_golem",    difficulty="Medium" },
            { monsterId="cursed_undead_sailor", difficulty="Medium" },
        },
        quests = { "depths_of_the_temple","artifact_recovery","guardian_test","sunken_treasure_hunt" },
        secrets = { "A puzzle room inside the temple grants access to a secret treasure vault (one per player per week)." },
        music = "rbxassetid://00000005",
    },

    -- ── EMBER PEAK (Level 60+) ────────────────────────────────────────────────
    {
        id = "ember_peak",
        name = "Ember Peak",
        levelReq = 60,
        hidden = false,
        biome = "Volcanic Highlands",
        description = "A volcanic archipelago alive with lava flows and fire magic. Home to phoenix creatures and flame-wielding witches.",
        worldPos = Vector3.new(2200, 0, 800),
        resources = { herbs=true, fish=true, minerals=true },
        npcs = {
            { npcId="pyromancer_ignis",   role="Sells fire spells and ember gear" },
            { npcId="lava_smith",         role="Crafts fire-forged items" },
            { npcId="phoenix_tamer",      role="Sells phoenix mount for those at level 120+" },
        },
        shopItems = { "ember_broom","lunar_rod","phoenix_bird","tome_fire","ember_vestments","void_resist_potion" },
        spells = { "fire_fireball","fire_ember_burst","fire_inferno","fire_phoenix_shroud" },
        bosses = {
            { bossId="magma_titan",       tier=3, spawnChance=0.15, goldReward=30000, levelMin=70 },
            { bossId="elder_fire_drake",  tier=3, spawnChance=0.12, goldReward=35000, levelMin=80 },
            { bossId="volcanic_phoenix",  tier=4, spawnChance=0.05, goldReward=80000, levelMin=100 },
        },
        ambientMonsters = {
            { monsterId="lava_golem",      difficulty="Hard"   },
            { monsterId="fire_salamander", difficulty="Medium" },
            { monsterId="ember_bat",       difficulty="Easy"   },
        },
        quests = { "trial_by_fire","ember_lotus_hunt","phoenix_egg_recovery","volcano_summit" },
        secrets = { "The volcano summit has a hidden altar that gives permanent +2% fire spell power (once ever)." },
        music = "rbxassetid://00000006",
    },

    -- ── CRYSTAL CAVERNS (Level 80+) ───────────────────────────────────────────
    {
        id = "crystal_caverns",
        name = "Crystal Caverns",
        levelReq = 80,
        hidden = false,
        biome = "Underground Crystal",
        description = "A vast underground cave system lit by glowing crystals. Rare materials and clarity magic abound.",
        worldPos = Vector3.new(-1200, 0, -800),
        resources = { herbs=true, fish=false, minerals=true },
        npcs = {
            { npcId="crystal_sage_vera",  role="Teaches clarity and arcane magic" },
            { npcId="gem_trader",         role="Buys gems and rare minerals" },
        },
        shopItems = { "ember_broom","artisans_charm","clarity_potion","crystal_fern","obsidian_shard" },
        spells = { "fire_crystal_lance","storm_arc_burst" },
        bosses = {
            { bossId="crystal_golem_king", tier=3, spawnChance=0.15, goldReward=40000, levelMin=90 },
        },
        ambientMonsters = {
            { monsterId="crystal_spider",  difficulty="Medium" },
            { monsterId="gem_elemental",   difficulty="Hard"   },
        },
        quests = { "crystal_collector","deep_cavern_dive","gem_trader_quest","cavern_race" },
        secrets = { "A prismatic crystal at the deepest point grants +5% crafting speed permanently (once ever)." },
        music = "rbxassetid://00000007",
    },

    -- ── OBSIDIAN SHORE (Level 110+) ───────────────────────────────────────────
    {
        id = "obsidian_shore",
        name = "Obsidian Shore",
        levelReq = 110,
        hidden = false,
        biome = "Dark Volcanic Coast",
        description = "Black glass beaches and shadow-infused waters. Shadow magic begins here.",
        worldPos = Vector3.new(3000, 0, -200),
        resources = { herbs=true, fish=true, minerals=true },
        npcs = {
            { npcId="shadow_mistress_yvaine", role="Sells shadow tomes and dark gear" },
        },
        shopItems = { "shadow_broom","tome_shadow","shadow_shroud","obsidian_wolf","shadow_pike" },
        spells = { "shadow_blink","shadow_void_bolt","shadow_dark_shroud" },
        bosses = {
            { bossId="shadow_colossus",   tier=3, spawnChance=0.15, goldReward=50000, levelMin=120 },
            { bossId="abyssal_leviathan", tier=4, spawnChance=0.06, goldReward=100000, levelMin=140 },
        },
        ambientMonsters = {
            { monsterId="shadow_wraith",   difficulty="Hard"   },
            { monsterId="obsidian_crab",   difficulty="Medium" },
        },
        quests = { "shadow_initiation","obsidian_ore_collection","dark_ritual","shadow_boss_hunt" },
        secrets = { "A shadow portal at midnight leads to a mirror dimension with 3× loot but 2× danger." },
        music = "rbxassetid://00000008",
    },

    -- ── VOID RIFT (Level 150+) ────────────────────────────────────────────────
    {
        id = "void_rift",
        name = "Void Rift",
        levelReq = 150,
        hidden = false,
        biome = "Void Dimension",
        description = "A tear in reality. Void magic dominates. Requires Void Resistance Potion to survive the environment.",
        worldPos = Vector3.new(-2500, 0, -1500),
        resources = { herbs=true, fish=true, minerals=true },
        npcs = {
            { npcId="void_oracle",           role="Sells void tomes and artifacts" },
            { npcId="dimensional_merchant",  role="Rare dimensional trades" },
        },
        shopItems = { "void_broom","tome_void","void_rod","void_serpent","void_resist_potion" },
        spells = { "void_rift_bolt","void_dimension_slash","void_collapse","void_null_zone" },
        bosses = {
            { bossId="void_titan",           tier=4, spawnChance=0.08, goldReward=120000, levelMin=160 },
            { bossId="void_rift_overlord",   tier=4, spawnChance=0.04, goldReward=200000, levelMin=200 },
        },
        ambientMonsters = {
            { monsterId="void_wraith",   difficulty="Hard" },
            { monsterId="dimensional_horror", difficulty="Hard" },
        },
        quests = { "void_initiation","void_crystal_harvest","rift_boss_challenge","void_dimension_race" },
        secrets = { "The Void Heart charm drops exclusively from the Void Rift Overlord (2% drop rate)." },
        music = "rbxassetid://00000009",
    },

    -- ── CELESTIAL ARCHIVE (Level 250+) ────────────────────────────────────────
    {
        id = "celestial_archive",
        name = "Celestial Archive",
        levelReq = 250,
        hidden = false,
        biome = "Sky Library",
        description = "A floating library island in the upper atmosphere. Ancient knowledge and celestial magic live here.",
        worldPos = Vector3.new(0, 500, -3000),
        resources = { herbs=true, fish=true, minerals=false },
        npcs = {
            { npcId="celestial_archivist",   role="Sells celestial tomes. Keeper of records." },
            { npcId="sky_fisher_elara",      role="Expert ocean fishing in the sky" },
        },
        shopItems = { "celestial_broom","celestial_broom","tome_celestial","lunar_galleon","celestial_robes","lunar_stag" },
        spells = { "celestial_starfall","celestial_nova","celestial_blessing","celestial_time_warp" },
        bosses = {
            { bossId="celestial_guardian",   tier=4, spawnChance=0.06, goldReward=180000, levelMin=280 },
            { bossId="archive_titan",        tier=3, spawnChance=0.12, goldReward=80000, levelMin=260 },
        },
        ambientMonsters = {
            { monsterId="celestial_construct", difficulty="Hard" },
        },
        quests = { "archive_scholar","celestial_tome_recovery","sky_boss_hunt","celestial_grand_ritual" },
        secrets = { "The top floor of the archive holds the Celestial Codex spell tome. No vendor sells it." },
        music = "rbxassetid://00000010",
    },

    -- ── ASTRAL PLANE (Level 400+) ──────────────────────────────────────────────
    {
        id = "astral_plane",
        name = "Astral Plane",
        levelReq = 400,
        hidden = false,
        biome = "Cosmic Dimension",
        description = "Beyond the sky. A shimmering astral realm of raw magical energy. The most powerful witches come here.",
        worldPos = Vector3.new(0, 2000, 0),
        resources = { herbs=true, fish=true, minerals=true },
        npcs = {
            { npcId="astral_empress",        role="Final progression vendor. Sells endgame gear." },
            { npcId="world_boss_herald",     role="Announces and manages world boss events." },
        },
        shopItems = { "phoenix_broom","astral_phoenix","void_ark","celestial_robes","grand_hex_charm_recipe" },
        spells = { "celestial_cosmic_storm","celestial_astral_rift","void_annihilation" },
        bosses = {
            { bossId="astral_colossus",      tier=4, spawnChance=0.05, goldReward=300000, levelMin=420 },
            { bossId="hex_empress_avatar",   tier=4, spawnChance=0.02, goldReward=600000, levelMin=500 },
        },
        ambientMonsters = {
            { monsterId="astral_golem",    difficulty="Hard" },
            { monsterId="cosmic_wraith",   difficulty="Hard" },
        },
        quests = { "astral_ascension","phoenix_mount_quest","hex_empress_challenge","astral_grand_boss" },
        secrets = { "A hidden altar gives the Astral Phoenix mount to whoever completes a secret 10-step puzzle chain." },
        music = "rbxassetid://00000011",
    },

    -- ── HIDDEN ISLANDS ─────────────────────────────────────────────────────────
    {
        id = "phantom_atoll",
        name = "Phantom Atoll",
        levelReq = 0,
        hidden = true,
        biome = "Ghostly Coast",
        unlockItem = "phantom_map",
        description = "A ghost island that doesn't appear on any map. Discovered only with a Phantom Map. Full of rare fish and lunar herbs.",
        worldPos = Vector3.new(-1800, 0, 1200),
        resources = { herbs=true, fish=true, minerals=false },
        npcs = {
            { npcId="phantom_merchant",  role="Sells rare phantom-themed items" },
        },
        shopItems = { "lunar_broom","lunar_orchid","lunar_casting_rod","moon_rabbit" },
        spells = { "shadow_phantom_dash" },
        bosses = {
            { bossId="phantom_captain",  tier=2, spawnChance=0.20, goldReward=20000, levelMin=30 },
        },
        ambientMonsters = {
            { monsterId="phantom_ghost",  difficulty="Medium" },
        },
        quests = { "phantom_atoll_treasure","phantom_fishing_contest" },
        secrets = { "A chest buried under the central palm spawns a Legendary item once per real-world day." },
        music = "rbxassetid://00000012",
    },
    {
        id = "witches_grotto",
        name = "Witch's Grotto",
        levelReq = 0,
        hidden = true,
        unlockItem = "grotto_key",
        biome = "Enchanted Cave",
        description = "A hidden grotto where the original Hexflow witches once lived. The Grand Hex Rose grows here.",
        worldPos = Vector3.new(600, 0, 2000),
        resources = { herbs=true, fish=false, minerals=false },
        npcs = {
            { npcId="ancient_witch_crone", role="Sells legendary recipes and lore" },
        },
        shopItems = { "grand_hex_charm_recipe","hex_rose","moon_sigil" },
        spells = { "shadow_hex_curse" },
        bosses = {
            { bossId="grotto_guardian",   tier=2, spawnChance=0.20, goldReward=25000, levelMin=100 },
        },
        ambientMonsters = {},
        quests = { "grotto_lore_quest","hex_rose_harvest","grand_charm_crafting" },
        secrets = { "Only players who have completed 50+ quests can enter the back chamber." },
        music = "rbxassetid://00000013",
    },
    {
        id = "sky_sanctuary",
        name = "Sky Sanctuary",
        levelReq = 0,
        hidden = true,
        unlockItem = "sky_crystal",
        biome = "Cloud Kingdom",
        description = "A sanctuary above the clouds. Sky Koi and Sky Blossom flourish here. Only accessible by flight.",
        worldPos = Vector3.new(-400, 800, 2500),
        resources = { herbs=true, fish=true, minerals=false },
        npcs = {
            { npcId="sky_monk_aero",  role="Teaching cloud-based rituals" },
        },
        shopItems = { "sky_blossom","sky_koi","storm_owl" },
        spells = { "celestial_wind_dash" },
        bosses = {
            { bossId="sky_titan",    tier=3, spawnChance=0.15, goldReward=50000, levelMin=80 },
        },
        ambientMonsters = {
            { monsterId="cloud_spirit",  difficulty="Medium" },
        },
        quests = { "sky_sanctuary_trial","cloud_fishing","sky_koi_collection" },
        secrets = { "The highest cloud platform has a permanent +3% exploration bonus shrine (once ever)." },
        music = "rbxassetid://00000014",
    },
    {
        id = "abyssal_trench",
        name = "Abyssal Trench",
        levelReq = 0,
        hidden = true,
        unlockItem = "trident_key",
        biome = "Deep Ocean Abyss",
        description = "The deepest part of the Hexflow ocean. Crushing darkness. The rarest fish and the World Serpent lurk here.",
        worldPos = Vector3.new(1000, -2000, -2000),
        resources = { herbs=true, fish=true, minerals=true },
        npcs = {
            { npcId="deep_sea_oracle",  role="Sells rare abyssal gear and charts" },
        },
        shopItems = { "void_rod","abyssal_whale","void_serpent" },
        spells = { "void_abyss_pull" },
        bosses = {
            { bossId="world_serpent_avatar", tier=4, spawnChance=0.03, goldReward=500000, levelMin=300 },
        },
        ambientMonsters = {
            { monsterId="abyssal_horror",  difficulty="Hard" },
            { monsterId="deep_leviathan",  difficulty="Hard" },
        },
        quests = { "trench_descent","world_serpent_hunt","abyssal_fishing_contest" },
        secrets = { "The World Serpent Avatar drops the Void Heart charm and Void Serpent mount on defeat (rare)." },
        music = "rbxassetid://00000015",
    },
    {
        id = "echo_island",
        name = "Echo Island",
        levelReq = 0,
        hidden = true,
        unlockItem = "echo_stone",
        biome = "Illusion Forest",
        description = "An island that echoes your actions. Doubles herb yield and has unique Echo fish species.",
        worldPos = Vector3.new(-3000, 0, 500),
        resources = { herbs=true, fish=true, minerals=false },
        npcs = {
            { npcId="echo_witch_mira",  role="Sells illusion spells and echo items" },
        },
        shopItems = { "echo_reed","echo_cuttlefish","world_tree_seed" },
        spells = { "shadow_illusion_clone" },
        bosses = {
            { bossId="echo_mirror_beast", tier=3, spawnChance=0.15, goldReward=80000, levelMin=200 },
        },
        ambientMonsters = {
            { monsterId="echo_mimic",   difficulty="Hard" },
        },
        quests = { "echo_island_mysteries","world_seed_recovery","echo_fishing_challenge" },
        secrets = { "The Echo Stone itself is found here — bring it back to unlock the island for other players." },
        music = "rbxassetid://00000016",
    },
}

-- ─── BOSS DEFINITIONS ─────────────────────────────────────────────────────────
-- All bosses that can spawn via EventService (optional combat encounters)
IslandData.BOSSES = {
    -- Tier 1 (Easy) — ~Level 10–30 players
    { id="forest_guardian",     name="Forest Guardian",     tier=1, hp=800,    damage=15, goldReward=1000,  xpReward=500,   description="A treant awakened by magical imbalance.",    loot={ {id="moonwort",qty=5,chance=1.0}, {id="charm_luck",qty=1,chance=0.10} } },
    { id="reef_crab_king",      name="Reef Crab King",      tier=1, hp=1000,   damage=18, goldReward=1500,  xpReward=700,   description="An enormous reef crab protecting its spawning ground.", loot={ {id="coral_petal",qty=4,chance=1.0}, {id="fishing_luck_potion",qty=1,chance=0.15} } },
    { id="swamp_wraith",        name="Swamp Wraith",        tier=1, hp=900,    damage=20, goldReward=1200,  xpReward=600,   description="A nature spirit twisted by dark magic.",       loot={ {id="swamp_moss",qty=6,chance=1.0}, {id="charm_xp",qty=1,chance=0.08} } },
    -- Tier 2 (Medium) — ~Level 30–80 players
    { id="reef_leviathan",      name="Reef Leviathan",      tier=2, hp=5000,   damage=40, goldReward=8000,  xpReward=2000,  description="A massive sea creature from the deep reef.",   loot={ {id="moon_jelly",qty=2,chance=0.80}, {id="storm_rod",qty=1,chance=0.05} } },
    { id="swamp_titan",         name="Swamp Titan",         tier=2, hp=6000,   damage=45, goldReward=10000, xpReward=2500,  description="An ancient tree giant.",                        loot={ {id="witch_hazel",qty=5,chance=0.80}, {id="lunar_orchid",qty=1,chance=0.15} } },
    { id="storm_colossus",      name="Storm Colossus",      tier=2, hp=7000,   damage=55, goldReward=15000, xpReward=3000,  description="A storm elemental given monstrous form.",       loot={ {id="storm_gem",qty=3,chance=0.80}, {id="tome_storm",qty=1,chance=0.08} } },
    { id="phantom_captain",     name="Phantom Captain",     tier=2, hp=5500,   damage=42, goldReward=20000, xpReward=2500,  description="The ghost of a legendary ocean captain.",       loot={ {id="lunar_orchid",qty=2,chance=0.70}, {id="lunar_rod",qty=1,chance=0.06} } },
    -- Tier 3 (Hard) — ~Level 80–200 players
    { id="ancient_temple_guardian",name="Ancient Temple Guardian",tier=3,hp=18000,damage=80,goldReward=25000,xpReward=6000, description="A massive stone golem protecting the Sunken Temple.",loot={ {id="obsidian_shard",qty=8,chance=0.90}, {id="void_crystal",qty=2,chance=0.30}, {id="enchanted_galleon",qty=1,chance=0.04} } },
    { id="magma_titan",          name="Magma Titan",         tier=3, hp=20000,  damage=90, goldReward=30000, xpReward=7000, description="A being of living lava.",                        loot={ {id="ember_lotus",qty=2,chance=0.70}, {id="void_resist_potion",qty=2,chance=0.80}, {id="ember_broom",qty=1,chance=0.03} } },
    { id="crystal_golem_king",   name="Crystal Golem King",  tier=3, hp=22000,  damage=85, goldReward=40000, xpReward=8000, description="Ruler of the Crystal Caverns.",                  loot={ {id="crystal_fern",qty=3,chance=0.80}, {id="obsidian_shard",qty=10,chance=0.90}, {id="clarity_potion",qty=3,chance=0.70}, {id="shadow_broom",qty=1,chance=0.03} } },
    { id="shadow_colossus",      name="Shadow Colossus",     tier=3, hp=25000,  damage=100,goldReward=50000, xpReward=9000, description="A being of pure shadow energy.",                  loot={ {id="void_flower",qty=2,chance=0.60}, {id="black_ivy",qty=8,chance=0.90}, {id="tome_shadow",qty=1,chance=0.06} } },
    { id="sky_titan",            name="Sky Titan",           tier=3, hp=20000,  damage=88, goldReward=50000, xpReward=8500, description="A cloud giant that rules the Sky Sanctuary.",     loot={ {id="sky_blossom",qty=3,chance=0.80}, {id="storm_owl",qty=1,chance=0.05} } },
    { id="echo_mirror_beast",    name="Echo Mirror Beast",   tier=3, hp=22000,  damage=95, goldReward=80000, xpReward=10000,description="Copies your own magic and throws it back.",        loot={ {id="echo_reed",qty=5,chance=0.80}, {id="world_seed",qty=1,chance=0.05} } },
    -- Tier 4 (World Boss) — ~Level 200+ players; announced server-wide
    { id="void_titan",           name="Void Titan",          tier=4, hp=80000,  damage=200,goldReward=120000,xpReward=20000,description="A titan that tears reality apart. World boss.", loot={ {id="void_crystal",qty=5,chance=1.0}, {id="void_flower",qty=3,chance=0.80}, {id="void_broom",qty=1,chance=0.05}, {id="charm_hex",qty=1,chance=0.08} } },
    { id="void_rift_overlord",   name="Void Rift Overlord",  tier=4, hp=120000, damage=280,goldReward=200000,xpReward=35000,description="Master of the Void Rift. Supreme boss.",        loot={ {id="charm_void",qty=1,chance=0.02}, {id="void_broom",qty=1,chance=0.08}, {id="tome_void",qty=1,chance=0.15} } },
    { id="astral_colossus",      name="Astral Colossus",     tier=4, hp=150000, damage=300,goldReward=300000,xpReward=50000,description="A cosmic entity from beyond the stars.",         loot={ {id="celestial_dust",qty=3,chance=0.80}, {id="astral_bloom",qty=3,chance=0.80}, {id="phoenix_broom",qty=1,chance=0.03} } },
    { id="hex_empress_avatar",   name="Hex Empress Avatar",  tier=4, hp=200000, damage=400,goldReward=600000,xpReward=80000,description="The avatar of the Hex Empress. Final world boss.", loot={ {id="hex_broom",qty=1,chance=0.01}, {id="hex_empress_gown",qty=1,chance=0.01}, {id="charm_void",qty=1,chance=0.05}, {id="grand_hex_charm_recipe",qty=1,chance=0.20} } },
    { id="world_serpent_avatar", name="World Serpent",       tier=4, hp=180000, damage=350,goldReward=500000,xpReward=70000,description="The ocean's greatest terror. Appears in the Abyssal Trench.", loot={ {id="world_serpent",qty=1,chance=0.30}, {id="void_serpent",qty=1,chance=0.04}, {id="charm_void",qty=1,chance=0.06} } },
}

-- ─── HELPER: get island by id ─────────────────────────────────────────────────
function IslandData.FindById(islandId)
    for _, island in ipairs(IslandData.ISLANDS) do
        if island.id == islandId then return island end
    end
    return nil
end

-- ─── HELPER: get boss by id ───────────────────────────────────────────────────
function IslandData.FindBossById(bossId)
    for _, boss in ipairs(IslandData.BOSSES) do
        if boss.id == bossId then return boss end
    end
    return nil
end

return IslandData
