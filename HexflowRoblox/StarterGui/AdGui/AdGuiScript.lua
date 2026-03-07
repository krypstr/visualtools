--[[
    AdGuiScript.lua — Hexflow (StarterGui/AdGui)
    "Watch Ad" panel. Shows available boosts, daily limit progress,
    and fires AdWatched to the server after simulating an ad completion.
    Psychology: shows cumulative daily reward to motivate watching all 20 ads.
]]

local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")

local player           = Players.LocalPlayer
local playerGui        = player.PlayerGui
local screenGui        = script.Parent

local Remotes

task.spawn(function()
    Remotes = ReplicatedStorage:WaitForChild("Remotes")

    -- Request current ad status on open
    Remotes.AdStatus:Connect(function(data)
        _updatePanel(data)
    end)
    Remotes.AdResult:Connect(function(result)
        _onAdResult(result)
    end)
end)

local panel       = screenGui:FindFirstChild("AdPanel", true)
local isOpen      = false

-- ─── OPEN / CLOSE ──────────────────────────────────────────────────────────────
local function openPanel()
    if not panel then return end
    isOpen = true
    panel.Visible = true
    Remotes.AdStatusRequest:FireServer()
end

local function closePanel()
    isOpen = false
    if panel then panel.Visible = false end
end

-- ─── UPDATE UI ─────────────────────────────────────────────────────────────────
function _updatePanel(data)
    if not panel then return end

    local progressLabel = panel:FindFirstChild("ProgressLabel", true)
    local goldLabel     = panel:FindFirstChild("GoldPerAdLabel", true)
    local mcLabel       = panel:FindFirstChild("MCPerAdLabel", true)
    local totalLabel    = panel:FindFirstChild("TotalTodayLabel", true)
    local progressBar   = panel:FindFirstChild("ProgressBarFill", true)

    if progressLabel then
        progressLabel.Text = data.adsWatchedToday .. " / " .. data.dailyLimit .. " ads watched today"
    end
    if goldLabel then goldLabel.Text = "+" .. data.goldPerAd .. " 🪙 per ad" end
    if mcLabel   then mcLabel.Text   = "+" .. data.mcPerAd .. " 🔮 per ad" end
    if totalLabel then
        local totalGold = data.adsWatchedToday * data.goldPerAd
        totalLabel.Text = "Today's earnings: " .. totalGold .. " 🪙"
    end
    if progressBar then
        progressBar.Size = UDim2.new(data.adsWatchedToday / math.max(1, data.dailyLimit), 0, 1, 0)
    end

    -- Update boost buttons
    local boostTypes = { "GOLD_BOOST", "XP_BOOST", "FISHING_LUCK", "CRAFT_SPEED" }
    local boostLabels = {
        GOLD_BOOST   = "+50% Gold (15 min)",
        XP_BOOST     = "+100% XP (20 min)",
        FISHING_LUCK = "+80% Fishing Luck (10 min)",
        CRAFT_SPEED  = "+100% Craft Speed (10 min)",
    }
    for _, boostType in ipairs(boostTypes) do
        local btn = panel:FindFirstChild(boostType .. "_Btn", true)
        if btn then
            -- Check if boost is already active
            local isActive = false
            local remaining = 0
            for _, boost in ipairs(data.activeBoosts or {}) do
                if boost.type == boostType then
                    isActive  = true
                    remaining = math.ceil(boost.remaining / 60)
                    break
                end
            end
            local lbl = btn:FindFirstChildOfClass("TextLabel")
            if lbl then
                if isActive then
                    lbl.Text = boostLabels[boostType] .. "\n✅ Active (" .. remaining .. " min)"
                elseif data.adsRemaining <= 0 then
                    lbl.Text = boostLabels[boostType] .. "\n(Daily limit reached)"
                else
                    lbl.Text = boostLabels[boostType] .. "\nWatch Ad to Activate"
                end
            end

            -- Wire button click
            if not btn:GetAttribute("Wired") then
                btn:SetAttribute("Wired", true)
                btn.Activated:Connect(function()
                    if data.adsRemaining > 0 and not isActive then
                        -- Simulate ad (Roblox Ad API is called here in a real game)
                        -- In production: use AdService:ShowVideoAd() and wait for completion
                        task.wait(0.5)  -- simulate brief ad
                        Remotes.AdWatched:FireServer(boostType)
                    end
                end)
            end
        end
    end

    -- Plain gold/MC button (no boost)
    local plainBtn = panel:FindFirstChild("WatchForGold_Btn", true)
    if plainBtn and not plainBtn:GetAttribute("Wired") then
        plainBtn:SetAttribute("Wired", true)
        plainBtn.Activated:Connect(function()
            task.wait(0.5)
            Remotes.AdWatched:FireServer(nil)
        end)
    end
end

-- ─── AD RESULT ─────────────────────────────────────────────────────────────────
function _onAdResult(result)
    local feedback = panel and panel:FindFirstChild("FeedbackLabel", true)
    if result.success then
        local msg = "+" .. result.goldEarned .. " 🪙  +" .. result.moonCrystalsEarned .. " 🔮"
        if result.boostApplied then
            msg = msg .. "\nBoost activated! ✅"
        end
        if feedback then feedback.Text = msg end
        -- Re-request status to refresh UI
        Remotes.AdStatusRequest:FireServer()
    else
        if feedback then feedback.Text = result.message or "Ad unavailable." end
    end
end

-- ─── OPEN BUTTON (in HUD) ──────────────────────────────────────────────────────
local hud = playerGui:WaitForChild("HUD", 10)
if hud then
    local adBtn = hud:FindFirstChild("AdButton", true)
    if adBtn then
        adBtn.Activated:Connect(openPanel)
    end
end

-- Close button
if panel then
    local closeBtn = panel:FindFirstChild("CloseButton", true)
    if closeBtn then closeBtn.Activated:Connect(closePanel) end
    panel.Visible = false
end
