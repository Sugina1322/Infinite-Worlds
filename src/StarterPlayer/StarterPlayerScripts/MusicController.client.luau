local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local SFXLibrary = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("SFXLibrary"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local clientSignals = ReplicatedStorage:WaitForChild("ClientSignals")
local WorldProgressUpdated = remotes:WaitForChild("WorldProgressUpdated")
local WorldInteraction = remotes:WaitForChild("WorldInteraction")
local LootDropped = remotes:WaitForChild("LootDropped")
local PlaySFX = clientSignals:WaitForChild("PlaySFX")

local DEFAULT_MASTER_VOLUME = 0.8
local DEFAULT_MUSIC_VOLUME = 0.7
local CROSSFADE_DURATION = 1.8

local function getOrCreateMusicGroup()
	local current = SoundService:FindFirstChild(SFXLibrary.MusicGroupName)
	if current and current:IsA("SoundGroup") then
		return current
	end

	local group = Instance.new("SoundGroup")
	group.Name = SFXLibrary.MusicGroupName
	group.Parent = SoundService
	return group
end

local musicGroup = getOrCreateMusicGroup()

local function syncSettingsVolume()
	local master = tonumber(player:GetAttribute("IWSettingMasterVolume")) or DEFAULT_MASTER_VOLUME
	local music = tonumber(player:GetAttribute("IWSettingMusicVolume")) or DEFAULT_MUSIC_VOLUME
	musicGroup.Volume = math.clamp(master, 0, 1) * math.clamp(music, 0, 1)
end

player:GetAttributeChangedSignal("IWSettingMasterVolume"):Connect(syncSettingsVolume)
player:GetAttributeChangedSignal("IWSettingMusicVolume"):Connect(syncSettingsVolume)
syncSettingsVolume()

local function createLoop(name, definition)
	local sound = Instance.new("Sound")
	sound.Name = "IW_Music_" .. name
	sound.SoundId = definition.soundId
	sound.Volume = 0
	sound.Looped = true
	sound.SoundGroup = musicGroup
	sound:SetAttribute("IWAudioCategory", "Music")
	sound:SetAttribute("IWAudioSource", definition.source)
	sound:SetAttribute("IWAudioCreator", definition.creator)
	sound.Parent = SoundService
	return sound
end

local tracks = {}
local preloadList = {}
for name, definition in pairs(SFXLibrary.MusicTracks) do
	local sound = createLoop(name, definition)
	tracks[name] = sound
	table.insert(preloadList, sound)
end

local ambienceDefinition = SFXLibrary.WorldAmbience
local ambience = createLoop("ForestAmbience", ambienceDefinition)
ambience:SetAttribute("IWAudioCategory", "Ambient")
table.insert(preloadList, ambience)

task.spawn(function()
	local ok, message = pcall(function()
		ContentProvider:PreloadAsync(preloadList)
	end)
	if not ok then
		warn("[MusicController] Audio preload failed: " .. tostring(message))
	end
end)

local fades = setmetatable({}, { __mode = "k" })
local currentState = nil
local bossActive = false
local transientDuck = 1
local transientDuckSerial = 0

local function fadeSound(sound, targetVolume, duration, stopWhenSilent)
	targetVolume = math.max(0, targetVolume)
	if targetVolume > 0 and not sound.Playing then
		sound:Play()
	end

	if duration <= 0 then
		sound.Volume = targetVolume
		if stopWhenSilent and targetVolume <= 0 then
			sound:Stop()
		end
		fades[sound] = nil
		return
	end

	fades[sound] = {
		startVolume = sound.Volume,
		targetVolume = targetVolume,
		duration = duration,
		elapsed = 0,
		stopWhenSilent = stopWhenSilent,
	}
end

RunService.Heartbeat:Connect(function(deltaTime)
	for sound, fade in pairs(fades) do
		if not sound.Parent then
			fades[sound] = nil
			continue
		end
		fade.elapsed += deltaTime
		local alpha = math.clamp(fade.elapsed / math.max(fade.duration, 0.001), 0, 1)
		local eased = 1 - (1 - alpha) * (1 - alpha)
		sound.Volume = fade.startVolume + (fade.targetVolume - fade.startVolume) * eased
		if alpha >= 1 then
			sound.Volume = fade.targetVolume
			fades[sound] = nil
			if fade.stopWhenSilent and fade.targetVolume <= 0 and sound.Playing then
				sound:Stop()
			end
		end
	end
end)

local function desiredState()
	if player:GetAttribute("IWGameplayStarted") ~= true then
		return "MainMenu"
	end
	return bossActive and "Boss" or "World1"
end

local function duckMultiplier()
	local cutsceneDuck = player:GetAttribute("IWTutorialCutsceneActive") == true and 0.42 or 1
	return math.min(cutsceneDuck, transientDuck)
end

local function ambienceVolumeForState(state)
	if state == "MainMenu" then
		return ambienceDefinition.menuVolume or 0.03
	elseif state == "Boss" then
		return ambienceDefinition.bossVolume or 0.04
	end
	return ambienceDefinition.worldVolume or 0.1
end

local function refreshMix(duration)
	local multiplier = duckMultiplier()
	for name, sound in pairs(tracks) do
		local definition = SFXLibrary.MusicTracks[name]
		local isCurrent = name == currentState
		fadeSound(
			sound,
			isCurrent and (definition.volume or 0.3) * multiplier or 0,
			duration,
			not isCurrent
		)
	end
	fadeSound(ambience, ambienceVolumeForState(currentState) * multiplier, duration, false)
end

local function updateState(force)
	local nextState = desiredState()
	if not force and nextState == currentState then
		refreshMix(0.35)
		return
	end
	currentState = nextState
	player:SetAttribute("IWAudioMusicState", currentState)
	refreshMix(force and 0 or CROSSFADE_DURATION)
end

local function duckBriefly(amount, holdDuration)
	transientDuckSerial += 1
	local serial = transientDuckSerial
	transientDuck = math.clamp(amount, 0.2, 1)
	refreshMix(0.16)
	task.delay(holdDuration, function()
		if transientDuckSerial ~= serial then return end
		transientDuck = 1
		refreshMix(0.72)
	end)
end

player:GetAttributeChangedSignal("IWGameplayStarted"):Connect(function()
	updateState(false)
end)
player:GetAttributeChangedSignal("IWTutorialCutsceneActive"):Connect(function()
	refreshMix(0.35)
end)

WorldProgressUpdated.OnClientEvent:Connect(function(snapshot)
	if type(snapshot) ~= "table" then return end
	bossActive = snapshot.bossActive == true
	updateState(false)
end)

WorldInteraction.OnClientEvent:Connect(function(payload)
	if type(payload) ~= "table" or payload.kind ~= "Milestone" then return end
	local title = string.upper(tostring(payload.title or ""))
	if string.find(title, "WARDEN AWAKENS", 1, true) then
		duckBriefly(0.34, 2.2)
	elseif string.find(title, "WARDEN FALLEN", 1, true) then
		duckBriefly(0.3, 2.4)
	elseif string.find(title, "CAMP BROKEN", 1, true) then
		duckBriefly(0.58, 1.15)
	else
		duckBriefly(0.65, 0.9)
	end
end)

LootDropped.OnClientEvent:Connect(function(drop)
	if type(drop) ~= "table" then return end
	local rarity = tostring(drop.rarity or "Common")
	if rarity == "Epic" or rarity == "Legendary" or rarity == "Mythic" or rarity == "Secret" then
		duckBriefly(rarity == "Epic" and 0.7 or 0.52, 0.85)
	end
end)

local majorCueDucks = {
	VoidAwakenBurst = { 0.35, 1.5 },
	RiftAwakenBurst = { 0.38, 1.45 },
	ForgeSuccess = { 0.68, 0.85 },
	PortalComplete = { 0.45, 1.4 },
}
PlaySFX.Event:Connect(function(eventName)
	local duck = majorCueDucks[eventName]
	if duck then
		duckBriefly(duck[1], duck[2])
	end
end)

updateState(true)
task.delay(0.6, function()
	WorldProgressUpdated:FireServer("Request")
end)
