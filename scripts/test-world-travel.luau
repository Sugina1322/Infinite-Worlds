-- Run with a loader that evaluates WorldTravelService against the supplied service doubles.
return function(loadService)
	local results = {}
	local characters = {}
	local function fixture(studio, failTeleport)
		local callbacks = {}
		local log = {}
		local config = {
			UniverseId = 10463273742,
			World1 = { placeId = 96282570062874, name = "World I" },
			World2 = { placeId = 119175518903136, name = "World II" },
		}
		local remote = { FireClient = function() end }
		local remotes = { FindFirstChild = function() return remote end }
		local modules = { WaitForChild = function() return config end }
		local services = {
			Players = { PlayerRemoving = { Connect = function(_, callback) callbacks.removing = callback end } },
			RunService = { IsStudio = function() return studio end },
			ReplicatedStorage = {
				WaitForChild = function() return modules end,
				FindFirstChild = function() return remotes end,
			},
			HttpService = game:GetService("HttpService"),
			TeleportService = {
				TeleportInitFailed = { Connect = function(_, callback) callbacks.failed = callback end },
				TeleportAsync = function(_, placeId, players, options)
					table.insert(log, { kind = "teleport", placeId = placeId, player = players[1], options = options })
					if failTeleport then error("Expected teleport failure") end
				end,
			},
		}
		local fakeGame = { GameId = config.UniverseId, PlaceId = config.World1.placeId }
		function fakeGame:GetService(name) return assert(services[name], name) end
		local character = Instance.new("Model")
		table.insert(characters, character)
		local root = Instance.new("Part", character)
		root.Name = "HumanoidRootPart"
		root.Anchored = true
		local humanoid = Instance.new("Humanoid", character)
		local attributes = {}
		local player = { Parent = services.Players, Character = character }
		function player:SetAttribute(key, value) attributes[key] = value end
		local service = loadService(fakeGame, function() return config end)
		local function save()
			table.insert(log, { kind = "save" })
			return true
		end
		return service, player, callbacks, log, save, fakeGame, attributes, root, humanoid
	end
	local function test(name, callback)
		callback()
		table.insert(results, name)
	end
	local ok, failure = pcall(function()
		test("Studio does not save, consume loans, or teleport", function()
			local service, player, _, log, save = fixture(true)
			assert(not service.Travel(player, "World2", save))
			assert(#log == 0 and not service.IsPending(player))
		end)
		test("Rejects unknown and current-place destinations", function()
			local service, player, _, log, save = fixture(false)
			assert(not service.Travel(player, "Unknown", save))
			assert(not service.Travel(player, "World1", save))
			assert(#log == 0)
		end)
		test("Rejects a different experience", function()
			local service, player, _, log, save, fakeGame = fixture(false)
			fakeGame.GameId = 1
			assert(not service.Travel(player, "World2", save) and #log == 0)
		end)
		test("Failed save releases player without teleporting", function()
			local service, player, _, log, _, _, attributes = fixture(false)
			assert(not service.Travel(player, "World2", function() return false end))
			assert(#log == 0 and not service.IsPending(player))
			assert(attributes.IWWorldTravelPending == false)
			assert(not player.Character:FindFirstChild("WorldTravelProtection"))
		end)
		test("Thrown save error releases player", function()
			local service, player = fixture(false)
			assert(not service.Travel(player, "World2", function() error("Expected save failure") end))
			assert(not service.IsPending(player))
		end)
		test("Saves before teleport and blocks duplicate handoffs", function()
			local service, player, _, log, save = fixture(false)
			assert(service.Travel(player, "World2", save))
			assert(log[1].kind == "save" and log[2].kind == "teleport")
			assert(log[2].placeId == 119175518903136 and log[2].player == player)
			local data = log[2].options:GetTeleportData()
			assert(data.arrival == "Hub" and data.inventory == nil and data.energy == nil)
			assert(service.IsPending(player))
			assert(not service.Travel(player, "World2", save) and #log == 2)
		end)
		test("Immediate teleport failure unlocks the saved source session", function()
			local service, player, _, log, save = fixture(false, true)
			assert(not service.Travel(player, "World2", save))
			assert(#log == 2 and not service.IsPending(player))
		end)
		test("World II returns to World I after saving", function()
			local service, player, _, log, save, fakeGame = fixture(false)
			fakeGame.PlaceId = 119175518903136
			assert(service.Travel(player, "World1", save))
			assert(log[1].kind == "save" and log[2].placeId == 96282570062874)
			assert(log[2].options:GetTeleportData().destination == "World1")
		end)
		test("Asynchronous failure matches cloned options and ignores stale requests", function()
			local service, player, callbacks, log, save = fixture(false)
			assert(service.Travel(player, "World2", save))
			local options = Instance.new("TeleportOptions")
			options:SetTeleportData({ requestId = "old-request" })
			callbacks.failed(player, nil, "old", 119175518903136, options)
			assert(service.IsPending(player))
			options:SetTeleportData(log[2].options:GetTeleportData())
			callbacks.failed(player, nil, "Expected async failure", 119175518903136, options)
			assert(not service.IsPending(player))
			options:Destroy()
		end)
		test("Prompt validates distance, enabled state, and a living character", function()
			local service, player, _, _, _, _, _, root, humanoid = fixture(false)
			local prompt = Instance.new("ProximityPrompt", root)
			assert(service.CanUsePrompt(player, prompt))
			prompt.Enabled = false
			assert(not service.CanUsePrompt(player, prompt))
			prompt.Enabled = true
			local distant = Instance.new("Part", player.Character)
			distant.Position = Vector3.new(1000, 0, 0)
			prompt.Parent = distant
			assert(not service.CanUsePrompt(player, prompt))
			prompt.Parent = root
			humanoid.Health = 0
			assert(not service.CanUsePrompt(player, prompt))
		end)
	end)
	for _, character in characters do character:Destroy() end
	assert(ok, failure)
	return results
end
