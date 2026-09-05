local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Forest = require(script.Parent:WaitForChild("World1Forest"))
local HubLayout = require(script.Parent:WaitForChild("World1HubLayout"))

local WORLD_NAME = "World1_FracturedGrove"
local DECOR_NAME = "ModernRPGEnvironment"
local GROUND_Y = 1.12

local Palette = {
	ground = Color3.fromRGB(104, 120, 70),
	groundDark = Color3.fromRGB(79, 94, 57),
	path = Color3.fromRGB(105, 108, 94),
	pathLight = Color3.fromRGB(122, 120, 101),
	stone = Color3.fromRGB(86, 91, 80),
	stoneDark = Color3.fromRGB(59, 65, 60),
	stoneLight = Color3.fromRGB(108, 113, 98),
	wood = Color3.fromRGB(83, 62, 43),
	woodDark = Color3.fromRGB(57, 43, 35),
	leaf = Color3.fromRGB(60, 103, 66),
	leafLight = Color3.fromRGB(84, 127, 74),
	leafDark = Color3.fromRGB(42, 78, 54),
	jade = Color3.fromRGB(89, 225, 166),
	jadeSoft = Color3.fromRGB(111, 201, 158),
	water = Color3.fromRGB(47, 81, 69),
	bronze = Color3.fromRGB(153, 112, 54),
	gold = Color3.fromRGB(246, 194, 96),
	warmLight = Color3.fromRGB(255, 211, 135),
}

local function makePart(parent, name, size, cframe, color, material, options)
	options = options or {}
	local part = Instance.new(options.className or "Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanCollide = options.canCollide == true
	part.CanTouch = false
	part.CanQuery = options.canQuery == true
	part.CastShadow = options.castShadow ~= false
	part.Transparency = options.transparency or 0
	part.Reflectance = options.reflectance or 0
	if options.shape and part:IsA("Part") then
		part.Shape = options.shape
	end
	part.Parent = parent
	return part
end

local function addPointLight(parent, name, color, brightness, range, shadows)
	local light = Instance.new("PointLight")
	light.Name = name
	light.Color = color
	light.Brightness = brightness
	light.Range = range
	light.Shadows = shadows == true
	light.Parent = parent
	return light
end

local function addMotes(parent, name, position, color, spread, rate)
	local anchor = makePart(
		parent,
		name,
		Vector3.new(1, 1, 1),
		CFrame.new(position),
		Color3.new(1, 1, 1),
		Enum.Material.SmoothPlastic,
		{ transparency = 1, castShadow = false }
	)

	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "DriftingMotes"
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new(color, Palette.gold)
	emitter.LightEmission = 0.65
	emitter.LightInfluence = 0.25
	emitter.Rate = rate
	emitter.Lifetime = NumberRange.new(5, 9)
	emitter.Speed = NumberRange.new(0.25, 0.7)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Acceleration = Vector3.new(0, 0.22, 0)
	emitter.Drag = 1
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-18, 18)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.2, 0.12),
		NumberSequenceKeypoint.new(0.75, 0.08),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.2),
		NumberSequenceKeypoint.new(0.8, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Shape = Enum.ParticleEmitterShape.Box
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	emitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	emitter.ShapePartial = 1
	emitter.SpreadAngle = Vector2.new(spread, spread)
	emitter.Parent = anchor
	return anchor
end

local function createTree(parent, name, position, height, canopyScale, colorIndex)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent

	local trunkHeight = height * 0.58
	local trunk = makePart(
		model,
		"Trunk",
		Vector3.new(trunkHeight, 1.45 * canopyScale, 1.45 * canopyScale),
		CFrame.new(position + Vector3.new(0, trunkHeight * 0.5, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		colorIndex % 2 == 0 and Palette.wood or Palette.woodDark,
		Enum.Material.Wood,
		{ shape = Enum.PartType.Cylinder, canCollide = false }
	)
	model.PrimaryPart = trunk

	local canopyColor = Palette.leaf
	if colorIndex % 3 == 1 then
		canopyColor = Palette.leafLight
	elseif colorIndex % 3 == 2 then
		canopyColor = Palette.leafDark
	end

	local crownY = height * 0.67
	local crownSize = 5.4 * canopyScale
	local canopyOffsets = {
		Vector3.new(0, 0, 0),
		Vector3.new(-crownSize * 0.34, crownSize * 0.2, 0.2),
		Vector3.new(crownSize * 0.34, crownSize * 0.12, -0.25),
		Vector3.new(0.25, crownSize * 0.42, 0.15),
	}
	for index, offset in ipairs(canopyOffsets) do
		makePart(
			model,
			"Canopy" .. index,
			Vector3.new(crownSize * 1.1, crownSize * 0.78, crownSize),
			CFrame.new(position + Vector3.new(0, crownY, 0) + offset) * CFrame.Angles(0, math.rad(index * 31), math.rad((index - 2) * 4)),
			index == 4 and Palette.leafLight or canopyColor,
			Enum.Material.LeafyGrass,
			{ shape = Enum.PartType.Ball, canCollide = false }
		)
	end

	return model
end

local function createShrub(parent, name, position, scale, colorIndex)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent

	local color = colorIndex % 2 == 0 and Palette.leaf or Palette.leafLight
	for index, offset in ipairs({
		Vector3.new(-0.8, 0.45, 0),
		Vector3.new(0.65, 0.5, 0.25),
		Vector3.new(0, 0.8, -0.35),
	}) do
		makePart(
			model,
			"Leaf" .. index,
			Vector3.new(2.4, 1.6, 2.1) * scale,
			CFrame.new(position + offset * scale),
			index == 3 and Palette.leafDark or color,
			Enum.Material.LeafyGrass,
			{ shape = Enum.PartType.Ball, castShadow = false }
		)
	end
	return model
end

local function createRockCluster(parent, name, position, scale, random)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent

	local count = random:NextInteger(2, 4)
	for index = 1, count do
		local width = random:NextNumber(2.5, 5.5) * scale
		local height = random:NextNumber(1.5, 4.8) * scale
		local depth = random:NextNumber(2.5, 5.5) * scale
		local offset = Vector3.new(random:NextNumber(-3, 3), height * 0.45, random:NextNumber(-2.5, 2.5)) * scale
		makePart(
			model,
			"Rock" .. index,
			Vector3.new(width, height, depth),
			CFrame.new(position + offset) * CFrame.Angles(
				math.rad(random:NextNumber(-12, 12)),
				math.rad(random:NextNumber(0, 180)),
				math.rad(random:NextNumber(-10, 10))
			),
			index % 2 == 0 and Palette.stone or Palette.stoneDark,
			Enum.Material.Rock,
			{ shape = index == 1 and Enum.PartType.Ball or nil }
		)
	end
	return model
end

local function createLantern(parent, name, position, rotation)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	local baseCFrame = CFrame.new(position) * CFrame.Angles(0, math.rad(rotation), 0)

	makePart(model, "Foot", Vector3.new(3.2, 0.55, 3.2), baseCFrame * CFrame.new(0, 0.25, 0), Palette.stoneDark, Enum.Material.Slate, { canCollide = false })
	makePart(model, "Pedestal", Vector3.new(1.35, 4.1, 1.35), baseCFrame * CFrame.new(0, 2.45, 0), Palette.stone, Enum.Material.Limestone, { canCollide = false })
	makePart(model, "BronzeBand", Vector3.new(1.65, 0.28, 1.65), baseCFrame * CFrame.new(0, 4.35, 0), Palette.bronze, Enum.Material.Metal, { canCollide = false })
	local glow = makePart(model, "LanternGlow", Vector3.new(1.05, 1.25, 1.05), baseCFrame * CFrame.new(0, 5.05, 0), Palette.warmLight, Enum.Material.Neon, { transparency = 0.08, canCollide = false, castShadow = false })
	makePart(model, "LanternCap", Vector3.new(2.15, 0.35, 2.15), baseCFrame * CFrame.new(0, 5.8, 0) * CFrame.Angles(0, 0, math.rad(3)), Palette.stoneDark, Enum.Material.Slate, { canCollide = false })
	makePart(model, "Crown", Vector3.new(0.4, 0.75, 0.4), baseCFrame * CFrame.new(0, 6.25, 0), Palette.bronze, Enum.Material.Metal, { canCollide = false })
	addPointLight(glow, "WarmWaylight", Palette.warmLight, 1.6, 16, true)
	return model
end

local function createArch(parent, name, position, width, height)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent

	for _, direction in ipairs({ -1, 1 }) do
		local x = direction * width * 0.5
		makePart(model, "Pillar", Vector3.new(3.1, height, 3.1), CFrame.new(position + Vector3.new(x, height * 0.5, 0)), Palette.stone, Enum.Material.Limestone, { canCollide = true })
		makePart(model, "PillarFoot", Vector3.new(4.4, 0.8, 4.4), CFrame.new(position + Vector3.new(x, 0.4, 0)), Palette.stoneDark, Enum.Material.Slate, { canCollide = true })
		makePart(model, "BronzeInlay", Vector3.new(3.35, 0.35, 3.35), CFrame.new(position + Vector3.new(x, height * 0.7, 0)), Palette.bronze, Enum.Material.Metal, { canCollide = false })
	end

	makePart(model, "Lintel", Vector3.new(width + 5, 2.3, 3.4), CFrame.new(position + Vector3.new(0, height + 0.45, 0)), Palette.stoneDark, Enum.Material.Slate, { canCollide = true })
	makePart(model, "JadeLine", Vector3.new(width + 2.8, 0.22, 3.55), CFrame.new(position + Vector3.new(0, height + 0.38, 0)), Palette.jadeSoft, Enum.Material.Neon, { transparency = 0.18, canCollide = false, castShadow = false })
	return model
end

local function createRuin(parent, name, position, rotation, random)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	local base = CFrame.new(position) * CFrame.Angles(0, math.rad(rotation), 0)

	makePart(model, "RuinFloor", Vector3.new(13, 0.55, 9), base * CFrame.new(0, 0.2, 0), Palette.stoneDark, Enum.Material.Slate, { canCollide = false })
	for index, x in ipairs({ -4.7, 0, 4.7 }) do
		local pillarHeight = random:NextNumber(4.5, 8.5)
		local tilt = index == 2 and math.rad(8) or math.rad(random:NextNumber(-4, 4))
		makePart(
			model,
			"BrokenPillar" .. index,
			Vector3.new(1.8, pillarHeight, 1.8),
			base * CFrame.new(x, pillarHeight * 0.5, 0) * CFrame.Angles(0, 0, tilt),
			index == 2 and Palette.stoneLight or Palette.stone,
			Enum.Material.Limestone,
			{ canCollide = false }
		)
	end
	makePart(model, "FallenLintel", Vector3.new(7, 1.1, 1.8), base * CFrame.new(1.5, 0.8, 2.6) * CFrame.Angles(0, math.rad(22), math.rad(7)), Palette.stone, Enum.Material.Limestone, { canCollide = false })
	return model
end

local function createJadeBloom(parent, name, position, tint)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	makePart(model, "Stem", Vector3.new(1.1, 0.16, 0.16), CFrame.new(position + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.rad(90)), Palette.leafDark, Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder, castShadow = false })
	local center = makePart(model, "Core", Vector3.new(0.42, 0.42, 0.42), CFrame.new(position + Vector3.new(0, 1.05, 0)), tint, Enum.Material.Neon, { shape = Enum.PartType.Ball, castShadow = false })
	for index = 1, 4 do
		local angle = math.rad(index * 90)
		makePart(
			model,
			"Petal" .. index,
			Vector3.new(0.65, 0.16, 0.34),
			CFrame.new(position + Vector3.new(math.cos(angle) * 0.42, 1.05, math.sin(angle) * 0.42)) * CFrame.Angles(0, -angle, 0),
			tint:Lerp(Color3.new(1, 1, 1), 0.25),
			Enum.Material.Neon,
			{ shape = Enum.PartType.Ball, transparency = 0.15, castShadow = false }
		)
	end
	addPointLight(center, "BloomLight", tint, 0.45, 7, false)
	return model
end

local function configureLighting()
	Lighting.ClockTime = 15.1
	Lighting.Brightness = 2.35
	Lighting.Ambient = Color3.fromRGB(107, 112, 94)
	Lighting.OutdoorAmbient = Color3.fromRGB(145, 153, 128)
	Lighting.ColorShift_Top = Color3.fromRGB(255, 244, 220)
	Lighting.ColorShift_Bottom = Color3.fromRGB(201, 220, 211)
	Lighting.EnvironmentDiffuseScale = 0.72
	Lighting.EnvironmentSpecularScale = 0.7
	Lighting.ExposureCompensation = 0.08
	Lighting.GeographicLatitude = 28
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.55
	Lighting.FogColor = Color3.fromRGB(184, 207, 200)
	Lighting.FogStart = 180
	Lighting.FogEnd = 620

	local atmosphere = Lighting:FindFirstChild("FracturedGroveAtmosphere")
	if not atmosphere or not atmosphere:IsA("Atmosphere") then
		if atmosphere then
			atmosphere:Destroy()
		end
		atmosphere = Instance.new("Atmosphere")
		atmosphere.Name = "FracturedGroveAtmosphere"
		atmosphere.Parent = Lighting
	end
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("Atmosphere") and child ~= atmosphere then
			child:Destroy()
		end
	end
	atmosphere.Density = 0.23
	atmosphere.Offset = 0.12
	atmosphere.Color = Color3.fromRGB(212, 222, 195)
	atmosphere.Decay = Color3.fromRGB(133, 151, 119)
	atmosphere.Glare = 0.12
	atmosphere.Haze = 0.75

	local colorEffect = Lighting:FindFirstChild("FracturedGroveColor")
	if not colorEffect or not colorEffect:IsA("ColorCorrectionEffect") then
		if colorEffect then
			colorEffect:Destroy()
		end
		colorEffect = Instance.new("ColorCorrectionEffect")
		colorEffect.Name = "FracturedGroveColor"
		colorEffect.Parent = Lighting
	end
	colorEffect.Enabled = true
	colorEffect.Brightness = 0.025
	colorEffect.Contrast = 0.025
	colorEffect.Saturation = 0.06
	colorEffect.TintColor = Color3.fromRGB(255, 251, 237)

	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if not bloom then
		bloom = Instance.new("BloomEffect")
		bloom.Name = "Bloom"
		bloom.Parent = Lighting
	end
	bloom.Enabled = true
	bloom.Intensity = 0.22
	bloom.Size = 22
	bloom.Threshold = 1.35

	local sunRays = Lighting:FindFirstChildOfClass("SunRaysEffect")
	if not sunRays then
		sunRays = Instance.new("SunRaysEffect")
		sunRays.Name = "SunRays"
		sunRays.Parent = Lighting
	end
	sunRays.Enabled = true
	sunRays.Intensity = 0.045
	sunRays.Spread = 0.62

	local depthOfField = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
	if depthOfField then
		depthOfField.Enabled = false
	end

	local clouds = Workspace.Terrain:FindFirstChild("FracturedGroveClouds")
	if not clouds or not clouds:IsA("Clouds") then
		if clouds then
			clouds:Destroy()
		end
		clouds = Instance.new("Clouds")
		clouds.Name = "FracturedGroveClouds"
		clouds.Parent = Workspace.Terrain
	end
	clouds.Color = Color3.fromRGB(238, 243, 235)
	clouds.Cover = 0.28
	clouds.Density = 0.36
end

local function buildTerrainBackdrop(parent)
	local terrain = Workspace.Terrain
	terrain.WaterColor = Palette.water
	terrain.WaterReflectance = 0.08
	terrain.WaterTransparency = 0.38
	terrain.WaterWaveSize = 0.08
	terrain.WaterWaveSpeed = 7

	pcall(function()
		terrain:SetMaterialColor(Enum.Material.Grass, Palette.groundDark)
		terrain:SetMaterialColor(Enum.Material.Ground, Palette.ground)
		terrain:SetMaterialColor(Enum.Material.Rock, Palette.stoneDark)
	end)

	-- Terrain snaps to four-stud voxels, so a precise part keeps the authored camps and props above ground.
	makePart(
		parent,
		"ValleyUnderlay",
		Vector3.new(520, 0.8, 560),
		CFrame.new(10.6, 0.687, -145),
		Palette.ground,
		Enum.Material.LeafyGrass,
		{ canCollide = true }
	)

	local hills = {
		{ Vector3.new(-148, -16, 78), 39 },
		{ Vector3.new(-72, -18, 88), 34 },
		{ Vector3.new(18, -19, 94), 37 },
		{ Vector3.new(112, -17, 86), 38 },
		{ Vector3.new(186, -16, 72), 44 },
		{ Vector3.new(-190, -16, -80), 42 },
		{ Vector3.new(-195, -17, -177), 46 },
		{ Vector3.new(-188, -17, -282), 43 },
		{ Vector3.new(201, -17, -74), 41 },
		{ Vector3.new(207, -18, -178), 47 },
		{ Vector3.new(199, -17, -284), 44 },
		{ Vector3.new(-119, -17, -395), 43 },
		{ Vector3.new(-28, -18, -408), 40 },
		{ Vector3.new(66, -17, -403), 44 },
		{ Vector3.new(151, -16, -392), 42 },
	}
	for _, hill in ipairs(hills) do
		terrain:FillBall(hill[1], hill[2], Enum.Material.Grass)
	end

	local rockyPeaks = {
		{ Vector3.new(-205, -10, -22), 23 },
		{ Vector3.new(220, -10, -132), 27 },
		{ Vector3.new(-211, -11, -241), 25 },
		{ Vector3.new(181, -11, -385), 27 },
	}
	for _, peak in ipairs(rockyPeaks) do
		terrain:FillBall(peak[1], peak[2], Enum.Material.Rock)
	end
end

local function refreshExistingWorld(world)
	local ground = world:FindFirstChild("Ground")
	if ground then
		for _, descendant in ipairs(ground:GetDescendants()) do
			if descendant:IsA("BasePart") then
				if descendant.Name == "GroveFloor" then
					descendant.Color = Palette.ground
					descendant.Material = Enum.Material.LeafyGrass
				elseif string.find(descendant.Name, "PathStone", 1, true) then
					local number = tonumber(string.match(descendant.Name, "%d+")) or 0
					descendant.Color = number % 2 == 0 and Palette.path or Palette.pathLight
					descendant.Material = Enum.Material.Limestone
				elseif descendant.Name == "SpawnDais" or descendant.Name == "PortalCourt" then
					descendant.Color = Palette.stoneLight
					descendant.Material = Enum.Material.Slate
				elseif descendant.Name == "BossCauseway" or descendant.Name == "BossArenaFloor" then
					descendant.Color = Palette.stone
					descendant.Material = Enum.Material.Rock
				end
			end
		end
	end

	local scenery = world:FindFirstChild("Scenery")
	if scenery then
		for _, model in ipairs(scenery:GetChildren()) do
			local modelNumber = tonumber(string.match(model.Name, "%d+")) or 0
			for _, descendant in ipairs(model:GetDescendants()) do
				if descendant:IsA("BasePart") then
					if descendant.Name == "Trunk" or string.find(descendant.Name, "Branch", 1, true) then
						descendant.Color = modelNumber % 2 == 0 and Palette.wood or Palette.woodDark
						descendant.Material = Enum.Material.Wood
					elseif string.find(descendant.Name, "Canopy", 1, true) then
						descendant.Color = modelNumber % 3 == 0 and Palette.leafLight or Palette.leaf
						descendant.Material = Enum.Material.LeafyGrass
					end
				end
			end
		end
	end

	local camps = world:FindFirstChild("Camps")
	if camps then
		local campPalette = {
			MossboundCamp = Color3.fromRGB(78, 139, 93),
			RiftfangCamp = Color3.fromRGB(70, 148, 157),
			StonebarkCamp = Color3.fromRGB(161, 116, 61),
		}
		for _, camp in ipairs(camps:GetChildren()) do
			if camp:IsA("Model") and campPalette[camp.Name] then
				for _, descendant in ipairs(camp:GetDescendants()) do
					if descendant:IsA("BasePart") then
						if descendant.Name == "CampGround" then
							descendant.Color = Palette.groundDark:Lerp(campPalette[camp.Name], 0.22)
							descendant.Material = Enum.Material.Ground
						elseif string.find(descendant.Name, "BoundaryStone", 1, true) then
							descendant.Color = Palette.stone
							descendant.Material = Enum.Material.Limestone
						elseif string.find(descendant.Name, "RiftCrystal", 1, true) then
							descendant.Color = campPalette[camp.Name]:Lerp(Color3.new(1, 1, 1), 0.18)
							descendant.Material = Enum.Material.Neon
						end
					end
				end
				local standard = camp:FindFirstChild("CampStandard")
				if standard and standard:IsA("BasePart") then
					local glow = standard:FindFirstChild("ModernCampGlow")
					if not glow then
						glow = Instance.new("PointLight")
						glow.Name = "ModernCampGlow"
						glow.Parent = standard
					end
					glow.Color = campPalette[camp.Name]
					glow.Brightness = 0.8
					glow.Range = 19
				end
			end
		end
	end
end

local function configureWorldSpawn(world)
	local ground = world:FindFirstChild("Ground")
	local dais = ground and ground:FindFirstChild("SpawnDais")
	if not dais or not dais:IsA("BasePart") then
		warn("[World1Environment] SpawnDais is missing")
		return
	end

	local spawnLocation = Workspace:FindFirstChildOfClass("SpawnLocation")
	if not spawnLocation then
		spawnLocation = Instance.new("SpawnLocation")
		spawnLocation.Name = "SpawnLocation"
		spawnLocation.Parent = Workspace
	end

	local raycastParameters = RaycastParams.new()
	raycastParameters.FilterType = Enum.RaycastFilterType.Exclude
	raycastParameters.FilterDescendantsInstances = { spawnLocation }
	raycastParameters.RespectCanCollide = true
	local spawnCenter = world:GetAttribute("ChronicleSpawnPosition") or dais.Position
	local hit = Workspace:Raycast(spawnCenter + Vector3.new(0, 10, 0), Vector3.new(0, -30, 0), raycastParameters)
	local surfaceY = hit and hit.Position.Y or dais.Position.Y + 0.4
	local spawnPosition = Vector3.new(spawnCenter.X, surfaceY + 0.55, spawnCenter.Z)

	spawnLocation.Size = Vector3.new(6, 1, 6)
	spawnLocation.CFrame = CFrame.lookAt(spawnPosition, spawnPosition + Vector3.new(0, 0, -1))
	spawnLocation.Anchored = true
	spawnLocation.CanCollide = false
	spawnLocation.CanTouch = false
	spawnLocation.CanQuery = false
	spawnLocation.Transparency = 1
	spawnLocation.Neutral = true
	spawnLocation.Enabled = true
	spawnLocation.Duration = 0
	spawnLocation.AllowTeamChangeOnTouch = false
	spawnLocation:SetAttribute("World1CenteredSpawn", true)

	local function assignRespawn(player)
		player.RespawnLocation = spawnLocation
	end
	for _, player in ipairs(Players:GetPlayers()) do
		assignRespawn(player)
	end
	Players.PlayerAdded:Connect(assignRespawn)
end

local function buildEnvironment(world)
	local existing = world:FindFirstChild(DECOR_NAME)
	if existing then
		existing:Destroy()
	end

	local decor = Instance.new("Folder")
	decor.Name = DECOR_NAME
	decor:SetAttribute("Style", "SunlitJadeGrove")
	decor:SetAttribute("Version", 1)
	decor.Parent = world

	local trees = Instance.new("Folder")
	trees.Name = "SunlitTrees"
	trees.Parent = decor
	local rocks = Instance.new("Folder")
	rocks.Name = "CliffsAndRocks"
	rocks.Parent = decor
	local pathLights = Instance.new("Folder")
	pathLights.Name = "PathLanterns"
	pathLights.Parent = decor
	local foliage = Instance.new("Folder")
	foliage.Name = "GroundFoliage"
	foliage.Parent = decor
	local landmarks = Instance.new("Folder")
	landmarks.Name = "RPGLandmarks"
	landmarks.Parent = decor
	local ambience = Instance.new("Folder")
	ambience.Name = "AmbientVFX"
	ambience.Parent = decor

	local random = Random.new(104729)
	buildTerrainBackdrop(decor)
	local treeZ = { -5, -29, -54, -78, -104, -132, -159, -187, -216, -244, -272 }
	for index, z in ipairs(treeZ) do
		createTree(
			trees,
			"WestGroveTree" .. index,
			Vector3.new(random:NextNumber(-84, -72), GROUND_Y, z + random:NextNumber(-7, 7)),
			random:NextNumber(14, 21),
			random:NextNumber(0.85, 1.2),
			index
		)
		createTree(
			trees,
			"EastGroveTree" .. index,
			Vector3.new(random:NextNumber(91, 104), GROUND_Y, z + random:NextNumber(-7, 7)),
			random:NextNumber(15, 23),
			random:NextNumber(0.9, 1.25),
			index + 1
		)
		if index % 2 == 1 then
			createTree(
				trees,
				"WestVistaTree" .. index,
				Vector3.new(random:NextNumber(-126, -108), GROUND_Y, z + random:NextNumber(-10, 10)),
				random:NextNumber(19, 28),
				random:NextNumber(1.05, 1.4),
				index + 2
			)
			createTree(
				trees,
				"EastVistaTree" .. index,
				Vector3.new(random:NextNumber(127, 145), GROUND_Y, z + random:NextNumber(-10, 10)),
				random:NextNumber(20, 29),
				random:NextNumber(1.05, 1.45),
				index + 3
			)
		end
	end
	for index = 1, 8 do
		createTree(
			trees,
			"SouthernVistaTree" .. index,
			Vector3.new(-105 + index * 28, GROUND_Y, random:NextNumber(-326, -309)),
			random:NextNumber(20, 30),
			random:NextNumber(1.05, 1.45),
			index + 4
		)
	end

	for index, z in ipairs({ -14, -45, -74, -108, -139, -171, -205, -238, -270 }) do
		createRockCluster(rocks, "WestCliff" .. index, Vector3.new(random:NextNumber(-92, -84), GROUND_Y, z), random:NextNumber(1.4, 2.15), random)
		createRockCluster(rocks, "EastCliff" .. index, Vector3.new(random:NextNumber(102, 111), GROUND_Y, z + 10), random:NextNumber(1.45, 2.25), random)
	end

	local creekPoints = {
		{ -61, -8, 8, 30, -7 },
		{ -66, -36, 9, 34, 10 },
		{ -64, -68, 10, 34, -8 },
		{ -70, -101, 9, 35, 9 },
		{ -67, -135, 11, 35, -7 },
		{ -73, -168, 9, 34, 7 },
		{ -70, -202, 10, 36, -6 },
		{ -75, -236, 8, 35, 5 },
	}
	for index, data in ipairs(creekPoints) do
		makePart(
			decor,
			"JadeCreek" .. index,
			Vector3.new(data[3], 0.14, data[4]),
			CFrame.new(data[1], GROUND_Y + 0.03, data[2]) * CFrame.Angles(0, math.rad(data[5]), 0),
			Palette.water,
			Enum.Material.SmoothPlastic,
			{ transparency = 0.12, reflectance = 0.05, castShadow = false }
		)
		if index % 2 == 0 then
			createRockCluster(rocks, "CreekBank" .. index, Vector3.new(data[1] + 7, GROUND_Y, data[2]), 0.62, random)
		end
	end

	local lanternZ = { -7, -32, -58, -84, -112, -139, -171, -204, -230 }
	for index, z in ipairs(lanternZ) do
		local side = index % 2 == 0 and -1 or 1
		createLantern(pathLights, "WayLantern" .. index, Vector3.new(10.6 + side * 17, GROUND_Y, z), side == 1 and 180 or 0)
	end

	for index = 1, 30 do
		local z = random:NextNumber(-266, 1)
		local side = index % 2 == 0 and -1 or 1
		local x = side == -1 and random:NextNumber(-78, -50) or random:NextNumber(70, 98)
		createShrub(foliage, "GroveShrub" .. index, Vector3.new(x, GROUND_Y, z), random:NextNumber(0.65, 1.15), index)
	end

	local campBlooms = {
		{ center = Vector3.new(-32.4, GROUND_Y, -61.2), color = Color3.fromRGB(104, 232, 146) },
		{ center = Vector3.new(53.6, GROUND_Y, -86.2), color = Color3.fromRGB(96, 217, 236) },
		{ center = Vector3.new(10.6, GROUND_Y, -128.2), color = Color3.fromRGB(255, 174, 91) },
	}
	for campIndex, camp in ipairs(campBlooms) do
		for bloomIndex = 1, 5 do
			local angle = math.rad((bloomIndex - 1) * 72 + campIndex * 13)
			local radius = 23 + (bloomIndex % 2) * 4
			createJadeBloom(
				foliage,
				"CampBloom" .. campIndex .. "_" .. bloomIndex,
				camp.center + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius),
				camp.color
			)
		end
	end

	if not world:GetAttribute("HasCustomChronicleSanctuary") then
		createArch(landmarks, "InitiateArch", Vector3.new(10.6, GROUND_Y, -8), 24, 11.5)
	end
	createArch(landmarks, "WardenGate", Vector3.new(10.6, GROUND_Y, -148), 34, 13.5)
	createRuin(landmarks, "WesternScholarRuin", Vector3.new(-54, GROUND_Y, -145), 18, random)
	createRuin(landmarks, "EasternWatchRuin", Vector3.new(76, GROUND_Y, -196), -24, random)

	addMotes(ambience, "SpawnMotes", Vector3.new(10.6, 7, -5), Palette.gold, 180, 2.2)
	addMotes(ambience, "MossboundMotes", Vector3.new(-32.4, 7, -61.2), Color3.fromRGB(105, 238, 157), 180, 2.8)
	addMotes(ambience, "RiftfangMotes", Vector3.new(53.6, 7, -86.2), Color3.fromRGB(91, 222, 239), 180, 2.8)
	addMotes(ambience, "StonebarkMotes", Vector3.new(10.6, 7, -128.2), Color3.fromRGB(255, 177, 91), 180, 2.8)
	addMotes(ambience, "WardenMotes", Vector3.new(10.6, 9, -182), Palette.jade, 180, 3.2)
	addMotes(ambience, "PortalMotes", Vector3.new(10.6, 9, -234), Color3.fromRGB(118, 198, 255), 180, 3)

	world:SetAttribute("EnvironmentStyle", "SunlitJadeGrove")
	world:SetAttribute("EnvironmentVersion", 1)
	HubLayout.Apply(world, decor)
	Forest.Build(world, decor)
	return decor
end

local world = Workspace:WaitForChild(WORLD_NAME, 30)
if not world then
	warn("[World1Environment] Could not find " .. WORLD_NAME)
	return
end

configureLighting()
refreshExistingWorld(world)
buildEnvironment(world)
configureWorldSpawn(world)
