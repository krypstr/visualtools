--[[
    QuestGuiScript.lua — Hexflow (StarterGui/QuestGui)
    Quest board and active quest tracker.
    Shows daily quests, active quests, and quest progress bars.
    Psychology: progress bars + "Nearly done!" nudges drive completion.
]]

local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local TweenService     = game:GetService("TweenService")

local player           = Players.LocalPlayer
local playerGui        = player.PlayerGui
local screenGui        = script.Parent

local QuestData = require(ReplicatedStorage.Modules.QuestData)
local Remotes

task.spawn(function()
    Remotes = ReplicatedStorage:WaitForChild("Remotes")

    Remotes.DailyQuestsUpdated:Connect(function(quests)
        _renderDailyQuests(quests)
    end)
    Remotes.QuestProgress:Connect(function(data)
        _updateQuestProgress(data)
    end)
    Remotes.QuestComplete:Connect(function(data)
        _onQuestComplete(data)
    end)
    Remotes.QuestNearlyComplete:Connect(function(data)
        _onNearlyComplete(data.questId)
    end)
    Remotes.QuestResult:Connect(function(result)
        _onQuestResult(result)
    end)
end)

local panel       = screenGui:FindFirstChild("QuestPanel", true)
local dailyList   = panel and panel:FindFirstChild("DailyQuestList", true)
local activeList  = panel and panel:FindFirstChild("ActiveQuestList", true)
local feedbackLbl = panel and panel:FindFirstChild("FeedbackLabel", true)

-- Local cache of active quest entries for progress bar updates
local activeQuestEntries = {}  -- [questId] = { entry, bars }

-- ─── RENDER DAILY QUESTS ──────────────────────────────────────────────────────
function _renderDailyQuests(quests)
    if not dailyList then return end
    for _, child in ipairs(dailyList:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end

    for _, aq in ipairs(quests or {}) do
        local questDef = QuestData.FindById(aq.questId)
        if questDef then
            _createQuestRow(dailyList, questDef, aq, true)
        end
    end
end

-- ─── CREATE QUEST ROW ─────────────────────────────────────────────────────────
function _createQuestRow(parent, questDef, aq, isDaily)
    local row = Instance.new("Frame")
    row.Name  = "Quest_" .. questDef.id
    row.Size  = UDim2.new(1, 0, 0, 80)
    row.BackgroundColor3 = isDaily
        and Color3.fromRGB(25, 35, 50) or Color3.fromRGB(30, 40, 30)
    row.Parent = parent

    -- Name
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size  = UDim2.new(0.7, 0, 0.35, 0)
    nameLabel.Position = UDim2.new(0, 8, 0, 4)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text  = (isDaily and "📅 " or "📜 ") .. questDef.name
    nameLabel.TextColor3 = Color3.fromRGB(255, 230, 100)
    nameLabel.Font  = Enum.Font.GothamBold
    nameLabel.TextSize = 14
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Parent = row

    -- Objectives
    local objText = ""
    for i, obj in ipairs(questDef.objectives) do
        local progressKey = obj.type .. "_" .. (obj.target or "any")
        local curr = aq.progress and aq.progress[progressKey] or 0
        objText = objText .. obj.description .. " (" .. curr .. "/" .. obj.qty .. ")\n"
    end

    local objLabel = Instance.new("TextLabel")
    objLabel.Size  = UDim2.new(1, -16, 0.35, 0)
    objLabel.Position = UDim2.new(0, 8, 0.35, 0)
    objLabel.BackgroundTransparency = 1
    objLabel.Text  = objText
    objLabel.TextColor3 = Color3.fromRGB(180,180,180)
    objLabel.Font  = Enum.Font.Gotham
    objLabel.TextSize = 11
    objLabel.TextXAlignment = Enum.TextXAlignment.Left
    objLabel.Name  = "ObjLabel"
    objLabel.Parent = row

    -- Reward summary
    local rewardLabel = Instance.new("TextLabel")
    rewardLabel.Size  = UDim2.new(0.5, 0, 0.25, 0)
    rewardLabel.Position = UDim2.new(0, 8, 0.72, 0)
    rewardLabel.BackgroundTransparency = 1
    rewardLabel.Text  = "Reward: 🪙 " .. (questDef.rewards.gold or 0)
        .. "  ✨ " .. (questDef.rewards.xp or 0) .. " XP"
    rewardLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
    rewardLabel.Font  = Enum.Font.Gotham
    rewardLabel.TextSize = 11
    rewardLabel.TextXAlignment = Enum.TextXAlignment.Left
    rewardLabel.Parent = row

    -- Store reference for progress updates
    activeQuestEntries[questDef.id] = { row = row, questDef = questDef, aq = aq }
end

-- ─── UPDATE QUEST PROGRESS ────────────────────────────────────────────────────
function _updateQuestProgress(data)
    local entry = activeQuestEntries[data.questId]
    if not entry then return end

    local questDef = entry.questDef
    local objLabel = entry.row:FindFirstChild("ObjLabel")
    if not objLabel then return end

    local objText = ""
    for _, obj in ipairs(questDef.objectives) do
        local progressKey = obj.type .. "_" .. (obj.target or "any")
        local curr = data.progress and data.progress[progressKey] or 0
        local done = curr >= obj.qty
        objText = objText .. (done and "✅ " or "⬜ ") .. obj.description .. " (" .. curr .. "/" .. obj.qty .. ")\n"
    end
    objLabel.Text = objText
end

-- ─── NEARLY COMPLETE HIGHLIGHT ────────────────────────────────────────────────
function _onNearlyComplete(questId)
    local entry = activeQuestEntries[questId]
    if not entry then return end

    local row = entry.row
    TweenService:Create(row, TweenInfo.new(0.3), {
        BackgroundColor3 = Color3.fromRGB(60, 80, 30)
    }):Play()
end

-- ─── QUEST COMPLETE CELEBRATION ───────────────────────────────────────────────
function _onQuestComplete(data)
    -- Remove from active list
    local entry = activeQuestEntries[data.questId]
    if entry then
        entry.row:Destroy()
        activeQuestEntries[data.questId] = nil
    end

    if feedbackLbl then
        feedbackLbl.Text = "✅ Quest Complete: " .. data.name
            .. "\n🪙 +" .. data.rewards.gold .. "  XP +" .. data.rewards.xp
        feedbackLbl.TextColor3 = Color3.fromRGB(100, 255, 100)
    end
end

function _onQuestResult(result)
    if feedbackLbl then
        feedbackLbl.Text = result.message or ""
        feedbackLbl.TextColor3 = result.success
            and Color3.fromRGB(100,255,100) or Color3.fromRGB(255,100,100)
    end
end

-- ─── CLOSE BUTTON ─────────────────────────────────────────────────────────────
if panel then
    local closeBtn = panel:FindFirstChild("CloseButton", true)
    if closeBtn then closeBtn.Activated:Connect(function() panel.Visible = false end) end
    panel.Visible = false
end

-- Open via HUD quest button
local hud = playerGui:WaitForChild("HUD", 10)
if hud then
    local questBtn = hud:FindFirstChild("QuestButton", true)
    if questBtn then
        questBtn.Activated:Connect(function()
            if panel then panel.Visible = not panel.Visible end
        end)
    end
end
