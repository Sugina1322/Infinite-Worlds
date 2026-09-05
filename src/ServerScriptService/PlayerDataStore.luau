local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SettingsConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("SettingsConfig"))

local PlayerDataStore = {}
local STORE_NAME = "InfiniteWorldsRNG_PlayerData_v2"
local STORE_VERSION = 7
-- Keep ordinary Studio acceptance tests isolated from production data and API-access noise.
-- Set this to true only for a deliberate persistence test with Studio API access enabled.
local STUDIO_DATASTORE_ENABLED = false
local store = DataStoreService:GetDataStore(STORE_NAME)
local memoryFallback = {}
local loadedSafely = {}
local warnedUnavailable = false
local announcedStudioFallback = false

local function deepCopy(value)
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, child in pairs(value) do
		copy[deepCopy(key)] = deepCopy(child)
	end
	return copy
end

local function defaultData()
	return {
		version = STORE_VERSION,
		inventory = {},
		upgrades = {},
		fusions = {},
		equipment = { Weapon = "", Relic = "" },
		energy = 0,
		luck = 5,
		worldFragments = 0,
		tutorialDiscoveries = {},
		settings = SettingsConfig.Default(),
		world1 = {
			camps = {},
			bossDefeated = false,
			tutorialVersion = 4,
			tutorialStage = 1,
		},
	}
end

local function keyFor(userId)
	return "Player_" .. tostring(userId)
end

local function attempts()
	return RunService:IsStudio() and 1 or 3
end

local function warnUnavailable(message)
	if warnedUnavailable then return end
	warnedUnavailable = true
	warn("[PlayerDataStore] Persistent storage unavailable; this server will use a session fallback. " .. tostring(message))
end

local function useStudioFallback()
	return RunService:IsStudio() and not STUDIO_DATASTORE_ENABLED
end

local function announceStudioFallback()
	if announcedStudioFallback then return end
	announcedStudioFallback = true
	print("[PlayerDataStore] Studio playtest is using session-only data.")
end

function PlayerDataStore.Load(userId)
	local key = keyFor(userId)
	loadedSafely[key] = false
	if useStudioFallback() then
		announceStudioFallback()
		local data = memoryFallback[key] or defaultData()
		memoryFallback[key] = deepCopy(data)
		return deepCopy(data), false
	end

	local lastError
	for attempt = 1, attempts() do
		local ok, result = pcall(function()
			return store:GetAsync(key)
		end)
		if ok then
			loadedSafely[key] = true
			if type(result) == "table" then
				memoryFallback[key] = deepCopy(result)
				return result, true
			end
			local fresh = defaultData()
			memoryFallback[key] = deepCopy(fresh)
			return fresh, true
		end
		lastError = result
		if attempt < attempts() then
			task.wait(attempt * 0.75)
		end
	end

	warnUnavailable(lastError)
	return deepCopy(memoryFallback[key] or defaultData()), false
end

function PlayerDataStore.Save(userId, data)
	local key = keyFor(userId)
	local payload = deepCopy(data)
	payload.version = STORE_VERSION
	memoryFallback[key] = deepCopy(payload)
	if useStudioFallback() then
		return false
	end
	-- A failed load must never replace an existing cross-world profile with defaults.
	if not loadedSafely[key] then return false end

	local lastError
	for attempt = 1, attempts() do
		local ok, result = pcall(function()
			return store:UpdateAsync(key, function(previous)
				-- World I does not own other worlds' progress fields.
				local merged = type(previous) == "table" and deepCopy(previous) or {}
				for field, value in pairs(payload) do merged[field] = value end
				return merged
			end)
		end)
		if ok then
			return true
		end
		lastError = result
		if attempt < attempts() then
			task.wait(attempt * 0.75)
		end
	end

	warnUnavailable(lastError)
	return false
end

function PlayerDataStore.Default()
	return defaultData()
end

return PlayerDataStore
