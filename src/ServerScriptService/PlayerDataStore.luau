local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SettingsConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("SettingsConfig"))

local PlayerDataStore = {}
local STORE_NAME = "InfiniteWorldsRNG_PlayerData_v2"
local STORE_VERSION = 7
local store = DataStoreService:GetDataStore(STORE_NAME)
local memoryFallback = {}
local warnedUnavailable = false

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

function PlayerDataStore.Load(userId)
	local key = keyFor(userId)
	local lastError
	for attempt = 1, attempts() do
		local ok, result = pcall(function()
			return store:GetAsync(key)
		end)
		if ok then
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

	local lastError
	for attempt = 1, attempts() do
		local ok, result = pcall(function()
			return store:UpdateAsync(key, function()
				return payload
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
