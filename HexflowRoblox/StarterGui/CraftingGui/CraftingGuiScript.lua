--[[
    CraftingGuiScript.lua — Hexflow (StarterGui/CraftingGui)
    Recipe browser and active crafting queue.
    Shows ingredient requirements vs. player inventory.
    Countdown timer on active craft. Ad boost button to halve time.
]]

local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local RecipeData       = require(ReplicatedStorage.Modules.RecipeData)

local player           = Players.LocalPlayer
local playerGui        = player.PlayerGui
local screenGui        = script.Parent

local Remotes
local playerInventory  = {}

task.spawn(function()
    Remotes = ReplicatedStorage:WaitForChild("Remotes")

    Remotes.PlayerDataSync:Connect(function(data)
        playerInventory = data.inventory or {}
        _refreshRecipeList()
    end)
    Remotes.CraftStarted:Connect(function(data)
        _showCraftProgress(data)
    end)
    Remotes.CraftResult:Connect(function(result)
        _onCraftResult(result)
    end)
    Remotes.CraftUpdated:Connect(function(data)
        _updateCraftTimer(data.finishAt)
    end)
end)

local panel         = screenGui:FindFirstChild("CraftingPanel", true)
local recipeList    = panel and panel:FindFirstChild("RecipeList", true)
local progressFrame = panel and panel:FindFirstChild("CraftProgressFrame", true)
local timerLabel    = progressFrame and progressFrame:FindFirstChild("TimerLabel", true)
local speedUpBtn    = progressFrame and progressFrame:FindFirstChild("SpeedUpButton", true)
local feedbackLbl   = panel and panel:FindFirstChild("FeedbackLabel", true)

local activeCraftFinishAt = 0

-- ─── INVENTORY COUNT HELPER ───────────────────────────────────────────────────
local function getInvCount(itemId)
    for _, slot in ipairs(playerInventory) do
        if slot.id == itemId then return slot.quantity end
    end
    return 0
end

local function canCraft(recipe)
    for _, req in ipairs(recipe.ingredients) do
        if getInvCount(req.id) < req.qty then return false end
    end
    return true
end

-- ─── REFRESH RECIPE LIST ──────────────────────────────────────────────────────
function _refreshRecipeList()
    if not recipeList then return end
    for _, child in ipairs(recipeList:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end

    for _, recipe in ipairs(RecipeData.RECIPES) do
        local craftable = canCraft(recipe)

        local row = Instance.new("Frame")
        row.Size  = UDim2.new(1, 0, 0, 70)
        row.BackgroundColor3 = craftable
            and Color3.fromRGB(25, 40, 25) or Color3.fromRGB(35, 30, 30)
        row.Parent = recipeList

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size  = UDim2.new(0.65, 0, 0.4, 0)
        nameLabel.Position = UDim2.new(0, 8, 0, 4)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text  = recipe.name
        nameLabel.TextColor3 = Color3.fromRGB(255,230,100)
        nameLabel.Font  = Enum.Font.GothamBold
        nameLabel.TextSize = 13
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.Parent = row

        -- Ingredients list
        local ingText = ""
        for _, req in ipairs(recipe.ingredients) do
            local have  = getInvCount(req.id)
            local ok    = have >= req.qty
            ingText     = ingText .. (ok and "✅" or "❌") .. " " .. req.id .. " ×" .. req.qty
                .. " (" .. have .. " owned)\n"
        end

        local ingLabel = Instance.new("TextLabel")
        ingLabel.Size  = UDim2.new(1, -16, 0.5, 0)
        ingLabel.Position = UDim2.new(0, 8, 0.42, 0)
        ingLabel.BackgroundTransparency = 1
        ingLabel.Text  = ingText
        ingLabel.TextColor3 = Color3.fromRGB(160, 160, 160)
        ingLabel.Font  = Enum.Font.Gotham
        ingLabel.TextSize = 10
        ingLabel.TextXAlignment = Enum.TextXAlignment.Left
        ingLabel.Parent = row

        -- Craft button
        local craftBtn = Instance.new("TextButton")
        craftBtn.Size  = UDim2.new(0.22, 0, 0.55, 0)
        craftBtn.Position = UDim2.new(0.76, 0, 0.22, 0)
        craftBtn.BackgroundColor3 = craftable
            and Color3.fromRGB(60,140,60) or Color3.fromRGB(70,70,70)
        craftBtn.Text  = craftable and "Craft" or "Need Materials"
        craftBtn.TextColor3 = Color3.fromRGB(255,255,255)
        craftBtn.Font  = Enum.Font.GothamBold
        craftBtn.TextSize = 12
        craftBtn.Parent = row

        local capturedId = recipe.id
        craftBtn.Activated:Connect(function()
            if craftable then
                Remotes.CraftRequest:FireServer(capturedId)
            else
                if feedbackLbl then
                    feedbackLbl.Text = "Missing ingredients for " .. recipe.name
                    feedbackLbl.TextColor3 = Color3.fromRGB(255,100,100)
                end
            end
        end)
    end
end

-- ─── CRAFT STARTED ────────────────────────────────────────────────────────────
function _showCraftProgress(data)
    activeCraftFinishAt = data.finishAt
    if progressFrame then progressFrame.Visible = true end
    if feedbackLbl then feedbackLbl.Text = "Crafting..." feedbackLbl.TextColor3 = Color3.fromRGB(100,200,255) end

    -- Countdown loop
    task.spawn(function()
        while activeCraftFinishAt > 0 and os.time() < activeCraftFinishAt do
            local remaining = activeCraftFinishAt - os.time()
            if timerLabel then timerLabel.Text = "⏱ " .. math.ceil(remaining) .. "s remaining" end
            task.wait(1)
        end
        activeCraftFinishAt = 0
        if progressFrame then progressFrame.Visible = false end
    end)
end

function _updateCraftTimer(newFinishAt)
    activeCraftFinishAt = newFinishAt
end

-- ─── CRAFT RESULT ─────────────────────────────────────────────────────────────
function _onCraftResult(result)
    if progressFrame then progressFrame.Visible = false end
    activeCraftFinishAt = 0

    if feedbackLbl then
        if result.success then
            feedbackLbl.Text = "✅ Crafted: " .. result.outputId .. " (×" .. result.outputQty .. ")\n+" .. result.xpEarned .. " XP"
            feedbackLbl.TextColor3 = Color3.fromRGB(100,255,100)
        else
            feedbackLbl.Text = result.message or "Craft failed."
            feedbackLbl.TextColor3 = Color3.fromRGB(255,100,100)
        end
    end
end

-- Speed up with ad
if speedUpBtn then
    speedUpBtn.Activated:Connect(function()
        -- Simulate ad watch, then fire craft speed boost
        task.wait(0.5)
        Remotes.AdWatched:FireServer("CRAFT_SPEED")
    end)
end

-- ─── CLOSE ────────────────────────────────────────────────────────────────────
if panel then
    local closeBtn = panel:FindFirstChild("CloseButton", true)
    if closeBtn then closeBtn.Activated:Connect(function() panel.Visible = false end) end
    panel.Visible = false
end

local hud = playerGui:WaitForChild("HUD", 10)
if hud then
    local craftBtn = hud:FindFirstChild("CraftButton", true)
    if craftBtn then
        craftBtn.Activated:Connect(function()
            if panel then panel.Visible = not panel.Visible end
        end)
    end
end
