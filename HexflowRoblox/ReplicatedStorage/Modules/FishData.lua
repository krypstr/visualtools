--[[
    FishData.lua — Hexflow
    60+ fish species with per-island availability, rarity weights, base gold
    values, and XP rewards. Skill and rod bonuses are applied in FishingService.
]]

local FishData = {}

--[[
    Each fish:
        id          string
        name        string
        rarity      "Common"|"Uncommon"|"Rare"|"Epic"|"Legendary"|"Mythical"
        baseGold    number  (multiplied by GameConfig.RARITY_GOLD_MULTIPLIERS)
        xp          number
        islands     table   (list of island IDs where this fish can be caught)
                            "any" = catchable anywhere
        weight      number  (out of 10000 per island; stacks with rarity roll)
        flavour     string
]]

FishData.FISH = {
    -- ── COMMON ──────────────────────────────────────────────────────────────
    { id="silver_minnow",   name="Silver Minnow",       rarity="Common",    baseGold=25,     xp=5,   islands={"any"},                         weight=2000, flavour="Tiny and shimmery. Found everywhere." },
    { id="blue_carp",       name="Blue Carp",            rarity="Common",    baseGold=30,     xp=5,   islands={"any"},                         weight=1800, flavour="Pudgy and slow. Very easy to catch." },
    { id="reef_sardine",    name="Reef Sardine",         rarity="Common",    baseGold=35,     xp=6,   islands={"coral_reef","starter_isle"},    weight=1600, flavour="Schools of these patrol the shallows." },
    { id="gray_eel",        name="Gray Eel",             rarity="Common",    baseGold=40,     xp=6,   islands={"whispering_mangrove","starter_isle"}, weight=1500, flavour="Slimy but harmless." },
    { id="marsh_frog",      name="Marsh Frog",           rarity="Common",    baseGold=30,     xp=5,   islands={"whispering_mangrove"},          weight=1400, flavour="Technically a fish. Don't ask." },
    { id="tide_shrimp",     name="Tide Shrimp",          rarity="Common",    baseGold=28,     xp=5,   islands={"coral_reef","ember_peak"},      weight=1600, flavour="Pink and curly. Vendors love them." },
    { id="mud_crab",        name="Mud Crab",             rarity="Common",    baseGold=45,     xp=7,   islands={"sunken_temple","obsidian_shore"}, weight=1300, flavour="Claws first, questions later." },

    -- ── UNCOMMON ────────────────────────────────────────────────────────────
    { id="golden_perch",    name="Golden Perch",         rarity="Uncommon",  baseGold=80,     xp=15,  islands={"any"},                         weight=900,  flavour="Its scales are worth more than its meat." },
    { id="storm_fin",       name="Storm Fin",            rarity="Uncommon",  baseGold=95,     xp=18,  islands={"storm_reaches","starter_isle"}, weight=750,  flavour="Flickers like lightning underwater." },
    { id="moon_jelly",      name="Moon Jellyfish",       rarity="Uncommon",  baseGold=90,     xp=16,  islands={"coral_reef","celestial_archive"}, weight=700, flavour="Translucent and beautiful." },
    { id="ember_puffer",    name="Ember Puffer",         rarity="Uncommon",  baseGold=100,    xp=18,  islands={"ember_peak"},                  weight=800,  flavour="Inflates and glows orange when caught." },
    { id="shadow_pike",     name="Shadow Pike",          rarity="Uncommon",  baseGold=110,    xp=20,  islands={"obsidian_shore","void_rift"},   weight=650,  flavour="Almost invisible in dark water." },
    { id="crystal_bass",    name="Crystal Bass",         rarity="Uncommon",  baseGold=105,    xp=19,  islands={"crystal_caverns"},             weight=750,  flavour="Its body refracts light like a prism." },
    { id="mangrove_eel",    name="Mangrove Eel",         rarity="Uncommon",  baseGold=85,     xp=16,  islands={"whispering_mangrove"},         weight=800,  flavour="Long, slender, faintly bioluminescent." },
    { id="tidal_seahorse",  name="Tidal Seahorse",       rarity="Uncommon",  baseGold=120,    xp=22,  islands={"coral_reef","phantom_atoll"},  weight=600,  flavour="Prances through the current." },

    -- ── RARE ────────────────────────────────────────────────────────────────
    { id="azure_marlin",    name="Azure Marlin",         rarity="Rare",      baseGold=200,    xp=35,  islands={"any"},                         weight=350,  flavour="Fast and fierce. A fight to land." },
    { id="flame_eel",       name="Flame Eel",            rarity="Rare",      baseGold=250,    xp=40,  islands={"ember_peak","storm_reaches"},  weight=280,  flavour="Scalding to hold. Bring gloves." },
    { id="coral_dragon_fish",name="Coral Dragonfish",   rarity="Rare",      baseGold=280,    xp=45,  islands={"coral_reef","witches_grotto"}, weight=250,  flavour="Miniature dragon. Breathes tiny bubbles." },
    { id="phantom_ray",     name="Phantom Ray",          rarity="Rare",      baseGold=260,    xp=42,  islands={"phantom_atoll","sunken_temple"},weight=260,  flavour="Nearly see-through. Glides like a ghost." },
    { id="void_lamprey",    name="Void Lamprey",         rarity="Rare",      baseGold=300,    xp=48,  islands={"void_rift","obsidian_shore"},  weight=220,  flavour="Attaches to void creatures. Very unpleasant." },
    { id="sky_koi",         name="Sky Koi",              rarity="Rare",      baseGold=320,    xp=50,  islands={"sky_sanctuary","celestial_archive"}, weight=200, flavour="Swims in the clouds. Requires sky fishing." },
    { id="obsidian_shark",  name="Obsidian Shark",       rarity="Rare",      baseGold=350,    xp=55,  islands={"obsidian_shore","abyssal_trench"},weight=180, flavour="Rock-hard skin. Handle with care." },

    -- ── EPIC ────────────────────────────────────────────────────────────────
    { id="astral_eel",      name="Astral Eel",           rarity="Epic",      baseGold=700,    xp=75,  islands={"astral_plane","celestial_archive"}, weight=120, flavour="Wriggles between planes of existence." },
    { id="tempest_whale",   name="Tempest Whale (Calf)", rarity="Epic",      baseGold=900,    xp=90,  islands={"storm_reaches","any"},          weight=100,  flavour="A baby storm whale. Still enormous." },
    { id="hexborn_tuna",    name="Hexborn Tuna",         rarity="Epic",      baseGold=800,    xp=80,  islands={"any"},                         weight=90,   flavour="Bred in magical waters. Rare anywhere." },
    { id="crimson_serpent", name="Crimson Sea Serpent",  rarity="Epic",      baseGold=1200,   xp=100, islands={"void_rift","abyssal_trench"},  weight=80,   flavour="Small cousin of the great void serpents." },
    { id="solar_bass",      name="Solar Bass",           rarity="Epic",      baseGold=1000,   xp=90,  islands={"astral_plane","sky_sanctuary"}, weight=85,  flavour="Contains a glowing core of solar energy." },
    { id="echo_cuttlefish", name="Echo Cuttlefish",      rarity="Epic",      baseGold=950,    xp=85,  islands={"echo_island"},                weight=110,   flavour="Mimics its surroundings perfectly." },

    -- ── LEGENDARY ───────────────────────────────────────────────────────────
    { id="ancient_leviathan",name="Ancient Leviathan Eel",rarity="Legendary",baseGold=4000,  xp=150, islands={"abyssal_trench","void_rift"},  weight=30,   flavour="As old as the ocean. Takes 60s to reel in." },
    { id="celestial_koi",   name="Celestial Koi",        rarity="Legendary", baseGold=5000,   xp=180, islands={"celestial_archive","astral_plane"}, weight=25, flavour="Its scales encode ancient knowledge." },
    { id="hex_salmon",      name="Grand Hex Salmon",     rarity="Legendary", baseGold=4500,   xp=160, islands={"any"},                        weight=20,   flavour="One spawns somewhere every real-world hour." },
    { id="void_dragon_fish", name="Void Dragonfish",     rarity="Legendary", baseGold=6000,   xp=200, islands={"void_rift"},                  weight=18,   flavour="A miniature void dragon, compressed to fish form." },
    { id="lunar_whale",     name="Lunar Whale",          rarity="Legendary", baseGold=5500,   xp=190, islands={"phantom_atoll","celestial_archive"}, weight=22, flavour="Only appears during Blood Moon events." },

    -- ── MYTHICAL ────────────────────────────────────────────────────────────
    { id="world_serpent",   name="World Serpent Scale",  rarity="Mythical",  baseGold=20000,  xp=300, islands={"abyssal_trench"},             weight=5,    flavour="Not a fish — a scale shed by the World Serpent itself." },
    { id="astral_phoenix_fish",name="Astral Phoenix Fish",rarity="Mythical", baseGold=25000,  xp=350, islands={"astral_plane"},               weight=4,    flavour="Burns your hand if you're unworthy. Incredibly rare." },
    { id="prime_hex_fish",  name="Prime Hex Fish",       rarity="Mythical",  baseGold=30000,  xp=400, islands={"any"},                        weight=3,    flavour="Rumoured to exist. Server-wide announcement on catch." },
}

-- ─── OCEAN CREATURES (non-fish; can also be 'caught' via special rods) ──────
FishData.OCEAN_CREATURES = {
    { id="star_jellyfish",  name="Star Jellyfish",        rarity="Uncommon",  baseGold=200,    xp=25,  islands={"coral_reef","phantom_atoll"}, flavour="Five-armed. Bioluminescent." },
    { id="sea_spirit",      name="Sea Spirit",            rarity="Rare",      baseGold=600,    xp=60,  islands={"any"},                       flavour="A wisp of ocean magic given form." },
    { id="void_squid",      name="Void Squid",            rarity="Epic",      baseGold=2000,   xp=100, islands={"void_rift","abyssal_trench"}, flavour="Ink-black. Teleports when startled." },
    { id="celestial_crab",  name="Celestial Crab",        rarity="Legendary", baseGold=8000,   xp=200, islands={"celestial_archive"},          flavour="Its shell maps the stars. Sells for fortune." },
}

-- ─── HELPER: get fish by island ─────────────────────────────────────────────
function FishData.GetFishForIsland(islandId)
    local result = {}
    for _, fish in ipairs(FishData.FISH) do
        for _, isle in ipairs(fish.islands) do
            if isle == "any" or isle == islandId then
                table.insert(result, fish)
                break
            end
        end
    end
    return result
end

return FishData
