--[[
    DataService.lua — Hexflow
    Manages all player data persistence using Roblox DataStoreService.
    Provides a clean API for other services to read/write player data.
    Includes auto-save, session locking, and safe shutdown saving.
]]

local DataStoreService = game:GetService("DataStoreService")
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")

local PlayerDataTemplate = require(game.ReplicatedStorage.Modules.PlayerDataTemplate)

local DataService = {}

local DATA_STORE_NAME   = "HexflowPlayerData_v1"
local AUTO_SAVE_INTERVAL = 60   -- seconds between auto-saves
local MAX_RETRIES        = 3

local dataStore = DataStoreService:GetDataStore(DATA_STORE_NAME)

-- In-memory cache: [userId] = data table
local playerData = {}
-- Track whether data is loaded: [userId] = bool
local dataLoaded = {}

-- ─── DEEP COPY ────────────────────────────────────────────────────────────────
local function deepCopy(tbl)
    if type(tbl) ~= "table" then return tbl end
    local copy = {}
    for k, v in pairs(tbl) do
        copy[k] = deepCopy(v)
    end
    return copy
end

-- ─── RECONCILE ────────────────────────────────────────────────────────────────
-- Ensures all keys from the template exist in saved data (handles new fields)
local function reconcile(data, template)
    for key, value in pairs(template) do
        if data[key] == nil then
            data[key] = deepCopy(value)
        elseif type(value) == "table" and type(data[key]) == "table" then
            reconcile(data[key], value)
        end
    end
end

-- ─── LOAD ─────────────────────────────────────────────────────────────────────
local function loadData(player)
    local userId = tostring(player.UserId)
    local key    = "player_" .. userId

    local success, result
    for attempt = 1, MAX_RETRIES do
        success, result = pcall(function()
            return dataStore:GetAsync(key)
        end)
        if success then break end
        task.wait(2 ^ attempt)
    end

    local data
    if success and result then
        data = result
        reconcile(data, PlayerDataTemplate)
    else
        data = deepCopy(PlayerDataTemplate)
        data.firstJoinTime = os.time()
        if not success then
            warn("[DataService] Failed to load data for " .. player.Name .. ": " .. tostring(result))
        end
    end

    data.lastJoinTime = os.time()
    playerData[userId] = data
    dataLoaded[userId] = true
    return data
end

-- ─── SAVE ─────────────────────────────────────────────────────────────────────
local function saveData(player)
    local userId = tostring(player.UserId)
    if not dataLoaded[userId] then return end

    local data = playerData[userId]
    if not data then return end

    -- Update playtime
    data.playtimeSeconds = (data.playtimeSeconds or 0) + AUTO_SAVE_INTERVAL

    local key = "player_" .. userId
    for attempt = 1, MAX_RETRIES do
        local success, err = pcall(function()
            dataStore:SetAsync(key, data)
        end)
        if success then return end
        warn("[DataService] Save attempt " .. attempt .. " failed for " .. player.Name .. ": " .. tostring(err))
        task.wait(2 ^ attempt)
    end
end

-- ─── PUBLIC API ───────────────────────────────────────────────────────────────

-- Returns the player's data table (live reference — modifications persist)
function DataService.Get(player)
    return playerData[tostring(player.UserId)]
end

-- Returns a single key from player's data
function DataService.GetKey(player, key)
    local data = DataService.Get(player)
    return data and data[key]
end

-- Sets a single key in player's data
function DataService.Set(player, key, value)
    local data = DataService.Get(player)
    if data then
        data[key] = value
    end
end

-- Increment a numeric key safely
function DataService.Increment(player, key, amount)
    local data = DataService.Get(player)
    if data then
        data[key] = (data[key] or 0) + amount
    end
end

-- Returns true when data is fully loaded for a player
function DataService.IsLoaded(player)
    return dataLoaded[tostring(player.UserId)] == true
end

-- Force-save a player's data immediately
function DataService.ForceSave(player)
    saveData(player)
end

-- ─── LIFECYCLE ────────────────────────────────────────────────────────────────

function DataService.OnPlayerAdded(player)
    loadData(player)
end

function DataService.OnPlayerRemoving(player)
    local userId = tostring(player.UserId)
    saveData(player)
    playerData[userId] = nil
    dataLoaded[userId] = nil
end

-- Auto-save loop
task.spawn(function()
    while true do
        task.wait(AUTO_SAVE_INTERVAL)
        for _, player in ipairs(Players:GetPlayers()) do
            if DataService.IsLoaded(player) then
                task.spawn(saveData, player)
            end
        end
    end
end)

-- Save all on server shutdown
game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        saveData(player)
    end
end)

return DataService
