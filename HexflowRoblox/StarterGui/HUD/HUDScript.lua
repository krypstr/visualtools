--[[
    HUDScript.lua — Hexflow (StarterGui/HUD)
    Bootstraps the HUD ScreenGui layout and wires up all stat displays.
    The actual GuiObjects (frames, labels, bars) are placed in Roblox Studio.
    This script manages visibility, animations, and live updates.
]]

local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local TweenService     = game:GetService("TweenService")

local player           = Players.LocalPlayer
local playerGui        = player.PlayerGui
local screenGui        = script.Parent  -- the ScreenGui

-- ─── WAIT FOR DATA SYNC ───────────────────────────────────────────────────────
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

-- ─── REFERENCES TO GUI ELEMENTS ───────────────────────────────────────────────
-- These Instances are expected to exist in the ScreenGui (placed in Studio).
-- If missing, the script silently skips that element (safe fallback).
local function findLabel(name)
    return screenGui:FindFirstChild(name, true)
end

local GoldLabel         = findLabel("GoldLabel")
local MCLabel           = findLabel("MCLabel")
local LevelLabel        = findLabel("LevelLabel")
local XPBarFill         = findLabel("XPBarFill")
local XPText            = findLabel("XPText")
local NotificationBanner= findLabel("NotificationBanner")
local LevelUpFrame      = findLabel("LevelUpFrame")
local NotificationFrame = findLabel("NotificationFrame")
local StreakLabel       = findLabel("StreakLabel")
local MiniMap           = findLabel("MiniMap")

-- ─── HELPERS ──────────────────────────────────────────────────────────────────
local GameConfig = require(ReplicatedStorage.Modules.GameConfig)

local function setLabel(label, text)
    if label then label.Text = text end
end

local function setBarRatio(bar, ratio)
    if bar then
        bar.Size = UDim2.new(math.clamp(ratio, 0, 1), 0, 1, 0)
    end
end

-- ─── UPDATE FROM CURRENCY ─────────────────────────────────────────────────────
Remotes.CurrencyUpdate:Connect(function(data)
    setLabel(GoldLabel, "🪙 " .. tostring(data.gold or 0))
    setLabel(MCLabel,   "🔮 " .. tostring(data.moonCrystals or 0))

    -- Animate gold change with colour flash
    if GoldLabel and data.goldDelta and data.goldDelta > 0 then
        TweenService:Create(GoldLabel, TweenInfo.new(0.1), { TextColor3 = Color3.fromRGB(255, 230, 50) }):Play()
        task.delay(0.5, function()
            TweenService:Create(GoldLabel, TweenInfo.new(0.3), { TextColor3 = Color3.fromRGB(255, 255, 255) }):Play()
        end)
    end
end)

-- ─── UPDATE FROM XP ───────────────────────────────────────────────────────────
Remotes.XPUpdate:Connect(function(data)
    setLabel(LevelLabel, "Lv. " .. tostring(data.level or 1))

    local xpToNext = GameConfig.XPToReachLevel((data.level or 1) + 1)
    local ratio    = math.clamp((data.xp or 0) / math.max(1, xpToNext), 0, 1)
    setBarRatio(XPBarFill, ratio)
    setLabel(XPText, tostring(data.xp or 0) .. " / " .. tostring(xpToNext) .. " XP")

    if data.levelsGained and data.levelsGained > 0 then
        -- Level up flash on the bar
        if XPBarFill then
            TweenService:Create(XPBarFill, TweenInfo.new(0.1), {
                BackgroundColor3 = Color3.fromRGB(255, 230, 50)
            }):Play()
            task.delay(1, function()
                TweenService:Create(XPBarFill, TweenInfo.new(0.5), {
                    BackgroundColor3 = Color3.fromRGB(80, 200, 120)
                }):Play()
            end)
        end
    end
end)

-- ─── FULL DATA SYNC (on join) ──────────────────────────────────────────────────
Remotes.PlayerDataSync:Connect(function(data)
    setLabel(GoldLabel, "🪙 " .. tostring(data.gold or 0))
    setLabel(MCLabel,   "🔮 " .. tostring(data.moonCrystals or 0))
    setLabel(LevelLabel,"Lv. " .. tostring(data.level or 1))
    setLabel(StreakLabel,"🔥 Day " .. tostring(data.loginStreak or 0))

    local xpToNext = GameConfig.XPToReachLevel((data.level or 1) + 1)
    setBarRatio(XPBarFill, (data.xp or 0) / math.max(1, xpToNext))
    setLabel(XPText, tostring(data.xp or 0) .. " / " .. tostring(xpToNext) .. " XP")
end)

-- ─── NOTIFICATION BANNER ──────────────────────────────────────────────────────
Remotes.ServerAnnouncement:Connect(function(message)
    if not NotificationBanner then return end
    local label = NotificationBanner:FindFirstChildOfClass("TextLabel")
    if label then label.Text = message end

    NotificationBanner.Visible = true
    NotificationBanner.BackgroundTransparency = 0

    task.delay(6, function()
        TweenService:Create(NotificationBanner, TweenInfo.new(1), {
            BackgroundTransparency = 1
        }):Play()
        task.delay(1, function()
            NotificationBanner.Visible = false
        end)
    end)
end)

-- ─── LEVEL UP OVERLAY ─────────────────────────────────────────────────────────
Remotes.XPUpdate:Connect(function(data)
    if not (data.levelsGained and data.levelsGained > 0) then return end
    if not LevelUpFrame then return end

    local lbl = LevelUpFrame:FindFirstChildOfClass("TextLabel")
    if lbl then lbl.Text = "⬆️ LEVEL UP!\nLevel " .. tostring(data.level) end

    LevelUpFrame.Visible = true
    TweenService:Create(LevelUpFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back), {
        Size     = UDim2.new(0.5, 0, 0.25, 0),
        Position = UDim2.new(0.25, 0, 0.37, 0),
    }):Play()

    task.delay(3, function()
        TweenService:Create(LevelUpFrame, TweenInfo.new(0.3), {
            Size     = UDim2.new(0, 0, 0, 0),
        }):Play()
        task.delay(0.3, function() LevelUpFrame.Visible = false end)
    end)
end)

print("[HUDScript] HUD initialised.")
