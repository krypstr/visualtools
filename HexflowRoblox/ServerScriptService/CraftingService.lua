--[[
    CraftingService.lua — Hexflow
    Handles crafting requests:
      • Validates ingredients are in inventory
      • Charges gold cost (never negative)
      • Starts a timed crafting process
      • Delivers output item when complete
      • Supports Crafting skill speed reduction
]]

local RecipeData      = require(game.ReplicatedStorage.Modules.RecipeData)
local GameConfig      = require(game.ReplicatedStorage.Modules.GameConfig)

local CraftingService = {}

local DataService, CurrencyService, ProgressionService, QuestService, Remotes

-- Active crafting jobs: [userId] = { recipeId, finishAt, outputId, xp }
local craftingJobs = {}

-- ─── HELPERS ──────────────────────────────────────────────────────────────────

local function hasIngredients(inventory, ingredients)
    for _, req in ipairs(ingredients) do
        local found = 0
        for _, slot in ipairs(inventory) do
            if slot.id == req.id then
                found = slot.quantity
                break
            end
        end
        if found < req.qty then
            return false, "Missing: " .. req.qty .. "x " .. req.id
        end
    end
    return true
end

local function consumeIngredients(inventory, ingredients)
    for _, req in ipairs(ingredients) do
        for _, slot in ipairs(inventory) do
            if slot.id == req.id then
                slot.quantity = slot.quantity - req.qty
                break
            end
        end
    end
    -- Clean up zero-quantity slots
    for i = #inventory, 1, -1 do
        if inventory[i].quantity <= 0 then
            table.remove(inventory, i)
        end
    end
end

local function addToInventory(inventory, itemId, qty, rarity)
    for _, slot in ipairs(inventory) do
        if slot.id == itemId then
            slot.quantity = slot.quantity + qty
            return
        end
    end
    table.insert(inventory, { id = itemId, quantity = qty, rarity = rarity or "Common" })
end

local function getCraftTime(recipe, craftingSkillLevel)
    -- Base time from GameConfig rarity table, or recipe override
    local base = recipe.baseTime or GameConfig.CRAFT_TIMES[recipe.outputRarity] or 30
    -- Each 10 crafting skill levels reduces time by 5%
    local reduction = math.min(0.50, math.floor(craftingSkillLevel / 10) * 0.05)
    return math.max(3, math.floor(base * (1 - reduction)))
end

-- ─── CRAFT REQUEST ────────────────────────────────────────────────────────────
function CraftingService.OnCraftRequest(player, recipeId)
    local userId = tostring(player.UserId)

    -- Only one craft job at a time
    if craftingJobs[userId] then
        Remotes.CraftResult:FireClient(player, { success = false, message = "Already crafting." })
        return
    end

    local data = DataService.Get(player)
    if not data then return end

    local recipe = RecipeData.FindById(recipeId)
    if not recipe then
        Remotes.CraftResult:FireClient(player, { success = false, message = "Unknown recipe." })
        return
    end

    -- Level and skill checks
    if data.level < recipe.levelReq then
        Remotes.CraftResult:FireClient(player, { success = false, message = "Level " .. recipe.levelReq .. " required." })
        return
    end

    local craftSkill = data.skills.Crafting and data.skills.Crafting.level or 1
    if craftSkill < recipe.craftingSkillReq then
        Remotes.CraftResult:FireClient(player, { success = false, message = "Crafting Skill " .. recipe.craftingSkillReq .. " required." })
        return
    end

    -- Gold cost check (NEVER negative)
    if recipe.goldCost and recipe.goldCost > 0 then
        local ok, msg = CurrencyService.SpendGold(player, recipe.goldCost)
        if not ok then
            Remotes.CraftResult:FireClient(player, { success = false, message = "Insufficient funds. Need " .. recipe.goldCost .. " gold." })
            return
        end
    end

    -- Ingredient check
    local hasAll, missingMsg = hasIngredients(data.inventory, recipe.ingredients)
    if not hasAll then
        -- Refund gold if already spent
        if recipe.goldCost and recipe.goldCost > 0 then
            CurrencyService.AddGold(player, recipe.goldCost)
        end
        Remotes.CraftResult:FireClient(player, { success = false, message = missingMsg })
        return
    end

    -- Consume ingredients
    consumeIngredients(data.inventory, recipe.ingredients)

    -- Calculate craft time
    local craftTime = getCraftTime(recipe, craftSkill)
    local finishAt  = os.time() + craftTime

    craftingJobs[userId] = {
        recipeId  = recipeId,
        finishAt  = finishAt,
        outputId  = recipe.outputId,
        outputQty = recipe.outputQty or 1,
        outputRarity = recipe.outputRarity,
        xp        = recipe.xp or 0,
    }

    -- Notify client: crafting started
    Remotes.CraftStarted:FireClient(player, {
        recipeId  = recipeId,
        craftTime = craftTime,
        finishAt  = finishAt,
    })

    -- Delayed delivery
    task.delay(craftTime, function()
        local job = craftingJobs[userId]
        if not job or job.recipeId ~= recipeId then return end  -- cancelled or replaced

        craftingJobs[userId] = nil

        local currentData = DataService.Get(player)
        if not currentData then return end

        -- Deliver output
        addToInventory(currentData.inventory, job.outputId, job.outputQty, job.outputRarity)
        currentData.stats.totalItemsCrafted = (currentData.stats.totalItemsCrafted or 0) + 1

        -- XP
        ProgressionService.AddXP(player, job.xp)
        ProgressionService.AddSkillXP(player, "Crafting", job.xp)

        -- Quest progress
        if QuestService then
            QuestService.OnObjectiveProgress(player, "craft", recipe.outputId, job.outputQty)
            QuestService.OnObjectiveProgress(player, "craft", "any", job.outputQty)
        end

        Remotes.CraftResult:FireClient(player, {
            success    = true,
            outputId   = job.outputId,
            outputQty  = job.outputQty,
            outputRarity = job.outputRarity,
            xpEarned   = job.xp,
        })
    end)
end

-- ─── SKIP WITH AD BOOST ───────────────────────────────────────────────────────
-- Called by AdService when CRAFT_SPEED boost is applied
function CraftingService.ApplyCraftSpeedBoost(player)
    local userId = tostring(player.UserId)
    local job    = craftingJobs[userId]
    if not job then return end

    -- Halve remaining time (ad boost)
    local remaining    = job.finishAt - os.time()
    local newRemaining = math.max(1, math.floor(remaining * 0.5))
    job.finishAt       = os.time() + newRemaining

    Remotes.CraftUpdated:FireClient(player, { finishAt = job.finishAt })
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function CraftingService.Init(deps)
    DataService        = deps.DataService
    CurrencyService    = deps.CurrencyService
    ProgressionService = deps.ProgressionService
    QuestService       = deps.QuestService
    Remotes            = deps.Remotes

    Remotes.CraftRequest:Connect(function(player, recipeId)
        CraftingService.OnCraftRequest(player, tostring(recipeId))
    end)
end

return CraftingService
