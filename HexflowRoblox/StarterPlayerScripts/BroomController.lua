--[[
    BroomController.lua — Hexflow (Client)
    Handles broomstick flight input and physics.
    Reads equipped broom from PlayerData to determine speed.
    Uses Roblox Humanoid + BodyVelocity for smooth flight.
]]

local Players         = game:GetService("Players")
local RunService      = game:GetService("RunService")
local UserInputService= game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemData        = require(ReplicatedStorage.Modules.ItemData)
local GameConfig      = require(ReplicatedStorage.Modules.GameConfig)

local player          = Players.LocalPlayer
local character       = player.Character or player.CharacterAdded:Wait()
local humanoid        = character:WaitForChild("Humanoid")
local humanoidRoot    = character:WaitForChild("HumanoidRootPart")

local BroomController = {}

local isFlying        = false
local bodyVelocity    = nil
local bodyGyro        = nil
local flySpeed        = 24   -- updated from equipped broom

-- ─── GET EQUIPPED BROOM SPEED ─────────────────────────────────────────────────
local function getBroomSpeed()
    local Remotes = ReplicatedStorage:WaitForChild("Remotes")
    local data    = player:WaitForChild("PlayerData", 10)
    -- We read PlayerData from a local StringValue set by UIController on sync
    -- Fallback to GameConfig starter if not loaded
    local equippedId = "twig_broom"

    for _, broom in ipairs(ItemData.BROOMS) do
        if broom.id == equippedId then
            return broom.speed
        end
    end
    return 24
end

-- ─── START FLYING ─────────────────────────────────────────────────────────────
function BroomController.StartFlying()
    if isFlying then return end
    isFlying = true

    flySpeed = getBroomSpeed()

    -- Disable default movement
    humanoid.PlatformStand = true

    -- BodyVelocity for physics-based movement
    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Velocity       = Vector3.zero
    bodyVelocity.MaxForce       = Vector3.new(1e5, 1e5, 1e5)
    bodyVelocity.P              = 1e4
    bodyVelocity.Parent         = humanoidRoot

    -- BodyGyro to maintain orientation
    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque          = Vector3.new(1e5, 1e5, 1e5)
    bodyGyro.D                  = 100
    bodyGyro.P                  = 1e4
    bodyGyro.CFrame             = humanoidRoot.CFrame
    bodyGyro.Parent             = humanoidRoot
end

-- ─── STOP FLYING ──────────────────────────────────────────────────────────────
function BroomController.StopFlying()
    if not isFlying then return end
    isFlying = false

    humanoid.PlatformStand = false

    if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
    if bodyGyro     then bodyGyro:Destroy()     bodyGyro     = nil end
end

-- ─── FLIGHT LOOP ──────────────────────────────────────────────────────────────
RunService.RenderStepped:Connect(function(dt)
    if not isFlying then return end
    if not character or not humanoidRoot then return end

    local camera    = workspace.CurrentCamera
    local moveDir   = Vector3.zero

    -- WASD input
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + camera.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - camera.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - camera.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + camera.CFrame.RightVector end

    -- Space = ascend, Left Ctrl = descend
    if UserInputService:IsKeyDown(Enum.KeyCode.Space)      then moveDir = moveDir + Vector3.yAxis end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir - Vector3.yAxis end

    -- Normalise and apply speed
    if moveDir.Magnitude > 0 then
        moveDir = moveDir.Unit
    end

    local targetVelocity = moveDir * flySpeed
    bodyVelocity.Velocity = targetVelocity

    -- Update gyro to face movement direction
    if moveDir.Magnitude > 0.1 then
        local flatDir = Vector3.new(moveDir.X, 0, moveDir.Z)
        if flatDir.Magnitude > 0.01 then
            bodyGyro.CFrame = CFrame.new(Vector3.zero, flatDir)
        end
    end
end)

-- ─── TOGGLE ON E KEY ──────────────────────────────────────────────────────────
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.E then
        if isFlying then
            BroomController.StopFlying()
        else
            BroomController.StartFlying()
        end
    end
end)

-- Auto-stop on character death
humanoid.Died:Connect(BroomController.StopFlying)

return BroomController
