--[[
    QuestService.lua — Hexflow
    Manages quest state: accepting, tracking progress, completing.
    Supports one-time quests, repeatable quests, and daily quests.
    Daily quests refresh every 24 hours with a random selection.
    Uses psychology: progress bars, near-completion nudges.
]]

local QuestData       = require(game.ReplicatedStorage.Modules.QuestData)
local GameConfig      = require(game.ReplicatedStorage.Modules.GameConfig)

local QuestService    = {}

local DataService, CurrencyService, ProgressionService, Remotes

-- ─── DAILY QUEST ROTATION ─────────────────────────────────────────────────────
local function refreshDailyQuests(player)
    local data  = DataService.Get(player)
    if not data then return end

    local now   = os.time()
    local today = math.floor(now / 86400)

    if (data.lastDailyReset or 0) >= today then return end  -- already refreshed today

    data.lastDailyReset = today

    -- Pick N random daily quests
    local allDaily = QuestData.GetDailyQuests()
    local count    = math.min(GameConfig.DAILY_QUEST_COUNT, #allDaily)
    local picked   = {}
    local indices  = {}
    for i = 1, #allDaily do indices[i] = i end

    for i = 1, count do
        local j = math.random(i, #indices)
        indices[i], indices[j] = indices[j], indices[i]
        local quest = allDaily[indices[i]]
        table.insert(picked, {
            questId  = quest.id,
            progress = {},
            started  = true,
        })
    end

    data.dailyQuests = picked

    Remotes.DailyQuestsUpdated:FireClient(player, picked)
end

-- ─── ACCEPT QUEST ─────────────────────────────────────────────────────────────
function QuestService.OnAcceptQuest(player, questId)
    local data = DataService.Get(player)
    if not data then return end

    local quest = QuestData.FindById(questId)
    if not quest then
        Remotes.QuestResult:FireClient(player, { success = false, message = "Unknown quest." })
        return
    end

    -- Level check
    if data.level < (quest.levelReq or 0) then
        Remotes.QuestResult:FireClient(player, {
            success = false,
            message = "Level " .. quest.levelReq .. " required for this quest.",
        })
        return
    end

    -- Already completed check (for non-repeatable)
    if not quest.repeatable and data.completedQuests[questId] then
        Remotes.QuestResult:FireClient(player, { success = false, message = "Quest already completed." })
        return
    end

    -- Already active
    for _, aq in ipairs(data.activeQuests or {}) do
        if aq.questId == questId then
            Remotes.QuestResult:FireClient(player, { success = false, message = "Quest already active." })
            return
        end
    end

    -- Cooldown check for repeatables
    if quest.repeatable and quest.repeatCooldown > 0 then
        local lastDone = data.questCooldowns and data.questCooldowns[questId] or 0
        if os.time() < lastDone + quest.repeatCooldown then
            local remaining = (lastDone + quest.repeatCooldown) - os.time()
            Remotes.QuestResult:FireClient(player, {
                success = false,
                message = "Quest on cooldown. Try again in " .. math.ceil(remaining / 60) .. " minutes.",
            })
            return
        end
    end

    -- Add to active quests with empty progress
    local entry = { questId = questId, progress = {} }
    for _, obj in ipairs(quest.objectives) do
        entry.progress[obj.type .. "_" .. (obj.target or "any")] = 0
    end

    table.insert(data.activeQuests, entry)

    Remotes.QuestResult:FireClient(player, {
        success  = true,
        accepted = true,
        quest    = quest,
        entry    = entry,
    })
end

-- ─── OBJECTIVE PROGRESS (called by other services) ────────────────────────────
function QuestService.OnObjectiveProgress(player, objectiveType, target, amount)
    local data = DataService.Get(player)
    if not data then return end

    local function processQuestList(questList)
        for _, aq in ipairs(questList) do
            local quest = QuestData.FindById(aq.questId)
            if not quest then continue end

            local anyChange = false
            for _, obj in ipairs(quest.objectives) do
                if obj.type == objectiveType and (obj.target == target or obj.target == "any") then
                    local key = obj.type .. "_" .. (obj.target or "any")
                    aq.progress[key] = math.min(obj.qty, (aq.progress[key] or 0) + amount)
                    anyChange = true
                end
            end

            if anyChange then
                -- Check if all objectives are complete
                local complete = true
                for _, obj in ipairs(quest.objectives) do
                    local key  = obj.type .. "_" .. (obj.target or "any")
                    local curr = aq.progress[key] or 0
                    if curr < obj.qty then complete = false break end
                end

                if complete then
                    QuestService._completeQuest(player, aq, quest, questList)
                else
                    -- Notify client of progress update (shows progress bar)
                    Remotes.QuestProgress:FireClient(player, {
                        questId  = aq.questId,
                        progress = aq.progress,
                    })

                    -- Psychology: "Nearly there!" nudge when 80%+ complete
                    local totalObj   = #quest.objectives
                    local doneObj    = 0
                    for _, obj in ipairs(quest.objectives) do
                        local key = obj.type .. "_" .. (obj.target or "any")
                        if (aq.progress[key] or 0) >= obj.qty then doneObj = doneObj + 1 end
                    end
                    if doneObj / totalObj >= 0.80 then
                        Remotes.QuestNearlyComplete:FireClient(player, { questId = aq.questId })
                    end
                end
            end
        end
    end

    processQuestList(data.activeQuests or {})
    processQuestList(data.dailyQuests  or {})
end

-- ─── COMPLETE QUEST ───────────────────────────────────────────────────────────
function QuestService._completeQuest(player, aq, quest, questList)
    local data = DataService.Get(player)
    if not data then return end

    -- Remove from active list
    for i, entry in ipairs(questList) do
        if entry == aq then table.remove(questList, i) break end
    end

    -- Mark completed (for non-daily)
    if not quest.dailyQuest then
        data.completedQuests[quest.id] = true
    end

    -- Cooldown timestamp for repeatables
    if quest.repeatable then
        data.questCooldowns = data.questCooldowns or {}
        data.questCooldowns[quest.id] = os.time()
    end

    -- Deliver rewards
    local rewards = quest.rewards or {}

    if rewards.gold and rewards.gold > 0 then
        CurrencyService.AddGoldWithBoosts(player, rewards.gold)
    end
    if rewards.xp and rewards.xp > 0 then
        ProgressionService.AddXP(player, rewards.xp)
    end
    for _, skillXp in ipairs(rewards.skillXp or {}) do
        ProgressionService.AddSkillXP(player, skillXp.skill, skillXp.xp)
    end
    for _, itemReward in ipairs(rewards.items or {}) do
        local found = false
        for _, slot in ipairs(data.inventory) do
            if slot.id == itemReward.id then
                slot.quantity = slot.quantity + itemReward.qty
                found = true
                break
            end
        end
        if not found then
            table.insert(data.inventory, { id = itemReward.id, quantity = itemReward.qty, rarity = "Common" })
        end
    end

    data.stats.totalQuestsComplete = (data.stats.totalQuestsComplete or 0) + 1

    -- Notify client
    Remotes.QuestComplete:FireClient(player, {
        questId  = quest.id,
        name     = quest.name,
        rewards  = rewards,
    })
end

-- ─── PLAYER JOIN: refresh dailies ─────────────────────────────────────────────
function QuestService.OnPlayerJoined(player)
    task.wait(2)  -- wait for data to load
    refreshDailyQuests(player)
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function QuestService.Init(deps)
    DataService        = deps.DataService
    CurrencyService    = deps.CurrencyService
    ProgressionService = deps.ProgressionService
    Remotes            = deps.Remotes

    Remotes.AcceptQuest:Connect(function(player, questId)
        QuestService.OnAcceptQuest(player, tostring(questId))
    end)

    game:GetService("Players").PlayerAdded:Connect(QuestService.OnPlayerJoined)
end

return QuestService
