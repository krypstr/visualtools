--[[
    HerbData.lua — Hexflow
    All magical herbs and materials that players gather in the world.
    Herbs respawn after RESPAWN_TIME seconds on their island nodes.
]]

local HerbData = {}

HerbData.RESPAWN_TIME = 120  -- base seconds; reduced by Herbalism skill

--[[
    Each herb:
        id          string
        name        string
        rarity      string
        baseGold    number  (sold raw to vendors)
        xp          number  (Herbalism XP on collect)
        islands     table   (list of island IDs; "any" = spawns everywhere)
        spawnChance number  (0–1, base chance on each node respawn)
        flavour     string
        craftUse    string  (brief description of what it's used for in crafting)
]]

HerbData.HERBS = {
    -- ── COMMON ──────────────────────────────────────────────────────────────
    { id="moonwort",        name="Moonwort",            rarity="Common",    baseGold=15,   xp=3,   islands={"any"},                         spawnChance=0.80, flavour="Silver-leafed fern. Grows in moonlight.", craftUse="Base ingredient for healing potions." },
    { id="stargrass",       name="Stargrass",           rarity="Common",    baseGold=12,   xp=3,   islands={"any"},                         spawnChance=0.85, flavour="Tiny star-shaped blades.", craftUse="Mana restoration brews." },
    { id="sea_kelp",        name="Sea Kelp",            rarity="Common",    baseGold=10,   xp=3,   islands={"coral_reef","starter_isle"},    spawnChance=0.90, flavour="Rubbery ocean plant.", craftUse="Fishing potion base." },
    { id="swamp_moss",      name="Swamp Moss",          rarity="Common",    baseGold=14,   xp=3,   islands={"whispering_mangrove"},          spawnChance=0.80, flavour="Spongy. Smells like rain.", craftUse="Camouflage potions." },
    { id="ember_thistle",   name="Ember Thistle",       rarity="Common",    baseGold=18,   xp=4,   islands={"ember_peak"},                  spawnChance=0.75, flavour="Thorns that glow orange.", craftUse="Fire spell amplifiers." },
    { id="frostbloom",      name="Frostbloom",          rarity="Common",    baseGold=16,   xp=4,   islands={"storm_reaches"},               spawnChance=0.75, flavour="Petals encased in thin ice.", craftUse="Storm spell ingredients." },
    { id="black_ivy",       name="Black Ivy",           rarity="Common",    baseGold=20,   xp=4,   islands={"obsidian_shore"},              spawnChance=0.70, flavour="Creeps across volcanic rock.", craftUse="Shadow spell base." },

    -- ── UNCOMMON ────────────────────────────────────────────────────────────
    { id="witch_hazel",     name="Witch Hazel",         rarity="Uncommon",  baseGold=50,   xp=10,  islands={"starter_isle","whispering_mangrove"}, spawnChance=0.40, flavour="Classic witchcraft herb.", craftUse="Amplifies all spells by 10% for 5 min." },
    { id="coral_petal",     name="Coral Petal",         rarity="Uncommon",  baseGold=55,   xp=11,  islands={"coral_reef"},                  spawnChance=0.45, flavour="Soft pink petal from living coral.", craftUse="Fishing luck potions." },
    { id="lightning_root",  name="Lightning Root",      rarity="Uncommon",  baseGold=65,   xp=12,  islands={"storm_reaches"},               spawnChance=0.35, flavour="Crackles faintly in your palm.", craftUse="Storm spell crafting." },
    { id="sunfire_petal",   name="Sunfire Petal",       rarity="Uncommon",  baseGold=70,   xp=13,  islands={"ember_peak"},                  spawnChance=0.35, flavour="Scorching to hold. Smells like summer.", craftUse="Fire resistance potion." },
    { id="void_moss",       name="Void Moss",           rarity="Uncommon",  baseGold=80,   xp=15,  islands={"void_rift","obsidian_shore"},  spawnChance=0.30, flavour="Black and cold. Seems to absorb light.", craftUse="Void spell crafting." },
    { id="sky_blossom",     name="Sky Blossom",         rarity="Uncommon",  baseGold=75,   xp=14,  islands={"sky_sanctuary"},               spawnChance=0.40, flavour="Floats slightly above the ground.", craftUse="Flying mount potions." },
    { id="echo_reed",       name="Echo Reed",           rarity="Uncommon",  baseGold=60,   xp=12,  islands={"echo_island"},                 spawnChance=0.45, flavour="Vibrates when touched. Records sounds.", craftUse="Illusion spell crafting." },

    -- ── RARE ────────────────────────────────────────────────────────────────
    { id="lunar_orchid",    name="Lunar Orchid",        rarity="Rare",      baseGold=180,  xp=28,  islands={"phantom_atoll","witches_grotto"}, spawnChance=0.15, flavour="Blooms only under the full moon.", craftUse="Grand luck potions. Highly sought." },
    { id="storm_blossom",   name="Storm Blossom",       rarity="Rare",      baseGold=200,  xp=30,  islands={"storm_reaches"},               spawnChance=0.12, flavour="Only blooms during magical storms.", craftUse="Storm spell mastery tome crafting." },
    { id="crystal_fern",    name="Crystal Fern",        rarity="Rare",      baseGold=220,  xp=32,  islands={"crystal_caverns"},             spawnChance=0.12, flavour="Glass-like. Shatters if dropped.", craftUse="Clarity potion — +20% skill XP for 30min." },
    { id="ember_lotus",     name="Ember Lotus",         rarity="Rare",      baseGold=240,  xp=35,  islands={"ember_peak"},                  spawnChance=0.10, flavour="Lives in lava pools. Fireproof gloves needed.", craftUse="Phoenix Mount potion ingredient." },
    { id="celestial_herb",  name="Celestial Herb",      rarity="Rare",      baseGold=260,  xp=38,  islands={"celestial_archive"},           spawnChance=0.10, flavour="Golden leaves that hum with energy.", craftUse="Legendary potion base." },
    { id="abyssal_coral",   name="Abyssal Coral",       rarity="Rare",      baseGold=280,  xp=40,  islands={"abyssal_trench"},              spawnChance=0.08, flavour="Grows only at crushing ocean depths.", craftUse="Deep sea fishing potions." },

    -- ── EPIC ────────────────────────────────────────────────────────────────
    { id="void_flower",     name="Void Flower",         rarity="Epic",      baseGold=800,  xp=80,  islands={"void_rift"},                   spawnChance=0.04, flavour="Black petals. Smells like nothing. Slightly terrifying.", craftUse="Void spell amplifier. Rare potion ingredient." },
    { id="astral_bloom",    name="Astral Bloom",        rarity="Epic",      baseGold=900,  xp=85,  islands={"astral_plane"},                spawnChance=0.04, flavour="Leaves trails of light. Found near Astral Plane altars.", craftUse="Astral Phoenix mount ingredient." },
    { id="hex_rose",        name="Grand Hex Rose",      rarity="Epic",      baseGold=1000, xp=90,  islands={"witches_grotto"},              spawnChance=0.03, flavour="Blood-red rose that never wilts. Enchanted.", craftUse="Crafting the Grand Hex Charm." },

    -- ── LEGENDARY ───────────────────────────────────────────────────────────
    { id="world_seed",      name="World Tree Seed",     rarity="Legendary", baseGold=5000, xp=200, islands={"echo_island"},                 spawnChance=0.01, flavour="A seed from the World Tree. Power radiates from it.", craftUse="Required for Mythical housing crafting." },
    { id="prime_moonpetal", name="Prime Moonpetal",     rarity="Legendary", baseGold=6000, xp=250, islands={"phantom_atoll"},               spawnChance=0.01, flavour="Grows only once a real-world month per server.", craftUse="Server-wide buff potion ingredient." },

    -- ── MATERIALS (non-herbs; collected via gathering) ───────────────────────
    { id="void_crystal",    name="Void Crystal",        rarity="Rare",      baseGold=350,  xp=40,  islands={"void_rift"},                   spawnChance=0.08, flavour="Crystallized void energy.", craftUse="Void gear crafting." },
    { id="storm_gem",       name="Storm Gem",           rarity="Rare",      baseGold=300,  xp=35,  islands={"storm_reaches"},               spawnChance=0.10, flavour="Stores lightning inside.", craftUse="Storm spell books." },
    { id="obsidian_shard",  name="Obsidian Shard",      rarity="Uncommon",  baseGold=90,   xp=15,  islands={"obsidian_shore"},              spawnChance=0.40, flavour="Volcanic glass. Sharp.", craftUse="Weapon crafting." },
    { id="celestial_dust",  name="Celestial Dust",      rarity="Epic",      baseGold=1200, xp=100, islands={"celestial_archive","astral_plane"}, spawnChance=0.03, flavour="Stardust in powdered form.", craftUse="Celestial spell tome crafting." },
}

-- ─── HELPER: get herbs by island ────────────────────────────────────────────
function HerbData.GetHerbsForIsland(islandId)
    local result = {}
    for _, herb in ipairs(HerbData.HERBS) do
        for _, isle in ipairs(herb.islands) do
            if isle == "any" or isle == islandId then
                table.insert(result, herb)
                break
            end
        end
    end
    return result
end

return HerbData
