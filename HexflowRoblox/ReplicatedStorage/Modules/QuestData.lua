--[[
    QuestData.lua — Hexflow
    All quest definitions. Quests use a simple objective system.
    Objective types: "collect", "catch", "kill", "discover", "craft",
                    "complete_ritual", "talk", "reach_level", "earn_gold"
]]

local QuestData = {}

--[[
    Each quest:
        id          string
        name        string
        giver       string  (NPC id)
        island      string  (island id where quest is given/tracked)
        levelReq    number
        objectives  table   { { type, target, qty, description } }
        rewards     table   { gold, xp, items={ {id,qty} }, skillXp={ {skill,xp} } }
        description string
        repeatable  bool    (can be done daily/weekly)
        repeatCooldown number (seconds; 0 = once-ever)
        dailyQuest  bool
]]

QuestData.QUESTS = {

    -- ── STARTER ISLE QUESTS ─────────────────────────────────────────────────
    {
        id="welcome_to_hexflow", name="Welcome to Hexflow",
        giver="elder_witch_maya", island="starter_isle", levelReq=0,
        objectives={
            { type="talk",    target="elder_witch_maya", qty=1, description="Speak with Elder Witch Maya" },
            { type="collect", target="moonwort",          qty=3, description="Collect 3 Moonwort" },
        },
        rewards={ gold=100, xp=75, items={ {id="starter_rod",qty=1} }, skillXp={ {skill="Herbalism",xp=20} } },
        description="Meet the Elder Witch and learn the basics of Hexflow.",
        repeatable=false, repeatCooldown=0, dailyQuest=false,
    },
    {
        id="first_fish", name="Your First Catch",
        giver="fishing_master_cork", island="starter_isle", levelReq=0,
        objectives={
            { type="catch", target="any", qty=5, description="Catch 5 fish" },
        },
        rewards={ gold=150, xp=100, items={}, skillXp={ {skill="Fishing",xp=30} } },
        description="The Fishing Master wants to see your skills. Catch your first 5 fish.",
        repeatable=false, repeatCooldown=0, dailyQuest=false,
    },
    {
        id="first_herb", name="Herb Gathering 101",
        giver="herb_vendor_lila", island="starter_isle", levelReq=0,
        objectives={
            { type="collect", target="moonwort",  qty=5, description="Collect 5 Moonwort" },
            { type="collect", target="stargrass", qty=5, description="Collect 5 Stargrass" },
        },
        rewards={ gold=200, xp=100, items={ {id="healing_potion",qty=2} }, skillXp={ {skill="Herbalism",xp=50} } },
        description="Learn the art of herb gathering from Lila the herbalist.",
        repeatable=false, repeatCooldown=0, dailyQuest=false,
    },
    {
        id="meet_the_elder", name="The Elder's Test",
        giver="elder_witch_maya", island="starter_isle", levelReq=3,
        objectives={
            { type="reach_level",  target="player",       qty=5,  description="Reach player Level 5" },
            { type="catch",        target="silver_minnow",qty=10, description="Catch 10 Silver Minnows" },
            { type="collect",      target="sea_kelp",     qty=8,  description="Collect 8 Sea Kelp" },
        },
        rewards={ gold=500, xp=300, items={ {id="pine_broom",qty=1} }, skillXp={ {skill="Fishing",xp=80}, {skill="Herbalism",xp=80} } },
        description="The Elder is impressed. Prove yourself with a real challenge.",
        repeatable=false, repeatCooldown=0, dailyQuest=false,
    },
    {
        id="first_broomstick_race", name="Race the Wind",
        giver="elder_witch_maya", island="starter_isle", levelReq=5,
        objectives={
            { type="discover", target="coral_reef", qty=1, description="Fly to Coral Reef Island" },
        },
        rewards={ gold=750, xp=500, items={ {id="charm_luck",qty=1} }, skillXp={ {skill="Exploration",xp=100} } },
        description="Test your broomstick by flying to the nearby Coral Reef Island.",
        repeatable=false, repeatCooldown=0, dailyQuest=false,
    },

    -- ── CORAL REEF QUESTS ───────────────────────────────────────────────────
    {
        id="reef_explorer", name="Reef Explorer",
        giver="reef_witch_sera", island="coral_reef", levelReq=10,
        objectives={
            { type="catch",   target="reef_sardine",  qty=15, description="Catch 15 Reef Sardines" },
            { type="collect", target="coral_petal",   qty=8,  description="Collect 8 Coral Petals" },
        },
        rewards={ gold=800, xp=400, items={}, skillXp={ {skill="Fishing",xp=100}, {skill="Herbalism",xp=80} } },
        description="Explore the reef and gather its gifts.",
        repeatable=false, repeatCooldown=0, dailyQuest=false,
    },
    {
        id="coral_collector", name="Coral Collector",
        giver="reef_witch_sera", island="coral_reef", levelReq=12,
        objectives={
            { type="catch",   target="coral_dragon_fish", qty=3, description="Catch 3 Coral Dragonfish" },
            { type="collect", target="sea_kelp",          qty=20,description="Collect 20 Sea Kelp" },
        },
        rewards={ gold=1500, xp=700, items={ {id="fishing_luck_potion",qty=2} }, skillXp={ {skill="Fishing",xp=150} } },
        description="Track down the elusive Coral Dragonfish.",
        repeatable=false, repeatCooldown=0, dailyQuest=false,
    },
    {
        id="sea_serpent_sighting", name="Sea Serpent Sighting",
        giver="fisherman_old_tide", island="coral_reef", levelReq=15,
        objectives={
            { type="discover", target="whispering_mangrove", qty=1, description="Sail to Whispering Mangrove" },
            { type="kill",     target="sea_wraith",          qty=3, description="Defeat 3 Sea Wraiths" },
        },
        rewards={ gold=2000, xp=1000, items={ {id="copper_rod",qty=1} }, skillXp={ {skill="Combat",xp=150}, {skill="Exploration",xp=100} } },
        description="Strange serpent sightings near the Mangrove. Investigate.",
        repeatable=false, repeatCooldown=0, dailyQuest=false,
    },

    -- ── DAILY QUESTS (rotate; tag dailyQuest=true) ─────────────────────────
    {
        id="daily_fishing_10",  name="Daily Catch",
        giver="fishing_master_cork", island="starter_isle", levelReq=0,
        objectives={ { type="catch", target="any", qty=10, description="Catch 10 fish today" } },
        rewards={ gold=300, xp=150, items={}, skillXp={ {skill="Fishing",xp=50} } },
        description="A fresh challenge every day. Catch 10 fish.",
        repeatable=true, repeatCooldown=86400, dailyQuest=true,
    },
    {
        id="daily_herb_15",     name="Herb of the Day",
        giver="herb_vendor_lila", island="starter_isle", levelReq=0,
        objectives={ { type="collect", target="any", qty=15, description="Collect 15 herbs" } },
        rewards={ gold=250, xp=120, items={}, skillXp={ {skill="Herbalism",xp=50} } },
        description="Fill your basket with 15 fresh herbs.",
        repeatable=true, repeatCooldown=86400, dailyQuest=true,
    },
    {
        id="daily_sell_gold",   name="Merchant's Request",
        giver="general_shop_starter", island="starter_isle", levelReq=5,
        objectives={ { type="earn_gold", target="sell", qty=500, description="Earn 500 gold by selling items" } },
        rewards={ gold=400, xp=200, items={}, skillXp={ {skill="Trading",xp=80} } },
        description="The merchant needs you to sell 500 gold worth of goods today.",
        repeatable=true, repeatCooldown=86400, dailyQuest=true,
    },
    {
        id="daily_craft_3",     name="Daily Craft",
        giver="elder_witch_maya", island="starter_isle", levelReq=5,
        objectives={ { type="craft", target="any", qty=3, description="Craft 3 items" } },
        rewards={ gold=350, xp=180, items={}, skillXp={ {skill="Crafting",xp=80} } },
        description="Flex your crafting skills. Make 3 items today.",
        repeatable=true, repeatCooldown=86400, dailyQuest=true,
    },
    {
        id="daily_explore_island", name="Island Hopper",
        giver="elder_witch_maya", island="starter_isle", levelReq=10,
        objectives={ { type="discover", target="any_new", qty=1, description="Visit any island you haven't visited today" } },
        rewards={ gold=500, xp=250, items={}, skillXp={ {skill="Exploration",xp=100} } },
        description="Get out there. Explore a new island today.",
        repeatable=true, repeatCooldown=86400, dailyQuest=true,
    },

    -- ── BOSS HUNT QUESTS ────────────────────────────────────────────────────
    {
        id="boss_hunt_easy",    name="Guardian Slayer",
        giver="elder_witch_maya", island="starter_isle", levelReq=0,
        objectives={ { type="kill", target="tier1_boss", qty=1, description="Defeat any Tier 1 boss" } },
        rewards={ gold=2000, xp=1000, items={ {id="charm_luck",qty=1} }, skillXp={ {skill="Combat",xp=200} } },
        description="A boss has spawned somewhere. Defeat it for glory and gold!",
        repeatable=true, repeatCooldown=3600, dailyQuest=false,
    },
    {
        id="boss_hunt_hard",    name="World Boss Challenger",
        giver="world_boss_herald", island="astral_plane", levelReq=200,
        objectives={ { type="kill", target="tier4_boss", qty=1, description="Defeat any Tier 4 World Boss" } },
        rewards={ gold=50000, xp=20000, items={ {id="grand_hex_charm_recipe",qty=1} }, skillXp={ {skill="Combat",xp=2000} } },
        description="Prove yourself against the greatest threats in the world. Fight a World Boss.",
        repeatable=true, repeatCooldown=86400, dailyQuest=false,
    },

    -- ── STORM REACHES QUESTS ────────────────────────────────────────────────
    {
        id="storm_survivor",    name="Storm Survivor",
        giver="storm_witch_zara", island="storm_reaches", levelReq=30,
        objectives={
            { type="collect", target="storm_gem",      qty=5,  description="Collect 5 Storm Gems" },
            { type="collect", target="lightning_root", qty=8,  description="Collect 8 Lightning Root" },
            { type="kill",    target="storm_elemental",qty=5,  description="Defeat 5 Storm Elementals" },
        },
        rewards={ gold=5000, xp=2500, items={ {id="storm_broom",qty=1} }, skillXp={ {skill="Combat",xp=300}, {skill="Herbalism",xp=200} } },
        description="Brave the Storm Reaches and gather its power.",
        repeatable=false, repeatCooldown=0, dailyQuest=false,
    },
    {
        id="thunder_drake_hunt", name="Thunder Drake Hunt",
        giver="storm_witch_zara", island="storm_reaches", levelReq=45,
        objectives={ { type="kill", target="thunder_drake", qty=1, description="Defeat the Thunder Drake boss" } },
        rewards={ gold=15000, xp=5000, items={ {id="storm_rod",qty=1} }, skillXp={ {skill="Combat",xp=500} } },
        description="The Thunder Drake threatens the Storm Reaches. Hunt it down.",
        repeatable=true, repeatCooldown=86400, dailyQuest=false,
    },

    -- ── VOID RIFT QUESTS ────────────────────────────────────────────────────
    {
        id="void_initiation",   name="Void Initiation",
        giver="void_oracle", island="void_rift", levelReq=150,
        objectives={
            { type="collect", target="void_crystal", qty=10, description="Collect 10 Void Crystals" },
            { type="collect", target="void_flower",  qty=3,  description="Collect 3 Void Flowers" },
            { type="craft",   target="void_sigil",   qty=1,  description="Craft a Void Sigil" },
        },
        rewards={ gold=20000, xp=8000, items={ {id="tome_void",qty=1} }, skillXp={ {skill="Magic",xp=800}, {skill="Crafting",xp=500} } },
        description="Prove yourself worthy of Void magic.",
        repeatable=false, repeatCooldown=0, dailyQuest=false,
    },
    {
        id="void_rift_boss_challenge", name="Rift Overlord Challenge",
        giver="void_oracle", island="void_rift", levelReq=200,
        objectives={ { type="kill", target="void_rift_overlord", qty=1, description="Defeat the Void Rift Overlord" } },
        rewards={ gold=100000, xp=30000, items={ {id="void_broom",qty=1} }, skillXp={ {skill="Combat",xp=3000} } },
        description="Face the Void Rift Overlord. The most dangerous quest in the Void.",
        repeatable=true, repeatCooldown=604800, dailyQuest=false,
    },

    -- ── GRAND / ENDGAME QUESTS ──────────────────────────────────────────────
    {
        id="astral_ascension",  name="Astral Ascension",
        giver="astral_empress", island="astral_plane", levelReq=400,
        objectives={
            { type="reach_level",       target="player",         qty=400, description="Reach player Level 400" },
            { type="complete_ritual",   target="celestial_ritual",qty=1,  description="Complete a Celestial Grand Ritual" },
            { type="kill",              target="astral_colossus", qty=1,  description="Defeat the Astral Colossus" },
            { type="craft",             target="celestial_sigil", qty=1,  description="Craft a Celestial Sigil" },
        },
        rewards={ gold=200000, xp=100000, items={ {id="celestial_broom",qty=1}, {id="celestial_robes",qty=1} }, skillXp={ {skill="Magic",xp=5000} } },
        description="The ultimate quest chain. Ascend to the Astral Plane and prove you are a Hex Empress.",
        repeatable=false, repeatCooldown=0, dailyQuest=false,
    },
    {
        id="hex_empress_challenge", name="The Hex Empress Challenge",
        giver="world_boss_herald", island="astral_plane", levelReq=500,
        objectives={ { type="kill", target="hex_empress_avatar", qty=1, description="Defeat the Hex Empress Avatar" } },
        rewards={ gold=500000, xp=200000, items={ {id="hex_broom",qty=1} }, skillXp={ {skill="Combat",xp=10000} } },
        description="Face the Hex Empress Avatar. Only the strongest witch can defeat her.",
        repeatable=true, repeatCooldown=604800, dailyQuest=false,
    },
}

-- ─── HELPERS ─────────────────────────────────────────────────────────────────
function QuestData.FindById(questId)
    for _, quest in ipairs(QuestData.QUESTS) do
        if quest.id == questId then return quest end
    end
    return nil
end

function QuestData.GetDailyQuests()
    local result = {}
    for _, quest in ipairs(QuestData.QUESTS) do
        if quest.dailyQuest then table.insert(result, quest) end
    end
    return result
end

function QuestData.GetQuestsForIsland(islandId)
    local result = {}
    for _, quest in ipairs(QuestData.QUESTS) do
        if quest.island == islandId then table.insert(result, quest) end
    end
    return result
end

return QuestData
