--[[
    RecipeData.lua — Hexflow
    All craftable items. Each recipe has:
        id          string
        name        string  (output item name)
        outputId    string  (item id given to player on success)
        outputRarity string
        outputQty   number  (default 1)
        ingredients table   { { id=string, qty=number }, ... }
        craftingSkillReq number (Crafting skill level required)
        levelReq    number  (Player level required)
        baseTime    number  (seconds; overridden by GameConfig.CRAFT_TIMES[rarity] if nil)
        goldCost    number  (gold fee to begin crafting, 0 for free)
        xp          number  (Crafting XP on completion)
        description string
]]

local RecipeData = {}

RecipeData.RECIPES = {
    -- ── POTIONS ─────────────────────────────────────────────────────────────
    {
        id="healing_potion",      name="Healing Potion",
        outputId="healing_potion", outputRarity="Common", outputQty=1,
        ingredients={ {id="moonwort",qty=3}, {id="stargrass",qty=2} },
        craftingSkillReq=1, levelReq=1, goldCost=0, xp=20,
        description="Restores 50 HP instantly in combat.",
    },
    {
        id="mana_brew",           name="Mana Brew",
        outputId="mana_brew",     outputRarity="Common", outputQty=1,
        ingredients={ {id="stargrass",qty=4}, {id="sea_kelp",qty=2} },
        craftingSkillReq=1, levelReq=1, goldCost=0, xp=20,
        description="Restores 40 Mana. Useful mid-combat.",
    },
    {
        id="fishing_luck_potion", name="Fishing Luck Potion",
        outputId="fishing_luck_potion", outputRarity="Uncommon", outputQty=1,
        ingredients={ {id="coral_petal",qty=3}, {id="sea_kelp",qty=3}, {id="moonwort",qty=2} },
        craftingSkillReq=10, levelReq=10, goldCost=50, xp=50,
        description="+20% rare fish chance for 10 minutes.",
    },
    {
        id="xp_potion",           name="XP Surge Potion",
        outputId="xp_potion",     outputRarity="Uncommon", outputQty=1,
        ingredients={ {id="witch_hazel",qty=2}, {id="stargrass",qty=4}, {id="lunar_orchid",qty=1} },
        craftingSkillReq=15, levelReq=15, goldCost=100, xp=75,
        description="+50% XP from all sources for 15 minutes.",
    },
    {
        id="storm_resist_potion", name="Storm Resistance Potion",
        outputId="storm_resist_potion", outputRarity="Rare", outputQty=1,
        ingredients={ {id="lightning_root",qty=3}, {id="frostbloom",qty=2}, {id="storm_blossom",qty=1} },
        craftingSkillReq=25, levelReq=30, goldCost=200, xp=120,
        description="Grants immunity to magical storms for 20 minutes.",
    },
    {
        id="grand_luck_potion",   name="Grand Luck Potion",
        outputId="grand_luck_potion", outputRarity="Epic", outputQty=1,
        ingredients={ {id="lunar_orchid",qty=2}, {id="crystal_fern",qty=1}, {id="witch_hazel",qty=3} },
        craftingSkillReq=50, levelReq=80, goldCost=1000, xp=300,
        description="+40% luck on ALL rolls (fish, herbs, drops) for 30 minutes.",
    },
    {
        id="clarity_potion",      name="Clarity Potion",
        outputId="clarity_potion", outputRarity="Rare", outputQty=1,
        ingredients={ {id="crystal_fern",qty=2}, {id="stargrass",qty=5} },
        craftingSkillReq=30, levelReq=45, goldCost=300, xp=150,
        description="+25% Skill XP from all activities for 30 minutes.",
    },
    {
        id="void_resist_potion",  name="Void Resistance Potion",
        outputId="void_resist_potion", outputRarity="Epic", outputQty=1,
        ingredients={ {id="void_flower",qty=1}, {id="black_ivy",qty=4}, {id="void_crystal",qty=2} },
        craftingSkillReq=60, levelReq=120, goldCost=2000, xp=400,
        description="Survive void-zone damage for 20 minutes. Required for Void Rift entry.",
    },

    -- ── ENCHANTED GEAR ───────────────────────────────────────────────────────
    {
        id="copper_rod_recipe",   name="Copper Rod (Crafted)",
        outputId="copper_rod",    outputRarity="Uncommon", outputQty=1,
        ingredients={ {id="obsidian_shard",qty=5}, {id="sea_kelp",qty=3}, {id="stargrass",qty=4} },
        craftingSkillReq=12, levelReq=12, goldCost=300, xp=80,
        description="Craft the Copper Rod instead of buying it.",
    },
    {
        id="storm_charm_recipe",  name="Storm Ward Charm",
        outputId="charm_storm",   outputRarity="Rare", outputQty=1,
        ingredients={ {id="storm_gem",qty=3}, {id="lightning_root",qty=4}, {id="frostbloom",qty=2} },
        craftingSkillReq=35, levelReq=55, goldCost=800, xp=200,
        description="+20% storm spell power, immune to storm slowdown.",
    },
    {
        id="grand_hex_charm_recipe", name="Grand Hex Charm",
        outputId="charm_hex",     outputRarity="Legendary", outputQty=1,
        ingredients={ {id="hex_rose",qty=3}, {id="void_flower",qty=2}, {id="celestial_dust",qty=1}, {id="astral_bloom",qty=2} },
        craftingSkillReq=90, levelReq=350, goldCost=50000, xp=5000,
        description="The Grand Hex Charm. +15% ALL bonuses. Visible glow on character.",
    },

    -- ── BUILDING MATERIALS ────────────────────────────────────────────────────
    {
        id="enchanted_plank",     name="Enchanted Plank",
        outputId="enchanted_plank", outputRarity="Uncommon", outputQty=5,
        ingredients={ {id="swamp_moss",qty=5}, {id="moonwort",qty=3} },
        craftingSkillReq=8, levelReq=10, goldCost=50, xp=40,
        description="Building material for house upgrades.",
    },
    {
        id="crystal_brick",       name="Crystal Brick",
        outputId="crystal_brick", outputRarity="Rare", outputQty=3,
        ingredients={ {id="crystal_fern",qty=2}, {id="void_crystal",qty=1}, {id="obsidian_shard",qty=4} },
        craftingSkillReq=40, levelReq=80, goldCost=500, xp=200,
        description="Premium building material for high-tier housing.",
    },

    -- ── RITUAL COMPONENTS ────────────────────────────────────────────────────
    {
        id="moon_sigil",          name="Moon Sigil",
        outputId="moon_sigil",    outputRarity="Rare", outputQty=1,
        ingredients={ {id="lunar_orchid",qty=1}, {id="moonwort",qty=10}, {id="stargrass",qty=8} },
        craftingSkillReq=20, levelReq=25, goldCost=200, xp=150,
        description="Used in advanced lunar rituals. Increases ritual power.",
    },
    {
        id="void_sigil",          name="Void Sigil",
        outputId="void_sigil",    outputRarity="Epic", outputQty=1,
        ingredients={ {id="void_flower",qty=2}, {id="void_crystal",qty=3}, {id="black_ivy",qty=5} },
        craftingSkillReq=55, levelReq=130, goldCost=2500, xp=600,
        description="Used in void rituals. Grants access to grand void rituals.",
    },
    {
        id="celestial_sigil",     name="Celestial Sigil",
        outputId="celestial_sigil", outputRarity="Legendary", outputQty=1,
        ingredients={ {id="celestial_herb",qty=3}, {id="celestial_dust",qty=2}, {id="astral_bloom",qty=2}, {id="prime_moonpetal",qty=1} },
        craftingSkillReq=85, levelReq=400, goldCost=20000, xp=3000,
        description="The most powerful ritual component. Enables Celestial Grand Rituals.",
    },

    -- ── TRANSPORTATION ────────────────────────────────────────────────────────
    {
        id="enchanted_rowboat",   name="Enchanted Rowboat",
        outputId="rowboat",       outputRarity="Common", outputQty=1,
        ingredients={ {id="swamp_moss",qty=8}, {id="sea_kelp",qty=5}, {id="obsidian_shard",qty=3} },
        craftingSkillReq=5, levelReq=10, goldCost=100, xp=60,
        description="Build a rowboat instead of buying one.",
    },
}

-- ─── HELPER: get recipe by id ────────────────────────────────────────────────
function RecipeData.FindById(recipeId)
    for _, recipe in ipairs(RecipeData.RECIPES) do
        if recipe.id == recipeId then return recipe end
    end
    return nil
end

-- ─── HELPER: get recipes available to a player ──────────────────────────────
function RecipeData.GetAvailableRecipes(playerLevel, craftingSkill)
    local result = {}
    for _, recipe in ipairs(RecipeData.RECIPES) do
        if playerLevel >= recipe.levelReq and craftingSkill >= recipe.craftingSkillReq then
            table.insert(result, recipe)
        end
    end
    return result
end

return RecipeData
