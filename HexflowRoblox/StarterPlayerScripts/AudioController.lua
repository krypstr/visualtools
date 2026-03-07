--[[
    AudioController.lua — Hexflow (Client)
    Dynamic music and ambient SFX manager.
    Crossfades between island themes, plays event stings,
    and manages ambient sounds (ocean, wind, fire crackle).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService      = game:GetService("TweenService")
local SoundService      = game:GetService("SoundService")
local Players           = game:GetService("Players")

local player            = Players.LocalPlayer

local AudioController   = {}

-- ─── SOUND IDs (replace with real Roblox asset IDs) ──────────────────────────
local MUSIC_TRACKS = {
    starter_isle      = "rbxassetid://00000001",
    coral_reef        = "rbxassetid://00000002",
    whispering_mangrove = "rbxassetid://00000003",
    storm_reaches     = "rbxassetid://00000004",
    sunken_temple     = "rbxassetid://00000005",
    ember_peak        = "rbxassetid://00000006",
    crystal_caverns   = "rbxassetid://00000007",
    obsidian_shore    = "rbxassetid://00000008",
    void_rift         = "rbxassetid://00000009",
    celestial_archive = "rbxassetid://00000010",
    astral_plane      = "rbxassetid://00000011",
    ocean             = "rbxassetid://00000020",
}

local SFX = {
    level_up          = "rbxassetid://00000100",
    fish_caught       = "rbxassetid://00000101",
    herb_collect      = "rbxassetid://00000102",
    craft_complete    = "rbxassetid://00000103",
    boss_spawn        = "rbxassetid://00000104",
    world_boss        = "rbxassetid://00000105",
    quest_complete    = "rbxassetid://00000106",
    blood_moon        = "rbxassetid://00000107",
    mythical_catch    = "rbxassetid://00000108",
    purchase          = "rbxassetid://00000109",
    spell_cast        = "rbxassetid://00000110",
}

-- Current music Sound instance
local currentMusic  = nil
local FADE_TIME     = 1.5   -- seconds

-- ─── PLAY MUSIC ───────────────────────────────────────────────────────────────
function AudioController.PlayMusic(islandId)
    local trackId = MUSIC_TRACKS[islandId] or MUSIC_TRACKS.ocean
    if currentMusic and currentMusic.SoundId == trackId then return end

    -- Fade out current
    if currentMusic then
        local fadeOut = TweenService:Create(currentMusic, TweenInfo.new(FADE_TIME), { Volume = 0 })
        fadeOut:Play()
        local old = currentMusic
        task.delay(FADE_TIME, function() old:Stop() old:Destroy() end)
    end

    -- Create new music
    local sound        = Instance.new("Sound")
    sound.SoundId      = trackId
    sound.Volume       = 0
    sound.Looped       = true
    sound.Parent       = SoundService
    sound:Play()

    TweenService:Create(sound, TweenInfo.new(FADE_TIME), { Volume = 0.5 }):Play()
    currentMusic = sound
end

-- ─── PLAY SFX ─────────────────────────────────────────────────────────────────
function AudioController.PlaySFX(sfxName)
    local id = SFX[sfxName]
    if not id then return end

    local sound    = Instance.new("Sound")
    sound.SoundId  = id
    sound.Volume   = 0.8
    sound.Parent   = SoundService
    sound:Play()
    sound.Ended:Connect(function() sound:Destroy() end)
end

-- ─── LISTEN TO REMOTES ────────────────────────────────────────────────────────
local function setupListeners()
    local Remotes = ReplicatedStorage:WaitForChild("Remotes")

    -- Island travel: switch music
    Remotes.TravelResult:Connect(function(result)
        if result.success and result.islandId then
            AudioController.PlayMusic(result.islandId)
        end
    end)

    -- XP: level-up chime
    Remotes.XPUpdate:Connect(function(data)
        if data.levelsGained and data.levelsGained > 0 then
            AudioController.PlaySFX("level_up")
        end
    end)

    -- Fishing results
    Remotes.FishingResult:Connect(function(result)
        if result.success then
            if result.fish and result.fish.rarity == "Mythical" then
                AudioController.PlaySFX("mythical_catch")
            else
                AudioController.PlaySFX("fish_caught")
            end
        end
    end)

    -- Herb collect
    Remotes.HerbCollectResult:Connect(function(result)
        if result.success then AudioController.PlaySFX("herb_collect") end
    end)

    -- Craft complete
    Remotes.CraftResult:Connect(function(result)
        if result.success then AudioController.PlaySFX("craft_complete") end
    end)

    -- Quest complete
    Remotes.QuestComplete:Connect(function()
        AudioController.PlaySFX("quest_complete")
    end)

    -- World events
    Remotes.EventStarted:Connect(function(data)
        if data.type == "BLOOD_MOON" then
            AudioController.PlaySFX("blood_moon")
        elseif data.type == "WORLD_BOSS" or data.type == "ROAMING_BOSS" then
            AudioController.PlaySFX("boss_spawn")
        end
    end)

    -- Shop purchase
    Remotes.BuyResult:Connect(function(result)
        if result.success then AudioController.PlaySFX("purchase") end
    end)
end

task.spawn(function()
    task.wait(1)
    setupListeners()
    AudioController.PlayMusic("starter_isle")  -- default start
end)

return AudioController
