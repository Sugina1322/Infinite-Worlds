local CreatorAuraLibrary = {}

-- These effects are rebuilt from audited Creator Store visual layers. The original
-- models, scripts, animation payloads, BillboardGuis, and helper packages are not used.
local STORE_AURAS = {
	riftwing_crest = {
		assetId = "90816193741219",
		name = "Wings Aura",
	},
	crystal_fang = {
		assetId = "81115178703249",
		name = "Sung Jinwoo Aura",
	},
	ember_ring = {
		assetId = "72477997710425",
		name = "Free New sol rng professional aura roll luck",
	},
	storm_charm = {
		assetId = "78011019574795",
		name = "electric aura",
	},
	warden_bough = {
		assetId = "125544229466189",
		name = "Big aura",
	},
}

local TEXTURES = {
	wings = {
		feather = "rbxassetid://8710671751",
		rings = "rbxassetid://6900421398",
		glow = "rbxassetid://1075864321",
		specs = "rbxassetid://10205180639",
		flame = "rbxassetid://10545078665",
	},
	darkFlame = {
		flame = "rbxassetid://17749735982",
		cleanBlast = "rbxassetid://11843575561",
		shadow = "rbxassetid://15371082237",
		glow = "rbxassetid://15371144313",
		smoke = "rbxassetid://15410021685",
		spark = "rbxassetid://16878183760",
		shard = "rbxassetid://16879806460",
	},
	ember = {
		flame = "rbxassetid://12800353201",
		ring = "rbxassetid://12403112662",
		magicCircle = "rbxassetid://12389945119",
		swirl = "rbxassetid://14032901187",
		lightning = "rbxassetid://12800312727",
		ember = "rbxassetid://7216855914",
		fog = "rbxassetid://14050361514",
	},
	electric = {
		primary = "rbxassetid://14197083420",
		fork = "rbxassetid://14068947349",
		flash = "rbxassetid://139759126655001",
		arc = "rbxassetid://16504113471",
	},
	celestial = {
		star = "rbxassetid://7216847514",
		vortex = "rbxassetid://7216848832",
		wind = "rbxassetid://5726444189",
		flare = "rbxassetid://11745872910",
		spark = "rbxassetid://7216851605",
		burst = "rbxassetid://11389369395",
		beam = "rbxassetid://11729593148",
	},
}

local function markAuraVisual(instance, defaultEnabled)
	instance:SetAttribute("EquipmentAuraVisual", true)
	instance:SetAttribute("AuraDefaultEnabled", defaultEnabled ~= false)
end

local function colorSequence(primaryColor, secondaryColor)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, primaryColor),
		ColorSequenceKeypoint.new(0.55, secondaryColor),
		ColorSequenceKeypoint.new(1, primaryColor),
	})
end

local function numberSequence(points)
	local keypoints = {}
	for _, point in ipairs(points) do
		table.insert(keypoints, NumberSequenceKeypoint.new(point[1], point[2]))
	end
	return NumberSequence.new(keypoints)
end

local function findPart(character, names)
	for _, name in ipairs(names) do
		local part = character:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			return part
		end
	end
	return nil
end

local function createAuraRoot(character, itemId, slotName)
	local storeAura = STORE_AURAS[itemId]
	local root = Instance.new("Folder")
	root.Name = slotName .. "CreatorAura"
	root:SetAttribute("EquipmentAuraRoot", true)
	root:SetAttribute("AuraSlot", slotName)
	root:SetAttribute("ItemId", itemId)
	if storeAura then
		root:SetAttribute("AuraDesign", "CreatorStoreAdaptation")
		root:SetAttribute("CreatorStoreAssetId", storeAura.assetId)
		root:SetAttribute("CreatorStoreAuraName", storeAura.name)
	else
		root:SetAttribute("AuraDesign", "Original")
	end
	root.Parent = character
	return root
end

local function createAttachment(parent, name, position, orientation, itemId, slotName)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Position = position or Vector3.zero
	attachment.Orientation = orientation or Vector3.zero
	attachment:SetAttribute("EquipmentAuraRoot", true)
	attachment:SetAttribute("AuraSlot", slotName)
	attachment:SetAttribute("ItemId", itemId)
	attachment.Parent = parent
	return attachment
end

local function createEmitter(parent, name, texture, rate, effectScale)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = name
	emitter.Texture = texture
	emitter.Rate = rate * effectScale
	emitter.LightInfluence = 0
	emitter.Enabled = true
	markAuraVisual(emitter, true)
	emitter.Parent = parent
	return emitter
end

local function configureFlipbook(emitter, layout, mode, minFps, maxFps)
	emitter.FlipbookLayout = layout
	emitter.FlipbookMode = mode
	emitter.FlipbookFramerate = NumberRange.new(minFps, maxFps or minFps)
	emitter.FlipbookStartRandom = false
end

local function createAuraLight(parent, name, color, brightness, range, lightScale)
	local light = Instance.new("PointLight")
	light.Name = name
	light.Color = color
	light.Brightness = brightness * lightScale
	light.Range = range
	light.Shadows = false
	markAuraVisual(light, true)
	light.Parent = parent
	return light
end

local function getGroundOffset(character, rootPart)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		return -(humanoid.HipHeight + rootPart.Size.Y * 0.5)
	end
	return -3
end

local function createRiftwingAscendance(character, rootPart, profile, slotName, effectScale, sizeScale, lightScale)
	local torso = findPart(character, { "UpperTorso", "Torso" }) or rootPart
	local root = createAuraRoot(character, "riftwing_crest", slotName)
	local emitters = {}
	local paleJade = Color3.fromRGB(187, 255, 220)
	local wingViolet = Color3.fromRGB(221, 140, 235)

	local wingSpecs = {
		{
			name = "WorldlingWingRight",
			cframe = CFrame.new(
				1.64477539,
				-0.37497234,
				1.14712524,
				-0.93301278,
				0.25881907,
				0.25000006,
				0.25000006,
				0.96592581,
				-0.06698728,
				-0.25881910,
				0,
				-0.96592593
			),
		},
		{
			name = "WorldlingWingLeft",
			cframe = CFrame.new(
				-1.35753632,
				-0.31394339,
				1.01230621,
				0.87159306,
				0.25881919,
				0.41633898,
				-0.23354277,
				0.96592587,
				-0.11155778,
				-0.43102580,
				0,
				0.90233964
			),
		},
	}

	for _, wingSpec in ipairs(wingSpecs) do
		local wingAttachment = createAttachment(
			torso,
			wingSpec.name,
			Vector3.zero,
			nil,
			"riftwing_crest",
			slotName
		)
		wingAttachment.CFrame = wingSpec.cframe

		local wing = createEmitter(wingAttachment, "RiftwingFeather", TEXTURES.wings.feather, 3.9, effectScale)
		wing.Color = ColorSequence.new(wingViolet)
		wing.Lifetime = NumberRange.new(4)
		-- A tiny velocity keeps VelocityPerpendicular stable on animated R15 torsos.
		wing.Speed = NumberRange.new(0.04)
		wing.LockedToPart = true
		wing.EmissionDirection = Enum.NormalId.Front
		wing.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		wing.SpreadAngle = Vector2.new(3, 3)
		wing.Rotation = NumberRange.new(0)
		wing.RotSpeed = NumberRange.new(0)
		wing.LightEmission = 0.75
		wing.Brightness = 2.4
		wing.Size = NumberSequence.new(4.2 * sizeScale)
		wing.Transparency = numberSequence({
			{ 0, 1 },
			{ 0.15, 0.18 },
			{ 0.85, 0.18 },
			{ 1, 1 },
		})
		table.insert(emitters, wing)

		local mote = createEmitter(wingAttachment, "RiftwingMotes", TEXTURES.wings.specs, 3.2, effectScale)
		mote.Color = colorSequence(profile.primaryColor, paleJade)
		mote.Lifetime = NumberRange.new(0.65, 1)
		mote.Speed = NumberRange.new(0.5, 1.5)
		mote.Drag = 2
		mote.SpreadAngle = Vector2.new(70, 70)
		mote.LockedToPart = false
		mote.Orientation = Enum.ParticleOrientation.FacingCamera
		mote.LightEmission = 0.9
		mote.Size = numberSequence({ { 0, 0 }, { 0.22, 0.18 * sizeScale }, { 1, 0 } })
		mote.Transparency = numberSequence({ { 0, 1 }, { 0.18, 0.22 }, { 1, 1 } })
		table.insert(emitters, mote)
	end

	local center = createAttachment(torso, "RiftwingCenter", Vector3.new(0, 0.05, 0.36), nil, "riftwing_crest", slotName)
	local circleSpecs = {
		{ name = "RiftwingCircleA", cframe = CFrame.identity, rotationSpeed = 1000 },
		{ name = "RiftwingCircleB", cframe = CFrame.Angles(0, 0, math.rad(-30)), rotationSpeed = -1000 },
	}
	for _, circleSpec in ipairs(circleSpecs) do
		local circleAttachment = createAttachment(
			torso,
			circleSpec.name .. "Attachment",
			Vector3.zero,
			nil,
			"riftwing_crest",
			slotName
		)
		circleAttachment.CFrame = CFrame.new(0, -0.033, 0.36) * circleSpec.cframe
		local circle = createEmitter(circleAttachment, circleSpec.name, TEXTURES.wings.rings, 6.1, effectScale)
		circle.Color = ColorSequence.new(wingViolet)
		circle.Lifetime = NumberRange.new(1)
		circle.Speed = NumberRange.new(0.1)
		circle.LockedToPart = true
		circle.EmissionDirection = Enum.NormalId.Top
		circle.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		circle.Rotation = NumberRange.new(0)
		circle.RotSpeed = NumberRange.new(circleSpec.rotationSpeed)
		circle.LightEmission = 1
		circle.Brightness = 10
		circle.Size = NumberSequence.new(5 * sizeScale)
		circle.Transparency = numberSequence({ { 0, 0 }, { 1, 0.57 } })
		table.insert(emitters, circle)
	end

	local glow = createEmitter(center, "RiftwingHeart", TEXTURES.wings.glow, 3.5, effectScale)
	glow.Color = ColorSequence.new(paleJade)
	glow.Lifetime = NumberRange.new(0.65, 0.9)
	glow.Speed = NumberRange.new(0)
	glow.LockedToPart = true
	glow.Orientation = Enum.ParticleOrientation.FacingCamera
	glow.LightEmission = 1
	glow.Size = numberSequence({ { 0, 0.25 }, { 0.35, 1.05 * sizeScale }, { 1, 0 } })
	glow.Transparency = numberSequence({ { 0, 1 }, { 0.18, 0.3 }, { 1, 1 } })
	table.insert(emitters, glow)

	createAuraLight(center, "RiftwingLight", wingViolet, 0.85, 10, lightScale)
	return { root = root, emitters = emitters }
end

local function createCrystalDarkFlame(character, rootPart, profile, slotName, effectScale, sizeScale, lightScale)
	local root = createAuraRoot(character, "crystal_fang", slotName)
	local emitters = {}
	local shadowBlue = Color3.fromRGB(38, 45, 126)
	local sourceBlue = Color3.fromRGB(94, 124, 255)
	local crystalBlue = profile.primaryColor
	local bodyParts = {
		{ names = { "Head" }, scale = 0.82 },
		{ names = { "UpperTorso", "Torso" }, scale = 1.22 },
		{ names = { "LeftUpperArm", "Left Arm" }, scale = 0.72 },
		{ names = { "RightUpperArm", "Right Arm" }, scale = 0.72 },
		{ names = { "LeftUpperLeg", "Left Leg" }, scale = 0.84 },
		{ names = { "RightUpperLeg", "Right Leg" }, scale = 0.84 },
	}

	for index, bodySpec in ipairs(bodyParts) do
		local bodyPart = findPart(character, bodySpec.names)
		if bodyPart then
			local attachment = createAttachment(
				bodyPart,
				string.format("CrystalShadowBody%02d", index),
				Vector3.zero,
				nil,
				"crystal_fang",
				slotName
			)
			local flameSize = bodySpec.scale * 2.48 * sizeScale
			local growingFlameSize = numberSequence({
				{ 0, 0 },
				{ 0.1, flameSize * 0.28 },
				{ 0.3, flameSize * 0.64 },
				{ 0.5, flameSize * 0.81 },
				{ 0.7, flameSize * 0.9 },
				{ 1, flameSize },
			})

			local flame = createEmitter(attachment, "CrystalShadowFlame", TEXTURES.darkFlame.shadow, 5, effectScale)
			flame.Color = colorSequence(sourceBlue, crystalBlue)
			flame.Lifetime = NumberRange.new(0.7)
			flame.Speed = NumberRange.new(0)
			flame.LockedToPart = true
			flame.Orientation = Enum.ParticleOrientation.FacingCamera
			flame.Rotation = NumberRange.new(-20, 20)
			flame.LightEmission = 0
			flame.Brightness = 7
			flame.ZOffset = -2.75
			configureFlipbook(flame, Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot, 70)
			flame.Size = growingFlameSize
			flame.Transparency = NumberSequence.new(0)
			table.insert(emitters, flame)

			local inner = createEmitter(attachment, "CrystalFlameCore", TEXTURES.darkFlame.cleanBlast, 5, effectScale)
			inner.Color = ColorSequence.new(sourceBlue)
			inner.Lifetime = NumberRange.new(0.7)
			inner.Speed = NumberRange.new(0)
			inner.LockedToPart = true
			inner.Orientation = Enum.ParticleOrientation.FacingCamera
			inner.LightEmission = 0
			inner.Brightness = 7
			inner.ZOffset = -2
			configureFlipbook(inner, Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot, 70)
			inner.Size = growingFlameSize
			inner.Transparency = NumberSequence.new(0)
			table.insert(emitters, inner)

			local plume = createEmitter(attachment, "CrystalShadowPlume", TEXTURES.darkFlame.flame, 5, effectScale)
			plume.Color = ColorSequence.new(Color3.fromRGB(27, 27, 27))
			plume.Lifetime = NumberRange.new(0.7)
			plume.Speed = NumberRange.new(0)
			plume.LockedToPart = true
			plume.Orientation = Enum.ParticleOrientation.FacingCamera
			plume.Rotation = NumberRange.new(-24, 24)
			plume.LightEmission = 0
			plume.Brightness = 1
			plume.ZOffset = -2.5
			configureFlipbook(plume, Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot, 1)
			plume.Size = numberSequence({
				{ 0, 0 },
				{ 0.1, flameSize * 0.23 },
				{ 0.3, flameSize * 0.54 },
				{ 0.5, flameSize * 0.68 },
				{ 0.7, flameSize * 0.75 },
				{ 1, flameSize * 0.84 },
			})
			plume.Transparency = numberSequence({ { 0, 0 }, { 1, 1 } })
			table.insert(emitters, plume)
		end
	end

	local rootAttachment = createAttachment(rootPart, "CrystalShadowBurst", Vector3.zero, nil, "crystal_fang", slotName)
	for index, texture in ipairs({ TEXTURES.darkFlame.spark, TEXTURES.darkFlame.shard }) do
		local spark = createEmitter(rootAttachment, "CrystalShadowSpark" .. index, texture, index == 1 and 5 or 2.4, effectScale)
		spark.Color = colorSequence(crystalBlue, shadowBlue)
		spark.Lifetime = NumberRange.new(0.45, 0.9)
		spark.Speed = NumberRange.new(5, 12)
		spark.Drag = 4
		spark.Acceleration = Vector3.new(0, 3.5, 0)
		spark.SpreadAngle = Vector2.new(180, 180)
		spark.Orientation = Enum.ParticleOrientation.FacingCamera
		spark.LightEmission = 1
		spark.Size = numberSequence({ { 0, 0 }, { 0.18, (index == 1 and 0.42 or 0.62) * sizeScale }, { 1, 0 } })
		spark.Transparency = numberSequence({ { 0, 0.12 }, { 1, 1 } })
		table.insert(emitters, spark)
	end

	createAuraLight(rootAttachment, "CrystalShadowLight", crystalBlue, 0.85, 9, lightScale)
	return { root = root, emitters = emitters }
end

local function createEmberSigil(character, rootPart, profile, slotName, effectScale, sizeScale, lightScale)
	local root = createAuraRoot(character, "ember_ring", slotName)
	local emitters = {}
	local emberRed = Color3.fromRGB(225, 42, 32)
	local emberGold = Color3.fromRGB(255, 167, 64)
	local floor = createAttachment(
		rootPart,
		"EmberSigilFloor",
		Vector3.new(0, getGroundOffset(character, rootPart) + 0.12, 0),
		nil,
		"ember_ring",
		slotName
	)

	local circle = createEmitter(floor, "EmberRunicCircle", TEXTURES.ember.magicCircle, 0.52, effectScale)
	circle.Color = colorSequence(emberRed, emberGold)
	circle.Lifetime = NumberRange.new(3.2, 3.8)
	circle.Speed = NumberRange.new(0.05)
	circle.LockedToPart = true
	circle.EmissionDirection = Enum.NormalId.Top
	circle.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	circle.Rotation = NumberRange.new(0)
	circle.RotSpeed = NumberRange.new(-7)
	circle.LightEmission = 0.72
	circle.Brightness = 2.8
	circle.Size = NumberSequence.new(5.7 * sizeScale)
	circle.Transparency = numberSequence({ { 0, 1 }, { 0.1, 0.24 }, { 0.82, 0.34 }, { 1, 1 } })
	table.insert(emitters, circle)

	local ring = createEmitter(floor, "EmberOrbitRing", TEXTURES.ember.ring, 2.2, effectScale)
	ring.Color = colorSequence(emberGold, emberRed)
	ring.Lifetime = NumberRange.new(0.75, 1.05)
	ring.Speed = NumberRange.new(0.07)
	ring.LockedToPart = true
	ring.EmissionDirection = Enum.NormalId.Top
	ring.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	ring.Rotation = NumberRange.new(-180, 180)
	ring.RotSpeed = NumberRange.new(45, 85)
	ring.LightEmission = 1
	ring.Size = numberSequence({ { 0, 2.5 * sizeScale }, { 0.32, 5.2 * sizeScale }, { 1, 0 } })
	ring.Transparency = numberSequence({ { 0, 0.45 }, { 0.25, 0.18 }, { 1, 1 } })
	table.insert(emitters, ring)

	local lightning = createEmitter(floor, "EmberSigilLightning", TEXTURES.ember.lightning, 2.8, effectScale)
	lightning.Color = colorSequence(emberGold, emberRed)
	lightning.Lifetime = NumberRange.new(0.2, 0.4)
	lightning.Speed = NumberRange.new(0.1)
	lightning.LockedToPart = true
	lightning.EmissionDirection = Enum.NormalId.Top
	lightning.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	lightning.Rotation = NumberRange.new(0, 360)
	lightning.LightEmission = 1
	configureFlipbook(lightning, Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.Loop, 9)
	lightning.Size = NumberSequence.new(3.8 * sizeScale)
	lightning.Transparency = numberSequence({ { 0, 0.25 }, { 0.8, 0.42 }, { 1, 1 } })
	table.insert(emitters, lightning)

	local torso = findPart(character, { "UpperTorso", "Torso" }) or rootPart
	local body = createAttachment(torso, "EmberSigilBody", Vector3.new(0, -0.25, 0), nil, "ember_ring", slotName)
	local flame = createEmitter(body, "EmberSigilFlame", TEXTURES.ember.flame, 5.5, effectScale)
	flame.Color = colorSequence(emberRed, emberGold)
	flame.Lifetime = NumberRange.new(0.7, 1.15)
	flame.Speed = NumberRange.new(0.8, 2.2)
	flame.Drag = 1.8
	flame.Acceleration = Vector3.new(0, 2.8, 0)
	flame.SpreadAngle = Vector2.new(35, 35)
	flame.Orientation = Enum.ParticleOrientation.FacingCamera
	flame.Rotation = NumberRange.new(0, 360)
	flame.RotSpeed = NumberRange.new(-12, 12)
	flame.LightEmission = 0.92
	configureFlipbook(flame, Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.Loop, 26, 32)
	flame.Size = numberSequence({ { 0, 0.3 }, { 0.28, 2.4 * sizeScale }, { 0.8, 1.4 * sizeScale }, { 1, 0 } })
	flame.Transparency = numberSequence({ { 0, 0.35 }, { 0.7, 0.5 }, { 1, 1 } })
	table.insert(emitters, flame)

	for index, texture in ipairs({ TEXTURES.ember.ember, TEXTURES.ember.fog }) do
		local accent = createEmitter(body, "EmberSigilAccent" .. index, texture, index == 1 and 7 or 1.8, effectScale)
		accent.Color = colorSequence(index == 1 and emberGold or emberRed, profile.primaryColor)
		accent.Lifetime = NumberRange.new(index == 1 and 0.7 or 1.1, index == 1 and 1.3 or 1.7)
		accent.Speed = NumberRange.new(index == 1 and 2 or 0.15, index == 1 and 5 or 0.5)
		accent.SpreadAngle = Vector2.new(180, 180)
		accent.Orientation = Enum.ParticleOrientation.FacingCamera
		accent.Rotation = NumberRange.new(0, 360)
		accent.RotSpeed = NumberRange.new(-15, 15)
		accent.LightEmission = index == 1 and 1 or 0.3
		accent.Size = numberSequence({ { 0, index == 1 and 0.14 or 1.4 }, { 0.5, index == 1 and 0.32 or 2.5 * sizeScale }, { 1, 0 } })
		accent.Transparency = numberSequence({ { 0, index == 1 and 0.08 or 0.72 }, { 1, 1 } })
		table.insert(emitters, accent)
	end

	createAuraLight(body, "EmberSigilLight", emberRed, 1.05, 9, lightScale)
	return { root = root, emitters = emitters }
end

local function createElectricMantle(character, rootPart, profile, slotName, effectScale, sizeScale, lightScale)
	local torso = findPart(character, { "UpperTorso", "Torso" }) or rootPart
	local root = createAuraRoot(character, "storm_charm", slotName)
	local attachment = createAttachment(torso, "StormMantleCore", Vector3.zero, nil, "storm_charm", slotName)
	local emitters = {}
	local electricBlue = Color3.fromRGB(34, 185, 255)

	local specs = {
		{ "StormArcPrimary", TEXTURES.electric.primary, 10, 3, 1, 0.68, 0 },
		{ "StormArcFork", TEXTURES.electric.fork, 3.5, 4, 1, 0.18, 0 },
		{ "StormArcFlash", TEXTURES.electric.flash, 8, 3, 0.2, 0.12, 1 },
		{ "StormArcCrown", TEXTURES.electric.arc, 8, 4, 1, 0.62, 0 },
	}
	for _, spec in ipairs(specs) do
		local arc = createEmitter(attachment, spec[1], spec[2], spec[3], effectScale)
		arc.Color = colorSequence(electricBlue, profile.secondaryColor)
		arc.Lifetime = NumberRange.new(spec[5])
		arc.Speed = NumberRange.new(0.05)
		arc.SpreadAngle = Vector2.new(360, 360)
		arc.LockedToPart = true
		arc.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		arc.Rotation = NumberRange.new(0, 360)
		arc.RotSpeed = spec[1] == "StormArcFork" and NumberRange.new(10) or NumberRange.new(0)
		arc.LightEmission = 1
		arc.Brightness = 3
		arc.ZOffset = spec[7]
		arc.Size = NumberSequence.new(spec[4] * sizeScale)
		arc.Transparency = numberSequence({ { 0, 1 }, { 0.14, spec[6] }, { 0.82, spec[6] }, { 1, 1 } })
		table.insert(emitters, arc)
	end

	createAuraLight(attachment, "StormMantleLight", electricBlue, 1.35, 10, lightScale)
	return { root = root, emitters = emitters }
end

local function createCelestialBough(character, rootPart, profile, slotName, effectScale, sizeScale, lightScale)
	local root = createAuraRoot(character, "warden_bough", slotName)
	local emitters = {}
	local jade = Color3.fromRGB(73, 232, 166)
	local gold = Color3.fromRGB(245, 192, 89)
	local floor = createAttachment(
		rootPart,
		"WardenCelestialFloor",
		Vector3.new(0, getGroundOffset(character, rootPart) + 0.14, 0),
		nil,
		"warden_bough",
		slotName
	)

	local floorSpecs = {
		{ "WardenStarSeal", TEXTURES.celestial.star, 2.1, 6.4, 2.1, -8 },
		{ "WardenJadeVortex", TEXTURES.celestial.vortex, 4.4, 7.2, 1.15, 18 },
		{ "WardenWindRing", TEXTURES.celestial.wind, 6.5, 6.5, 0.9, -22 },
	}
	for _, spec in ipairs(floorSpecs) do
		local particle = createEmitter(floor, spec[1], spec[2], spec[3], effectScale)
		particle.Color = colorSequence(jade, gold)
		particle.Lifetime = NumberRange.new(spec[5], spec[5] + 0.25)
		particle.Speed = NumberRange.new(0.08)
		particle.LockedToPart = true
		particle.EmissionDirection = Enum.NormalId.Top
		particle.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		particle.Rotation = NumberRange.new(-180, 180)
		particle.RotSpeed = NumberRange.new(spec[6])
		particle.LightEmission = 0.82
		particle.Brightness = 2.7
		particle.Size = numberSequence({ { 0, spec[4] * 0.74 * sizeScale }, { 0.25, spec[4] * sizeScale }, { 1, 0 } })
		particle.Transparency = numberSequence({ { 0, 0.72 }, { 0.2, 0.28 }, { 0.78, 0.42 }, { 1, 1 } })
		table.insert(emitters, particle)
	end

	local torso = findPart(character, { "UpperTorso", "Torso" }) or rootPart
	local crown = createAttachment(torso, "WardenCelestialCrown", Vector3.new(0, 1.35, 0.35), nil, "warden_bough", slotName)
	local mantle = createEmitter(crown, "WardenJadeMantle", TEXTURES.celestial.vortex, 2.2, effectScale)
	mantle.Color = colorSequence(jade, gold)
	mantle.Lifetime = NumberRange.new(1.05, 1.25)
	mantle.Speed = NumberRange.new(0)
	mantle.LockedToPart = true
	mantle.Orientation = Enum.ParticleOrientation.FacingCamera
	mantle.Rotation = NumberRange.new(-180, 180)
	mantle.RotSpeed = NumberRange.new(-12, 12)
	mantle.LightEmission = 0.78
	mantle.Brightness = 2.5
	mantle.Size = numberSequence({ { 0, 1.4 * sizeScale }, { 0.35, 3.8 * sizeScale }, { 1, 0 } })
	mantle.Transparency = numberSequence({ { 0, 0.76 }, { 0.22, 0.38 }, { 1, 1 } })
	table.insert(emitters, mantle)

	local spark = createEmitter(crown, "WardenCelestialSparks", TEXTURES.celestial.spark, 12, effectScale)
	spark.Color = colorSequence(gold, jade)
	spark.Lifetime = NumberRange.new(0.55, 1.05)
	spark.Speed = NumberRange.new(2, 5.5)
	spark.Drag = 2.4
	spark.Acceleration = Vector3.new(0, 2.2, 0)
	spark.SpreadAngle = Vector2.new(180, 180)
	spark.Orientation = Enum.ParticleOrientation.FacingCamera
	spark.LightEmission = 1
	spark.Size = numberSequence({ { 0, 0 }, { 0.22, 0.34 * sizeScale }, { 1, 0 } })
	spark.Transparency = numberSequence({ { 0, 0.12 }, { 1, 1 } })
	table.insert(emitters, spark)

	local left = createAttachment(torso, "WardenHaloLeft", Vector3.new(-2.3, 1.75, 0.3), nil, "warden_bough", slotName)
	local right = createAttachment(torso, "WardenHaloRight", Vector3.new(2.3, 1.75, 0.3), nil, "warden_bough", slotName)
	for index, curve in ipairs({ -3.1, 3.1 }) do
		local beam = Instance.new("Beam")
		beam.Name = "WardenCelestialArc" .. index
		beam.Attachment0 = left
		beam.Attachment1 = right
		beam.Texture = TEXTURES.celestial.beam
		beam.TextureMode = Enum.TextureMode.Wrap
		beam.TextureLength = 1.8
		beam.TextureSpeed = index == 1 and -0.18 or 0.18
		beam.CurveSize0 = curve
		beam.CurveSize1 = curve
		beam.Segments = 24
		beam.FaceCamera = true
		beam.Width0 = 0.14 * sizeScale
		beam.Width1 = 0.14 * sizeScale
		beam.Color = colorSequence(jade, gold)
		beam.Transparency = numberSequence({ { 0, 0.18 }, { 0.5, 0.38 }, { 1, 0.18 } })
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Enabled = true
		markAuraVisual(beam, true)
		beam.Parent = crown
	end

	createAuraLight(crown, "WardenCelestialLight", jade, 1.2, 11, lightScale)
	return { root = root, emitters = emitters }
end

local ORIGINAL_AURA_DESIGNS = {
	galehook_spear = {
		name = "Gale Wake",
		lightColor = Color3.fromRGB(86, 226, 198),
		lightBrightness = 0.75,
		lightRange = 9,
		layers = {
			{
				name = "GaleGroundWake", texture = TEXTURES.celestial.wind, anchor = "root", ground = true,
				rate = 2.4, lifetime = { 0.75, 1.05 }, speed = { 0.06, 0.09 }, flat = true, locked = true,
				rotation = { 0, 360 }, rotSpeed = { 35, 65 }, size = { { 0, 2.2 }, { 0.45, 5.2 }, { 1, 0 } },
				transparency = { { 0, 0.5 }, { 0.35, 0.2 }, { 1, 1 } },
			},
			{
				name = "GaleRibbons", texture = TEXTURES.wings.specs, anchor = "torso", position = Vector3.new(0, -0.6, 0),
				rate = 14, lifetime = { 0.55, 1.05 }, speed = { 1.2, 3.2 }, spread = { 180, 180 },
				acceleration = Vector3.new(0, 2.4, 0), rotation = { 0, 360 }, rotSpeed = { -120, 120 },
				size = { { 0, 0 }, { 0.2, 0.22 }, { 1, 0 } }, transparency = { { 0, 0.12 }, { 1, 1 } },
			},
			{
				name = "GaleBodySheen", texture = TEXTURES.wings.glow, anchor = "torso",
				rate = 1.8, lifetime = { 0.8, 1.15 }, speed = { 0.08, 0.12 }, locked = true,
				rotation = { 0, 360 }, rotSpeed = { -12, 12 }, size = { { 0, 1.3 }, { 0.45, 2.8 }, { 1, 0 } },
				transparency = { { 0, 0.7 }, { 0.35, 0.42 }, { 1, 1 } },
			},
		},
	},
	frostveil_katana = {
		name = "Winter Bloom",
		lightColor = Color3.fromRGB(151, 236, 255),
		lightBrightness = 0.9,
		lightRange = 10,
		layers = {
			{
				name = "WinterSeal", texture = TEXTURES.darkFlame.cleanBlast, anchor = "root", ground = true,
				rate = 1.6, lifetime = { 1.1, 1.45 }, speed = { 0.05, 0.08 }, flat = true, locked = true,
				rotation = { 0, 360 }, rotSpeed = { -18, 18 }, size = { { 0, 2.5 }, { 0.38, 4.8 }, { 1, 0 } },
				transparency = { { 0, 0.58 }, { 0.32, 0.24 }, { 1, 1 } },
			},
			{
				name = "FrostPetals", texture = TEXTURES.darkFlame.shard, anchor = "torso", position = Vector3.new(0, -0.55, 0),
				rate = 12, lifetime = { 0.65, 1.25 }, speed = { 0.5, 1.8 }, spread = { 170, 170 },
				acceleration = Vector3.new(0, 1.4, 0), rotation = { 0, 360 }, rotSpeed = { -70, 70 },
				size = { { 0, 0.08 }, { 0.35, 0.42 }, { 1, 0 } }, transparency = { { 0, 0.08 }, { 0.72, 0.32 }, { 1, 1 } },
			},
			{
				name = "FrostCrown", texture = TEXTURES.darkFlame.spark, anchor = "head", position = Vector3.new(0, 0.25, 0),
				rate = 7, lifetime = { 0.4, 0.8 }, speed = { 0.3, 1.1 }, spread = { 120, 120 },
				acceleration = Vector3.new(0, 0.7, 0), size = { { 0, 0 }, { 0.2, 0.3 }, { 1, 0 } },
				transparency = { { 0, 0.06 }, { 1, 1 } },
			},
		},
	},
	cinderchain_gauntlets = {
		name = "Cinder Pulse",
		lightColor = Color3.fromRGB(255, 111, 44),
		lightBrightness = 1.1,
		lightRange = 10,
		layers = {
			{
				name = "CinderShockRing", texture = TEXTURES.ember.ring, anchor = "root", ground = true,
				rate = 3.1, lifetime = { 0.55, 0.82 }, speed = { 0.07, 0.1 }, flat = true, locked = true,
				rotation = { 0, 360 }, rotSpeed = { 55, 95 }, size = { { 0, 2.1 }, { 0.38, 5.4 }, { 1, 0 } },
				transparency = { { 0, 0.42 }, { 0.25, 0.12 }, { 1, 1 } },
			},
			{
				name = "CinderFist", texture = TEXTURES.ember.ember, anchor = "rightArm",
				rate = 18, lifetime = { 0.35, 0.8 }, speed = { 1.1, 3.5 }, spread = { 70, 70 },
				acceleration = Vector3.new(0, 2.8, 0), rotation = { 0, 360 }, rotSpeed = { -110, 110 },
				size = { { 0, 0.08 }, { 0.28, 0.3 }, { 1, 0 } }, transparency = { { 0, 0.04 }, { 1, 1 } },
			},
			{
				name = "CinderHeat", texture = TEXTURES.ember.fog, anchor = "torso", position = Vector3.new(0, -0.55, 0),
				rate = 3.2, lifetime = { 0.85, 1.4 }, speed = { 0.25, 0.7 }, spread = { 130, 130 },
				acceleration = Vector3.new(0, 1.7, 0), rotation = { 0, 360 }, rotSpeed = { -18, 18 },
				size = { { 0, 0.4 }, { 0.45, 1.8 }, { 1, 0 } }, transparency = { { 0, 0.7 }, { 0.45, 0.48 }, { 1, 1 } },
			},
		},
	},
	starfall_longbow = {
		name = "Astral Rain",
		lightColor = Color3.fromRGB(129, 118, 255),
		lightBrightness = 1.25,
		lightRange = 12,
		layers = {
			{
				name = "AstralVortex", texture = TEXTURES.celestial.vortex, anchor = "root", ground = true,
				rate = 1.8, lifetime = { 1.3, 1.7 }, speed = { 0.06, 0.09 }, flat = true, locked = true,
				rotation = { 0, 360 }, rotSpeed = { -24, 24 }, size = { { 0, 3 }, { 0.4, 6.2 }, { 1, 0 } },
				transparency = { { 0, 0.62 }, { 0.32, 0.24 }, { 1, 1 } },
			},
			{
				name = "StarfallMotes", texture = TEXTURES.celestial.star, anchor = "head", position = Vector3.new(0, 2, 0),
				rate = 15, lifetime = { 0.9, 1.8 }, speed = { 0.35, 1.2 }, spread = { 180, 180 },
				acceleration = Vector3.new(0, -1.5, 0), rotation = { 0, 360 }, rotSpeed = { -60, 60 },
				size = { { 0, 0 }, { 0.22, 0.38 }, { 1, 0 } }, transparency = { { 0, 0.05 }, { 0.75, 0.25 }, { 1, 1 } },
			},
			{
				name = "ConstellationFlare", texture = TEXTURES.celestial.flare, anchor = "torso", position = Vector3.new(0, 0.35, 0),
				rate = 2.4, lifetime = { 0.75, 1.15 }, speed = { 0.08, 0.12 }, locked = true,
				rotation = { 0, 360 }, rotSpeed = { -8, 8 }, size = { { 0, 0.8 }, { 0.4, 2.4 }, { 1, 0 } },
				transparency = { { 0, 0.65 }, { 0.4, 0.24 }, { 1, 1 } },
			},
		},
	},
	moonwater_pearl = {
		name = "Tidal Halo",
		lightColor = Color3.fromRGB(78, 175, 255),
		lightBrightness = 0.85,
		lightRange = 9,
		layers = {
			{
				name = "MoonwaterOrbit", texture = TEXTURES.wings.rings, anchor = "torso", position = Vector3.new(0, -0.55, 0),
				rate = 2.1, lifetime = { 1.15, 1.55 }, speed = { 0.05, 0.08 }, flat = true, locked = true,
				rotation = { 0, 360 }, rotSpeed = { 22, 42 }, size = { { 0, 2 }, { 0.38, 4.2 }, { 1, 0 } },
				transparency = { { 0, 0.55 }, { 0.32, 0.24 }, { 1, 1 } },
			},
			{
				name = "TidalDroplets", texture = TEXTURES.wings.specs, anchor = "torso", position = Vector3.new(0, -0.8, 0),
				rate = 11, lifetime = { 0.7, 1.4 }, speed = { 0.45, 1.35 }, spread = { 180, 180 },
				acceleration = Vector3.new(0, 0.9, 0), rotation = { 0, 360 }, rotSpeed = { -50, 50 },
				size = { { 0, 0.05 }, { 0.3, 0.26 }, { 1, 0 } }, transparency = { { 0, 0.12 }, { 1, 1 } },
			},
			{
				name = "PearlMoonGlow", texture = TEXTURES.wings.glow, anchor = "torso", position = Vector3.new(0.7, 0.25, 0),
				rate = 1.2, lifetime = { 1.2, 1.6 }, speed = { 0.05, 0.08 }, locked = true,
				rotation = { 0, 360 }, rotSpeed = { -5, 5 }, size = { { 0, 0.7 }, { 0.42, 1.55 }, { 1, 0 } },
				transparency = { { 0, 0.62 }, { 0.4, 0.28 }, { 1, 1 } },
			},
		},
	},
	bloodmoon_talisman = {
		name = "Crimson Eclipse",
		lightColor = Color3.fromRGB(190, 31, 42),
		lightBrightness = 1,
		lightRange = 10,
		layers = {
			{
				name = "BloodmoonDisc", texture = TEXTURES.darkFlame.shadow, anchor = "torso", position = Vector3.new(0, 0.55, 0.45),
				rate = 1.3, lifetime = { 1.3, 1.7 }, speed = { 0.05, 0.08 }, locked = true,
				rotation = { 0, 360 }, rotSpeed = { -6, 6 }, size = { { 0, 1.4 }, { 0.4, 3.5 }, { 1, 0 } },
				transparency = { { 0, 0.58 }, { 0.38, 0.2 }, { 1, 1 } },
				primaryColor = Color3.fromRGB(65, 6, 18), secondaryColor = Color3.fromRGB(210, 34, 45),
			},
			{
				name = "EclipseRing", texture = TEXTURES.ember.ring, anchor = "root", ground = true,
				rate = 1.9, lifetime = { 0.9, 1.3 }, speed = { 0.06, 0.09 }, flat = true, locked = true,
				rotation = { 0, 360 }, rotSpeed = { -32, -18 }, size = { { 0, 2.4 }, { 0.4, 5 }, { 1, 0 } },
				transparency = { { 0, 0.62 }, { 0.35, 0.22 }, { 1, 1 } },
			},
			{
				name = "BloodmoonSmoke", texture = TEXTURES.darkFlame.smoke, anchor = "torso", position = Vector3.new(0, -0.7, 0),
				rate = 5, lifetime = { 0.9, 1.65 }, speed = { 0.25, 0.8 }, spread = { 150, 150 },
				acceleration = Vector3.new(0, 0.8, 0), rotation = { 0, 360 }, rotSpeed = { -16, 16 },
				size = { { 0, 0.4 }, { 0.45, 1.9 }, { 1, 0 } }, transparency = { { 0, 0.75 }, { 0.45, 0.46 }, { 1, 1 } },
			},
		},
	},
	echoing_temple_bell = {
		name = "Resonant Sutra",
		lightColor = Color3.fromRGB(235, 187, 78),
		lightBrightness = 1.15,
		lightRange = 11,
		layers = {
			{
				name = "SutraSeal", texture = TEXTURES.ember.magicCircle, anchor = "root", ground = true,
				rate = 1.2, lifetime = { 1.8, 2.25 }, speed = { 0.05, 0.08 }, flat = true, locked = true,
				rotation = { 0, 360 }, rotSpeed = { 7, 14 }, size = { { 0, 3.2 }, { 0.32, 5.8 }, { 1, 0 } },
				transparency = { { 0, 0.68 }, { 0.32, 0.28 }, { 1, 1 } },
			},
			{
				name = "BellResonance", texture = TEXTURES.celestial.flare, anchor = "torso",
				rate = 3.2, lifetime = { 0.7, 1.05 }, speed = { 0.06, 0.09 }, locked = true,
				rotation = { 0, 360 }, rotSpeed = { -4, 4 }, size = { { 0, 0.7 }, { 0.45, 3.6 }, { 1, 0 } },
				transparency = { { 0, 0.54 }, { 0.38, 0.14 }, { 1, 1 } },
			},
			{
				name = "JadeChimes", texture = TEXTURES.celestial.spark, anchor = "head", position = Vector3.new(0, 0.4, 0),
				rate = 13, lifetime = { 0.7, 1.35 }, speed = { 0.35, 1.4 }, spread = { 180, 180 },
				acceleration = Vector3.new(0, 0.6, 0), rotation = { 0, 360 }, rotSpeed = { -45, 45 },
				size = { { 0, 0 }, { 0.25, 0.32 }, { 1, 0 } }, transparency = { { 0, 0.06 }, { 1, 1 } },
			},
		},
	},
	hollow_lotus = {
		name = "Void Bloom",
		lightColor = Color3.fromRGB(142, 76, 230),
		lightBrightness = 1.3,
		lightRange = 12,
		layers = {
			{
				name = "HollowLotusSeal", texture = TEXTURES.celestial.vortex, anchor = "root", ground = true,
				rate = 2.5, lifetime = { 1.05, 1.5 }, speed = { 0.05, 0.08 }, flat = true, locked = true,
				rotation = { 0, 360 }, rotSpeed = { 34, 58 }, size = { { 0, 2.8 }, { 0.4, 6.4 }, { 1, 0 } },
				transparency = { { 0, 0.58 }, { 0.32, 0.18 }, { 1, 1 } },
			},
			{
				name = "VoidPetals", texture = TEXTURES.darkFlame.flame, anchor = "torso", position = Vector3.new(0, -0.65, 0),
				rate = 11, lifetime = { 0.75, 1.45 }, speed = { 0.45, 1.6 }, spread = { 180, 180 },
				acceleration = Vector3.new(0, 1.5, 0), rotation = { 0, 360 }, rotSpeed = { -85, 85 },
				size = { { 0, 0.12 }, { 0.35, 0.68 }, { 1, 0 } }, transparency = { { 0, 0.18 }, { 0.68, 0.38 }, { 1, 1 } },
			},
			{
				name = "LotusStars", texture = TEXTURES.celestial.star, anchor = "head", position = Vector3.new(0, 0.6, 0),
				rate = 9, lifetime = { 0.65, 1.2 }, speed = { 0.25, 1 }, spread = { 180, 180 },
				acceleration = Vector3.new(0, 0.45, 0), rotation = { 0, 360 }, rotSpeed = { -60, 60 },
				size = { { 0, 0 }, { 0.22, 0.38 }, { 1, 0 } }, transparency = { { 0, 0.08 }, { 1, 1 } },
			},
		},
	},
}

local function scaledNumberSequence(points, scale)
	local scaled = {}
	for _, point in ipairs(points) do
		table.insert(scaled, { point[1], point[2] * scale })
	end
	return numberSequence(scaled)
end

local function originalAuraAnchor(character, rootPart, anchorName)
	if anchorName == "torso" then
		return findPart(character, { "UpperTorso", "Torso" }) or rootPart
	elseif anchorName == "head" then
		return findPart(character, { "Head" }) or rootPart
	elseif anchorName == "rightArm" then
		return findPart(character, { "RightHand", "RightLowerArm", "Right Arm", "RightUpperArm" }) or rootPart
	end
	return rootPart
end

local function createOriginalAura(character, rootPart, profile, slotName, effectScale, sizeScale, lightScale, itemId)
	local design = ORIGINAL_AURA_DESIGNS[itemId]
	local root = createAuraRoot(character, itemId, slotName)
	root:SetAttribute("OriginalAuraName", design.name)
	local emitters = {}
	local lightParent = rootPart

	for index, layer in ipairs(design.layers) do
		local anchorPart = originalAuraAnchor(character, rootPart, layer.anchor)
		local position = layer.position or Vector3.zero
		if layer.ground then
			position = Vector3.new(0, getGroundOffset(character, rootPart) + 0.1, 0)
		end
		local attachment = createAttachment(anchorPart, layer.name .. "Attachment", position, nil, itemId, slotName)
		local emitter = createEmitter(attachment, layer.name, layer.texture, layer.rate, effectScale)
		emitter.Color = colorSequence(layer.primaryColor or profile.primaryColor, layer.secondaryColor or profile.secondaryColor)
		emitter.Lifetime = NumberRange.new(layer.lifetime[1], layer.lifetime[2])
		emitter.Speed = NumberRange.new(layer.speed[1], layer.speed[2])
		emitter.SpreadAngle = Vector2.new((layer.spread or { 0, 0 })[1], (layer.spread or { 0, 0 })[2])
		emitter.Acceleration = layer.acceleration or Vector3.zero
		emitter.Drag = layer.drag or 1.5
		emitter.LockedToPart = layer.locked == true
		emitter.EmissionDirection = Enum.NormalId.Top
		emitter.Orientation = layer.flat and Enum.ParticleOrientation.VelocityPerpendicular or Enum.ParticleOrientation.FacingCamera
		emitter.Rotation = NumberRange.new((layer.rotation or { 0, 360 })[1], (layer.rotation or { 0, 360 })[2])
		emitter.RotSpeed = NumberRange.new((layer.rotSpeed or { -20, 20 })[1], (layer.rotSpeed or { -20, 20 })[2])
		emitter.LightEmission = 1
		emitter.Brightness = layer.brightness or 2
		emitter.Size = scaledNumberSequence(layer.size, sizeScale)
		emitter.Transparency = numberSequence(layer.transparency)
		table.insert(emitters, emitter)
		if index == 1 then
			lightParent = attachment
		end
	end

	createAuraLight(lightParent, design.name:gsub("%s", "") .. "Light", design.lightColor, design.lightBrightness, design.lightRange, lightScale)
	return { root = root, emitters = emitters }
end

local function originalAuraBuilder(itemId)
	return function(character, rootPart, profile, slotName, effectScale, sizeScale, lightScale)
		return createOriginalAura(character, rootPart, profile, slotName, effectScale, sizeScale, lightScale, itemId)
	end
end

local BUILDERS = {
	riftwing_crest = createRiftwingAscendance,
	crystal_fang = createCrystalDarkFlame,
	ember_ring = createEmberSigil,
	storm_charm = createElectricMantle,
	warden_bough = createCelestialBough,
	galehook_spear = originalAuraBuilder("galehook_spear"),
	frostveil_katana = originalAuraBuilder("frostveil_katana"),
	cinderchain_gauntlets = originalAuraBuilder("cinderchain_gauntlets"),
	starfall_longbow = originalAuraBuilder("starfall_longbow"),
	moonwater_pearl = originalAuraBuilder("moonwater_pearl"),
	bloodmoon_talisman = originalAuraBuilder("bloodmoon_talisman"),
	echoing_temple_bell = originalAuraBuilder("echoing_temple_bell"),
	hollow_lotus = originalAuraBuilder("hollow_lotus"),
}

function CreatorAuraLibrary.Supports(itemId)
	return BUILDERS[itemId] ~= nil
end

function CreatorAuraLibrary.GetStoreMetadata(itemId)
	return STORE_AURAS[itemId]
end

function CreatorAuraLibrary.Create(character, rootPart, item, slotName, effectScale, sizeScale, lightScale)
	local builder = BUILDERS[item.id]
	if not builder then
		return nil
	end

	local slotEffectScale = slotName == "Relic" and 0.82 or 1
	return builder(
		character,
		rootPart,
		item.playerAura,
		slotName,
		math.clamp(effectScale * slotEffectScale, 0.75, 2.1),
		math.clamp(sizeScale, 0.9, 1.38),
		math.clamp(lightScale, 0.85, 1.8)
	)
end

return CreatorAuraLibrary
