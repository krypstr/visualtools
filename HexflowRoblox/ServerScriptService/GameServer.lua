--[[
    GameServer.lua — Hexflow
    Bootstrap script. Runs in ServerScriptService.
    Responsibilities:
      1. Create all RemoteEvents and RemoteFunctions
      2. Initialise all services in dependency order
      3. Connect player lifecycle events
      4. Handle Roblox MarketplaceService receipts (developer products)
]]

local Players            = game:GetService("Players")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local ServerScriptService= game:GetService("ServerScriptService")

-- ─── CREATE REMOTES FOLDER ────────────────────────────────────────────────────
local RemotesFolder = Instance.new("Folder")
RemotesFolder.Name  = "Remotes"
RemotesFolder.Parent= ReplicatedStorage

local function makeEvent(name)
    local re = Instance.new("RemoteEvent")
    re.Name  = name
    re.Parent= RemotesFolder
    return re
end

local function makeFunction(name)
    local rf = Instance.new("RemoteFunction")
    rf.Name  = name
    rf.Parent= RemotesFolder
    return rf
end

-- ─── ALL REMOTE EVENTS ────────────────────────────────────────────────────────
local Remotes = {
    -- Currency
    CurrencyUpdate        = makeEvent("CurrencyUpdate"),

    -- Progression
    XPUpdate              = makeEvent("XPUpdate"),
    SkillUpdate           = makeEvent("SkillUpdate"),
    TitleUnlocked         = makeEvent("TitleUnlocked"),

    -- Fishing
    FishingCast           = makeEvent("FishingCast"),         -- Client → Server
    FishingReel           = makeEvent("FishingReel"),         -- Client → Server
    FishingStarted        = makeEvent("FishingStarted"),      -- Server → Client
    FishingResult         = makeEvent("FishingResult"),       -- Server → Client

    -- Herbs
    HerbCollect           = makeEvent("HerbCollect"),         -- Client → Server
    HerbCollectResult     = makeEvent("HerbCollectResult"),   -- Server → Client

    -- Crafting
    CraftRequest          = makeEvent("CraftRequest"),        -- Client → Server
    CraftStarted          = makeEvent("CraftStarted"),        -- Server → Client
    CraftResult           = makeEvent("CraftResult"),         -- Server → Client
    CraftUpdated          = makeEvent("CraftUpdated"),        -- Server → Client (boost applied)

    -- Rituals
    RitualStart           = makeEvent("RitualStart"),         -- Client → Server
    RitualStarted         = makeEvent("RitualStarted"),       -- Server → Client
    RitualComplete        = makeEvent("RitualComplete"),      -- Server → Client
    RitualResult          = makeEvent("RitualResult"),        -- Server → Client (error)
    GetRitualsRequest     = makeEvent("GetRitualsRequest"),   -- Client → Server
    GetRitualsResponse    = makeEvent("GetRitualsResponse"),  -- Server → Client

    -- Islands
    TravelRequest         = makeEvent("TravelRequest"),       -- Client → Server
    TravelResult          = makeEvent("TravelResult"),        -- Server → Client
    MapRequest            = makeEvent("MapRequest"),          -- Client → Server
    MapData               = makeEvent("MapData"),             -- Server → Client

    -- Shop
    GetShopRequest        = makeEvent("GetShopRequest"),      -- Client → Server
    ShopInventory         = makeEvent("ShopInventory"),       -- Server → Client
    BuyRequest            = makeEvent("BuyRequest"),          -- Client → Server
    BuyResult             = makeEvent("BuyResult"),           -- Server → Client
    SellRequest           = makeEvent("SellRequest"),         -- Client → Server
    SellResult            = makeEvent("SellResult"),          -- Server → Client
    EquipRequest          = makeEvent("EquipRequest"),        -- Client → Server
    EquipResult           = makeEvent("EquipResult"),         -- Server → Client

    -- Quests
    AcceptQuest           = makeEvent("AcceptQuest"),         -- Client → Server
    QuestResult           = makeEvent("QuestResult"),         -- Server → Client
    QuestProgress         = makeEvent("QuestProgress"),       -- Server → Client
    QuestComplete         = makeEvent("QuestComplete"),       -- Server → Client
    QuestNearlyComplete   = makeEvent("QuestNearlyComplete"), -- Server → Client (psychology nudge)
    DailyQuestsUpdated    = makeEvent("DailyQuestsUpdated"),  -- Server → Client

    -- Housing
    HouseUpgrade          = makeEvent("HouseUpgrade"),        -- Client → Server
    HouseResult           = makeEvent("HouseResult"),         -- Server → Client
    PlaceFurniture        = makeEvent("PlaceFurniture"),      -- Client → Server
    RemoveFurniture       = makeEvent("RemoveFurniture"),     -- Client → Server
    PlantHerb             = makeEvent("PlantHerb"),           -- Client → Server
    HarvestHerb           = makeEvent("HarvestHerb"),         -- Client → Server

    -- Combat / Monsters
    AttackMonster         = makeEvent("AttackMonster"),       -- Client → Server
    CombatResult          = makeEvent("CombatResult"),        -- Server → Client
    MonsterHealthUpdate   = makeEvent("MonsterHealthUpdate"), -- Server → AllClients
    SeaMonsterEncounter   = makeEvent("SeaMonsterEncounter"),

    -- Tournament
    TournamentRegister    = makeEvent("TournamentRegister"),  -- Client → Server
    TournamentResult      = makeEvent("TournamentResult"),    -- Server → Client
    TournamentOpen        = makeEvent("TournamentOpen"),      -- Server → AllClients
    MatchStart            = makeEvent("MatchStart"),          -- Server → Client
    MatchResult           = makeEvent("MatchResult"),         -- Client → Server
    MatchEnd              = makeEvent("MatchEnd"),            -- Server → Client

    -- Ads
    AdWatched             = makeEvent("AdWatched"),           -- Client → Server
    AdResult              = makeEvent("AdResult"),            -- Server → Client
    AdStatusRequest       = makeEvent("AdStatusRequest"),     -- Client → Server
    AdStatus              = makeEvent("AdStatus"),            -- Server → Client

    -- Guilds
    GuildCreate           = makeEvent("GuildCreate"),         -- Client → Server
    GuildJoin             = makeEvent("GuildJoin"),           -- Client → Server
    GuildLeave            = makeEvent("GuildLeave"),          -- Client → Server
    GuildContribute       = makeEvent("GuildContribute"),     -- Client → Server
    GuildInfoRequest      = makeEvent("GuildInfoRequest"),    -- Client → Server
    GuildInfo             = makeEvent("GuildInfo"),           -- Server → Client
    GuildListRequest      = makeEvent("GuildListRequest"),    -- Client → Server
    GuildList             = makeEvent("GuildList"),           -- Server → Client
    GuildResult           = makeEvent("GuildResult"),         -- Server → Client

    -- Leaderboards
    LeaderboardRequest    = makeEvent("LeaderboardRequest"),  -- Client → Server
    LeaderboardData       = makeEvent("LeaderboardData"),     -- Server → Client

    -- World / Events
    ServerAnnouncement    = makeEvent("ServerAnnouncement"),  -- Server → AllClients
    EventStarted          = makeEvent("EventStarted"),        -- Server → AllClients
    EventEnded            = makeEvent("EventEnded"),          -- Server → AllClients

    -- Player data sync (send full data to client on join)
    PlayerDataSync        = makeEvent("PlayerDataSync"),      -- Server → Client
}

-- ─── LOAD SERVICES ────────────────────────────────────────────────────────────
local SSS = ServerScriptService

local DataService        = require(SSS.DataService)
local CurrencyService    = require(SSS.CurrencyService)
local ProgressionService = require(SSS.ProgressionService)
local QuestService       = require(SSS.QuestService)
local FishingService     = require(SSS.FishingService)
local HerbService        = require(SSS.HerbService)
local CraftingService    = require(SSS.CraftingService)
local RitualService      = require(SSS.RitualService)
local IslandService      = require(SSS.IslandService)
local SpawnService       = require(SSS.SpawnService)
local EventService       = require(SSS.EventService)
local ShopService        = require(SSS.ShopService)
local HousingService     = require(SSS.HousingService)
local TournamentService  = require(SSS.TournamentService)
local AdService          = require(SSS.AdService)
local GuildService       = require(SSS.GuildService)
local LeaderboardService = require(SSS.LeaderboardService)

-- Dependency package passed to all services
local deps = {
    DataService        = DataService,
    CurrencyService    = CurrencyService,
    ProgressionService = ProgressionService,
    QuestService       = QuestService,
    SpawnService       = SpawnService,
    Remotes            = Remotes,
}

-- ─── INITIALISE SERVICES (order matters) ──────────────────────────────────────
CurrencyService.Init(Remotes)
ProgressionService.Init(DataService, Remotes)
QuestService.Init(deps)
FishingService.Init(deps)
HerbService.Init(deps)
CraftingService.Init(deps)
RitualService.Init(deps)
IslandService.Init(deps)
SpawnService.Init(deps)
EventService.Init(deps)
ShopService.Init(deps)
HousingService.Init(deps)
TournamentService.Init(deps)
AdService.Init(deps)
GuildService.Init(deps)
LeaderboardService.Init(deps)

-- ─── DAILY STREAK CHECK ───────────────────────────────────────────────────────
local GameConfig = require(game.ReplicatedStorage.Modules.GameConfig)

local function checkLoginStreak(player)
    local data = DataService.Get(player)
    if not data then return end

    local today = math.floor(os.time() / 86400)
    local lastDay = data.lastLoginDay or 0

    if today == lastDay then return end  -- already claimed today

    if today == lastDay + 1 then
        data.loginStreak = (data.loginStreak or 0) + 1
    else
        data.loginStreak = 1  -- streak broken
    end
    data.lastLoginDay = today

    -- Find the best streak reward tier
    local streakReward = nil
    local milestones   = { 30, 21, 14, 7, 3, 1 }
    for _, m in ipairs(milestones) do
        if data.loginStreak >= m and GameConfig.DAILY_STREAK_REWARDS[m] then
            streakReward = GameConfig.DAILY_STREAK_REWARDS[m]
            break
        end
    end

    if streakReward then
        if streakReward.gold > 0 then CurrencyService.AddGold(player, streakReward.gold) end
        if streakReward.mc > 0   then CurrencyService.AddMoonCrystals(player, streakReward.mc) end
        if streakReward.bonus then
            -- Add loot box to inventory
            table.insert(data.inventory, { id = streakReward.bonus:lower():gsub(" ", "_"), quantity = 1, rarity = "Legendary" })
        end

        Remotes.ServerAnnouncement:FireClient(player,
            "🎁 Day " .. data.loginStreak .. " Login Streak! +" .. streakReward.gold .. " gold!"
        )
    end
end

-- ─── PLAYER LIFECYCLE ─────────────────────────────────────────────────────────
Players.PlayerAdded:Connect(function(player)
    DataService.OnPlayerAdded(player)

    -- Wait for data to load before proceeding
    local deadline = tick() + 10
    repeat task.wait(0.1) until DataService.IsLoaded(player) or tick() > deadline

    if not DataService.IsLoaded(player) then
        warn("[GameServer] Data did not load in time for " .. player.Name)
        player:Kick("Failed to load your data. Please rejoin.")
        return
    end

    local data = DataService.Get(player)

    -- Grant starter items to brand-new players
    if #data.inventory == 0 then
        table.insert(data.inventory, { id = "twig_broom",   quantity = 1, rarity = "Common" })
        table.insert(data.inventory, { id = "starter_rod",  quantity = 1, rarity = "Common" })
        table.insert(data.inventory, { id = "novice_robe",  quantity = 1, rarity = "Common" })
        table.insert(data.inventory, { id = "healing_potion", quantity = 3, rarity = "Common" })
    end

    -- Sync full data to client
    Remotes.PlayerDataSync:FireClient(player, {
        gold            = data.gold,
        moonCrystals    = data.moonCrystals,
        level           = data.level,
        xp              = data.xp,
        skills          = data.skills,
        inventory       = data.inventory,
        equippedItems   = data.equippedItems,
        houseTier       = data.houseTier,
        discoveredIslands = data.discoveredIslands,
        activeQuests    = data.activeQuests,
        dailyQuests     = data.dailyQuests,
        stats           = data.stats,
        loginStreak     = data.loginStreak,
    })

    -- Daily streak
    checkLoginStreak(player)
end)

Players.PlayerRemoving:Connect(function(player)
    LeaderboardService.UpdateAll()
    DataService.OnPlayerRemoving(player)
end)

-- ─── MARKETPLACE RECEIPT HANDLER ──────────────────────────────────────────────
MarketplaceService.ProcessReceipt = function(receiptInfo)
    local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
    if not player then
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end

    -- Wait for data to load
    local deadline = tick() + 10
    repeat task.wait(0.1) until DataService.IsLoaded(player) or tick() > deadline

    if not DataService.IsLoaded(player) then
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end

    local ok = CurrencyService.HandlePurchase(player, receiptInfo.ProductId)
    if ok then
        return Enum.ProductPurchaseDecision.PurchaseGranted
    end
    return Enum.ProductPurchaseDecision.NotProcessedYet
end

print("[Hexflow GameServer] All services initialised. Server ready.")
