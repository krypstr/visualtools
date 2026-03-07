--[[
    TournamentGuiScript.lua — Hexflow (StarterGui/TournamentGui)
    Tournament registration, live bracket view, and match results.
    Shows bet sizing with min/max validation.
    Gold never goes negative — validated server-side.
]]

local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local GameConfig       = require(ReplicatedStorage.Modules.GameConfig)

local player           = Players.LocalPlayer
local playerGui        = player.PlayerGui
local screenGui        = script.Parent

local Remotes

task.spawn(function()
    Remotes = ReplicatedStorage:WaitForChild("Remotes")

    Remotes.TournamentOpen:Connect(function(data)
        _onTournamentOpen(data)
    end)
    Remotes.TournamentResult:Connect(function(result)
        _onRegisterResult(result)
    end)
    Remotes.MatchStart:Connect(function(data)
        _onMatchStart(data)
    end)
    Remotes.MatchEnd:Connect(function(result)
        _onMatchEnd(result)
    end)
end)

local panel       = screenGui:FindFirstChild("TournamentPanel", true)
local regFrame    = panel and panel:FindFirstChild("RegistrationFrame", true)
local matchFrame  = panel and panel:FindFirstChild("MatchFrame", true)
local betInput    = regFrame and regFrame:FindFirstChild("BetInput", true)
local registerBtn = regFrame and regFrame:FindFirstChild("RegisterButton", true)
local feedbackLbl = panel and panel:FindFirstChild("FeedbackLabel", true)
local timerLabel  = panel and panel:FindFirstChild("TimerLabel", true)

-- ─── TOURNAMENT OPEN ──────────────────────────────────────────────────────────
function _onTournamentOpen(data)
    if not panel then return end
    panel.Visible = true
    if regFrame  then regFrame.Visible  = true end
    if matchFrame then matchFrame.Visible = false end

    if feedbackLbl then
        feedbackLbl.Text = "Tournament open! Register to compete.\nBet: "
            .. GameConfig.TOURNAMENT_MIN_BET .. " – " .. GameConfig.TOURNAMENT_MAX_BET .. " gold."
        feedbackLbl.TextColor3 = Color3.fromRGB(255, 230, 100)
    end

    -- Countdown timer
    local countdown = data.registrationTime or 60
    task.spawn(function()
        while countdown > 0 do
            if timerLabel then timerLabel.Text = "⏱ " .. countdown .. "s" end
            task.wait(1)
            countdown = countdown - 1
        end
        if timerLabel then timerLabel.Text = "Closed!" end
    end)
end

-- ─── REGISTER BUTTON ──────────────────────────────────────────────────────────
if registerBtn then
    registerBtn.Activated:Connect(function()
        local betText = betInput and betInput.Text or ""
        local bet     = tonumber(betText) or GameConfig.TOURNAMENT_MIN_BET

        if bet < GameConfig.TOURNAMENT_MIN_BET then
            if feedbackLbl then feedbackLbl.Text = "Min bet: " .. GameConfig.TOURNAMENT_MIN_BET .. " gold." end
            return
        end
        if bet > GameConfig.TOURNAMENT_MAX_BET then
            if feedbackLbl then feedbackLbl.Text = "Max bet: " .. GameConfig.TOURNAMENT_MAX_BET .. " gold." end
            return
        end

        Remotes.TournamentRegister:FireServer(bet)
    end)
end

function _onRegisterResult(result)
    if feedbackLbl then
        feedbackLbl.Text = result.message or ""
        feedbackLbl.TextColor3 = result.success
            and Color3.fromRGB(100,255,100) or Color3.fromRGB(255,100,100)
    end
    if result.success and result.registered then
        if registerBtn then registerBtn.Active = false registerBtn.Text = "✅ Registered" end
    end
end

-- ─── MATCH START ──────────────────────────────────────────────────────────────
function _onMatchStart(data)
    if regFrame  then regFrame.Visible  = false end
    if matchFrame then matchFrame.Visible = true end

    local oppLabel = matchFrame and matchFrame:FindFirstChild("OpponentLabel", true)
    local betLabel = matchFrame and matchFrame:FindFirstChild("BetLabel", true)

    if oppLabel then oppLabel.Text = "vs. " .. data.opponent end
    if betLabel then betLabel.Text = "Bet: 🪙 " .. data.bet .. "  |  Win: 🪙 " .. math.floor(data.bet * 1.8) end

    if feedbackLbl then
        feedbackLbl.Text = "Match started! Use your spells to win!"
        feedbackLbl.TextColor3 = Color3.fromRGB(255, 200, 50)
    end
end

-- ─── MATCH END ────────────────────────────────────────────────────────────────
function _onMatchEnd(result)
    if matchFrame then matchFrame.Visible = false end

    if feedbackLbl then
        if result.won then
            feedbackLbl.Text = "🏆 You WON! +" .. result.prize .. " 🪙\n+" .. result.xpEarned .. " XP"
            feedbackLbl.TextColor3 = Color3.fromRGB(100, 255, 100)
        else
            feedbackLbl.Text = "You lost. Better luck next time!\n+" .. result.xpEarned .. " XP"
            feedbackLbl.TextColor3 = Color3.fromRGB(200, 100, 100)
        end
    end

    task.delay(5, function()
        if panel then panel.Visible = false end
    end)
end

-- ─── CLOSE ────────────────────────────────────────────────────────────────────
if panel then
    local closeBtn = panel:FindFirstChild("CloseButton", true)
    if closeBtn then closeBtn.Activated:Connect(function() panel.Visible = false end) end
    panel.Visible = false
end
