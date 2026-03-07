--[[
    ItemData.lua — Hexflow
    Full catalog of all equippable items:
        Broomsticks, Mounts, Boats, Fishing Rods, Spell Books, Charms, Outfits
    Each entry includes: id, name, rarity, price (gold), levelRequired,
    description, and stat bonuses.
]]

local ItemData = {}

-- ─── BROOMSTICKS ───────────────────────────────────────────────────────────
-- Speed in studs/second. Base walk speed is 16.
ItemData.BROOMS = {
    { id = "twig_broom",        name = "Twig Broom",           rarity = "Common",    price = 0,       levelReq = 0,   speed = 24,  description = "A barely functional broom made of twigs." },
    { id = "pine_broom",        name = "Pine Broom",           rarity = "Common",    price = 300,     levelReq = 5,   speed = 32,  description = "Sturdier than twigs. A proper starter's broom." },
    { id = "copper_broom",      name = "Copper-Tipped Broom",  rarity = "Uncommon",  price = 1200,    levelReq = 15,  speed = 42,  description = "Copper runework etched onto the handle for speed." },
    { id = "enchanted_broom",   name = "Enchanted Broom",      rarity = "Uncommon",  price = 3500,    levelReq = 30,  speed = 54,  description = "Faintly glows with a green enchantment." },
    { id = "storm_broom",       name = "Storm Rider",          rarity = "Rare",      price = 9000,    levelReq = 50,  speed = 68,  description = "Crackles with lightning as it flies." },
    { id = "lunar_broom",       name = "Lunar Sweep",          rarity = "Rare",      price = 18000,   levelReq = 75,  speed = 80,  description = "Leaves a trail of silver moonlight." },
    { id = "ember_broom",       name = "Ember Glider",         rarity = "Epic",      price = 40000,   levelReq = 100, speed = 95,  description = "Blazes with magical fire. Immune to storm zones." },
    { id = "shadow_broom",      name = "Shadow Wing",          rarity = "Epic",      price = 80000,   levelReq = 140, speed = 110, description = "Phases in and out of shadow. +15% gold from all activities." },
    { id = "void_broom",        name = "Voidborne",            rarity = "Legendary", price = 200000,  levelReq = 200, speed = 130, description = "Carved from the void itself. Players see your name glow purple." },
    { id = "celestial_broom",   name = "Celestial Arc",        rarity = "Legendary", price = 500000,  levelReq = 350, speed = 155, description = "Trails stardust. +20% XP from all sources." },
    { id = "phoenix_broom",     name = "Phoenix Plume",        rarity = "Mythical",  price = 1500000, levelReq = 500, speed = 180, description = "Reborn in magical flame. Legendary aura. 25% speed boost in water zones." },
    { id = "hex_broom",         name = "Hexflow Supreme",      rarity = "Mythical",  price = 0,       levelReq = 1000, speed = 220, description = "Dropped only by the Hex Empress world boss. The rarest broom in the world." },
}

-- ─── MOUNTS ────────────────────────────────────────────────────────────────
ItemData.MOUNTS = {
    { id = "spirit_fox",        name = "Spirit Fox",           rarity = "Uncommon",  price = 2500,    levelReq = 20,  speed = 45,  type = "land",   description = "A ghostly fox that trots alongside you." },
    { id = "moon_rabbit",       name = "Moon Rabbit",          rarity = "Uncommon",  price = 4000,    levelReq = 30,  speed = 50,  type = "land",   description = "Hops at great speed. Glows silver at night." },
    { id = "storm_owl",         name = "Storm Owl",            rarity = "Rare",      price = 12000,   levelReq = 50,  speed = 70,  type = "air",    description = "Rides wind currents. Flies faster in storms." },
    { id = "sea_turtle",        name = "Arcane Sea Turtle",    rarity = "Rare",      price = 15000,   levelReq = 45,  speed = 55,  type = "sea",    description = "+20% fishing luck when mounted." },
    { id = "obsidian_wolf",     name = "Obsidian Wolf",        rarity = "Epic",      price = 45000,   levelReq = 110, speed = 90,  type = "land",   description = "Howls on island arrival. +10% combat damage." },
    { id = "coral_dragon",      name = "Coral Dragon",         rarity = "Epic",      price = 90000,   levelReq = 150, speed = 105, type = "air",    description = "Breathes magic sparks. Displays coral crown overhead." },
    { id = "abyssal_whale",     name = "Abyssal Whale",        rarity = "Epic",      price = 80000,   levelReq = 130, speed = 65,  type = "sea",    description = "Enormous. Other players can ride with you (up to 4)." },
    { id = "phoenix_bird",      name = "Phoenix",              rarity = "Legendary", price = 300000,  levelReq = 300, speed = 140, type = "air",    description = "Blazes across the sky. +25% XP and gold on islands." },
    { id = "lunar_stag",        name = "Lunar Stag",           rarity = "Legendary", price = 400000,  levelReq = 400, speed = 130, type = "land",   description = "Antlers glow moonbeams. Passive +15% herb yield." },
    { id = "void_serpent",      name = "Void Serpent",         rarity = "Mythical",  price = 1200000, levelReq = 600, speed = 160, type = "sea",    description = "A sea serpent tamed from the Void Rift. Intimidates sea monsters (reduced attack rate)." },
    { id = "astral_phoenix",    name = "Astral Phoenix",       rarity = "Mythical",  price = 0,       levelReq = 750, speed = 200, type = "air",    description = "Obtainable only from the Astral Plane's hidden altar. The rarest mount." },
}

-- ─── BOATS ─────────────────────────────────────────────────────────────────
ItemData.BOATS = {
    { id = "rowboat",           name = "Rowboat",              rarity = "Common",    price = 500,     levelReq = 11,  speed = 20,  capacity = 1, description = "Basic ocean travel. Vulnerable to sea monsters." },
    { id = "fishing_skiff",     name = "Fishing Skiff",        rarity = "Uncommon",  price = 3000,    levelReq = 25,  speed = 28,  capacity = 2, description = "+10% fishing luck on open ocean." },
    { id = "enchanted_galleon", name = "Enchanted Galleon",    rarity = "Rare",      price = 15000,   levelReq = 60,  speed = 38,  capacity = 4, description = "Carries a crew. +15% gold from ocean activities." },
    { id = "storm_clipper",     name = "Storm Clipper",        rarity = "Epic",      price = 60000,   levelReq = 100, speed = 55,  capacity = 4, description = "Immune to magical storms. Travels through hazard zones." },
    { id = "lunar_galleon",     name = "Lunar Galleon",        rarity = "Legendary", price = 250000,  levelReq = 250, speed = 70,  capacity = 6, description = "+25% rare island discovery chance. Glows at night." },
    { id = "void_ark",          name = "Void Ark",             rarity = "Mythical",  price = 800000,  levelReq = 400, speed = 90,  capacity = 8, description = "Largest ship in Hexflow. Built-in teleport to any discovered island. Crafting station on board." },
}

-- ─── FISHING RODS ──────────────────────────────────────────────────────────
ItemData.FISHING_RODS = {
    { id = "starter_rod",       name = "Starter Rod",          rarity = "Common",    price = 0,       levelReq = 0,   luckBonus = 0,    description = "A plain wooden rod." },
    { id = "willow_rod",        name = "Willow Rod",           rarity = "Common",    price = 400,     levelReq = 5,   luckBonus = 0.05, description = "+5% rare fish chance." },
    { id = "copper_rod",        name = "Copper Rod",           rarity = "Uncommon",  price = 1500,    levelReq = 15,  luckBonus = 0.10, description = "+10% rare fish chance." },
    { id = "enchanted_rod",     name = "Enchanted Rod",        rarity = "Rare",      price = 6000,    levelReq = 35,  luckBonus = 0.18, description = "+18% rare. Catches magical sea creatures." },
    { id = "storm_rod",         name = "Storm Rod",            rarity = "Rare",      price = 14000,   levelReq = 60,  luckBonus = 0.25, description = "+25% rare. Faster cast time in rain." },
    { id = "lunar_rod",         name = "Lunar Casting Rod",    rarity = "Epic",      price = 40000,   levelReq = 100, luckBonus = 0.35, description = "+35% rare. +50% fish XP at night." },
    { id = "dragonbone_rod",    name = "Dragonbone Rod",       rarity = "Legendary", price = 180000,  levelReq = 200, luckBonus = 0.50, description = "+50% rare. Chance to catch Legendary fish guaranteed once per day." },
    { id = "void_rod",          name = "Void Rod",             rarity = "Mythical",  price = 0,       levelReq = 350, luckBonus = 0.70, description = "Crafted from a Void Serpent scale. +70% rare. Can catch Mythical fish." },
}

-- ─── SPELL BOOKS ───────────────────────────────────────────────────────────
-- Full spell definitions live in SpellData.lua; this references them by school.
ItemData.SPELL_BOOKS = {
    { id = "tome_nature",       name = "Tome of Nature",       rarity = "Common",    price = 800,     levelReq = 10,  school = "Nature",   description = "Unlocks Nature magic school." },
    { id = "tome_storm",        name = "Tome of Storms",       rarity = "Uncommon",  price = 3000,    levelReq = 26,  school = "Storm",    description = "Unlocks Storm magic school." },
    { id = "tome_fire",         name = "Tome of Ember",        rarity = "Rare",      price = 12000,   levelReq = 60,  school = "Fire",     description = "Unlocks Fire magic school." },
    { id = "tome_shadow",       name = "Tome of Shadows",      rarity = "Epic",      price = 50000,   levelReq = 120, school = "Shadow",   description = "Unlocks Shadow magic school." },
    { id = "tome_void",         name = "Tome of the Void",     rarity = "Legendary", price = 200000,  levelReq = 200, school = "Void",     description = "Unlocks Void magic school. Rare drop from Void Rift bosses." },
    { id = "tome_celestial",    name = "Celestial Codex",      rarity = "Mythical",  price = 0,       levelReq = 400, school = "Celestial",description = "Obtained at Celestial Archive. The most powerful school." },
}

-- ─── CHARMS (passive buff accessories) ─────────────────────────────────────
ItemData.CHARMS = {
    { id = "charm_luck",        name = "Clover Charm",         rarity = "Common",    price = 500,     levelReq = 1,   buff = { luckBonus = 0.05 },              description = "+5% luck on all rolls." },
    { id = "charm_gold",        name = "Gold Coin Charm",      rarity = "Uncommon",  price = 2000,    levelReq = 10,  buff = { goldBonus = 0.08 },              description = "+8% gold from all sources." },
    { id = "charm_xp",          name = "Ancient Rune Charm",   rarity = "Uncommon",  price = 2500,    levelReq = 15,  buff = { xpBonus = 0.10 },                description = "+10% XP from all sources." },
    { id = "charm_fish",        name = "Sea Shard Charm",      rarity = "Rare",      price = 8000,    levelReq = 30,  buff = { fishLuck = 0.15, goldBonus = 0.05 }, description = "+15% fish rarity. +5% gold." },
    { id = "charm_craft",       name = "Artisan's Charm",      rarity = "Rare",      price = 10000,   levelReq = 40,  buff = { craftSpeed = 0.20 },             description = "+20% crafting speed." },
    { id = "charm_combat",      name = "Battle Ward",          rarity = "Epic",      price = 35000,   levelReq = 80,  buff = { damageBonus = 0.15, defense = 0.15 }, description = "+15% damage, +15% defense." },
    { id = "charm_treasure",    name = "Treasure Seeker's Eye", rarity = "Epic",     price = 60000,   levelReq = 120, buff = { rareIsland = 0.10, herbLuck = 0.15 }, description = "+10% hidden island discovery. +15% rare herb." },
    { id = "charm_hex",         name = "Grand Hex Charm",      rarity = "Legendary", price = 250000,  levelReq = 300, buff = { allBonus = 0.15 },               description = "+15% to ALL bonuses. Visible glow on character." },
    { id = "charm_void",        name = "Void Heart",           rarity = "Mythical",  price = 0,       levelReq = 500, buff = { allBonus = 0.25, bossGold = 0.50 }, description = "+25% all bonuses. +50% boss gold. Drop from Void Rift final boss." },
}

-- ─── OUTFITS ───────────────────────────────────────────────────────────────
ItemData.OUTFITS = {
    { id = "novice_robe",       name = "Novice Robe",          rarity = "Common",    price = 0,       levelReq = 0,   description = "The starting outfit for every witch." },
    { id = "apprentice_cloak",  name = "Apprentice Cloak",     rarity = "Common",    price = 600,     levelReq = 10,  description = "A slightly more distinguished look." },
    { id = "coral_vestment",    name = "Coral Vestment",        rarity = "Uncommon",  price = 3000,    levelReq = 25,  description = "Decorated with coral from the Reef." },
    { id = "storm_mantle",      name = "Storm Mantle",         rarity = "Rare",      price = 12000,   levelReq = 55,  description = "Crackling with static. Rain doesn't wet you." },
    { id = "ember_vestments",   name = "Ember Vestments",      rarity = "Epic",      price = 50000,   levelReq = 100, description = "Glows with inner fire. +10% fire spell power." },
    { id = "shadow_shroud",     name = "Shadow Shroud",        rarity = "Epic",      price = 80000,   levelReq = 150, description = "You appear darker to other players. +10% shadow spell power." },
    { id = "celestial_robes",   name = "Celestial Robes",      rarity = "Legendary", price = 350000,  levelReq = 400, description = "Trails stardust. Cosmetic prestige item." },
    { id = "hex_empress_gown",  name = "Hex Empress Gown",     rarity = "Mythical",  price = 0,       levelReq = 1000, description = "Worn only by the Legendary Hexflow. Drop from final world boss." },
}

-- ─── HELPER: find item by id across all tables ──────────────────────────────
function ItemData.FindById(itemId)
    local allTables = {
        ItemData.BROOMS, ItemData.MOUNTS, ItemData.BOATS,
        ItemData.FISHING_RODS, ItemData.SPELL_BOOKS,
        ItemData.CHARMS, ItemData.OUTFITS,
    }
    for _, tbl in ipairs(allTables) do
        for _, item in ipairs(tbl) do
            if item.id == itemId then return item end
        end
    end
    return nil
end

return ItemData
