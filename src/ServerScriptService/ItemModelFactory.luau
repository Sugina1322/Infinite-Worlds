local ItemModelFactory = {}

local BRONZE = Color3.fromRGB(112, 75, 40)
local DARK_BRONZE = Color3.fromRGB(43, 31, 32)
local RIFT_VIOLET = Color3.fromRGB(221, 140, 235)
local PALE_JADE = Color3.fromRGB(187, 255, 220)
local GENERATED_MODEL_VERSION = 2

local function configurePart(part, name, size, cframe, color, material)
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material
	part.Anchored = false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = true
	part.Massless = true
	return part
end

local function addPart(model, className, name, size, cframe, color, material)
	local part = configurePart(Instance.new(className), name, size, cframe, color, material)
	part.Parent = model
	return part
end

local function weldTo(handle, part)
	if part == handle then return end
	local weld = Instance.new("WeldConstraint")
	weld.Name = "InternalWeld"
	weld.Part0 = handle
	weld.Part1 = part
	weld.Parent = part
end

local function buildRiftwingCrest()
	local model = Instance.new("Model")
	model.Name = "riftwing_crest"
	model:SetAttribute("GeneratedItemModel", true)
	model:SetAttribute("GeneratedItemModelVersion", GENERATED_MODEL_VERSION)

	local faceRotation = CFrame.Angles(0, math.rad(90), 0)
	local handle = addPart(
		model,
		"Part",
		"Handle",
		Vector3.new(0.18, 0.92, 0.92),
		faceRotation,
		BRONZE,
		Enum.Material.Metal
	)
	handle.Shape = Enum.PartType.Cylinder
	model.PrimaryPart = handle

	local grip = Instance.new("Attachment")
	grip.Name = "GripAttachment"
	grip.Parent = handle

	local inlay = addPart(
		model,
		"Part",
		"RiftInlay",
		Vector3.new(0.14, 0.7, 0.7),
		CFrame.new(0, 0, -0.12) * faceRotation,
		DARK_BRONZE,
		Enum.Material.Slate
	)
	inlay.Shape = Enum.PartType.Cylinder

	local core = addPart(
		model,
		"Part",
		"RiftCore",
		Vector3.new(0.36, 0.36, 0.36),
		CFrame.new(0, 0, -0.25),
		RIFT_VIOLET,
		Enum.Material.Neon
	)
	core.Shape = Enum.PartType.Ball

	for index = 0, 7 do
		local angle = math.rad(index * 45)
		local radius = 0.53
		local rune = addPart(
			model,
			"Part",
			"BronzeRune" .. tostring(index + 1),
			Vector3.new(0.09, 0.22, 0.11),
			CFrame.new(math.sin(angle) * radius, math.cos(angle) * radius, -0.18)
				* CFrame.Angles(0, 0, -angle),
			index % 2 == 0 and BRONZE or PALE_JADE,
			index % 2 == 0 and Enum.Material.Metal or Enum.Material.Neon
		)
		weldTo(handle, rune)
	end

	for _, side in ipairs({ -1, 1 }) do
		for featherIndex = 1, 3 do
			local distance = 0.48 + featherIndex * 0.2
			local feather = addPart(
				model,
				"WedgePart",
				"WingFeather" .. (side < 0 and "L" or "R") .. tostring(featherIndex),
				Vector3.new(0.2, 0.34 + featherIndex * 0.08, 0.18),
				CFrame.new(side * distance, 0.22 - featherIndex * 0.13, -0.08)
					* CFrame.Angles(math.rad(8), 0, math.rad(side * (28 + featherIndex * 7))),
				featherIndex == 1 and PALE_JADE or RIFT_VIOLET,
				Enum.Material.Neon
			)
			weldTo(handle, feather)
		end
	end

	local crown = addPart(
		model,
		"WedgePart",
		"CrownShard",
		Vector3.new(0.3, 0.46, 0.18),
		CFrame.new(0, 0.67, -0.08) * CFrame.Angles(0, math.rad(90), 0),
		PALE_JADE,
		Enum.Material.Neon
	)
	local tailLeft = addPart(
		model,
		"WedgePart",
		"TailShardLeft",
		Vector3.new(0.22, 0.48, 0.16),
		CFrame.new(-0.18, -0.66, -0.06) * CFrame.Angles(math.rad(180), 0, math.rad(-12)),
		BRONZE,
		Enum.Material.Metal
	)
	local tailRight = addPart(
		model,
		"WedgePart",
		"TailShardRight",
		Vector3.new(0.22, 0.48, 0.16),
		CFrame.new(0.18, -0.66, -0.06) * CFrame.Angles(math.rad(180), 0, math.rad(12)),
		BRONZE,
		Enum.Material.Metal
	)

	for _, part in ipairs({ inlay, core, crown, tailLeft, tailRight }) do
		weldTo(handle, part)
	end

	local coreAttachment = Instance.new("Attachment")
	coreAttachment.Name = "RiftCoreAttachment"
	coreAttachment.Parent = core

	local motes = Instance.new("ParticleEmitter")
	motes.Name = "RiftCoreMotes"
	motes.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	motes.Color = ColorSequence.new(RIFT_VIOLET, PALE_JADE)
	motes.LightEmission = 1
	motes.LightInfluence = 0
	motes.Rate = 4
	motes.Lifetime = NumberRange.new(0.55, 0.9)
	motes.Speed = NumberRange.new(0.1, 0.4)
	motes.SpreadAngle = Vector2.new(180, 180)
	motes.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.2, 0.13),
		NumberSequenceKeypoint.new(1, 0),
	})
	motes.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.18),
		NumberSequenceKeypoint.new(1, 1),
	})
	motes.Parent = coreAttachment

	local light = Instance.new("PointLight")
	light.Name = "RiftCoreLight"
	light.Color = RIFT_VIOLET
	light.Brightness = 1.4
	light.Range = 5
	light.Shadows = false
	light.Parent = core

	return model
end

local function finishModel(model, handle)
	model.PrimaryPart = handle
	if not handle:FindFirstChild("GripAttachment") then
		local grip = Instance.new("Attachment")
		grip.Name = "GripAttachment"
		grip.Parent = handle
	end
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BasePart") then
			weldTo(handle, descendant)
		end
	end
	return model
end

local function newGeneratedModel(name)
	local model = Instance.new("Model")
	model.Name = name
	model:SetAttribute("GeneratedItemModel", true)
	model:SetAttribute("GeneratedItemModelVersion", GENERATED_MODEL_VERSION)
	return model
end

local function addBarBetween(model, name, pointA, pointB, width, color, material)
	local midpoint = (pointA + pointB) * 0.5
	local bar = addPart(
		model,
		"Part",
		name,
		Vector3.new(width, width, (pointB - pointA).Magnitude),
		CFrame.lookAt(midpoint, pointB),
		color,
		material
	)
	return bar
end

local function buildGalehookSpear()
	local model = newGeneratedModel("galehook_spear")
	local bronze = Color3.fromRGB(154, 105, 57)
	local darkWood = Color3.fromRGB(67, 57, 48)
	local jade = Color3.fromRGB(86, 226, 198)
	local pale = Color3.fromRGB(218, 255, 232)

	local handle = addPart(model, "Part", "Handle", Vector3.new(0.28, 2.75, 0.28), CFrame.new(0, -0.45, 0), darkWood, Enum.Material.Wood)
	addPart(model, "Part", "LowerCap", Vector3.new(0.38, 0.22, 0.38), CFrame.new(0, -1.9, 0), bronze, Enum.Material.Metal)
	addPart(model, "Part", "UpperCollar", Vector3.new(0.44, 0.22, 0.44), CFrame.new(0, 0.96, 0), bronze, Enum.Material.Metal)
	for index = 1, 3 do
		addPart(
			model,
			"Part",
			"GripRing" .. tostring(index),
			Vector3.new(0.34, 0.08, 0.34),
			CFrame.new(0, -1.28 + (index - 1) * 0.3, 0),
			bronze,
			Enum.Material.Metal
		)
	end
	local channel = addPart(model, "Part", "GaleChannel", Vector3.new(0.14, 1.35, 0.14), CFrame.new(0, 1.62, 0), jade, Enum.Material.Neon)
	local tip = addPart(model, "WedgePart", "GaleTip", Vector3.new(0.62, 1.2, 0.26), CFrame.new(0, 2.48, 0) * CFrame.Angles(0, math.rad(90), 0), pale, Enum.Material.Metal)
	addPart(model, "WedgePart", "GaleHook", Vector3.new(0.3, 0.76, 0.24), CFrame.new(0.42, 1.98, 0) * CFrame.Angles(0, math.rad(90), math.rad(-45)), jade, Enum.Material.Neon)
	channel.Transparency = 0.08
	tip.Reflectance = 0.12
	return finishModel(model, handle)
end

local function buildFrostveilKatana()
	local model = newGeneratedModel("frostveil_katana")
	local dark = Color3.fromRGB(29, 36, 43)
	local silver = Color3.fromRGB(165, 187, 196)
	local ice = Color3.fromRGB(151, 236, 255)
	local frost = Color3.fromRGB(222, 252, 255)

	local handle = addPart(model, "Part", "Handle", Vector3.new(0.24, 1.02, 0.28), CFrame.new(0, -0.55, 0), dark, Enum.Material.Wood)
	for index = 1, 4 do
		addPart(model, "Part", "HandleWrap" .. index, Vector3.new(0.29, 0.08, 0.33), CFrame.new(0, -0.95 + index * 0.2, 0), ice, Enum.Material.Fabric)
	end
	addPart(model, "Part", "FrostGuard", Vector3.new(0.9, 0.12, 0.32), CFrame.new(0, 0.02, 0), silver, Enum.Material.Metal)
	addPart(model, "Part", "FrostBlade", Vector3.new(0.2, 2.42, 0.13), CFrame.new(0, 1.3, 0), silver, Enum.Material.Metal)
	local edge = addPart(model, "Part", "FrostEdge", Vector3.new(0.055, 2.35, 0.15), CFrame.new(0.125, 1.33, 0), ice, Enum.Material.Neon)
	local tip = addPart(model, "WedgePart", "FrostTip", Vector3.new(0.24, 0.58, 0.14), CFrame.new(0, 2.78, 0) * CFrame.Angles(0, math.rad(90), 0), frost, Enum.Material.Neon)
	edge.Transparency = 0.06
	tip.Transparency = 0.04
	return finishModel(model, handle)
end

local function buildCinderchainGauntlets()
	local model = newGeneratedModel("cinderchain_gauntlets")
	local iron = Color3.fromRGB(48, 42, 40)
	local bronze = Color3.fromRGB(123, 74, 42)
	local ember = Color3.fromRGB(255, 111, 44)
	local red = Color3.fromRGB(173, 28, 25)

	local handle = addPart(model, "Part", "Handle", Vector3.new(0.72, 0.9, 0.66), CFrame.new(0, 0, 0), iron, Enum.Material.Metal)
	addPart(model, "Part", "WristCuff", Vector3.new(0.88, 0.34, 0.82), CFrame.new(0, -0.57, 0), bronze, Enum.Material.Metal)
	local core = addPart(model, "Part", "CinderCore", Vector3.new(0.44, 0.38, 0.18), CFrame.new(0, 0.05, -0.42), red, Enum.Material.Neon)
	core.Shape = Enum.PartType.Ball
	local knuckleCore = addPart(model, "Part", "KnuckleCore", Vector3.new(0.78, 0.2, 0.7), CFrame.new(0, 0.53, -0.05), ember, Enum.Material.Neon)
	for index = 1, 4 do
		local x = -0.3 + (index - 1) * 0.2
		local knuckle = addPart(model, "Part", "ChainKnuckle" .. index, Vector3.new(0.16, 0.25, 0.74), CFrame.new(x, 0.56, -0.03), index % 2 == 0 and bronze or iron, Enum.Material.Metal)
		knuckle.Shape = Enum.PartType.Cylinder
	end
	for index = 1, 3 do
		local link = addPart(model, "Part", "CinderLink" .. index, Vector3.new(0.12, 0.12, 0.12), CFrame.new(-0.42 + index * 0.22, -0.46, -0.42), ember, Enum.Material.Neon)
		link.Shape = Enum.PartType.Ball
	end
	knuckleCore.Transparency = 0.16
	return finishModel(model, handle)
end

local function buildStarfallLongbow()
	local model = newGeneratedModel("starfall_longbow")
	local moonwood = Color3.fromRGB(96, 72, 118)
	local bronze = Color3.fromRGB(168, 122, 65)
	local violet = Color3.fromRGB(145, 127, 255)
	local gold = Color3.fromRGB(255, 213, 105)

	local handle = addPart(model, "Part", "Handle", Vector3.new(0.24, 0.88, 0.28), CFrame.new(0, 0, 0), bronze, Enum.Material.Wood)
	local topPoints = {
		Vector3.new(0, 0.38, 0), Vector3.new(0.22, 0.9, 0),
		Vector3.new(0.46, 1.48, 0), Vector3.new(0.5, 1.94, 0), Vector3.new(0.24, 2.35, 0),
	}
	local bottomPoints = {
		Vector3.new(0, -0.38, 0), Vector3.new(0.22, -0.9, 0),
		Vector3.new(0.46, -1.48, 0), Vector3.new(0.5, -1.94, 0), Vector3.new(0.24, -2.35, 0),
	}
	for index = 1, #topPoints - 1 do
		addBarBetween(model, "UpperLimb" .. index, topPoints[index], topPoints[index + 1], 0.18, index == 2 and violet or moonwood, index == 2 and Enum.Material.Neon or Enum.Material.Wood)
		addBarBetween(model, "LowerLimb" .. index, bottomPoints[index], bottomPoints[index + 1], 0.18, index == 2 and violet or moonwood, index == 2 and Enum.Material.Neon or Enum.Material.Wood)
	end
	for index = -2, 2 do
		addPart(model, "Part", "GripWrap" .. tostring(index + 3), Vector3.new(0.265, 0.08, 0.305), CFrame.new(0, index * 0.15, 0), moonwood, Enum.Material.Leather)
	end
	addPart(model, "WedgePart", "ArrowRest", Vector3.new(0.34, 0.1, 0.34), CFrame.new(-0.18, 0.18, -0.08) * CFrame.Angles(0, math.rad(90), 0), bronze, Enum.Material.Metal)
	local upperTip = addPart(model, "Part", "UpperBowTip", Vector3.new(0.16, 0.16, 0.18), CFrame.new(topPoints[#topPoints]), gold, Enum.Material.Metal)
	upperTip.Shape = Enum.PartType.Ball
	local lowerTip = addPart(model, "Part", "LowerBowTip", Vector3.new(0.16, 0.16, 0.18), CFrame.new(bottomPoints[#bottomPoints]), gold, Enum.Material.Metal)
	lowerTip.Shape = Enum.PartType.Ball
	local nockPoint = Vector3.new(-0.42, 0, 0)
	addBarBetween(model, "UpperString", topPoints[#topPoints], nockPoint, 0.035, gold, Enum.Material.Neon)
	addBarBetween(model, "LowerString", nockPoint, bottomPoints[#bottomPoints], 0.035, gold, Enum.Material.Neon)
	local nock = addPart(model, "Part", "AstralNock", Vector3.new(0.2, 0.2, 0.2), CFrame.new(nockPoint), violet, Enum.Material.Neon)
	nock.Shape = Enum.PartType.Ball
	addBarBetween(model, "AstralArrow", nockPoint + Vector3.new(0, 0, 0.15), nockPoint + Vector3.new(0, 0, -1.62), 0.07, gold, Enum.Material.Neon)
	local tip = addPart(model, "WedgePart", "StarTip", Vector3.new(0.25, 0.38, 0.2), CFrame.new(nockPoint + Vector3.new(0, 0, -1.78)) * CFrame.Angles(math.rad(90), 0, 0), gold, Enum.Material.Neon)
	addPart(model, "WedgePart", "ArrowFletchingLeft", Vector3.new(0.22, 0.28, 0.08), CFrame.new(nockPoint + Vector3.new(-0.08, 0, 0.04)) * CFrame.Angles(0, math.rad(90), 0), violet, Enum.Material.Neon)
	addPart(model, "WedgePart", "ArrowFletchingRight", Vector3.new(0.22, 0.28, 0.08), CFrame.new(nockPoint + Vector3.new(0.08, 0, 0.04)) * CFrame.Angles(0, math.rad(-90), 0), violet, Enum.Material.Neon)
	return finishModel(model, handle)
end

local function buildMoonwaterPearl()
	local model = newGeneratedModel("moonwater_pearl")
	local blue = Color3.fromRGB(78, 175, 255)
	local jade = Color3.fromRGB(95, 232, 191)
	local bronze = Color3.fromRGB(117, 88, 52)
	local handle = addPart(model, "Part", "Handle", Vector3.new(0.5, 0.5, 0.5), CFrame.new(), blue, Enum.Material.Neon)
	handle.Shape = Enum.PartType.Ball
	for index = 0, 7 do
		local angle = math.rad(index * 45)
		local bead = addPart(model, "Part", "TideBead" .. tostring(index + 1), Vector3.new(0.12, 0.12, 0.12), CFrame.new(math.cos(angle) * 0.52, math.sin(angle) * 0.52, 0), index % 2 == 0 and jade or bronze, index % 2 == 0 and Enum.Material.Neon or Enum.Material.Metal)
		bead.Shape = Enum.PartType.Ball
	end
	addPart(model, "Part", "PearlCrown", Vector3.new(0.18, 0.3, 0.18), CFrame.new(0, 0.48, 0), bronze, Enum.Material.Metal)
	return finishModel(model, handle)
end

local function buildBloodmoonTalisman()
	local model = newGeneratedModel("bloodmoon_talisman")
	local ink = Color3.fromRGB(35, 18, 22)
	local bronze = Color3.fromRGB(115, 67, 45)
	local red = Color3.fromRGB(190, 31, 42)
	local parchment = Color3.fromRGB(181, 139, 91)
	local handle = addPart(model, "Part", "Handle", Vector3.new(0.62, 1.08, 0.14), CFrame.new(), ink, Enum.Material.Slate)
	addPart(model, "Part", "TalismanInset", Vector3.new(0.48, 0.9, 0.06), CFrame.new(0, 0, -0.1), parchment, Enum.Material.Fabric)
	local moon = addPart(model, "Part", "BloodMoonCore", Vector3.new(0.35, 0.35, 0.1), CFrame.new(0, 0.16, -0.17), red, Enum.Material.Neon)
	moon.Shape = Enum.PartType.Ball
	for _, x in ipairs({ -0.33, 0.33 }) do
		addPart(model, "Part", "BronzeRail" .. tostring(x), Vector3.new(0.08, 1.18, 0.2), CFrame.new(x, 0, 0), bronze, Enum.Material.Metal)
	end
	for index, x in ipairs({ -0.18, 0, 0.18 }) do
		addPart(model, "WedgePart", "PrayerTail" .. index, Vector3.new(0.13, 0.55, 0.08), CFrame.new(x, -0.78, 0) * CFrame.Angles(math.rad(180), 0, 0), index == 2 and red or parchment, Enum.Material.Fabric)
	end
	return finishModel(model, handle)
end

local function buildEchoingTempleBell()
	local model = newGeneratedModel("echoing_temple_bell")
	local bronze = Color3.fromRGB(137, 100, 48)
	local dark = Color3.fromRGB(52, 43, 35)
	local jade = Color3.fromRGB(91, 213, 155)
	local gold = Color3.fromRGB(235, 187, 78)
	local handle = addPart(model, "Part", "Handle", Vector3.new(0.72, 0.84, 0.72), CFrame.new(0, -0.05, 0) * CFrame.Angles(0, 0, math.rad(90)), bronze, Enum.Material.Metal)
	handle.Shape = Enum.PartType.Cylinder
	local rim = addPart(model, "Part", "BellRim", Vector3.new(0.18, 0.94, 0.94), CFrame.new(0, -0.49, 0) * CFrame.Angles(0, 0, math.rad(90)), dark, Enum.Material.Metal)
	rim.Shape = Enum.PartType.Cylinder
	local throat = addPart(model, "Part", "JadeThroat", Vector3.new(0.22, 0.3, 0.22), CFrame.new(0, -0.62, 0), jade, Enum.Material.Neon)
	throat.Shape = Enum.PartType.Ball
	addPart(model, "Part", "BellCrown", Vector3.new(0.36, 0.18, 0.36), CFrame.new(0, 0.47, 0), gold, Enum.Material.Metal)
	for index = 0, 5 do
		local angle = math.rad(index * 60)
		local rune = addPart(model, "Part", "BellRune" .. tostring(index + 1), Vector3.new(0.09, 0.16, 0.09), CFrame.new(math.cos(angle) * 0.37, math.sin(angle) * 0.18, -0.38), index % 2 == 0 and jade or gold, Enum.Material.Neon)
		rune.Shape = Enum.PartType.Ball
	end
	return finishModel(model, handle)
end

local function buildHollowLotus()
	local model = newGeneratedModel("hollow_lotus")
	local violet = Color3.fromRGB(142, 76, 230)
	local magenta = Color3.fromRGB(235, 92, 196)
	local ink = Color3.fromRGB(30, 20, 40)
	local handle = addPart(model, "Part", "Handle", Vector3.new(0.38, 0.38, 0.38), CFrame.new(), violet, Enum.Material.Neon)
	handle.Shape = Enum.PartType.Ball
	for index = 0, 7 do
		local angle = math.rad(index * 45)
		local radius = index % 2 == 0 and 0.48 or 0.42
		addPart(
			model,
			"WedgePart",
			"LotusPetal" .. tostring(index + 1),
			Vector3.new(0.3, 0.62, 0.15),
			CFrame.new(math.cos(angle) * radius, math.sin(angle) * radius, 0)
				* CFrame.Angles(0, 0, angle - math.rad(90)),
			index % 2 == 0 and magenta or violet,
			Enum.Material.Neon
		)
	end
	for index = 0, 3 do
		local angle = math.rad(index * 90 + 45)
		local inner = addPart(model, "Part", "HollowSeed" .. tostring(index + 1), Vector3.new(0.14, 0.14, 0.14), CFrame.new(math.cos(angle) * 0.28, math.sin(angle) * 0.28, -0.16), ink, Enum.Material.Slate)
		inner.Shape = Enum.PartType.Ball
	end
	return finishModel(model, handle)
end

local BUILDERS = {
	riftwing_crest = buildRiftwingCrest,
	galehook_spear = buildGalehookSpear,
	frostveil_katana = buildFrostveilKatana,
	cinderchain_gauntlets = buildCinderchainGauntlets,
	starfall_longbow = buildStarfallLongbow,
	moonwater_pearl = buildMoonwaterPearl,
	bloodmoon_talisman = buildBloodmoonTalisman,
	echoing_temple_bell = buildEchoingTempleBell,
	hollow_lotus = buildHollowLotus,
}

function ItemModelFactory.Ensure(itemModels)
	local ensured = {}
	for itemId, builder in pairs(BUILDERS) do
		local model = itemModels:FindFirstChild(itemId)
		if model
			and model:GetAttribute("GeneratedItemModel") == true
			and model:GetAttribute("GeneratedItemModelVersion") ~= GENERATED_MODEL_VERSION
		then
			model:Destroy()
			model = nil
		end
		if not model then
			model = builder()
			model.Parent = itemModels
		end
		ensured[itemId] = model
	end
	return ensured
end

return ItemModelFactory
