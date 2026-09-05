local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local PathfindingService = game:GetService("PathfindingService")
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

local oldDirectionGui = playerGui:FindFirstChild("TutorialDirectionGui")
if oldDirectionGui then oldDirectionGui:Destroy() end

local directionGui = Instance.new("ScreenGui")
directionGui.Name = "TutorialDirectionGui"
directionGui.ResetOnSpawn = false
directionGui.IgnoreGuiInset = false
directionGui.DisplayOrder = 50
directionGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
directionGui.Parent = playerGui

local directionFrame = Instance.new("Frame")
directionFrame.Name = "ObjectiveDirection"
directionFrame.AnchorPoint = Vector2.new(0.5, 0.5)
directionFrame.Size = UDim2.fromOffset(150, 78)
directionFrame.BackgroundTransparency = 1
directionFrame.Visible = false
directionFrame.Parent = directionGui

local directionArrow = Instance.new("TextLabel")
directionArrow.Name = "Arrow"
directionArrow.AnchorPoint = Vector2.new(0.5, 0.5)
directionArrow.Position = UDim2.fromOffset(75, 28)
directionArrow.Size = UDim2.fromOffset(50, 50)
directionArrow.BackgroundTransparency = 1
directionArrow.Font = Enum.Font.GothamBlack
directionArrow.Text = ">"
directionArrow.TextColor3 = COLORS.gold
directionArrow.TextSize = 43
directionArrow.TextStrokeColor3 = COLORS.ink
directionArrow.TextStrokeTransparency = 0.08
directionArrow.Parent = directionFrame

local directionDistance = Instance.new("TextLabel")
directionDistance.Name = "Distance"
directionDistance.Position = UDim2.fromOffset(0, 56)
directionDistance.Size = UDim2.fromOffset(150, 18)
directionDistance.BackgroundColor3 = COLORS.ink
directionDistance.BackgroundTransparency = 0.18
directionDistance.BorderSizePixel = 0
directionDistance.Font = Enum.Font.GothamBold
directionDistance.Text = "OBJECTIVE"
directionDistance.TextColor3 = COLORS.ivory
directionDistance.TextSize = 9
directionDistance.TextStrokeColor3 = COLORS.ink
directionDistance.TextStrokeTransparency = 0.25
directionDistance.Parent = directionFrame

local directionScale = Instance.new("UIScale")
directionScale.Name = "Pulse"
directionScale.Parent = directionFrame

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

local objectiveAttachment = Instance.new("Attachment")
objectiveAttachment.Name = "ObjectiveEndpoint"
objectiveAttachment.Parent = beacon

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

local pathBeam = Instance.new("Beam")
pathBeam.Name = "ObjectivePath"
pathBeam.Attachment1 = objectiveAttachment
pathBeam.Color = ColorSequence.new(COLORS.gold, COLORS.jade)
pathBeam.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.88),
	NumberSequenceKeypoint.new(0.5, 0.58),
	NumberSequenceKeypoint.new(1, 0.32),
})
pathBeam.Width0 = 0.025
pathBeam.Width1 = 0.07
pathBeam.FaceCamera = true
pathBeam.LightEmission = 0.55
pathBeam.Segments = 18
pathBeam.Enabled = false
pathBeam.Parent = beacon

local routeVisuals = Instance.new("Folder")
routeVisuals.Name = "WalkingRoute"
routeVisuals.Parent = guidance
local routeSegments = {}

local function hideRouteSegments()
	for _, segment in routeSegments do segment.beam.Enabled = false end
end

local function renderPath(points)
	local previous = pathBeam.Attachment0
	local used = 0
	for _, position in points do
		if (previous.WorldPosition - position).Magnitude < 1 then continue end
		used += 1
		local segment = routeSegments[used]
		if not segment then
			local point = Instance.new("Part")
			point.Name = "RoutePoint" .. used
			point.Size = Vector3.new(0.2, 0.2, 0.2)
			point.Anchored = true
			point.Transparency = 1
			point.CanCollide = false
			point.CanTouch = false
			point.CanQuery = false
			point.Parent = routeVisuals
			local attachment = Instance.new("Attachment")
			attachment.Parent = point
			local link = pathBeam:Clone()
			link.Name = "RouteSegment" .. used
			link.Width0 = 0.07
			link.Width1 = 0.07
			link.Transparency = NumberSequence.new(0.38)
			link.Parent = routeVisuals
			segment = { point = point, attachment = attachment, beam = link }
			routeSegments[used] = segment
		end
		segment.point.Position = position
		segment.beam.Attachment0 = previous
		segment.beam.Attachment1 = segment.attachment
		segment.beam.Enabled = true
		previous = segment.attachment
	end
	for index = used + 1, #routeSegments do routeSegments[index].beam.Enabled = false end
	-- The final link always terminates on the real objective, never on an approach waypoint.
	pathBeam.Attachment0 = previous
	pathBeam.Attachment1 = objectiveAttachment
	pathBeam.Enabled = true
end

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
billboard.Size = UDim2.fromOffset(230, 90)
billboard.StudsOffsetWorldSpace = Vector3.new(0, 7.2, 0)
billboard.Enabled = false
billboard.Parent = beacon

local markerFrame = Instance.new("Frame")
markerFrame.Name = "Frame"
markerFrame.AnchorPoint = Vector2.new(0.5, 0)
markerFrame.Position = UDim2.new(0.5, 0, 0, 0)
markerFrame.Size = UDim2.new(1, -10, 0, 54)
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

local markerArrow = Instance.new("TextLabel")
markerArrow.Name = "Arrow"
markerArrow.AnchorPoint = Vector2.new(0.5, 0)
markerArrow.Position = UDim2.new(0.5, 0, 0, 48)
markerArrow.Size = UDim2.fromOffset(44, 38)
markerArrow.BackgroundTransparency = 1
markerArrow.Font = Enum.Font.GothamBlack
markerArrow.Text = "V"
markerArrow.TextColor3 = COLORS.gold
markerArrow.TextSize = 34
markerArrow.TextStrokeColor3 = COLORS.ink
markerArrow.TextStrokeTransparency = 0.08
markerArrow.Parent = billboard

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
local currentPathAttachment = nil
local refreshElapsed = 0
local pulseTweens = {}
local walkingRoute = {}
local walkingIndex = 1
local walkingTarget = nil
local walkingRoot = nil
local pathRequest = 0
local pathPending = false
local nextPathAt = 0
local sightTarget = nil
local nextSightAt = 0
local directSight = false

local function clearWalkingRoute()
	hideRouteSegments()
	if walkingTarget == nil then return end
	walkingTarget = nil
	walkingRoot = nil
	walkingRoute = {}
	pathRequest += 1
	pathPending = false
	nextPathAt = 0
end

local function hasDirectSight(root, destination)
	if sightTarget ~= currentTarget or os.clock() >= nextSightAt then
		sightTarget = currentTarget
		nextSightAt = os.clock() + 0.2
		local targetModel = currentTarget:IsA("Model") and currentTarget or currentTarget:FindFirstAncestorOfClass("Model")
		local ignore = { player.Character, guidance, currentTarget }
		if targetModel then table.insert(ignore, targetModel) end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = ignore
		params.RespectCanCollide = true
		directSight = Workspace:Raycast(root.Position, destination - root.Position, params) == nil
	end
	return directSight
end

local function updateWalkingRoute(root, destination)
	local world = Workspace:FindFirstChild("World1_FracturedGrove")
	local inHub = world and world:GetAttribute("HasCustomChronicleSanctuary")
		and math.abs(root.Position.X) < 85 and root.Position.Z > -95 and root.Position.Z < 65
	if not inHub or hasDirectSight(root, destination) then
		clearWalkingRoute()
		renderPath({})
		return
	end
	if walkingTarget ~= currentTarget or walkingRoot ~= root then
		clearWalkingRoute()
		walkingTarget = currentTarget
		walkingRoot = root
	end
	local approach = currentTarget:GetAttribute("ApproachPosition")
	local goal = typeof(approach) == "Vector3" and approach or destination
	if not pathPending and os.clock() >= nextPathAt then
		pathPending = true
		nextPathAt = os.clock() + 1.5
		pathRequest += 1
		local request, target = pathRequest, currentTarget
		local origin = root.Position
		task.spawn(function()
			local path = PathfindingService:CreatePath({ AgentRadius = 2.5, AgentHeight = 6, AgentCanJump = false, WaypointSpacing = 6 })
			local ok = pcall(function() path:ComputeAsync(origin, goal) end)
			if request == pathRequest and target == currentTarget then
				walkingRoute = ok and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or {}
				walkingIndex = math.min(2, #walkingRoute)
				-- A response may arrive after the player passed its first few waypoints.
				local nearest = math.huge
				for index = 2, #walkingRoute do
					local start = walkingRoute[index - 1].Position
					local finish = walkingRoute[index].Position
					local edge = Vector2.new(finish.X - start.X, finish.Z - start.Z)
					local offset = Vector2.new(root.Position.X - start.X, root.Position.Z - start.Z)
					local t = edge.Magnitude > 0.01 and math.clamp(offset:Dot(edge) / edge:Dot(edge), 0, 1) or 0
					local distance = (offset - edge * t).Magnitude
					if distance < nearest then
						nearest = distance
						walkingIndex = index
					end
				end
				pathPending = false
			end
			path:Destroy()
		end)
	end
	while walkingIndex > 0 and walkingIndex < #walkingRoute do
		local point = walkingRoute[walkingIndex].Position
		local delta = Vector2.new(point.X - root.Position.X, point.Z - root.Position.Z)
		if delta.Magnitude >= 2.5 then break end
		walkingIndex += 1
	end
	if not walkingRoute[walkingIndex] then
		hideRouteSegments()
		pathBeam.Enabled = false
		return
	end
	local points = {}
	for index = walkingIndex, #walkingRoute do
		table.insert(points, walkingRoute[index].Position + Vector3.new(0, 0.6, 0))
	end
	renderPath(points)
end

local combatGui = playerGui:WaitForChild("CombatHudGui", 10)

local function gameplayActive()
	return player:GetAttribute("IWGameplayStarted") == true
		and player:GetAttribute("IWTutorialCutsceneActive") ~= true
		and (combatGui == nil or combatGui.Enabled)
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
	stroke.Transparency = 0.22
	stroke.Thickness = 2
	stroke.Parent = object
	local tween = TweenService:Create(
		stroke,
		TweenInfo.new(0.72, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0, Thickness = 4 }
	)
	pulseTweens[object] = tween
	tween:Play()
end

local function refreshGuiPulses()
	clearInventoryPulse()
	if not latestTutorial or not latestTutorial.active then
		return
	end

	if latestTutorial.targetId == "Inventory" then
		local inventoryGui = playerGui:FindFirstChild("InventoryGui")
		local combatHud = playerGui:FindFirstChild("CombatHudGui")
		local isRelicLesson = latestTutorial.id == "equip_relic"
		local isTemperLesson = latestTutorial.id == "temper_weapon"
		local preferredItemId = isRelicLesson and "riftwing_crest" or "void_needle"
		local preferredRow = nil
		if inventoryGui then
			for _, descendant in ipairs(inventoryGui:GetDescendants()) do
				if descendant:IsA("GuiObject") and descendant:GetAttribute("ItemId") == preferredItemId then
					preferredRow = descendant
					break
				end
			end
		end
		if inventoryGui and inventoryGui:GetAttribute("SelectedItemId") == preferredItemId then
			addPulse(inventoryGui:FindFirstChild(isTemperLesson and "UpgradeButton" or "EquipButton", true))
		else
			addPulse(preferredRow)
		end
		addPulse(combatHud and combatHud:FindFirstChild(isRelicLesson and "RelicSlot" or "WeaponSlot", true))
	elseif latestTutorial.targetId == "Shop" then
		local shopGui = playerGui:FindFirstChild("ShopGui")
		local root = shopGui and shopGui:FindFirstChild("Root")
		if root and root.Visible then
			addPulse(shopGui:FindFirstChild("fortune_incense", true))
			addPulse(shopGui:FindFirstChild("PurchaseButton", true))
		end
	end
end

local function isGuiTargetVisible(object)
	if not object or not object:IsA("GuiObject") then return false end
	local current = object
	while current and current ~= playerGui do
		if current:IsA("GuiObject") and not current.Visible then
			return false
		elseif current:IsA("LayerCollector") and not current.Enabled then
			return false
		end
		current = current.Parent
	end
	return object.AbsoluteSize.X > 0 and object.AbsoluteSize.Y > 0
end

local function findInventoryGuiTarget()
	local inventoryGui = playerGui:FindFirstChild("InventoryGui")
	local isRelicLesson = latestTutorial and latestTutorial.id == "equip_relic"
	local isTemperLesson = latestTutorial and latestTutorial.id == "temper_weapon"
	local preferredItemId = isRelicLesson and "riftwing_crest" or "void_needle"
	if inventoryGui and inventoryGui.Enabled then
		local preferredRow = nil
		for _, descendant in ipairs(inventoryGui:GetDescendants()) do
			if descendant:IsA("GuiObject")
				and descendant:GetAttribute("ItemId") == preferredItemId
				and isGuiTargetVisible(descendant) then
				preferredRow = descendant
				break
			end
		end
		if inventoryGui:GetAttribute("SelectedItemId") ~= preferredItemId and preferredRow then
			return preferredRow
		end
		local actionButton = inventoryGui:FindFirstChild(isTemperLesson and "UpgradeButton" or "EquipButton", true)
		if isGuiTargetVisible(actionButton) then
			return actionButton
		end
		if preferredRow then return preferredRow end
	end

	local combatHud = playerGui:FindFirstChild("CombatHudGui")
	local openButton = combatHud and (combatHud:FindFirstChild("OpenInventoryButton", true)
		or combatHud:FindFirstChild("ItemsButton", true))
	return isGuiTargetVisible(openButton) and openButton or nil
end

local function findShopGuiTarget()
	local shopGui = playerGui:FindFirstChild("ShopGui")
	local root = shopGui and shopGui:FindFirstChild("Root")
	if root and root.Visible then
		local purchaseButton = shopGui:FindFirstChild("PurchaseButton", true)
		if isGuiTargetVisible(purchaseButton) then
			return purchaseButton
		end
	end
	return nil
end

local function shopGuiOpen()
	local shopGui = playerGui:FindFirstChild("ShopGui")
	local root = shopGui and shopGui:FindFirstChild("Root")
	return shopGui ~= nil and shopGui.Enabled and root ~= nil and root.Visible
end

local function ensurePathAttachment()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		currentPathAttachment = nil
		pathBeam.Attachment0 = nil
		return nil
	end
	if not currentPathAttachment or currentPathAttachment.Parent ~= root then
		currentPathAttachment = root:FindFirstChild("_TutorialPathOrigin")
		if not currentPathAttachment then
			currentPathAttachment = Instance.new("Attachment")
			currentPathAttachment.Name = "_TutorialPathOrigin"
			currentPathAttachment.Position = Vector3.new(0, 1.2, 0)
			currentPathAttachment.Parent = root
		end
	end
	pathBeam.Attachment0 = currentPathAttachment
	return currentPathAttachment
end

local function showGuiDirection(target)
	if not target then
		directionFrame.Visible = false
		return
	end
	local center = target.AbsolutePosition + target.AbsoluteSize * 0.5
	local camera = Workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	directionFrame.Position = UDim2.fromOffset(
		math.clamp(center.X, 86, viewport.X - 86),
		math.clamp(center.Y - 68, 74, viewport.Y - 86)
	)
	directionArrow.Rotation = 90
	directionDistance.Text = latestTutorial and latestTutorial.targetLabel or "OPEN ITEMS"
	directionFrame.Visible = true
end

local function updateWorldDirection(position, distance)
	local camera = Workspace.CurrentCamera
	if not camera then
		directionFrame.Visible = false
		return
	end

	local viewport = camera.ViewportSize
	local projected, onScreen = camera:WorldToViewportPoint(position)
	local safeOnScreen = onScreen and projected.Z > 0
		and projected.X > 86 and projected.X < viewport.X - 86
		and projected.Y > 80 and projected.Y < viewport.Y - 96
	if safeOnScreen then
		-- The world-space marker and downward arrow take over once the target is visible.
		directionFrame.Visible = false
		return
	end

	local center = viewport * 0.5
	local point = Vector2.new(projected.X, projected.Y)
	if projected.Z < 0 then
		point = center - (point - center)
	end
	local direction = point - center
	if direction.Magnitude < 0.001 then
		direction = Vector2.new(0, -1)
	else
		direction = direction.Unit
	end

	-- Keep the cue on a central compass ring so it never covers the status or objective panels.
	local radiusX = math.clamp(viewport.X * 0.24, 120, 320)
	local radiusY = math.clamp(viewport.Y * 0.23, 90, 175)
	local ellipseScale = 1 / math.sqrt(
		(direction.X * direction.X) / (radiusX * radiusX)
			+ (direction.Y * direction.Y) / (radiusY * radiusY)
	)
	local compassPosition = center + direction * ellipseScale
	directionFrame.Position = UDim2.fromOffset(compassPosition.X, compassPosition.Y)
	directionArrow.Rotation = math.deg(math.atan2(direction.Y, direction.X))
	directionDistance.Text = string.format("%s  |  %d", latestTutorial and latestTutorial.targetLabel or "OBJECTIVE", math.floor(distance + 0.5))
	directionFrame.Visible = true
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
	elseif targetId == "Shop" then
		local shop = interactives and interactives:FindFirstChild("WorldMerchantShop")
		return shop and (shop:FindFirstChild("ShopFocusTarget", true)
			or shop:FindFirstChild("ShopSignAnchor", true))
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
	local guiTargetActive = targetId == "Inventory" or (targetId == "Shop" and shopGuiOpen())
	if not latestTutorial or not latestTutorial.active or targetId == nil or guiTargetActive then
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
	refreshGuiPulses()
end

WorldProgressUpdated.OnClientEvent:Connect(function(snapshot)
	if type(snapshot) == "table" then
		renderTutorial(snapshot.tutorial)
	end
end)

InventoryUpdated.OnClientEvent:Connect(function()
	task.defer(refreshGuiPulses)
end)

task.spawn(function()
	local inventoryGui = playerGui:WaitForChild("InventoryGui", 10)
	if inventoryGui then
		inventoryGui:GetAttributeChangedSignal("SelectedItemId"):Connect(function()
			task.defer(refreshGuiPulses)
		end)
	end
end)

if combatGui then
	combatGui:GetPropertyChangedSignal("Enabled"):Connect(function()
		refreshTarget()
		refreshGuiPulses()
	end)
end

task.spawn(function()
	local shopGui = playerGui:WaitForChild("ShopGui", 10)
	local shopRoot = shopGui and shopGui:WaitForChild("Root", 10)
	if shopRoot then
		shopRoot:GetPropertyChangedSignal("Visible"):Connect(function()
			refreshTarget()
			refreshGuiPulses()
		end)
	end
end)

RunService.Heartbeat:Connect(function(deltaTime)
	refreshElapsed += deltaTime
	if refreshElapsed >= 0.35 then
		refreshElapsed = 0
		refreshTarget()
	end

	local guiTargetActive = latestTutorial and (latestTutorial.targetId == "Inventory"
		or (latestTutorial.targetId == "Shop" and shopGuiOpen()))
	local visible = gameplayActive()
		and latestTutorial ~= nil
		and latestTutorial.active == true
		and not guiTargetActive
		and currentTarget ~= nil
	local position = visible and targetPosition(currentTarget) or nil
	if not position then
		clearWalkingRoute()
		beam.Enabled = false
		pathBeam.Enabled = false
		billboard.Enabled = false
		motes.Rate = 0
		guideLight.Brightness = 0
		targetHighlight.Enabled = false
		if gameplayActive() and latestTutorial and latestTutorial.active and guiTargetActive then
			showGuiDirection(latestTutorial.targetId == "Shop" and findShopGuiTarget() or findInventoryGuiTarget())
		else
			directionFrame.Visible = false
		end
		return
	end

	beacon.Position = position
	beam.Enabled = true
	local pathOrigin = ensurePathAttachment()
	billboard.Enabled = true
	motes.Rate = 7
	guideLight.Brightness = 0.7
	targetHighlight.Enabled = true

	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local distance = root and (root.Position - position).Magnitude or 0
	if root and pathOrigin then
		updateWalkingRoute(root, position)
	else
		clearWalkingRoute()
		pathBeam.Enabled = false
	end
	markerDistance.Text = string.format("DESTINATION  |  %d STUDS", math.floor(distance + 0.5))
	updateWorldDirection(position, distance)

	local pulse = (math.sin(os.clock() * 2.2) + 1) * 0.5
	beam.Width0 = 0.08 + pulse * 0.05
	targetHighlight.OutlineTransparency = 0.14 + pulse * 0.2
	markerArrow.Position = UDim2.new(0.5, 0, 0, 48 + pulse * 4)
	directionScale.Scale = 0.96 + pulse * 0.08
end)

task.delay(0.75, function()
	WorldProgressUpdated:FireServer("Request")
end)
