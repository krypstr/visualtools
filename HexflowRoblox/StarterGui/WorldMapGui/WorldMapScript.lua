--[[
    WorldMapScript.lua — Hexflow (StarterGui/WorldMapGui)
    Interactive world map. Shows all islands with:
      • Locked (grayed out with level requirement)
      • Discovered (highlighted)
      • Hidden (shown as "???" until discovered)
    Clicking an island fires TravelRequest to server.
]]

local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")

local player           = Players.LocalPlayer
local playerGui        = player.PlayerGui
local screenGui        = script.Parent

local Remotes
local mapData          = {}

task.spawn(function()
    Remotes = ReplicatedStorage:WaitForChild("Remotes")

    Remotes.MapData:Connect(function(data)
        mapData = data
        _renderMap(data)
    end)
    Remotes.TravelResult:Connect(function(result)
        _onTravelResult(result)
    end)
end)

local panel       = screenGui:FindFirstChild("MapPanel", true)
local mapFrame    = panel and panel:FindFirstChild("MapFrame", true)
local detailFrame = panel and panel:FindFirstChild("IslandDetailFrame", true)
local travelBtn   = detailFrame and detailFrame:FindFirstChild("TravelButton", true)
local feedbackLbl = panel and panel:FindFirstChild("FeedbackLabel", true)

local selectedIsland = nil

-- Island icon positions on the map (relative UDim2; set to match Studio world layout)
local ISLAND_POSITIONS = {
    starter_isle       = UDim2.new(0.45, 0, 0.50, 0),
    coral_reef         = UDim2.new(0.60, 0, 0.40, 0),
    whispering_mangrove= UDim2.new(0.30, 0, 0.42, 0),
    storm_reaches      = UDim2.new(0.75, 0, 0.55, 0),
    sunken_temple      = UDim2.new(0.55, 0, 0.68, 0),
    ember_peak         = UDim2.new(0.80, 0, 0.35, 0),
    crystal_caverns    = UDim2.new(0.20, 0, 0.60, 0),
    obsidian_shore     = UDim2.new(0.85, 0, 0.50, 0),
    void_rift          = UDim2.new(0.12, 0, 0.70, 0),
    celestial_archive  = UDim2.new(0.45, 0, 0.15, 0),
    astral_plane       = UDim2.new(0.45, 0, 0.05, 0),
    phantom_atoll      = UDim2.new(0.25, 0, 0.30, 0),
    witches_grotto     = UDim2.new(0.60, 0, 0.25, 0),
    sky_sanctuary      = UDim2.new(0.38, 0, 0.22, 0),
    abyssal_trench     = UDim2.new(0.55, 0, 0.82, 0),
    echo_island        = UDim2.new(0.10, 0, 0.40, 0),
}

-- ─── RENDER MAP ───────────────────────────────────────────────────────────────
function _renderMap(islands)
    if not mapFrame then return end

    -- Clear old island dots
    for _, child in ipairs(mapFrame:GetChildren()) do
        if child:IsA("ImageButton") or child:IsA("TextButton") then
            child:Destroy()
        end
    end

    for _, island in ipairs(islands) do
        local pos = ISLAND_POSITIONS[island.id] or UDim2.new(0.5, 0, 0.5, 0)

        local btn = Instance.new("TextButton")
        btn.Size  = UDim2.new(0, 36, 0, 36)
        btn.AnchorPoint = Vector2.new(0.5, 0.5)
        btn.Position    = pos
        btn.Text        = ""
        btn.Name        = "Island_" .. island.id

        if island.locked then
            btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        elseif island.discovered then
            btn.BackgroundColor3 = Color3.fromRGB(80, 180, 80)
        else
            btn.BackgroundColor3 = Color3.fromRGB(150, 120, 50)
        end

        -- Lock icon label
        local lbl = Instance.new("TextLabel")
        lbl.Size  = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = Color3.fromRGB(255,255,255)
        lbl.Font  = Enum.Font.GothamBold
        lbl.TextSize = 14

        if island.locked then
            lbl.Text = "🔒"
        elseif island.hidden and not island.discovered then
            lbl.Text = "❓"
        else
            lbl.Text = "🏝️"
        end
        lbl.Parent = btn

        -- Name tooltip (shown on hover)
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size  = UDim2.new(0, 120, 0, 24)
        nameLabel.AnchorPoint = Vector2.new(0.5, 1)
        nameLabel.Position = UDim2.new(0.5, 0, -0.1, 0)
        nameLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        nameLabel.BackgroundTransparency = 0.2
        nameLabel.TextColor3 = Color3.fromRGB(255,255,255)
        nameLabel.Font = Enum.Font.Gotham
        nameLabel.TextSize = 11
        nameLabel.Text  = island.locked
            and (island.name .. "\nLv. " .. island.levelReq .. " Required")
            or (island.hidden and not island.discovered and "???")
            or island.name
        nameLabel.Visible = false
        nameLabel.Parent  = btn

        btn.MouseEnter:Connect(function() nameLabel.Visible = true end)
        btn.MouseLeave:Connect(function() nameLabel.Visible = false end)

        btn.Activated:Connect(function()
            selectedIsland = island
            _showIslandDetail(island)
        end)

        btn.Parent = mapFrame
    end
end

-- ─── ISLAND DETAIL PANEL ──────────────────────────────────────────────────────
function _showIslandDetail(island)
    if not detailFrame then return end

    local nameLabel  = detailFrame:FindFirstChild("IslandName", true)
    local biomeLabel = detailFrame:FindFirstChild("BiomeName", true)
    local descLabel  = detailFrame:FindFirstChild("Description", true)
    local lockLabel  = detailFrame:FindFirstChild("LockInfo", true)

    if nameLabel  then nameLabel.Text  = island.locked and "🔒 " .. island.name or island.name end
    if biomeLabel then biomeLabel.Text = island.biome or "" end
    if descLabel  then
        descLabel.Text = (island.hidden and not island.discovered)
            and "Hidden island. Requires a special item to discover."
            or (island.locked and "Requires Level " .. island.levelReq .. " to access.")
            or ("A discovered island in the " .. (island.biome or "ocean") .. ".")
    end
    if lockLabel  then
        lockLabel.Text    = island.locked and ("Level " .. island.levelReq .. " required") or ""
        lockLabel.Visible = island.locked
    end

    if travelBtn then
        travelBtn.Active = not island.locked
        travelBtn.BackgroundColor3 = island.locked
            and Color3.fromRGB(80,80,80) or Color3.fromRGB(60,140,60)
        travelBtn.Text = island.locked and "🔒 Locked" or "✈️ Travel"
    end

    detailFrame.Visible = true
end

-- ─── TRAVEL BUTTON ────────────────────────────────────────────────────────────
if travelBtn then
    travelBtn.Activated:Connect(function()
        if selectedIsland and not selectedIsland.locked then
            Remotes.TravelRequest:FireServer(selectedIsland.id)
        end
    end)
end

function _onTravelResult(result)
    if feedbackLbl then
        feedbackLbl.Text = result.success
            and ("Traveling to " .. (result.island and result.island.name or "island") .. "…")
            or (result.message or "Cannot travel there.")
        feedbackLbl.TextColor3 = result.success
            and Color3.fromRGB(100,255,100) or Color3.fromRGB(255,100,100)
    end
    if result.success then
        task.delay(1.5, function()
            if panel then panel.Visible = false end
        end)
    end
end

-- ─── OPEN/CLOSE MAP ───────────────────────────────────────────────────────────
if panel then
    local closeBtn = panel:FindFirstChild("CloseButton", true)
    if closeBtn then closeBtn.Activated:Connect(function() panel.Visible = false end) end
    panel.Visible = false
end

local hud = playerGui:WaitForChild("HUD", 10)
if hud then
    local mapBtn = hud:FindFirstChild("MapButton", true)
    if mapBtn then
        mapBtn.Activated:Connect(function()
            if panel then
                panel.Visible = not panel.Visible
                if panel.Visible then
                    Remotes.MapRequest:FireServer()
                end
            end
        end)
    end
end
