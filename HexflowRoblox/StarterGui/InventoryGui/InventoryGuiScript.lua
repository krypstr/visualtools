--[[
    InventoryGuiScript.lua — Hexflow (StarterGui/InventoryGui)
    Shows all items in inventory with rarity colour coding.
    Equip, sell, and discard from here.
    Psychology: seeing your rare items collected motivates more grinding.
]]

local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local ItemData         = require(ReplicatedStorage.Modules.ItemData)

local player           = Players.LocalPlayer
local playerGui        = player.PlayerGui
local screenGui        = script.Parent

local Remotes
local playerInventory  = {}

task.spawn(function()
    Remotes = ReplicatedStorage:WaitForChild("Remotes")

    Remotes.PlayerDataSync:Connect(function(data)
        playerInventory = data.inventory or {}
        _renderInventory()
    end)
    Remotes.FishingResult:Connect(function(result)
        if result.success then _refreshFromServer() end
    end)
    Remotes.HerbCollectResult:Connect(function(result)
        if result.success then _refreshFromServer() end
    end)
    Remotes.CraftResult:Connect(function(result)
        if result.success then _refreshFromServer() end
    end)
    Remotes.BuyResult:Connect(function(result)
        if result.success then _refreshFromServer() end
    end)
    Remotes.SellResult:Connect(function(result)
        if result.success then _refreshFromServer() end
    end)
    Remotes.EquipResult:Connect(function(result)
        _onEquipResult(result)
    end)
end)

local function _refreshFromServer()
    -- In a full implementation, fire a GetInventoryRequest remote.
    -- For now the PlayerDataSync on each join keeps it updated.
end

local panel     = screenGui:FindFirstChild("InventoryPanel", true)
local itemGrid  = panel and panel:FindFirstChild("ItemGrid", true)
local detailFrm = panel and panel:FindFirstChild("ItemDetail", true)
local feedbackLbl = panel and panel:FindFirstChild("FeedbackLabel", true)

local RARITY_COLORS = {
    Common    = Color3.fromRGB(180,180,180),
    Uncommon  = Color3.fromRGB(80,200,80),
    Rare      = Color3.fromRGB(60,120,255),
    Epic      = Color3.fromRGB(163,53,238),
    Legendary = Color3.fromRGB(255,170,0),
    Mythical  = Color3.fromRGB(255,50,50),
}

local selectedItem = nil

-- ─── RENDER INVENTORY ─────────────────────────────────────────────────────────
function _renderInventory()
    if not itemGrid then return end

    for _, child in ipairs(itemGrid:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end

    -- Sort: Mythical first, then by rarity, then by name
    local rarityOrder = { Mythical=6, Legendary=5, Epic=4, Rare=3, Uncommon=2, Common=1 }
    local sorted = {}
    for _, slot in ipairs(playerInventory) do
        if slot.quantity > 0 then table.insert(sorted, slot) end
    end
    table.sort(sorted, function(a, b)
        local ra = rarityOrder[a.rarity] or 0
        local rb = rarityOrder[b.rarity] or 0
        if ra ~= rb then return ra > rb end
        return (a.id or "") < (b.id or "")
    end)

    for _, slot in ipairs(sorted) do
        local cell = Instance.new("Frame")
        cell.Size  = UDim2.new(0, 72, 0, 72)
        cell.BackgroundColor3 = Color3.fromRGB(25, 30, 40)
        cell.Parent = itemGrid

        -- Rarity border
        local border = Instance.new("UIStroke")
        border.Color     = RARITY_COLORS[slot.rarity] or Color3.fromRGB(100,100,100)
        border.Thickness = 2
        border.Parent    = cell

        -- Item label (first 10 chars of id for space)
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size  = UDim2.new(1, 0, 0.6, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text  = slot.id:sub(1, 10)
        nameLabel.TextColor3 = Color3.fromRGB(220,220,220)
        nameLabel.Font  = Enum.Font.Gotham
        nameLabel.TextSize = 10
        nameLabel.TextWrapped = true
        nameLabel.Parent = cell

        -- Quantity badge
        local qtyLabel = Instance.new("TextLabel")
        qtyLabel.Size  = UDim2.new(0.5, 0, 0.35, 0)
        qtyLabel.Position = UDim2.new(0.5, 0, 0.65, 0)
        qtyLabel.BackgroundColor3 = Color3.fromRGB(40,40,40)
        qtyLabel.Text  = "×" .. slot.quantity
        qtyLabel.TextColor3 = Color3.fromRGB(255,255,200)
        qtyLabel.Font  = Enum.Font.GothamBold
        qtyLabel.TextSize = 12
        qtyLabel.Parent = cell

        local clickBtn = Instance.new("TextButton")
        clickBtn.Size  = UDim2.new(1,0,1,0)
        clickBtn.BackgroundTransparency = 1
        clickBtn.Text  = ""
        clickBtn.Parent= cell

        local capturedSlot = slot
        clickBtn.Activated:Connect(function()
            selectedItem = capturedSlot
            _showItemDetail(capturedSlot)
        end)
    end
end

-- ─── ITEM DETAIL ──────────────────────────────────────────────────────────────
function _showItemDetail(slot)
    if not detailFrm then return end

    local itemDef   = ItemData.FindById(slot.id)
    local nameLabel = detailFrm:FindFirstChild("ItemName", true)
    local descLabel = detailFrm:FindFirstChild("ItemDesc", true)
    local rarLabel  = detailFrm:FindFirstChild("RarityLabel", true)
    local equipBtn  = detailFrm:FindFirstChild("EquipButton", true)
    local sellBtn   = detailFrm:FindFirstChild("SellButton", true)

    if nameLabel then nameLabel.Text = itemDef and itemDef.name or slot.id end
    if descLabel then descLabel.Text = itemDef and (itemDef.description or itemDef.flavour or "") or "" end
    if rarLabel  then
        rarLabel.Text       = slot.rarity or "Common"
        rarLabel.TextColor3 = RARITY_COLORS[slot.rarity] or Color3.fromRGB(180,180,180)
    end

    -- Determine equipment slot from item type
    local EQUIP_SLOTS = {
        BROOMS = "broom", FISHING_RODS = "rod", SPELL_BOOKS = "spellBook",
        MOUNTS = "mount", BOATS = "boat", CHARMS = "charm1", OUTFITS = "outfit",
    }
    local equipSlot
    for tblName, slotName in pairs(EQUIP_SLOTS) do
        local tbl = ItemData[tblName]
        if tbl then
            for _, item in ipairs(tbl) do
                if item.id == slot.id then equipSlot = slotName break end
            end
        end
        if equipSlot then break end
    end

    if equipBtn then
        equipBtn.Visible = equipSlot ~= nil
        if not equipBtn:GetAttribute("Wired") then
            equipBtn:SetAttribute("Wired", true)
            equipBtn.Activated:Connect(function()
                if selectedItem and equipSlot then
                    Remotes.EquipRequest:FireServer(selectedItem.id, equipSlot)
                end
            end)
        end
    end

    if sellBtn then
        if not sellBtn:GetAttribute("Wired") then
            sellBtn:SetAttribute("Wired", true)
            sellBtn.Activated:Connect(function()
                if selectedItem then
                    Remotes.SellRequest:FireServer(selectedItem.id, 1)
                end
            end)
        end
    end

    detailFrm.Visible = true
end

function _onEquipResult(result)
    if feedbackLbl then
        feedbackLbl.Text = result.success
            and ("✅ Equipped " .. result.itemId .. " in slot: " .. result.slot)
            or (result.message or "Equip failed.")
        feedbackLbl.TextColor3 = result.success
            and Color3.fromRGB(100,255,100) or Color3.fromRGB(255,100,100)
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
    local invBtn = hud:FindFirstChild("InventoryButton", true)
    if invBtn then
        invBtn.Activated:Connect(function()
            if panel then
                panel.Visible = not panel.Visible
                if panel.Visible then _renderInventory() end
            end
        end)
    end
end
