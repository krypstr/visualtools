--[[
    ShopGuiScript.lua — Hexflow (StarterGui/ShopGui)
    NPC shop panel. Shows island shop inventory, handles buy/sell/equip.
    Gold is shown live. "Insufficient funds" shown inline — never confusing.
    Psychology: shows "You can afford X items" to motivate spending.
]]

local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local TweenService     = game:GetService("TweenService")

local player           = Players.LocalPlayer
local playerGui        = player.PlayerGui
local screenGui        = script.Parent

local Remotes
local currentIslandId  = nil
local shopData         = {}

task.spawn(function()
    Remotes = ReplicatedStorage:WaitForChild("Remotes")

    Remotes.ShopInventory:Connect(function(data)
        shopData      = data.items or {}
        currentIslandId = data.islandId
        _renderShop(shopData)
    end)
    Remotes.BuyResult:Connect(function(result)
        _onBuyResult(result)
    end)
    Remotes.SellResult:Connect(function(result)
        _onSellResult(result)
    end)
    Remotes.CurrencyUpdate:Connect(function(data)
        _updateGoldDisplay(data.gold)
    end)
end)

local panel       = screenGui:FindFirstChild("ShopPanel", true)
local itemList    = panel and panel:FindFirstChild("ItemList", true)
local goldDisplay = panel and panel:FindFirstChild("GoldDisplay", true)
local feedbackLbl = panel and panel:FindFirstChild("FeedbackLabel", true)
local tabBuy      = panel and panel:FindFirstChild("TabBuy", true)
local tabSell     = panel and panel:FindFirstChild("TabSell", true)
local currentTab  = "buy"
local currentGold = 0

-- ─── OPEN SHOP ─────────────────────────────────────────────────────────────────
function OpenShop(islandId)
    if not panel then return end
    panel.Visible  = true
    currentIslandId = islandId
    Remotes.GetShopRequest:FireServer(islandId)
    _updateGoldDisplay(currentGold)
end

-- ─── RENDER SHOP LIST ─────────────────────────────────────────────────────────
function _renderShop(items)
    if not itemList then return end
    -- Clear existing rows
    for _, child in ipairs(itemList:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end

    local canAffordCount = 0
    for _, item in ipairs(items) do
        if item.canAfford then canAffordCount = canAffordCount + 1 end

        local row = Instance.new("Frame")
        row.Size  = UDim2.new(1, 0, 0, 60)
        row.BackgroundColor3 = item.canAfford and Color3.fromRGB(30, 40, 30) or Color3.fromRGB(40, 30, 30)
        row.Parent = itemList

        -- Rarity colour strip
        local rarityColors = {
            Common=Color3.fromRGB(180,180,180), Uncommon=Color3.fromRGB(80,200,80),
            Rare=Color3.fromRGB(60,120,255),    Epic=Color3.fromRGB(163,53,238),
            Legendary=Color3.fromRGB(255,170,0),Mythical=Color3.fromRGB(255,50,50),
        }
        local strip = Instance.new("Frame")
        strip.Size  = UDim2.new(0, 4, 1, 0)
        strip.BackgroundColor3 = rarityColors[item.rarity] or Color3.fromRGB(180,180,180)
        strip.Parent = row

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size  = UDim2.new(0.5, -10, 0.5, 0)
        nameLabel.Position = UDim2.new(0, 12, 0, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text  = item.name
        nameLabel.TextColor3 = Color3.fromRGB(255,255,255)
        nameLabel.Font  = Enum.Font.GothamBold
        nameLabel.TextSize = 14
        nameLabel.Parent = row

        local priceLabel = Instance.new("TextLabel")
        priceLabel.Size  = UDim2.new(0.25, 0, 0.5, 0)
        priceLabel.Position = UDim2.new(0.5, 0, 0, 0)
        priceLabel.BackgroundTransparency = 1
        priceLabel.Text  = "🪙 " .. tostring(item.price)
        priceLabel.TextColor3 = item.canAfford and Color3.fromRGB(200,255,150) or Color3.fromRGB(255,100,100)
        priceLabel.Font  = Enum.Font.Gotham
        priceLabel.TextSize = 13
        priceLabel.Parent = row

        local buyBtn = Instance.new("TextButton")
        buyBtn.Size  = UDim2.new(0.2, 0, 0.7, 0)
        buyBtn.Position = UDim2.new(0.78, 0, 0.15, 0)
        buyBtn.Text  = item.canAfford and (item.meetsLevel and "Buy" or "Lv." .. item.levelReq) or "Buy"
        buyBtn.BackgroundColor3 = item.canAfford and item.meetsLevel
            and Color3.fromRGB(60,140,60) or Color3.fromRGB(80,80,80)
        buyBtn.TextColor3 = Color3.fromRGB(255,255,255)
        buyBtn.Font  = Enum.Font.GothamBold
        buyBtn.TextSize = 13
        buyBtn.Parent = row

        local capturedItem = item
        buyBtn.Activated:Connect(function()
            if not capturedItem.canAfford then
                _showFeedback("Insufficient funds. Need " .. capturedItem.price .. " 🪙", false)
            elseif not capturedItem.meetsLevel then
                _showFeedback("Level " .. capturedItem.levelReq .. " required.", false)
            else
                Remotes.BuyRequest:FireServer(currentIslandId, capturedItem.id)
            end
        end)
    end

    -- Psychology: "You can afford X items" motivator
    if feedbackLbl then
        feedbackLbl.Text = "You can afford " .. canAffordCount .. " of " .. #items .. " items"
        feedbackLbl.TextColor3 = canAffordCount > 0
            and Color3.fromRGB(150, 255, 150) or Color3.fromRGB(200,200,200)
    end
end

function _updateGoldDisplay(gold)
    currentGold = gold
    if goldDisplay then goldDisplay.Text = "🪙 " .. tostring(gold) end
end

function _showFeedback(msg, success)
    if feedbackLbl then
        feedbackLbl.Text = msg
        feedbackLbl.TextColor3 = success and Color3.fromRGB(100,255,100) or Color3.fromRGB(255,100,100)
    end
end

function _onBuyResult(result)
    if result.success then
        _showFeedback("Purchased: " .. result.itemName .. " (-" .. result.goldSpent .. " 🪙)", true)
        _updateGoldDisplay(result.goldLeft)
        -- Re-request shop to update canAfford flags
        if currentIslandId then Remotes.GetShopRequest:FireServer(currentIslandId) end
    else
        _showFeedback(result.message or "Purchase failed.", false)
    end
end

function _onSellResult(result)
    if result.success then
        _showFeedback("Sold for +" .. result.goldEarned .. " 🪙", true)
        _updateGoldDisplay(result.goldTotal)
    else
        _showFeedback(result.message or "Sell failed.", false)
    end
end

-- ─── CLOSE BUTTON ─────────────────────────────────────────────────────────────
if panel then
    local closeBtn = panel:FindFirstChild("CloseButton", true)
    if closeBtn then
        closeBtn.Activated:Connect(function()
            panel.Visible = false
        end)
    end
    panel.Visible = false
end
