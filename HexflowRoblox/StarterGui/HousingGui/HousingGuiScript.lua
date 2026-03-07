--[[
    HousingGuiScript.lua — Hexflow (StarterGui/HousingGui)
    House upgrade panel, furniture placement, and garden management.
    Shows current tier, next tier cost, and active perks.
    Gold check shown inline — never confusing.
]]

local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local GameConfig       = require(ReplicatedStorage.Modules.GameConfig)

local player           = Players.LocalPlayer
local playerGui        = player.PlayerGui
local screenGui        = script.Parent

local Remotes
local currentHouseTier = 1
local currentGold      = 0

task.spawn(function()
    Remotes = ReplicatedStorage:WaitForChild("Remotes")

    Remotes.PlayerDataSync:Connect(function(data)
        currentHouseTier = data.houseTier or 1
        currentGold      = data.gold or 0
        _refreshHousePanel()
    end)
    Remotes.CurrencyUpdate:Connect(function(data)
        currentGold = data.gold or 0
        _refreshHousePanel()
    end)
    Remotes.HouseResult:Connect(function(result)
        _onHouseResult(result)
    end)
end)

local panel        = screenGui:FindFirstChild("HousePanel", true)
local tierLabel    = panel and panel:FindFirstChild("TierLabel", true)
local perkLabel    = panel and panel:FindFirstChild("PerkLabel", true)
local upgradeBtn   = panel and panel:FindFirstChild("UpgradeButton", true)
local upgradeInfo  = panel and panel:FindFirstChild("UpgradeInfo", true)
local feedbackLbl  = panel and panel:FindFirstChild("FeedbackLabel", true)
local gardenFrame  = panel and panel:FindFirstChild("GardenFrame", true)

-- ─── REFRESH PANEL ────────────────────────────────────────────────────────────
function _refreshHousePanel()
    local tiers    = GameConfig.HOUSE_TIERS
    local tier     = tiers[currentHouseTier]
    local nextTier = tiers[currentHouseTier + 1]

    if tierLabel then
        tierLabel.Text = "🏠 " .. (tier and tier.name or "Unknown") .. "  (Tier " .. currentHouseTier .. ")"
    end
    if perkLabel then
        perkLabel.Text = "Perk: " .. (tier and tier.perk or "None")
    end

    if upgradeBtn and upgradeInfo then
        if nextTier then
            local canAfford = currentGold >= nextTier.price
            upgradeInfo.Text = "Next: " .. nextTier.name .. "\nCost: 🪙 " .. nextTier.price
                .. "\nPerk: " .. nextTier.perk
            upgradeBtn.BackgroundColor3 = canAfford
                and Color3.fromRGB(60,140,60) or Color3.fromRGB(80,80,80)
            upgradeBtn.Text = canAfford and "Upgrade →" or "Need 🪙 " .. nextTier.price
            upgradeBtn.Active = true
        else
            upgradeInfo.Text = "Maximum tier reached!"
            upgradeBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 30)
            upgradeBtn.Text = "Max Tier"
            upgradeBtn.Active = false
        end
    end
end

-- ─── UPGRADE BUTTON ───────────────────────────────────────────────────────────
if upgradeBtn then
    upgradeBtn.Activated:Connect(function()
        Remotes.HouseUpgrade:FireServer()
    end)
end

-- ─── HOUSE RESULT ─────────────────────────────────────────────────────────────
function _onHouseResult(result)
    if feedbackLbl then
        if result.success then
            if result.action == "upgrade" then
                feedbackLbl.Text = "🏠 Upgraded to " .. result.tierName .. "!\nPerk: " .. result.perk
                feedbackLbl.TextColor3 = Color3.fromRGB(100,255,100)
                currentHouseTier = result.newTier
                _refreshHousePanel()
            elseif result.action == "plant_herb" then
                feedbackLbl.Text = "🌱 Planted! Ready in " .. math.ceil(result.growTime/60) .. " minutes."
                feedbackLbl.TextColor3 = Color3.fromRGB(100,255,100)
            elseif result.action == "harvest_herb" then
                feedbackLbl.Text = "🌿 Harvested " .. result.quantity .. "× " .. result.herbId .. "!"
                feedbackLbl.TextColor3 = Color3.fromRGB(100,255,100)
            end
        else
            feedbackLbl.Text = result.message or "Action failed."
            feedbackLbl.TextColor3 = Color3.fromRGB(255,100,100)
        end
    end
end

-- ─── GARDEN SLOTS ─────────────────────────────────────────────────────────────
-- In a full implementation, each garden slot is a button showing grow timer.
-- For now we wire a simple plant/harvest by slot index.
if gardenFrame then
    for slotIndex = 1, 6 do
        local slotBtn = gardenFrame:FindFirstChild("Slot" .. slotIndex, true)
        if slotBtn then
            slotBtn.Activated:Connect(function()
                -- Determine if slot is planted or empty from server data
                -- Simplified: try to harvest; if empty, prompt to plant
                Remotes.HarvestHerb:FireServer(slotIndex)
            end)
        end
    end
end

-- ─── CLOSE ────────────────────────────────────────────────────────────────────
if panel then
    local closeBtn = panel:FindFirstChild("CloseButton", true)
    if closeBtn then closeBtn.Activated:Connect(function() panel.Visible = false end) end
    panel.Visible = false
end

local hud = playerGui:WaitForChild("HUD", 10)
if hud then
    local houseBtn = hud:FindFirstChild("HouseButton", true)
    if houseBtn then
        houseBtn.Activated:Connect(function()
            if panel then panel.Visible = not panel.Visible end
        end)
    end
end
