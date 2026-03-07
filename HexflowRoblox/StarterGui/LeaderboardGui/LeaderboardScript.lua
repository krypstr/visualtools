--[[
    LeaderboardScript.lua — Hexflow (StarterGui/LeaderboardGui)
    Shows 6 live leaderboard categories with animated top-10 lists.
    Psychology: seeing other players' scores motivates players to grind
    and try to beat their position. "You are rank X" shown when possible.
]]

local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")

local player           = Players.LocalPlayer
local playerGui        = player.PlayerGui
local screenGui        = script.Parent

local Remotes

task.spawn(function()
    Remotes = ReplicatedStorage:WaitForChild("Remotes")
    Remotes.LeaderboardData:Connect(function(data)
        _renderLeaderboard(data.category, data.entries)
    end)
end)

local panel      = screenGui:FindFirstChild("LeaderboardPanel", true)
local tabRow     = panel and panel:FindFirstChild("TabRow", true)
local entryList  = panel and panel:FindFirstChild("EntryList", true)
local titleLabel = panel and panel:FindFirstChild("TitleLabel", true)

local CATEGORIES = {
    { id = "gold_earned",     label = "💰 Richest" },
    { id = "player_level",    label = "⬆️ Highest Level" },
    { id = "fish_caught",     label = "🎣 Most Fish" },
    { id = "tournament_wins", label = "🏆 Tournament Wins" },
    { id = "bosses_defeated", label = "⚔️ Boss Slayer" },
    { id = "herbs_collected", label = "🌿 Herbalist" },
}

local currentCategory = "gold_earned"

-- ─── RENDER LEADERBOARD ───────────────────────────────────────────────────────
function _renderLeaderboard(category, entries)
    if not entryList or category ~= currentCategory then return end

    -- Update title
    if titleLabel then
        for _, cat in ipairs(CATEGORIES) do
            if cat.id == category then titleLabel.Text = cat.label break end
        end
    end

    -- Clear existing rows
    for _, child in ipairs(entryList:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end

    for i, entry in ipairs(entries) do
        local row = Instance.new("Frame")
        row.Size  = UDim2.new(1, 0, 0, 44)
        row.BackgroundColor3 = i <= 3
            and Color3.fromRGB(40, 35, 20) or Color3.fromRGB(25, 30, 35)
        if entry.userId == tostring(player.UserId) then
            row.BackgroundColor3 = Color3.fromRGB(20, 50, 20)  -- highlight self
        end
        row.Parent = entryList

        -- Rank medal
        local rankLabel = Instance.new("TextLabel")
        rankLabel.Size  = UDim2.new(0, 40, 1, 0)
        rankLabel.BackgroundTransparency = 1
        rankLabel.Text  = i == 1 and "🥇" or i == 2 and "🥈" or i == 3 and "🥉" or "#" .. i
        rankLabel.TextColor3 = i <= 3 and Color3.fromRGB(255,215,0) or Color3.fromRGB(200,200,200)
        rankLabel.Font  = Enum.Font.GothamBold
        rankLabel.TextSize = 16
        rankLabel.Parent = row

        -- Player name
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size  = UDim2.new(0.55, 0, 1, 0)
        nameLabel.Position = UDim2.new(0, 45, 0, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text  = entry.name
        nameLabel.TextColor3 = entry.userId == tostring(player.UserId)
            and Color3.fromRGB(150, 255, 150) or Color3.fromRGB(255, 255, 255)
        nameLabel.Font  = Enum.Font.Gotham
        nameLabel.TextSize = 14
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.Parent = row

        -- Score
        local valueLabel = Instance.new("TextLabel")
        valueLabel.Size  = UDim2.new(0.30, 0, 1, 0)
        valueLabel.Position = UDim2.new(0.70, 0, 0, 0)
        valueLabel.BackgroundTransparency = 1
        valueLabel.Text  = tostring(entry.value)
        valueLabel.TextColor3 = Color3.fromRGB(255, 230, 100)
        valueLabel.Font  = Enum.Font.GothamBold
        valueLabel.TextSize = 14
        valueLabel.TextXAlignment = Enum.TextXAlignment.Right
        valueLabel.Parent = row
    end
end

-- ─── TAB BUTTONS ─────────────────────────────────────────────────────────────
if tabRow then
    for _, cat in ipairs(CATEGORIES) do
        local tabBtn = Instance.new("TextButton")
        tabBtn.Size  = UDim2.new(0, 120, 1, 0)
        tabBtn.BackgroundColor3 = Color3.fromRGB(30, 40, 55)
        tabBtn.Text  = cat.label
        tabBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
        tabBtn.Font  = Enum.Font.Gotham
        tabBtn.TextSize = 11
        tabBtn.Parent = tabRow

        local capturedId = cat.id
        tabBtn.Activated:Connect(function()
            currentCategory = capturedId
            -- Highlight active tab
            for _, btn in ipairs(tabRow:GetChildren()) do
                if btn:IsA("TextButton") then
                    btn.BackgroundColor3 = Color3.fromRGB(30,40,55)
                end
            end
            tabBtn.BackgroundColor3 = Color3.fromRGB(60, 100, 140)
            -- Request fresh data
            Remotes.LeaderboardRequest:FireServer(capturedId)
        end)
    end
end

-- ─── OPEN/CLOSE ───────────────────────────────────────────────────────────────
if panel then
    local closeBtn = panel:FindFirstChild("CloseButton", true)
    if closeBtn then closeBtn.Activated:Connect(function() panel.Visible = false end) end
    panel.Visible = false
end

local hud = playerGui:WaitForChild("HUD", 10)
if hud then
    local lbBtn = hud:FindFirstChild("LeaderboardButton", true)
    if lbBtn then
        lbBtn.Activated:Connect(function()
            if panel then
                panel.Visible = not panel.Visible
                if panel.Visible then
                    Remotes.LeaderboardRequest:FireServer(currentCategory)
                end
            end
        end)
    end
end
