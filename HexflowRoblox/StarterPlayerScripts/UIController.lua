--[[
    UIController.lua — Hexflow (Client)
    Master UI controller. Receives PlayerDataSync and all update events
    from the server and updates the HUD and all GUI panels accordingly.
    Opens/closes panels in response to player actions.
]]

local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local TweenService     = game:GetService("TweenService")

local player           = Players.LocalPlayer
local playerGui        = player.PlayerGui

local UIController     = {}

-- Local cache of player state (updated by server remotes)
local localData = {
    gold         = 0,
    moonCrystals = 0,
    level        = 1,
    xp           = 0,
    skills       = {},
    loginStreak  = 0,
}

local Remotes

task.spawn(function()
    Remotes = ReplicatedStorage:WaitForChild("Remotes")
    UIController._setupListeners()
end)

-- ─── HUD UPDATE ───────────────────────────────────────────────────────────────
local function updateHUD()
    local hud = playerGui:FindFirstChild("HUD")
    if not hud then return end

    -- Gold
    local goldLabel = hud:FindFirstChild("GoldLabel", true)
    if goldLabel then goldLabel.Text = "🪙 " .. tostring(localData.gold) end

    -- Moon Crystals
    local mcLabel = hud:FindFirstChild("MCLabel", true)
    if mcLabel then mcLabel.Text = "🔮 " .. tostring(localData.moonCrystals) end

    -- Level
    local levelLabel = hud:FindFirstChild("LevelLabel", true)
    if levelLabel then levelLabel.Text = "Lv. " .. tostring(localData.level) end

    -- XP Bar
    local xpBar = hud:FindFirstChild("XPBar", true)
    if xpBar then
        local GameConfig = require(ReplicatedStorage.Modules.GameConfig)
        local xpToNext   = GameConfig.XPToReachLevel(localData.level + 1)
        local ratio      = math.clamp(localData.xp / math.max(1, xpToNext), 0, 1)
        xpBar.Size       = UDim2.new(ratio, 0, 1, 0)
    end
end

-- ─── FULL SYNC (on join) ──────────────────────────────────────────────────────
local function onPlayerDataSync(data)
    localData.gold         = data.gold
    localData.moonCrystals = data.moonCrystals
    localData.level        = data.level
    localData.xp           = data.xp
    localData.skills       = data.skills
    localData.loginStreak  = data.loginStreak

    updateHUD()

    -- Show daily streak notification
    if data.loginStreak > 0 then
        UIController.ShowNotification("🔥 Day " .. data.loginStreak .. " Login Streak!", 5)
    end
end

-- ─── CURRENCY UPDATE ──────────────────────────────────────────────────────────
local function onCurrencyUpdate(data)
    localData.gold         = data.gold
    localData.moonCrystals = data.moonCrystals
    updateHUD()

    -- Animated gold popup
    if data.goldDelta and data.goldDelta ~= 0 then
        local sign = data.goldDelta > 0 and "+" or ""
        UIController.ShowFloatingText(sign .. data.goldDelta .. " 🪙", data.goldDelta > 0)
    end
end

-- ─── XP UPDATE ────────────────────────────────────────────────────────────────
local function onXPUpdate(data)
    localData.xp    = data.xp
    localData.level = data.level
    updateHUD()

    if data.levelsGained and data.levelsGained > 0 then
        UIController.ShowLevelUpEffect(data.level)
    end
end

-- ─── LEVEL UP EFFECT (psychology: satisfying feedback) ────────────────────────
function UIController.ShowLevelUpEffect(newLevel)
    local hud = playerGui:FindFirstChild("HUD")
    if not hud then return end

    local frame = hud:FindFirstChild("LevelUpFrame")
    if not frame then return end

    frame.LevelLabel.Text = "LEVEL UP!\nLevel " .. newLevel
    frame.Visible         = true

    TweenService:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size     = UDim2.new(0.4, 0, 0.2, 0),
        Position = UDim2.new(0.3, 0, 0.4, 0),
    }):Play()

    task.delay(3, function()
        TweenService:Create(frame, TweenInfo.new(0.3), {
            Size     = UDim2.new(0, 0, 0, 0),
        }):Play()
        task.delay(0.3, function() frame.Visible = false end)
    end)
end

-- ─── NOTIFICATION BANNER ──────────────────────────────────────────────────────
function UIController.ShowNotification(text, duration)
    local hud = playerGui:FindFirstChild("HUD")
    if not hud then return end

    local banner = hud:FindFirstChild("NotificationBanner")
    if not banner then return end

    banner.Text.Text = text
    banner.Visible   = true

    TweenService:Create(banner, TweenInfo.new(0.2), { BackgroundTransparency = 0.1 }):Play()
    task.delay(duration or 3, function()
        TweenService:Create(banner, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
        task.delay(0.5, function() banner.Visible = false end)
    end)
end

-- ─── FLOATING TEXT ────────────────────────────────────────────────────────────
function UIController.ShowFloatingText(text, isPositive)
    -- Creates a brief floating label in screen space
    local label       = Instance.new("TextLabel")
    label.Size        = UDim2.new(0, 200, 0, 40)
    label.AnchorPoint = Vector2.new(0.5, 1)
    label.Position    = UDim2.new(0.5, 0, 0.45, 0)
    label.BackgroundTransparency = 1
    label.TextColor3  = isPositive and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 80, 80)
    label.TextSize    = 20
    label.Font        = Enum.Font.GothamBold
    label.Text        = text
    label.ZIndex      = 10
    label.Parent      = playerGui:FindFirstChild("HUD") or playerGui

    TweenService:Create(label, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position             = UDim2.new(0.5, 0, 0.30, 0),
        TextTransparency     = 1,
    }):Play()

    task.delay(1.5, function() label:Destroy() end)
end

-- ─── SERVER ANNOUNCEMENT ──────────────────────────────────────────────────────
local function onServerAnnouncement(message)
    UIController.ShowNotification("📢 " .. message, 6)
end

-- ─── QUEST NEARLY COMPLETE (psychology: nudge) ─────────────────────────────────
local function onQuestNearlyComplete(data)
    UIController.ShowNotification("⚡ Almost done: " .. (data.questId or "quest") .. " — keep going!", 4)
end

-- ─── QUEST COMPLETE ───────────────────────────────────────────────────────────
local function onQuestComplete(data)
    UIController.ShowNotification(
        "✅ Quest Complete: " .. data.name .. "\n+" .. data.rewards.gold .. " 🪙 +" .. data.rewards.xp .. " XP", 5
    )
end

-- ─── TITLE UNLOCKED ───────────────────────────────────────────────────────────
local function onTitleUnlocked(title)
    UIController.ShowNotification("🏅 Title Unlocked: " .. title, 5)
end

-- ─── EVENT STARTED ────────────────────────────────────────────────────────────
local function onEventStarted(data)
    local labels = {
        BLOOD_MOON        = "🌑 Blood Moon is active! Double rare drops!",
        OCEAN_STORM       = "⛈️ Ocean Storm approaching! Be careful at sea!",
        SHIPWRECK         = "🚢 Ancient Shipwreck spotted nearby! Find the treasure!",
        SEA_SERPENT_SURGE = "🐉 Sea Serpents are surging! Fight them for huge rewards!",
        ROAMING_BOSS      = "⚠️ Boss event active! Check the map!",
        WORLD_BOSS        = "🌍 WORLD BOSS active! Rally together!",
    }
    local msg = labels[data.type] or "A world event has begun!"
    UIController.ShowNotification(msg, 8)
end

-- ─── SETUP REMOTE LISTENERS ───────────────────────────────────────────────────
function UIController._setupListeners()
    Remotes.PlayerDataSync:Connect(onPlayerDataSync)
    Remotes.CurrencyUpdate:Connect(onCurrencyUpdate)
    Remotes.XPUpdate:Connect(onXPUpdate)
    Remotes.ServerAnnouncement:Connect(onServerAnnouncement)
    Remotes.QuestNearlyComplete:Connect(onQuestNearlyComplete)
    Remotes.QuestComplete:Connect(onQuestComplete)
    Remotes.TitleUnlocked:Connect(onTitleUnlocked)
    Remotes.EventStarted:Connect(onEventStarted)
end

return UIController
