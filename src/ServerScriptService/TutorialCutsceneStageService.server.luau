local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local StageAction = Remotes:FindFirstChild("TutorialCutsceneStage")
if StageAction and not StageAction:IsA("RemoteFunction") then
	error("ReplicatedStorage.Remotes.TutorialCutsceneStage must be a RemoteFunction")
end
if not StageAction then
	StageAction = Instance.new("RemoteFunction")
	StageAction.Name = "TutorialCutsceneStage"
	StageAction.Parent = Remotes
end

local CUTSCENES = {
	void_needle_awaken = {
		itemId = "void_needle",
		equippedAttribute = "EquippedWeaponId",
	},
	riftwing_crest_awaken = {
		itemId = "riftwing_crest",
		equippedAttribute = "EquippedRelicId",
	},
}

local ENTER_COOLDOWN = 1
local MAX_STAGE_DURATION = 12
local activeStages = {}
local lastEnterAt = {}
local characterRemovingConnections = {}

local function setStageAttributes(player, cutsceneId)
	player:SetAttribute("TutorialCutsceneStaged", cutsceneId ~= nil)
	player:SetAttribute("TutorialCutsceneStageId", cutsceneId)
end

local function returnToOrigin(player, expectedState)
	local state = activeStages[player]
	if not state or (expectedState and state ~= expectedState) then
		return false
	end
	activeStages[player] = nil
	setStageAttributes(player, nil)

	local character = state.character
	local rootPart = state.rootPart
	if player.Character == character and character.Parent and rootPart.Parent then
		rootPart.Anchored = true
		character:PivotTo(state.origin)
		rootPart.AssemblyLinearVelocity = Vector3.zero
		rootPart.AssemblyAngularVelocity = Vector3.zero
		rootPart.Anchored = state.wasAnchored
		return true
	end
	return false
end

local function stagePositionFor(player, origin)
	local lane = player.UserId % 9 - 4
	local row = math.floor(player.UserId / 9) % 5 - 2
	return Vector3.new(
		origin.Position.X + lane * 120,
		math.max(origin.Position.Y + 850, 900),
		origin.Position.Z + row * 120
	)
end

local function enterStage(player, cutsceneId, itemId)
	local config = CUTSCENES[cutsceneId]
	if not config or config.itemId ~= itemId then
		return { ok = false, message = "Unknown tutorial cutscene." }
	end
	if activeStages[player] then
		return { ok = false, message = "A tutorial cutscene is already staged." }
	end

	local now = os.clock()
	if lastEnterAt[player] and now - lastEnterAt[player] < ENTER_COOLDOWN then
		return { ok = false, message = "Cutscene staging is cooling down." }
	end
	lastEnterAt[player] = now

	local readyId = player:GetAttribute("TutorialCutsceneReadyId")
	local readyUntil = player:GetAttribute("TutorialCutsceneReadyUntil")
	if readyId ~= cutsceneId
		or typeof(readyUntil) ~= "number"
		or Workspace:GetServerTimeNow() > readyUntil
	then
		return { ok = false, message = "Cutscene staging was not authorized." }
	end
	if player:GetAttribute(config.equippedAttribute) ~= itemId then
		return { ok = false, message = "The required tutorial item is not equipped." }
	end

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not humanoid or humanoid.Health <= 0 or not rootPart then
		return { ok = false, message = "Character is not ready for a cutscene." }
	end

	player:SetAttribute("TutorialCutsceneReadyId", nil)
	player:SetAttribute("TutorialCutsceneReadyUntil", nil)

	local origin = character:GetPivot()
	local stagePosition = stagePositionFor(player, origin)
	local stageCFrame = CFrame.new(stagePosition) * origin.Rotation
	local state = {
		cutsceneId = cutsceneId,
		character = character,
		rootPart = rootPart,
		origin = origin,
		wasAnchored = rootPart.Anchored,
	}
	activeStages[player] = state
	setStageAttributes(player, cutsceneId)

	rootPart.Anchored = true
	rootPart.AssemblyLinearVelocity = Vector3.zero
	rootPart.AssemblyAngularVelocity = Vector3.zero
	character:PivotTo(stageCFrame)

	task.delay(MAX_STAGE_DURATION, function()
		returnToOrigin(player, state)
	end)

	return {
		ok = true,
		stagePosition = stagePosition,
	}
end

StageAction.OnServerInvoke = function(player, action, cutsceneId, itemId, ...)
	if select("#", ...) > 0
		or typeof(action) ~= "string"
		or typeof(cutsceneId) ~= "string"
	then
		return { ok = false, message = "Invalid cutscene request." }
	end

	if action == "enter" then
		if typeof(itemId) ~= "string" then
			return { ok = false, message = "Invalid cutscene item." }
		end
		return enterStage(player, cutsceneId, itemId)
	end
	if action == "exit" then
		local state = activeStages[player]
		if not state then
			return { ok = true, alreadyReturned = true }
		end
		if state.cutsceneId ~= cutsceneId then
			return { ok = false, message = "Cutscene return token did not match." }
		end
		local returnPosition = state.origin.Position
		return {
			ok = returnToOrigin(player, state),
			returnPosition = returnPosition,
		}
	end
	return { ok = false, message = "Unknown cutscene action." }
end

local function setupPlayer(player)
	setStageAttributes(player, nil)
	if characterRemovingConnections[player] then
		characterRemovingConnections[player]:Disconnect()
	end
	characterRemovingConnections[player] = player.CharacterRemoving:Connect(function(character)
		local state = activeStages[player]
		if state and state.character == character then
			activeStages[player] = nil
			setStageAttributes(player, nil)
		end
	end)
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
	activeStages[player] = nil
	lastEnterAt[player] = nil
	if characterRemovingConnections[player] then
		characterRemovingConnections[player]:Disconnect()
		characterRemovingConnections[player] = nil
	end
end)

for _, player in ipairs(Players:GetPlayers()) do
	setupPlayer(player)
end
