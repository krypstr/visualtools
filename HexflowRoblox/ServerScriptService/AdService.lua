--[[
    AdService.lua — Hexflow
    Manages rewarded ad watching.
    Uses Roblox PolicyService to check if ads are allowed for the player.
    Enforces daily cap (20 ads). Grants gold + Moon Crystals per ad.
    Applies timed boost effects (gold multiplier, XP multiplier, etc.)
    All reward grants are server-side. Client only signals "ad completed."
]]

local PolicyService   = game:GetService("PolicyService")
local GameConfig      = require(game.ReplicatedStorage.Modules.GameConfig)

local AdService       = {}

local DataService, CurrencyService, Remotes

-- Valid boost types clients may request
local VALID_BOOSTS = { "GOLD_BOOST", "XP_BOOST", "FISHING_LUCK", "CRAFT_SPEED" }
local BOOST_VALID  = {}
for _, b in ipairs(VALID_BOOSTS) do BOOST_VALID[b] = true end

-- ─── DAILY RESET CHECK ────────────────────────────────────────────────────────
local function resetDailyAdsIfNeeded(data)
    local today = math.floor(os.time() / 86400)
    if (data.lastAdReset or 0) < today then
        data.adsWatchedToday = 0
        data.lastAdReset     = today
    end
end

-- ─── CAN SHOW ADS ─────────────────────────────────────────────────────────────
-- Checks Roblox policy for the player
local function canShowAds(player)
    local ok, policy = pcall(function()
        return PolicyService:GetPolicyInfoForPlayerAsync(player)
    end)
    if not ok then return false end
    return policy.AreAdsAllowed == true
end

-- ─── AD WATCHED (fired by client after AdGui confirms completion) ──────────────
function AdService.OnAdWatched(player, boostType)
    local data = DataService.Get(player)
    if not data then return end

    -- Policy check
    if not canShowAds(player) then
        Remotes.AdResult:FireClient(player, { success = false, message = "Ads are not available for your account." })
        return
    end

    -- Daily cap check
    resetDailyAdsIfNeeded(data)
    if (data.adsWatchedToday or 0) >= GameConfig.DAILY_AD_LIMIT then
        Remotes.AdResult:FireClient(player, {
            success = false,
            message = "Daily ad limit reached (" .. GameConfig.DAILY_AD_LIMIT .. " ads/day). Come back tomorrow!",
        })
        return
    end

    -- Increment counter
    data.adsWatchedToday   = (data.adsWatchedToday or 0) + 1
    data.stats.totalAdsWatched = (data.stats.totalAdsWatched or 0) + 1

    -- Grant base currency reward
    CurrencyService.AddGold(player, GameConfig.AD_GOLD_REWARD)
    CurrencyService.AddMoonCrystals(player, GameConfig.AD_MOON_CRYSTAL_REWARD)

    local boostApplied = nil

    -- Apply boost if requested and valid
    if boostType and BOOST_VALID[boostType] then
        local boostConfig = GameConfig.AD_BOOSTS[boostType]
        if boostConfig then
            local now       = os.time()
            local expiresAt = now + boostConfig.duration

            -- Replace existing boost of same type or add new one
            local replaced = false
            for i, boost in ipairs(data.activeBoosts or {}) do
                if boost.boostType == boostType then
                    -- Extend: take the later of current expiry or new expiry
                    data.activeBoosts[i].expiresAt = math.max(data.activeBoosts[i].expiresAt, expiresAt)
                    replaced = true
                    break
                end
            end
            if not replaced then
                data.activeBoosts = data.activeBoosts or {}
                table.insert(data.activeBoosts, { boostType = boostType, expiresAt = expiresAt })
            end

            boostApplied = {
                type      = boostType,
                duration  = boostConfig.duration,
                expiresAt = expiresAt,
            }
        end
    end

    -- Clean up expired boosts
    local now = os.time()
    local activeBoosts = {}
    for _, boost in ipairs(data.activeBoosts or {}) do
        if boost.expiresAt > now then table.insert(activeBoosts, boost) end
    end
    data.activeBoosts = activeBoosts

    Remotes.AdResult:FireClient(player, {
        success            = true,
        goldEarned         = GameConfig.AD_GOLD_REWARD,
        moonCrystalsEarned = GameConfig.AD_MOON_CRYSTAL_REWARD,
        adsWatchedToday    = data.adsWatchedToday,
        adsRemaining       = GameConfig.DAILY_AD_LIMIT - data.adsWatchedToday,
        boostApplied       = boostApplied,
    })
end

-- ─── GET AD STATUS (client polls this on open) ────────────────────────────────
function AdService.OnStatusRequest(player)
    local data = DataService.Get(player)
    if not data then return end

    resetDailyAdsIfNeeded(data)

    local adsAllowed = canShowAds(player)
    local remaining  = math.max(0, GameConfig.DAILY_AD_LIMIT - (data.adsWatchedToday or 0))

    -- Current active boosts summary
    local now = os.time()
    local boostSummary = {}
    for _, boost in ipairs(data.activeBoosts or {}) do
        if boost.expiresAt > now then
            table.insert(boostSummary, {
                type      = boost.boostType,
                expiresAt = boost.expiresAt,
                remaining = boost.expiresAt - now,
            })
        end
    end

    Remotes.AdStatus:FireClient(player, {
        adsAllowed       = adsAllowed,
        adsWatchedToday  = data.adsWatchedToday or 0,
        adsRemaining     = remaining,
        goldPerAd        = GameConfig.AD_GOLD_REWARD,
        mcPerAd          = GameConfig.AD_MOON_CRYSTAL_REWARD,
        activeBoosts     = boostSummary,
        dailyLimit       = GameConfig.DAILY_AD_LIMIT,
        availableBoosts  = VALID_BOOSTS,
    })
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function AdService.Init(deps)
    DataService     = deps.DataService
    CurrencyService = deps.CurrencyService
    Remotes         = deps.Remotes

    Remotes.AdWatched:Connect(function(player, boostType)
        AdService.OnAdWatched(player, boostType and tostring(boostType) or nil)
    end)
    Remotes.AdStatusRequest:Connect(function(player)
        AdService.OnStatusRequest(player)
    end)
end

return AdService
