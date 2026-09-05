local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Config = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("WorldTravelConfig"))

local WorldTravelService = {}
local pending = {}
local cooldowns = {}

local function notify(player, title, message)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local event = remotes and remotes:FindFirstChild("WorldInteraction")
	if event and player.Parent then
		event:FireClient(player, { kind = "Message", title = title, text = message })
	end
end

local function release(player, state, message)
	if pending[player] ~= state then return end
	pending[player] = nil
	if state.protection then state.protection:Destroy() end
	if player.Parent then
		player:SetAttribute("IWWorldTravelPending", false)
		if message then notify(player, "THRESHOLD UNAVAILABLE", message) end
	end
end

function WorldTravelService.IsPending(player)
	return pending[player] ~= nil
end

function WorldTravelService.CanUsePrompt(player, prompt)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 or not prompt.Enabled then return false end
	local host = prompt.Parent
	local position = host and (host:IsA("Attachment") and host.WorldPosition
		or host:IsA("BasePart") and host.Position)
	return typeof(position) == "Vector3" and (root.Position - position).Magnitude <= prompt.MaxActivationDistance + 3
end

function WorldTravelService.Travel(player, destinationKey, saveBeforeTravel)
	local destination = Config[destinationKey]
	if type(destination) ~= "table" or destination.placeId == game.PlaceId then return false end
	if pending[player] or os.clock() < (cooldowns[player] or 0) then return false end
	cooldowns[player] = os.clock() + 3
	if RunService:IsStudio() then
		notify(player, "WORLD TRAVEL READY", "This gate leads to " .. destination.name
			.. ". Test the published game in Roblox Player to travel between places.")
		return false
	end
	if game.GameId ~= Config.UniverseId then
		notify(player, "THRESHOLD UNAVAILABLE", "This place is not in the Infinite Worlds experience.")
		return false
	end

	local state = { destination = destination.placeId, requestId = HttpService:GenerateGUID(false) }
	pending[player] = state
	player:SetAttribute("IWWorldTravelPending", true)
	local protection = Instance.new("ForceField")
	protection.Name = "WorldTravelProtection"
	protection.Visible = false
	protection.Parent = player.Character
	state.protection = protection
	notify(player, "OPENING THE THRESHOLD", "Saving your journey...")
	local ok, saved = pcall(saveBeforeTravel)
	if not ok or saved ~= true then
		if not ok then warn("[WorldTravel] Save failed: " .. tostring(saved)) end
		release(player, state, "Your progress could not be saved. Stay here and try the gate again.")
		return false
	end
	if not player.Parent then release(player, state); return false end

	local options = Instance.new("TeleportOptions")
	-- Inventory and progression stay in DataStore, never in client-readable teleport data.
	options:SetTeleportData({ sourcePlaceId = game.PlaceId, destination = destinationKey, arrival = "Hub", requestId = state.requestId })
	state.options = options
	notify(player, "CROSSING THE THRESHOLD", "Travelling to " .. destination.name .. "...")
	local teleported, failure = pcall(function()
		TeleportService:TeleportAsync(destination.placeId, { player }, options)
	end)
	if not teleported then
		warn("[WorldTravel] Teleport failed: " .. tostring(failure))
		release(player, state, "The next world could not be reached. Your progress is saved; try the gate again.")
		return false
	end
	-- Keep the saved source session read-only until the player leaves or Roblox reports failure.
	return true
end

TeleportService.TeleportInitFailed:Connect(function(player, _, message, placeId, options)
	local state = pending[player]
	if not state or state.destination ~= placeId or not options then return end
	local data = options:GetTeleportData()
	if type(data) ~= "table" or data.requestId ~= state.requestId then return end
	warn("[WorldTravel] Teleport initialization failed: " .. tostring(message))
	release(player, state, "The next world could not be reached. Your progress is saved; try the gate again.")
end)

Players.PlayerRemoving:Connect(function(player)
	local state = pending[player]
	if state and state.protection then state.protection:Destroy() end
	-- Defer cleanup so the owning save service can detect the completed handoff on PlayerRemoving.
	task.defer(function()
		pending[player] = nil
		cooldowns[player] = nil
	end)
end)

return WorldTravelService
