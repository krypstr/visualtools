--[[
    FishingGuiScript.lua — Hexflow (StarterGui/FishingGui)
    Fishing mini-game UI frames:
      • WaitFrame: "Waiting for bite..." indicator
      • ReelFrame: timing bar that shrinks — press F to reel
      • CatchFrame: shows caught fish with rarity colour + gold/XP
      • MissFrame: "The fish got away!"
    Near-miss psychology: shows "So close to Legendary!" label.
]]

local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local TweenService     = game:GetService("TweenService")

local player           = Players.LocalPlayer
local screenGui        = script.Parent

-- The actual frames are ScreenGui children placed in Roblox Studio.
-- This script wires their visibility and content.

local waitFrame   = screenGui:FindFirstChild("WaitFrame",  true)
local reelFrame   = screenGui:FindFirstChild("ReelFrame",  true)
local catchFrame  = screenGui:FindFirstChild("CatchFrame", true)
local missFrame   = screenGui:FindFirstChild("MissFrame",  true)
local timingBar   = reelFrame and reelFrame:FindFirstChild("TimingBar", true)

local RARITY_COLORS = {
    Common    = Color3.fromRGB(180,180,180),
    Uncommon  = Color3.fromRGB(80,200,80),
    Rare      = Color3.fromRGB(60,120,255),
    Epic      = Color3.fromRGB(163,53,238),
    Legendary = Color3.fromRGB(255,170,0),
    Mythical  = Color3.fromRGB(255,50,50),
}

-- Ensure all frames start hidden
if waitFrame  then waitFrame.Visible  = false end
if reelFrame  then reelFrame.Visible  = false end
if catchFrame then catchFrame.Visible = false end
if missFrame  then missFrame.Visible  = false end

-- ─── LISTEN TO FISHING REMOTES ────────────────────────────────────────────────
local Remotes

task.spawn(function()
    Remotes = ReplicatedStorage:WaitForChild("Remotes")

    -- Fishing started: show wait frame
    Remotes.FishingStarted:Connect(function(data)
        if waitFrame then
            waitFrame.Visible = true
            local lbl = waitFrame:FindFirstChildOfClass("TextLabel")
            if lbl then lbl.Text = "🎣 Waiting for a bite..." end
        end
        if reelFrame  then reelFrame.Visible  = false end
        if catchFrame then catchFrame.Visible = false end
        if missFrame  then missFrame.Visible  = false end

        -- After castTime, transition to reel frame
        task.delay(data.castTime, function()
            if waitFrame  then waitFrame.Visible  = false end
            if reelFrame  then
                reelFrame.Visible = true
                -- Animate timing bar shrinking
                if timingBar then
                    timingBar.Size = UDim2.new(1, 0, 1, 0)
                    TweenService:Create(timingBar, TweenInfo.new(data.windowTime, Enum.EasingStyle.Linear), {
                        Size = UDim2.new(0, 0, 1, 0)
                    }):Play()
                end
                local reelLbl = reelFrame:FindFirstChildOfClass("TextLabel")
                if reelLbl then reelLbl.Text = "🎣 Press F to reel!" end
            end
        end)
    end)

    -- Fishing result
    Remotes.FishingResult:Connect(function(result)
        if waitFrame  then waitFrame.Visible  = false end
        if reelFrame  then reelFrame.Visible  = false end

        if result.success then
            if catchFrame then
                catchFrame.Visible = true

                local fishName  = catchFrame:FindFirstChild("FishName",   true)
                local rarLabel  = catchFrame:FindFirstChild("RarityLabel",true)
                local goldLabel = catchFrame:FindFirstChild("GoldLabel",  true)
                local xpLabel   = catchFrame:FindFirstChild("XPLabel",    true)
                local nearMiss  = catchFrame:FindFirstChild("NearMissLabel",true)

                if fishName  then fishName.Text  = result.fish.name end
                if rarLabel  then
                    rarLabel.Text      = "✨ " .. result.fish.rarity
                    rarLabel.TextColor3 = RARITY_COLORS[result.fish.rarity] or Color3.fromRGB(255,255,255)
                end
                if goldLabel then goldLabel.Text = "+" .. result.goldEarned .. " 🪙" end
                if xpLabel   then xpLabel.Text   = "+" .. result.xpEarned .. " XP" end

                if nearMiss then
                    nearMiss.Visible = result.nearMiss == true
                    if result.nearMiss then
                        nearMiss.Text = "⚡ So close to Legendary! Try again!"
                    end
                end

                -- Scale-in animation for satisfying feedback
                catchFrame.Size        = UDim2.new(0, 0, 0, 0)
                catchFrame.AnchorPoint = Vector2.new(0.5, 0.5)
                catchFrame.Position    = UDim2.new(0.5, 0, 0.5, 0)
                TweenService:Create(catchFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
                    Size = UDim2.new(0.35, 0, 0.25, 0),
                }):Play()

                task.delay(3.5, function()
                    TweenService:Create(catchFrame, TweenInfo.new(0.2), {
                        Size = UDim2.new(0, 0, 0, 0),
                    }):Play()
                    task.delay(0.2, function() catchFrame.Visible = false end)
                end)
            end
        else
            if missFrame then
                missFrame.Visible = true
                local lbl = missFrame:FindFirstChildOfClass("TextLabel")
                if lbl then lbl.Text = result.message or "The fish got away! 😢" end
                task.delay(2, function() missFrame.Visible = false end)
            end
        end
    end)
end)
