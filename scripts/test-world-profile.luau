-- Supply a loader that evaluates PlayerDataStore against the supplied service doubles.
return function(loadStore)
	local function copy(value)
		if type(value) ~= "table" then return value end
		local result = {}
		for key, child in pairs(value) do result[key] = copy(child) end
		return result
	end
	local profile = {
		inventory = { void_needle = 2, riftwing_crest = 1, warden_bough = 1 },
		equipment = { Weapon = "warden_bough", Relic = "riftwing_crest" },
		energy = 125, luck = 17, worldFragments = 8,
		upgrades = { warden_bough = 2 }, fusions = { void_needle = 1 },
		world1 = { bossDefeated = true, tutorialStage = 13, tutorialVersion = 4, camps = { Mossbound = true } },
	}
	local writes = 0
	local failLoad = false
	local backend = {
		GetAsync = function(_, key)
			assert(key == "Player_42")
			if failLoad then error("Expected read failure") end
			return copy(profile)
		end,
		UpdateAsync = function(_, key, transform)
			assert(key == "Player_42")
			writes += 1
			profile = transform(copy(profile))
			return copy(profile)
		end,
	}
	local services = {
		DataStoreService = { GetDataStore = function(_, name)
			assert(name == "InfiniteWorldsRNG_PlayerData_v2")
			return backend
		end },
		RunService = { IsStudio = function() return false end },
		ReplicatedStorage = { WaitForChild = function(self) return self end },
	}
	local fakeGame = { GetService = function(_, name) return assert(services[name]) end }
	local function newSession()
		return loadStore(fakeGame, function() return { Default = function() return {} end } end)
	end
	local results = {}
	local world2 = newSession()
	local arrived, loaded = world2.Load(42)
	assert(loaded and arrived.world1.bossDefeated and arrived.inventory.void_needle == 2)
	table.insert(results, "World II loads World I earned inventory and completion")
	local world2Snapshot = copy(arrived)
	world2Snapshot.world1 = nil
	world2Snapshot.world2 = { camps = { Frostpine = true }, bossDefeated = false, tutorialStage = 13 }
	world2Snapshot.energy = 175
	world2Snapshot.inventory.crystal_fang = 1
	assert(world2.Save(42, world2Snapshot))
	assert(profile.world1.bossDefeated and profile.world1.tutorialStage == 13)
	table.insert(results, "World II saves leave World I progress unchanged")
	local world1 = newSession()
	local returned, returnLoaded = world1.Load(42)
	assert(returnLoaded and returned.world2.camps.Frostpine and returned.energy == 175)
	assert(returned.inventory.void_needle == 2 and returned.inventory.crystal_fang == 1)
	assert(returned.equipment.Relic == "riftwing_crest" and returned.upgrades.warden_bough == 2)
	assert(returned.fusions.void_needle == 1 and returned.luck == 17 and returned.worldFragments == 8)
	table.insert(results, "Return trip retains equipment, counts, stats, upgrades, and fusion")
	returned.world2 = nil
	returned.energy = 180
	assert(world1.Save(42, returned))
	assert(profile.world2.camps.Frostpine and profile.energy == 180)
	table.insert(results, "World I saves leave World II progress unchanged")
	local failed = newSession()
	failLoad = true
	local _, success = failed.Load(42)
	assert(not success)
	local before = writes
	assert(not failed.Save(42, { inventory = {}, energy = 0 }))
	assert(writes == before and profile.energy == 180)
	table.insert(results, "Failed load cannot erase the shared profile")
	return results
end
