--[[
    FishingController.lua — Hexflow (Client)
    Handles the fishing mini-game UI interaction.
    Communicates with FishingService via RemoteEvents.
    The timing bar reaction window is shown client-side;
    the actual loot roll is always server-side.
]]

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local ReplicatedStorage= game:GetService("ReplicatedStorage")

local player           = Players.LocalPlayer
local playerGui        = player.PlayerGui
local Remotes

local FishingController = {}

local isCasting      = false
local isWaiting      = false
local currentIsland  = "starter_isle"  -- updated by IslandService

-- ─── WAIT FOR REMOTES ────────────────────────────────────────────────────────
task.spawn(function()
    Remotes = ReplicatedStorage:WaitForChild("Remotes")
    FishingController._setupListeners()
end)

-- ─── CAST (player presses F key near water) ───────────────────────────────────
function FishingController.TryCast()
    if isCasting or isWaiting then return end
    isCasting = true
    Remotes.FishingCast:FireServer(currentIsland)
end

-- ─── SERVER CONFIRMS CAST STARTED ─────────────────────────────────────────────
local function onFishingStarted(data)
    isCasting  = false
    isWaiting  = true

    -- Show "Waiting..." UI
    local fishingGui = playerGui:FindFirstChild("FishingGui")
    if fishingGui then
        fishingGui.WaitFrame.Visible = true
        fishingGui.ReelFrame.Visible = false
    end

    -- After castTime seconds, show the timing bar
    task.delay(data.castTime, function()
        if not isWaiting then return end

        if fishingGui then
            fishingGui.WaitFrame.Visible = false
            fishingGui.ReelFrame.Visible = true
            -- Animate the timing bar shrinking over windowTime seconds
            local bar = fishingGui.ReelFrame:FindFirstChild("TimingBar")
            if bar then
                local tween = TweenService:Create(bar, TweenInfo.new(data.windowTime, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 1, 0) })
                tween:Play()
            end
        end

        -- Auto-fail after windowTime if player doesn't press
        task.delay(data.windowTime, function()
            if isWaiting then
                isWaiting = false
                if fishingGui then
                    fishingGui.ReelFrame.Visible = false
                end
                Remotes.FishingReel:FireServer(false)
            end
        end)
    end)
end

-- ─── PLAYER PRESSES REEL BUTTON ───────────────────────────────────────────────
local function onReelInput()
    if not isWaiting then return end
    isWaiting = false

    local fishingGui = playerGui:FindFirstChild("FishingGui")
    if fishingGui then
        fishingGui.ReelFrame.Visible = false
        fishingGui.WaitFrame.Visible = false
    end

    Remotes.FishingReel:FireServer(true)
end

-- ─── SERVER SENDS FISHING RESULT ──────────────────────────────────────────────
local function onFishingResult(result)
    isCasting = false
    isWaiting = false

    local fishingGui = playerGui:FindFirstChild("FishingGui")
    if not fishingGui then return end

    if result.success then
        -- Show catch panel
        fishingGui.CatchFrame.Visible = true
        fishingGui.CatchFrame.FishName.Text   = result.fish.name
        fishingGui.CatchFrame.Rarity.Text     = result.fish.rarity
        fishingGui.CatchFrame.GoldLabel.Text  = "+" .. result.goldEarned .. " 🪙"
        fishingGui.CatchFrame.XPLabel.Text    = "+" .. result.xpEarned .. " XP"

        -- Near-miss psychology: show "Almost Legendary!" banner
        if result.nearMiss then
            fishingGui.CatchFrame.NearMissLabel.Visible = true
            fishingGui.CatchFrame.NearMissLabel.Text    = "✨ So close to Legendary! ✨"
        else
            fishingGui.CatchFrame.NearMissLabel.Visible = false
        end

        -- Colour by rarity
        local rarityColors = {
            Common    = Color3.fromRGB(180,180,180),
            Uncommon  = Color3.fromRGB(80,200,80),
            Rare      = Color3.fromRGB(60,120,255),
            Epic      = Color3.fromRGB(163,53,238),
            Legendary = Color3.fromRGB(255,170,0),
            Mythical  = Color3.fromRGB(255,50,50),
        }
        fishingGui.CatchFrame.Rarity.TextColor3 = rarityColors[result.fish.rarity] or Color3.fromRGB(255,255,255)

        task.delay(3, function()
            fishingGui.CatchFrame.Visible = false
        end)
    else
        -- Got away notification
        fishingGui.MissFrame.Visible = true
        fishingGui.MissFrame.Label.Text = result.message or "The fish got away!"
        task.delay(2, function() fishingGui.MissFrame.Visible = false end)
    end
end

-- ─── INPUT BINDINGS ───────────────────────────────────────────────────────────
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    -- F key = cast / reel
    if input.KeyCode == Enum.KeyCode.F then
        if isWaiting then
            onReelInput()
        else
            FishingController.TryCast()
        end
    end
end)

-- ─── SETUP LISTENERS ──────────────────────────────────────────────────────────
function FishingController._setupListeners()
    Remotes.FishingStarted:Connect(onFishingStarted)
    Remotes.FishingResult:Connect(onFishingResult)
end

-- ─── SET CURRENT ISLAND (called by UIController on travel) ───────────────────
function FishingController.SetIsland(islandId)
    currentIsland = islandId
end

return FishingController
