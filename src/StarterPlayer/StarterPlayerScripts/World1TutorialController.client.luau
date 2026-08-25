local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local WorldProgressUpdated = remotes:WaitForChild("WorldProgressUpdated")
local InventoryUpdated = remotes:WaitForChild("InventoryUpdated")

local COLORS = {
	ink = Color3.fromRGB(14, 13, 11),
	bronze = Color3.fromRGB(151, 105, 50),
	gold = Color3.fromRGB(230, 188, 103),
	ivory = Color3.fromRGB(238, 226, 203),
	jade = Color3.fromRGB(87, 174, 124),
}

local oldGuidance = Workspace:FindFirstChild("_LocalTutorialGuidance")
if oldGuidance then oldGuidance:Destroy() end

local guidance = Instance.new("Folder")
guidance.Name = "_LocalTutorialGuidance"
guidance.Parent = Workspace

local beacon = Instance.new("Part")
beacon.Name = "LessonBeacon"
beacon.Anchored = true
beacon.CanCollide = false
beacon.CanQuery = false
beacon.CanTouch = false
beacon.CastShadow = false
beacon.Size = Vector3.new(0.2, 0.2, 0.2)
beacon.Transparency = 1
beacon.Parent = guidance

local lowerAttachment = Instance.new("Attachment")
lowerAttachment.Name = "Lower"
lowerAttachment.Position = Vector3.new(0, -1.5, 0)
lowerAttachment.Parent = beacon

local upperAttachment = Instance.new("Attachment")
upperAttachment.Name = "Upper"
upperAttachment.Position = Vector3.new(0, 5.5, 0)
upperAttachment.Parent = beacon

local beam = Instance.new("Beam")
beam.Name = "GuideBeam"
beam.Attachment0 = lowerAttachment
beam.Attachment1 = upperAttachment
beam.Color = ColorSequence.new(COLORS.gold, COLORS.jade)
beam.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.78),
	NumberSequenceKeypoint.new(0.45, 0.28),
	NumberSequenceKeypoint.new(1, 1),
})
beam.Width0 = 0.1
beam.Width1 = 0.025
beam.FaceCamera = true
beam.LightEmission = 0.8
beam.Enabled = false
beam.Parent = beacon

local motes = Instance.new("ParticleEmitter")
motes.Name = "GuideMotes"
motes.Texture = "rbxasset://textures/particles/sparkles_main.dds"
motes.Color = ColorSequence.new(COLORS.gold, COLORS.jade)
motes.LightEmission = 0.72
motes.Lifetime = NumberRange.new(0.7, 1.3)
motes.Rate = 0
motes.Speed = NumberRange.new(0.5, 1.25)
motes.SpreadAngle = Vector2.new(22, 22)
motes.Acceleration = Vector3.new(0, 1.2, 0)
motes.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.1),
	NumberSequenceKeypoint.new(0.55, 0.18),
	NumberSequenceKeypoint.new(1, 0),
})
motes.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.24),
	NumberSequenceKeypoint.new(1, 1),
})
motes.Parent = lowerAttachment

local guideLight = Instance.new("PointLight")
guideLight.Name = "GuideLight"
guideLight.Color = COLORS.jade
guideLight.Brightness = 0
guideLight.Range = 12
guideLight.Shadows = false
guideLight.Parent = beacon

local billboard = Instance.new("BillboardGui")
billboard.Name = "LessonMarker"
billboard.AlwaysOnTop = true
billboard.MaxDistance = 500
billboard.Size = UDim2.fromOffset(230, 56)
billboard.StudsOffsetWorldSpace = Vector3.new(0, 6.6, 0)
billboard.Enabled = false
billboard.Parent = beacon

local markerFrame = Instance.new("Frame")
markerFrame.Name = "Frame"
markerFrame.AnchorPoint = Vector2.new(0.5, 0.5)
markerFrame.Position = UDim2.fromScale(0.5, 0.5)
markerFrame.Size = UDim2.new(1, -10, 1, -6)
markerFrame.BackgroundColor3 = COLORS.ink
markerFrame.BackgroundTransparency = 0.12
markerFrame.BorderSizePixel = 0
markerFrame.Parent = billboard

local markerCorner = Instance.new("UICorner")
markerCorner.CornerRadius = UDim.new(0, 3)
markerCorner.Parent = markerFrame

local markerStroke = Instance.new("UIStroke")
markerStroke.Color = COLORS.gold
markerStroke.Transparency = 0.22
markerStroke.Thickness = 1
markerStroke.Parent = markerFrame

local markerEdge = Instance.new("Frame")
markerEdge.Name = "Edge"
markerEdge.Size = UDim2.new(0, 3, 1, 0)
markerEdge.BackgroundColor3 = COLORS.jade
markerEdge.BorderSizePixel = 0
markerEdge.Parent = markerFrame

local markerTitle = Instance.new("TextLabel")
markerTitle.Name = "Target"
markerTitle.BackgroundTransparency = 1
markerTitle.Position = UDim2.fromOffset(14, 6)
markerTitle.Size = UDim2.new(1, -28, 0, 23)
markerTitle.Font = Enum.Font.Antique
markerTitle.Text = "WORLD FORGE"
markerTitle.TextColor3 = COLORS.ivory
markerTitle.TextSize = 16
markerTitle.TextXAlignment = Enum.TextXAlignment.Left
markerTitle.Parent = markerFrame

local markerDistance = Instance.new("TextLabel")
markerDistance.Name = "Distance"
markerDistance.BackgroundTransparency = 1
markerDistance.Position = UDim2.fromOffset(14, 29)
markerDistance.Size = UDim2.new(1, -28, 0, 14)
markerDistance.Font = Enum.Font.GothamBold
markerDistance.Text = "DESTINATION"
markerDistance.TextColor3 = COLORS.gold
markerDistance.TextSize = 8
markerDistance.TextXAlignment = Enum.TextXAlignment.Left
markerDistance.Parent = markerFrame

local targetHighlight = Instance.new("Highlight")
targetHighlight.Name = "LessonHighlight"
targetHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
targetHighlight.FillColor = COLORS.jade
targetHighlight.FillTransparency = 0.9
targetHighlight.OutlineColor = COLORS.gold
targetHighlight.OutlineTransparency = 0.2
targetHighlight.Enabled = false
targetHighlight.Parent = guidance

local latestTutorial = nil
local currentTarget = nil
local refreshElapsed = 0
local pulseTweens = {}

local combatGui = playerGui:WaitForChild("CombatHudGui", 10)

local function gameplayActive()
	return combatGui == nil or combatGui.Enabled
end

local function clearInventoryPulse()
	for object, tween in pairs(pulseTweens) do
		if tween then tween:Cancel() end
		local stroke = object and object:FindFirstChild("TutorialPulse")
		if stroke then stroke:Destroy() end
	end
	table.clear(pulseTweens)
end

local function addPulse(object)
	if not object or not object:IsA("GuiObject") or object:FindFirstChild("TutorialPulse") then
		return
	end
	local stroke = Instance.new("UIStroke")
	stroke.Name = "TutorialPulse"
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = COLORS.gold
	stroke.Transparency = 0.5
	stroke.Thickness = 1
	stroke.Parent = object
	local tween = TweenService:Create(
		stroke,
		TweenInfo.new(0.78, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0.05, Thickness = 2.5 }
	)
	pulseTweens[object] = tween
	tween:Play()
end

local function refreshInventoryPulse()
	clearInventoryPulse()
	if not latestTutorial or not latestTutorial.active or latestTutorial.targetId ~= "Inventory" then
		return
	end
	local inventoryGui = playerGui:FindFirstChild("InventoryGui")
	local combatHud = playerGui:FindFirstChild("CombatHudGui")
	local isRelicLesson = latestTutorial.id == "equip_relic"
	local preferredItemId = isRelicLesson and "storm_charm" or "void_needle"
	addPulse(inventoryGui and inventoryGui:FindFirstChild("EquipButton", true))
	addPulse(combatHud and combatHud:FindFirstChild(isRelicLesson and "RelicSlot" or "WeaponSlot", true))
	if inventoryGui then
		for _, descendant in ipairs(inventoryGui:GetDescendants()) do
			if descendant:IsA("GuiObject") and descendant:GetAttribute("ItemId") == preferredItemId then
				addPulse(descendant)
			end
		end
	end
end

local function findCampTarget(campId)
	local npcs = Workspace:FindFirstChild("NPCs")
	if npcs then
		for _, enemy in ipairs(npcs:GetChildren()) do
			if enemy:IsA("Model") and enemy:GetAttribute("CampId") == campId and enemy:GetAttribute("Alive") then
				return enemy
			end
		end
	end
	local spawns = Workspace:FindFirstChild("EnemySpawns")
	return spawns and spawns:FindFirstChild(campId .. "Spawn")
end

local function resolveTarget(targetId)
	local world = Workspace:FindFirstChild("World1_FracturedGrove")
	local interactives = world and world:FindFirstChild("Interactives")
	if targetId == "Chronicle" then
		local chronicle = interactives and interactives:FindFirstChild("WorldChronicle")
		return chronicle and chronicle:FindFirstChild("ChronicleTablet", true)
	elseif targetId == "Forge" then
		local forge = interactives and interactives:FindFirstChild("WorldForge")
		return forge and forge:FindFirstChild("ForgeCore", true)
	elseif targetId == "Mossbound" or targetId == "Riftfang" or targetId == "Stonebark" then
		return findCampTarget(targetId)
	elseif targetId == "BossAltar" then
		local altar = interactives and interactives:FindFirstChild("BossAltar")
		return altar and altar:FindFirstChild("AltarRune", true)
	elseif targetId == "Boss" then
		local npcs = Workspace:FindFirstChild("NPCs")
		if npcs then
			for _, enemy in ipairs(npcs:GetChildren()) do
				if enemy:IsA("Model") and enemy:GetAttribute("IsBoss") and enemy:GetAttribute("Alive") then
					return enemy
				end
			end
		end
		local altar = interactives and interactives:FindFirstChild("BossAltar")
		return altar and altar:FindFirstChild("AltarRune", true)
	elseif targetId == "Portal" then
		local portal = interactives and interactives:FindFirstChild("World2Portal")
		return portal and portal:FindFirstChild("PortalSurface", true)
	end
	return nil
end

local function targetPosition(target)
	if not target or not target.Parent then return nil end
	if target:IsA("BasePart") then
		return target.Position
	elseif target:IsA("Model") then
		local cframe, size = target:GetBoundingBox()
		return cframe.Position + Vector3.new(0, math.max(1, size.Y * 0.15), 0)
	end
	local part = target:FindFirstAncestorWhichIsA("BasePart")
	return part and part.Position or nil
end

local function refreshTarget()
	local targetId = latestTutorial and latestTutorial.targetId
	if not latestTutorial or not latestTutorial.active or targetId == nil or targetId == "Inventory" then
		currentTarget = nil
		targetHighlight.Adornee = nil
		return
	end
	currentTarget = resolveTarget(targetId)
	if currentTarget and not (currentTarget:IsA("BasePart") and currentTarget.Transparency >= 0.98) then
		targetHighlight.Adornee = currentTarget
	else
		targetHighlight.Adornee = nil
	end
end

local function renderTutorial(tutorial)
	latestTutorial = type(tutorial) == "table" and tutorial or nil
	markerTitle.Text = latestTutorial and (latestTutorial.targetLabel or latestTutorial.title or "NEXT TRIAL") or "NEXT TRIAL"
	refreshTarget()
	refreshInventoryPulse()
end

WorldProgressUpdated.OnClientEvent:Connect(function(snapshot)
	if type(snapshot) == "table" then
		renderTutorial(snapshot.tutorial)
	end
end)

InventoryUpdated.OnClientEvent:Connect(function()
	task.defer(refreshInventoryPulse)
end)

if combatGui then
	combatGui:GetPropertyChangedSignal("Enabled"):Connect(function()
		refreshTarget()
		refreshInventoryPulse()
	end)
end

RunService.Heartbeat:Connect(function(deltaTime)
	refreshElapsed += deltaTime
	if refreshElapsed >= 0.35 then
		refreshElapsed = 0
		refreshTarget()
	end

	local visible = gameplayActive()
		and latestTutorial ~= nil
		and latestTutorial.active == true
		and latestTutorial.targetId ~= "Inventory"
		and currentTarget ~= nil
	local position = visible and targetPosition(currentTarget) or nil
	if not position then
		beam.Enabled = false
		billboard.Enabled = false
		motes.Rate = 0
		guideLight.Brightness = 0
		targetHighlight.Enabled = false
		return
	end

	beacon.Position = position
	beam.Enabled = true
	billboard.Enabled = true
	motes.Rate = 7
	guideLight.Brightness = 0.7
	targetHighlight.Enabled = true

	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local distance = root and (root.Position - position).Magnitude or 0
	markerDistance.Text = string.format("DESTINATION  |  %d STUDS", math.floor(distance + 0.5))

	local pulse = (math.sin(os.clock() * 2.2) + 1) * 0.5
	beam.Width0 = 0.08 + pulse * 0.05
	targetHighlight.OutlineTransparency = 0.14 + pulse * 0.2
end)

task.delay(0.75, function()
	WorldProgressUpdated:FireServer("Request")
end)
