--[[
    CurrencyService.lua — Hexflow
    Manages gold and Moon Crystal transactions.
    CRITICAL RULES:
      • Currency can NEVER go negative.
      • All add/spend operations are server-authoritative.
      • Clients fire RemoteEvents to request; server validates and executes.
]]

local Players         = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Lazy-require to avoid circular dependency at module load time
local function getDataService()
    return require(script.Parent.DataService)
end

local CurrencyService = {}

-- RemoteEvents (created once by GameServer.lua; referenced here)
local Remotes         -- set via CurrencyService.Init()

-- ─── INTERNAL HELPERS ─────────────────────────────────────────────────────────

local function getData(player)
    return getDataService().Get(player)
end

local function notifyClient(player, goldDelta, mcDelta)
    if Remotes and Remotes.CurrencyUpdate then
        Remotes.CurrencyUpdate:FireClient(player, {
            gold         = getData(player).gold,
            moonCrystals = getData(player).moonCrystals,
            goldDelta    = goldDelta or 0,
            mcDelta      = mcDelta or 0,
        })
    end
end

-- ─── GOLD ─────────────────────────────────────────────────────────────────────

-- Add gold. amount must be positive.
function CurrencyService.AddGold(player, amount)
    assert(type(amount) == "number" and amount > 0, "AddGold: amount must be a positive number")
    local data = getData(player)
    if not data then return false end

    data.gold = data.gold + amount
    data.stats.totalGoldEarned = (data.stats.totalGoldEarned or 0) + amount
    notifyClient(player, amount, 0)
    return true
end

-- Spend gold. Fails (returns false) if player cannot afford it.
-- NEVER allows negative balance.
function CurrencyService.SpendGold(player, amount)
    assert(type(amount) == "number" and amount > 0, "SpendGold: amount must be a positive number")
    local data = getData(player)
    if not data then return false, "Data not loaded" end

    if data.gold < amount then
        return false, "Insufficient funds"
    end

    data.gold = data.gold - amount
    notifyClient(player, -amount, 0)
    return true
end

-- Returns current gold balance
function CurrencyService.GetGold(player)
    local data = getData(player)
    return data and data.gold or 0
end

-- Returns whether player can afford gold cost
function CurrencyService.CanAffordGold(player, amount)
    return CurrencyService.GetGold(player) >= amount
end

-- ─── MOON CRYSTALS ────────────────────────────────────────────────────────────

function CurrencyService.AddMoonCrystals(player, amount)
    assert(type(amount) == "number" and amount > 0, "AddMoonCrystals: amount must be positive")
    local data = getData(player)
    if not data then return false end

    data.moonCrystals = data.moonCrystals + amount
    notifyClient(player, 0, amount)
    return true
end

function CurrencyService.SpendMoonCrystals(player, amount)
    assert(type(amount) == "number" and amount > 0, "SpendMoonCrystals: amount must be positive")
    local data = getData(player)
    if not data then return false, "Data not loaded" end

    if data.moonCrystals < amount then
        return false, "Insufficient Moon Crystals"
    end

    data.moonCrystals = data.moonCrystals - amount
    notifyClient(player, 0, -amount)
    return true
end

function CurrencyService.GetMoonCrystals(player)
    local data = getData(player)
    return data and data.moonCrystals or 0
end

function CurrencyService.CanAffordMoonCrystals(player, amount)
    return CurrencyService.GetMoonCrystals(player) >= amount
end

-- ─── ACTIVE BOOST HELPERS ─────────────────────────────────────────────────────

-- Returns the current gold multiplier for a player based on active boosts
function CurrencyService.GetGoldMultiplier(player)
    local data = getData(player)
    if not data then return 1.0 end

    local multiplier = 1.0
    local now = os.time()
    for _, boost in ipairs(data.activeBoosts or {}) do
        if boost.boostType == "GOLD_BOOST" and boost.expiresAt > now then
            multiplier = multiplier * 1.5
        end
    end
    return multiplier
end

-- Apply a gold amount with all active multipliers applied
function CurrencyService.AddGoldWithBoosts(player, baseAmount)
    local multiplier = CurrencyService.GetGoldMultiplier(player)
    local finalAmount = math.floor(baseAmount * multiplier)
    return CurrencyService.AddGold(player, finalAmount), finalAmount
end

-- ─── DEVELOPER PRODUCT HANDLING ──────────────────────────────────────────────
-- Called by MarketplaceService.ProcessReceipt in GameServer.lua
-- productId → currency grant mapping
local PRODUCT_GRANTS = {
    [1001] = { gold = 1000,   mc = 0   },  -- Gold Pack Small
    [1002] = { gold = 5000,   mc = 0   },  -- Gold Pack Medium
    [1003] = { gold = 15000,  mc = 0   },  -- Gold Pack Large
    [1004] = { gold = 50000,  mc = 0   },  -- Gold Pack Mega
    [1005] = { gold = 0,      mc = 100 },  -- Moon Crystal Pack Small
    [1006] = { gold = 0,      mc = 500 },  -- Moon Crystal Pack Large
    [1007] = { gold = 5000,   mc = 100 },  -- Combo Pack
}

function CurrencyService.HandlePurchase(player, productId)
    local grant = PRODUCT_GRANTS[productId]
    if not grant then return false end

    if grant.gold  > 0 then CurrencyService.AddGold(player, grant.gold) end
    if grant.mc    > 0 then CurrencyService.AddMoonCrystals(player, grant.mc) end
    return true
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function CurrencyService.Init(remotes)
    Remotes = remotes
end

return CurrencyService
