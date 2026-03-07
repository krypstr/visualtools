--[[
    SpellController.lua — Hexflow (Client)
    Handles spell casting input, cooldown timers, and visual effects.
    Communicates attack events to server via AttackMonster remote.
]]

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local ReplicatedStorage= game:GetService("ReplicatedStorage")

local SpellData        = require(ReplicatedStorage.Modules.SpellData)

local player           = Players.LocalPlayer
local playerGui        = player.PlayerGui

local SpellController  = {}

-- Equipped spells (up to 4 hotbar slots)
local equippedSpells   = {}  -- { spellId, cooldownEnd }
local cooldowns        = {}  -- [spellId] = tickTime when cooldown ends

local Remotes

task.spawn(function()
    Remotes = ReplicatedStorage:WaitForChild("Remotes")
    SpellController._setupListeners()
end)

-- ─── EQUIP SPELL ──────────────────────────────────────────────────────────────
function SpellController.EquipSpell(slot, spellId)
    equippedSpells[slot] = spellId
    SpellController._updateHotbarUI()
end

-- ─── CAST SPELL ───────────────────────────────────────────────────────────────
function SpellController.CastSpell(slot)
    local spellId = equippedSpells[slot]
    if not spellId then return end

    local spell = SpellData.FindById(spellId)
    if not spell then return end

    -- Check cooldown
    local now = tick()
    if cooldowns[spellId] and now < cooldowns[spellId] then
        local remaining = math.ceil(cooldowns[spellId] - now)
        SpellController._showCooldownFlash(slot, remaining)
        return
    end

    -- Find nearest target monster (client-side raycasting)
    local target = SpellController._findNearestMonster()
    if not target then
        -- Show "no target" indicator
        SpellController._showNoTarget()
        return
    end

    -- Set cooldown
    cooldowns[spellId] = now + spell.cooldown

    -- Fire server attack event
    Remotes.AttackMonster:FireServer(target.instanceId, spellId)

    -- Play client-side visual effect
    SpellController._playSpellEffect(spell, target.position)

    -- Update UI cooldown indicator
    SpellController._startCooldownUI(slot, spell.cooldown)
end

-- ─── FIND NEAREST MONSTER ─────────────────────────────────────────────────────
function SpellController._findNearestMonster()
    -- In a real implementation, this uses CollectionService tags on monster models.
    -- Returns { instanceId, position } of the nearest tagged monster within 50 studs.
    local character   = player.Character
    if not character then return nil end
    local root        = character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end

    local nearest     = nil
    local nearestDist = 50  -- max attack range

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:GetAttribute("MonsterInstanceId") then
            local modelRoot = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
            if modelRoot then
                local dist = (modelRoot.Position - root.Position).Magnitude
                if dist < nearestDist then
                    nearestDist = dist
                    nearest     = { instanceId = obj:GetAttribute("MonsterInstanceId"), position = modelRoot.Position }
                end
            end
        end
    end

    return nearest
end

-- ─── VISUAL EFFECTS ───────────────────────────────────────────────────────────
function SpellController._playSpellEffect(spell, targetPos)
    -- School-based colour
    local schoolColors = {
        Nature    = Color3.fromRGB(80, 200, 80),
        Storm     = Color3.fromRGB(180, 200, 255),
        Fire      = Color3.fromRGB(255, 120, 30),
        Shadow    = Color3.fromRGB(100, 0, 150),
        Void      = Color3.fromRGB(40, 0, 80),
        Celestial = Color3.fromRGB(255, 220, 80),
    }
    local color = schoolColors[spell.school] or Color3.fromRGB(255,255,255)

    -- Simple Part projectile effect (replace with real VFX in Studio)
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local part       = Instance.new("Part")
    part.Size        = Vector3.new(0.5, 0.5, 0.5)
    part.Shape       = Enum.PartType.Ball
    part.Color       = color
    part.Material    = Enum.Material.Neon
    part.CanCollide  = false
    part.Anchored    = true
    part.CFrame      = CFrame.new(root.Position)
    part.Parent      = workspace

    -- Tween toward target
    local TweenService = game:GetService("TweenService")
    local tween = TweenService:Create(part, TweenInfo.new(0.3, Enum.EasingStyle.Linear), {
        CFrame = CFrame.new(targetPos)
    })
    tween:Play()
    tween.Completed:Connect(function()
        part:Destroy()
    end)
end

-- ─── UI HELPERS ───────────────────────────────────────────────────────────────
function SpellController._updateHotbarUI()
    local gui = playerGui:FindFirstChild("HUD")
    if not gui then return end
    local hotbar = gui:FindFirstChild("SpellHotbar")
    if not hotbar then return end

    for slot = 1, 4 do
        local slotFrame = hotbar:FindFirstChild("Slot" .. slot)
        if slotFrame then
            local spellId = equippedSpells[slot]
            local spell   = spellId and SpellData.FindById(spellId)
            slotFrame.SpellName.Text = spell and spell.name or "Empty"
        end
    end
end

function SpellController._startCooldownUI(slot, duration)
    local gui = playerGui:FindFirstChild("HUD")
    if not gui then return end
    local slotFrame = gui:FindFirstChild("SpellHotbar") and gui.SpellHotbar:FindFirstChild("Slot" .. slot)
    if not slotFrame then return end

    local overlay = slotFrame:FindFirstChild("CooldownOverlay")
    if overlay then
        overlay.Visible = true
        local TweenService = game:GetService("TweenService")
        TweenService:Create(overlay, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
            Size = UDim2.new(0, 0, 1, 0)
        }):Play()
        task.delay(duration, function()
            overlay.Visible = false
            overlay.Size    = UDim2.new(1, 0, 1, 0)
        end)
    end
end

function SpellController._showCooldownFlash(slot, remaining)
    -- Flash the slot red briefly
end

function SpellController._showNoTarget()
    -- Show "No target in range" briefly
end

-- ─── COMBAT RESULT FROM SERVER ────────────────────────────────────────────────
function SpellController._setupListeners()
    Remotes.CombatResult:Connect(function(result)
        if result.defeated then
            -- Show victory notification
            local gui = playerGui:FindFirstChild("HUD")
            if gui and gui:FindFirstChild("NotificationFrame") then
                local n = gui.NotificationFrame
                n.Text.Text = "🗡️ Defeated! +" .. result.goldEarned .. " 🪙 +" .. result.xpEarned .. " XP"
                n.Visible   = true
                task.delay(3, function() n.Visible = false end)
            end
        end
    end)
end

-- ─── INPUT BINDINGS (1-4 hotbar keys) ─────────────────────────────────────────
local HOTBAR_KEYS = {
    [Enum.KeyCode.One]   = 1,
    [Enum.KeyCode.Two]   = 2,
    [Enum.KeyCode.Three] = 3,
    [Enum.KeyCode.Four]  = 4,
}

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    local slot = HOTBAR_KEYS[input.KeyCode]
    if slot then SpellController.CastSpell(slot) end
end)

return SpellController
