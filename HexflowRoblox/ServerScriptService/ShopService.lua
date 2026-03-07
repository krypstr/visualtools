--[[
    ShopService.lua — Hexflow
    Handles all NPC shop purchases.
    CRITICAL: Gold is NEVER allowed to go negative.
    All purchases are server-validated before any item is delivered.
]]

local ItemData        = require(game.ReplicatedStorage.Modules.ItemData)
local IslandData      = require(game.ReplicatedStorage.Modules.IslandData)
local GameConfig      = require(game.ReplicatedStorage.Modules.GameConfig)
local HerbData        = require(game.ReplicatedStorage.Modules.HerbData)

local ShopService     = {}

local DataService, CurrencyService, ProgressionService, QuestService, Remotes

-- ─── PRICE LOOKUP ─────────────────────────────────────────────────────────────
-- Returns the gold price of an item (from ItemData or HerbData)
local function getItemPrice(itemId)
    -- Check all ItemData tables
    local allTables = {
        ItemData.BROOMS, ItemData.MOUNTS, ItemData.BOATS,
        ItemData.FISHING_RODS, ItemData.SPELL_BOOKS,
        ItemData.CHARMS, ItemData.OUTFITS,
    }
    for _, tbl in ipairs(allTables) do
        for _, item in ipairs(tbl) do
            if item.id == itemId then return item.price, item.levelReq or 0, item end
        end
    end
    -- Check herbs (direct sell price)
    for _, herb in ipairs(HerbData.HERBS) do
        if herb.id == itemId then return herb.baseGold, 0, herb end
    end
    return nil
end

-- ─── GET SHOP INVENTORY ───────────────────────────────────────────────────────
function ShopService.OnGetShopRequest(player, islandId)
    local island = IslandData.FindById(islandId)
    if not island then
        Remotes.ShopInventory:FireClient(player, { success = false })
        return
    end

    local data = DataService.Get(player)
    if not data then return end

    local shopItems = {}
    for _, itemId in ipairs(island.shopItems or {}) do
        local price, levelReq, itemDef = getItemPrice(itemId)
        if price and itemDef then
            -- Apply Trading skill discount
            local discount = ProgressionService.GetSkillBonus(player, "Trading", "buy_discount")
            local finalPrice = math.max(1, math.floor(price * (1 - discount)))

            table.insert(shopItems, {
                id          = itemId,
                name        = itemDef.name,
                rarity      = itemDef.rarity,
                price       = finalPrice,
                originalPrice = price,
                levelReq    = levelReq,
                description = itemDef.description or itemDef.flavour or "",
                canAfford   = data.gold >= finalPrice,
                meetsLevel  = data.level >= levelReq,
            })
        end
    end

    Remotes.ShopInventory:FireClient(player, {
        success  = true,
        islandId = islandId,
        items    = shopItems,
    })
end

-- ─── BUY ITEM ─────────────────────────────────────────────────────────────────
function ShopService.OnBuyRequest(player, islandId, itemId)
    local data = DataService.Get(player)
    if not data then return end

    -- Validate island
    local island = IslandData.FindById(islandId)
    if not island then
        Remotes.BuyResult:FireClient(player, { success = false, message = "Invalid island." })
        return
    end

    -- Validate item is sold on this island
    local soldHere = false
    for _, id in ipairs(island.shopItems or {}) do
        if id == itemId then soldHere = true break end
    end
    if not soldHere then
        Remotes.BuyResult:FireClient(player, { success = false, message = "This item is not sold here." })
        return
    end

    local price, levelReq, itemDef = getItemPrice(itemId)
    if not price or not itemDef then
        Remotes.BuyResult:FireClient(player, { success = false, message = "Item not found." })
        return
    end

    -- Level requirement
    if data.level < levelReq then
        Remotes.BuyResult:FireClient(player, {
            success = false,
            message = "You need to be Level " .. levelReq .. " to buy this item.",
        })
        return
    end

    -- Trading skill discount
    local discount   = ProgressionService.GetSkillBonus(player, "Trading", "buy_discount")
    local finalPrice = math.max(1, math.floor(price * (1 - discount)))

    -- CURRENCY CHECK — never allow negative balance
    local ok, msg = CurrencyService.SpendGold(player, finalPrice)
    if not ok then
        Remotes.BuyResult:FireClient(player, {
            success = false,
            message = "Insufficient funds. You need " .. finalPrice .. " gold.",
        })
        return
    end

    -- Deliver item to inventory
    local found = false
    for _, slot in ipairs(data.inventory) do
        if slot.id == itemId then
            slot.quantity = slot.quantity + 1
            found = true
            break
        end
    end
    if not found then
        table.insert(data.inventory, { id = itemId, quantity = 1, rarity = itemDef.rarity or "Common" })
    end

    -- Trading skill XP
    ProgressionService.AddSkillXP(player, "Trading", math.max(5, math.floor(finalPrice / 100)))

    Remotes.BuyResult:FireClient(player, {
        success    = true,
        itemId     = itemId,
        itemName   = itemDef.name,
        goldSpent  = finalPrice,
        goldLeft   = data.gold,
    })
end

-- ─── SELL ITEM ────────────────────────────────────────────────────────────────
function ShopService.OnSellRequest(player, itemId, quantity)
    quantity = math.max(1, math.floor(quantity or 1))
    local data = DataService.Get(player)
    if not data then return end

    -- Check inventory
    local slot
    for _, s in ipairs(data.inventory) do
        if s.id == itemId then slot = s break end
    end

    if not slot or slot.quantity < quantity then
        Remotes.SellResult:FireClient(player, { success = false, message = "You don't have enough of that item." })
        return
    end

    -- Get sell price (60% of buy price; Trading skill increases this)
    local price = getItemPrice(itemId)
    if not price then
        -- Try herb price
        for _, herb in ipairs(HerbData.HERBS) do
            if herb.id == itemId then price = herb.baseGold break end
        end
    end
    if not price then
        Remotes.SellResult:FireClient(player, { success = false, message = "This item cannot be sold." })
        return
    end

    local sellMultiplier = 0.60 + ProgressionService.GetSkillBonus(player, "Trading", "sell_bonus")
    local sellPrice      = math.max(1, math.floor(price * sellMultiplier * quantity))

    -- Remove from inventory
    slot.quantity = slot.quantity - quantity
    if slot.quantity <= 0 then
        for i, s in ipairs(data.inventory) do
            if s.id == itemId then table.remove(data.inventory, i) break end
        end
    end

    -- Grant gold
    CurrencyService.AddGold(player, sellPrice)

    -- Trading XP + quest progress
    ProgressionService.AddSkillXP(player, "Trading", math.max(3, math.floor(sellPrice / 150)))
    if QuestService then
        QuestService.OnObjectiveProgress(player, "earn_gold", "sell", sellPrice)
    end

    Remotes.SellResult:FireClient(player, {
        success    = true,
        itemId     = itemId,
        quantity   = quantity,
        goldEarned = sellPrice,
        goldTotal  = data.gold,
    })
end

-- ─── EQUIP ITEM ───────────────────────────────────────────────────────────────
function ShopService.OnEquipRequest(player, itemId, slot)
    local data = DataService.Get(player)
    if not data then return end

    -- Check ownership
    local hasItem = false
    for _, invSlot in ipairs(data.inventory) do
        if invSlot.id == itemId then hasItem = true break end
    end
    if not hasItem then
        Remotes.EquipResult:FireClient(player, { success = false, message = "You don't own that item." })
        return
    end

    -- Validate slot
    local validSlots = { "broom", "mount", "rod", "spellBook", "charm1", "charm2", "outfit" }
    local slotValid = false
    for _, s in ipairs(validSlots) do if s == slot then slotValid = true break end end
    if not slotValid then
        Remotes.EquipResult:FireClient(player, { success = false, message = "Invalid equipment slot." })
        return
    end

    data.equippedItems[slot] = itemId
    Remotes.EquipResult:FireClient(player, { success = true, slot = slot, itemId = itemId })
end

-- ─── INIT ─────────────────────────────────────────────────────────────────────
function ShopService.Init(deps)
    DataService        = deps.DataService
    CurrencyService    = deps.CurrencyService
    ProgressionService = deps.ProgressionService
    QuestService       = deps.QuestService
    Remotes            = deps.Remotes

    Remotes.GetShopRequest:Connect(function(player, islandId)
        ShopService.OnGetShopRequest(player, tostring(islandId))
    end)
    Remotes.BuyRequest:Connect(function(player, islandId, itemId)
        ShopService.OnBuyRequest(player, tostring(islandId), tostring(itemId))
    end)
    Remotes.SellRequest:Connect(function(player, itemId, quantity)
        ShopService.OnSellRequest(player, tostring(itemId), tonumber(quantity))
    end)
    Remotes.EquipRequest:Connect(function(player, itemId, slot)
        ShopService.OnEquipRequest(player, tostring(itemId), tostring(slot))
    end)
end

return ShopService
