local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local ItemDatabase = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("ItemDatabase"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local ClientSignals = ReplicatedStorage:WaitForChild("ClientSignals")

local player = Players.LocalPlayer
local attackSignal = ClientSignals:WaitForChild("CombatAttackAnimation")
local attackBroadcast = Remotes:WaitForChild("WeaponAttackBroadcast")
local combatStateUpdated = Remotes:WaitForChild("CombatStateUpdated")
local lastLocalAttackAt = -math.huge
local lastEffectAt = setmetatable({}, { __mode = "k" })

-- Start trails just before the weapon reaches its contact pose, then land hit feedback at contact.
local CONTACT_TIMING = {
	BareHands = {
		trail = { 0.045, 0.04, 0.075 },
		impact = { 0.11, 0.1, 0.16 },
	},
	Greatblade = {
		trail = { 0.12, 0.1, 0.16 },
		impact = { 0.27, 0.25, 0.34 },
	},
	Fangblade = {
		trail = { 0.06, 0.055, 0.09 },
		impact = { 0.16, 0.15, 0.22 },
	},
	Needle = {
		trail = { 0.045, 0.045, 0.07 },
		impact = { 0.12, 0.12, 0.17 },
	},
	Spear = {
		trail = { 0.095, 0.075, 0.13 },
		impact = { 0.23, 0.2, 0.28 },
	},
	Katana = {
		trail = { 0.16, 0.15, 0.22 },
		impact = { 0.4, 0.38, 0.56 },
	},
	Gauntlet = {
		trail = { 0.085, 0.065, 0.13 },
		impact = { 0.21, 0.17, 0.27 },
	},
	Bow = {
		trail = { 0.09, 0.09, 0.19 },
		impact = { 0.2, 0.21, 0.38 },
	},
}

-- Visual-only textures isolated from free Creator Store VFX packs 101607431161792 and 135585147527367.
local VFX_TEXTURES = {
	Spark = "rbxassetid://7483357409",
	Charge = "rbxassetid://8133065785",
	Specks = "rbxassetid://8030760338",
	Ring = "rbxassetid://7541669000",
	Lines = "rbxassetid://7845168136",
	Hit = "rbxassetid://7919757890",
}

local function easeOutQuart(value)
	return 1 - (1 - math.clamp(value, 0, 1)) ^ 4
end

local getWeaponVisual

local function effectPart(name, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(0.1, 0.1, 0.1)
	part.Parent = parent
	return part
end

local function validVector3(value)
	return typeof(value) == "Vector3"
		and value.X == value.X and value.Y == value.Y and value.Z == value.Z
		and value.Magnitude < 10000
end

local bowPreview = nil

local function clearBowPreview()
	if bowPreview then
		for _, stringPart in ipairs(bowPreview.stringParts or {}) do
			if stringPart.Parent then
				stringPart.Transparency = stringPart:GetAttribute("BowOriginalTransparency") or 0
			end
		end
		for _, attachment in ipairs(bowPreview.tipAttachments or {}) do
			if attachment.Parent then attachment:Destroy() end
		end
		if bowPreview.folder and bowPreview.folder.Parent then
			bowPreview.folder:Destroy()
		end
		bowPreview = nil
	end
end

local function createBowPreview(model)
	local upperTip = model:FindFirstChild("UpperBowTip", true)
	local lowerTip = model:FindFirstChild("LowerBowTip", true)
	local nock = model:FindFirstChild("AstralNock", true)
	if not (upperTip and upperTip:IsA("BasePart") and lowerTip and lowerTip:IsA("BasePart") and nock and nock:IsA("BasePart")) then
		return nil
	end

	local folder = Instance.new("Folder")
	folder.Name = "LocalBowChargeVFX"
	folder.Parent = workspace
	local arrow = Instance.new("Part")
	arrow.Name = "ChargingAstralArrow"
	arrow.Anchored = true
	arrow.CanCollide = false
	arrow.CanTouch = false
	arrow.CanQuery = false
	arrow.CastShadow = false
	arrow.Material = Enum.Material.Neon
	arrow.Color = Color3.fromRGB(255, 213, 105)
	arrow.Size = Vector3.new(0.07, 0.07, 2.15)
	arrow.Parent = folder

	local nockAttachment = Instance.new("Attachment")
	nockAttachment.Name = "DrawNock"
	nockAttachment.Position = Vector3.new(0, 0, arrow.Size.Z * 0.5)
	nockAttachment.Parent = arrow
	local upperAttachment = Instance.new("Attachment")
	upperAttachment.Name = "DynamicStringUpper"
	upperAttachment.Parent = upperTip
	local lowerAttachment = Instance.new("Attachment")
	lowerAttachment.Name = "DynamicStringLower"
	lowerAttachment.Parent = lowerTip

	for _, tipAttachment in ipairs({ upperAttachment, lowerAttachment }) do
		local beam = Instance.new("Beam")
		beam.Name = "DrawnBowString"
		beam.Attachment0 = tipAttachment
		beam.Attachment1 = nockAttachment
		beam.Color = ColorSequence.new(Color3.fromRGB(255, 232, 158), Color3.fromRGB(151, 126, 255))
		beam.LightEmission = 0.65
		beam.LightInfluence = 0
		beam.Width0 = 0.025
		beam.Width1 = 0.035
		beam.FaceCamera = true
		beam.Parent = tipAttachment
	end

	local particles = Instance.new("ParticleEmitter")
	particles.Name = "DrawCharge"
	particles.Texture = VFX_TEXTURES.Specks
	particles.Color = ColorSequence.new(Color3.fromRGB(255, 213, 105), Color3.fromRGB(129, 118, 255))
	particles.LightEmission = 1
	particles.LightInfluence = 0
	particles.Rate = 12
	particles.Lifetime = NumberRange.new(0.18, 0.38)
	particles.Speed = NumberRange.new(0.15, 0.55)
	particles.SpreadAngle = Vector2.new(180, 180)
	particles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.12),
		NumberSequenceKeypoint.new(1, 0),
	})
	particles.Parent = nockAttachment

	local light = Instance.new("PointLight")
	light.Name = "DrawLight"
	light.Color = Color3.fromRGB(151, 126, 255)
	light.Brightness = 0.8
	light.Range = 5
	light.Shadows = false
	light.Parent = arrow

	local stringParts = {}
	for _, stringName in ipairs({ "UpperString", "LowerString" }) do
		local stringPart = model:FindFirstChild(stringName, true)
		if stringPart and stringPart:IsA("BasePart") then
			stringPart:SetAttribute("BowOriginalTransparency", stringPart.Transparency)
			stringPart.Transparency = 1
			table.insert(stringParts, stringPart)
		end
	end

	return {
		model = model,
		folder = folder,
		arrow = arrow,
		nock = nock,
		light = light,
		particles = particles,
		stringParts = stringParts,
		tipAttachments = { upperAttachment, lowerAttachment },
	}
end

local function updateBowPreview()
	local item = ItemDatabase.GetById(player:GetAttribute("EquippedWeaponId"))
	local charging = player:GetAttribute("LocalBowCharging") == true
	if not item or item.weaponClass ~= "Bow" or not charging or player:GetAttribute("IWSettingCombatVfxEnabled") == false then
		clearBowPreview()
		return
	end
	local model = getWeaponVisual(player.Character)
	if not model then
		clearBowPreview()
		return
	end
	if not bowPreview or bowPreview.model ~= model or not bowPreview.folder.Parent then
		clearBowPreview()
		bowPreview = createBowPreview(model)
	end
	if not bowPreview then return end

	local camera = workspace.CurrentCamera
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local direction = camera and camera.CFrame.LookVector or (root and root.CFrame.LookVector)
	if not direction then
		clearBowPreview()
		return
	end
	local chargeAlpha = math.clamp(tonumber(player:GetAttribute("LocalBowChargeAlpha")) or 0, 0, 1)
	local arrowLength = 2.15 + chargeAlpha * 0.7
	local origin = bowPreview.nock.Position - direction * (0.05 + chargeAlpha * 0.34)
	bowPreview.arrow.Size = Vector3.new(0.07 + chargeAlpha * 0.035, 0.07 + chargeAlpha * 0.035, arrowLength)
	bowPreview.arrow.CFrame = CFrame.lookAt(origin + direction * arrowLength * 0.5, origin + direction)
	local nockAttachment = bowPreview.arrow:FindFirstChild("DrawNock")
	if nockAttachment then nockAttachment.Position = Vector3.new(0, 0, arrowLength * 0.5) end
	bowPreview.light.Brightness = 0.8 + chargeAlpha * 2.4
	bowPreview.light.Range = 5 + chargeAlpha * 5
	bowPreview.particles.Rate = 12 + chargeAlpha * 34
end

local function getWeaponItem(actor, itemId)
	itemId = itemId or actor:GetAttribute("EquippedWeaponId")
	local item = ItemDatabase.GetById(itemId)
	if item and item.type == "Weapon" and item.vfx then
		return item
	end
end

local function contactDelay(item, comboStage, timingKind)
	local profileName = item and (item.animationProfile or item.weaponClass) or "BareHands"
	local profileTiming = CONTACT_TIMING[profileName] or CONTACT_TIMING.BareHands
	return profileTiming[timingKind][comboStage] or 0
end

getWeaponVisual = function(character)
	local container = character and character:FindFirstChild("EquippedItemVisuals")
	return container and container:FindFirstChild("WeaponVisual")
end

local function pulseEquippedWeapon(character, profile, trailDuration)
	local model = getWeaponVisual(character)
	if not model then return end

	local trail = model:FindFirstChild("WeaponTrail", true)
	if trail and trail:IsA("Trail") then
		local activeDuration = math.max(trailDuration or profile.trailLifetime or 0.16, 0.12)
		local disableAt = os.clock() + activeDuration
		trail:SetAttribute("DisableAt", disableAt)
		trail.Enabled = true
		task.delay(activeDuration, function()
			if trail.Parent and (trail:GetAttribute("DisableAt") or 0) <= os.clock() then
				trail.Enabled = false
			end
		end)
	end

	local aura = model:FindFirstChild("WeaponAura", true)
	if aura and aura:IsA("ParticleEmitter") then
		aura:Emit(profile.attackBurst or 18)
	end

	local light = model:FindFirstChild("WeaponAuraLight", true)
	if light and light:IsA("PointLight") then
		light.Brightness = profile.style == "HeavyArc" and 2.8 or 3.6
		TweenService:Create(light, TweenInfo.new(0.34, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Brightness = profile.style == "HeavyArc" and 0.3 or 0.45,
		}):Play()
	end
end

local function createBurst(character, profile, strength)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local holder = effectPart("WeaponBurst", workspace)
	holder.CFrame = root.CFrame * CFrame.new(0, 0.75, -2.3)
	Debris:AddItem(holder, 1.5)

	local attachment = Instance.new("Attachment")
	attachment.Parent = holder

	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = profile.style == "HeavyArc" and VFX_TEXTURES.Spark
		or (profile.style == "CrystalCrescent" and VFX_TEXTURES.Charge or VFX_TEXTURES.Lines)
	emitter.Enabled = false
	emitter.Color = ColorSequence.new(profile.primaryColor, profile.secondaryColor)
	emitter.LightEmission = profile.style == "HeavyArc" and 0.5 or 1
	emitter.LightInfluence = 0
	emitter.EmissionDirection = Enum.NormalId.Front
	emitter.Orientation = profile.style == "HeavyArc"
		and Enum.ParticleOrientation.FacingCameraWorldUp
		or Enum.ParticleOrientation.VelocityParallel
	emitter.Lifetime = profile.style == "HeavyArc" and NumberRange.new(0.3, 0.65) or NumberRange.new(0.18, 0.42)
	emitter.Speed = profile.style == "HeavyArc" and NumberRange.new(2.5, 5.5) or NumberRange.new(4.5, 9)
	emitter.Drag = profile.style == "HeavyArc" and 4 or 1.5
	emitter.Acceleration = profile.style == "HeavyArc" and Vector3.new(0, -3, 0) or Vector3.new(0, 1.5, 0)
	emitter.SpreadAngle = profile.style == "VoidPierce" and Vector2.new(12, 12) or Vector2.new(38, 38)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-160, 160)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, profile.style == "HeavyArc" and 0.28 or 0.12),
		NumberSequenceKeypoint.new(0.5, profile.style == "HeavyArc" and 0.7 or 0.22),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(0.7, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Parent = attachment
	emitter:Emit(math.max(6, math.floor((profile.attackBurst or 18) * (strength or 0.55))))
end

local function createSweep(character, profile, options)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local folder = Instance.new("Folder")
	folder.Name = profile.style .. "Sweep"
	folder.Parent = workspace
	Debris:AddItem(folder, (options.duration or 0.22) + (profile.trailLifetime or 0.16) + 0.5)

	local anchor = effectPart("SweepAnchor", folder)
	local halfWidth = (options.width or 0.8) * 0.5

	local bottom = Instance.new("Attachment")
	bottom.Position = Vector3.new(0, -halfWidth, 0)
	bottom.Parent = anchor
	local top = Instance.new("Attachment")
	top.Position = Vector3.new(0, halfWidth, 0)
	top.Parent = anchor

	local trail = Instance.new("Trail")
	trail.Attachment0 = bottom
	trail.Attachment1 = top
	trail.FaceCamera = true
	trail.Lifetime = options.lifetime or profile.trailLifetime or 0.16
	trail.MinLength = 0.02
	trail.LightEmission = 0.72
	trail.LightInfluence = 0
	trail.Color = ColorSequence.new(options.colorA or profile.primaryColor, options.colorB or profile.secondaryColor)
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, 0.12),
		NumberSequenceKeypoint.new(0.68, 0.32),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.WidthScale = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.16, 1),
		NumberSequenceKeypoint.new(0.72, 0.42),
		NumberSequenceKeypoint.new(1, 0),
	})
	trail.Parent = anchor

	local light = Instance.new("PointLight")
	light.Color = options.colorA or profile.primaryColor
	light.Brightness = options.brightness or 0.65
	light.Range = 4
	light.Shadows = false
	light.Parent = anchor

	local startAngle = math.rad(options.startAngle or -105)
	local endAngle = math.rad(options.endAngle or 55)
	local duration = options.duration or 0.22
	local radius = options.radius or 3
	local height = options.height or 0.8
	local lift = options.lift or 0.45
	local startedAt = os.clock()

	local function place(alpha)
		local angle = startAngle + (endAngle - startAngle) * easeOutQuart(alpha)
		local localPosition = Vector3.new(
			math.sin(angle) * radius,
			height + math.sin(alpha * math.pi) * lift,
			-math.cos(angle) * radius
		)
		anchor.CFrame = root.CFrame * CFrame.new(localPosition)
			* CFrame.Angles(0, -angle, math.rad(90 + (options.roll or 0)))
	end

	place(0)
	trail.Enabled = true
	local connection
	connection = RunService.RenderStepped:Connect(function()
		if not anchor.Parent or not root.Parent then
			connection:Disconnect()
			return
		end
		local alpha = math.clamp((os.clock() - startedAt) / duration, 0, 1)
		place(alpha)
		if alpha >= 1 then
			connection:Disconnect()
			light.Enabled = false
			task.delay(trail.Lifetime, function()
				if folder.Parent then folder:Destroy() end
			end)
		end
	end)
end

local function createPierce(character, profile, options)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	options = options or {}

	local folder = Instance.new("Folder")
	folder.Name = "VoidPierce"
	folder.Parent = workspace
	Debris:AddItem(folder, 0.65)

	local startPart = effectPart("PierceOrigin", folder)
	local endPart = effectPart("PiercePoint", folder)
	local sideOffset = options.sideOffset or 0
	local startPosition = root.CFrame:PointToWorldSpace(Vector3.new(0.45 + sideOffset, 0.95, -1.2))
	local endPosition = root.CFrame:PointToWorldSpace(Vector3.new((options.endSideOffset or 0.15) + sideOffset, 0.92, -(options.distance or 8.6)))
	startPart.CFrame = CFrame.new(startPosition)
	endPart.CFrame = CFrame.new(startPosition)

	local origin = Instance.new("Attachment")
	origin.Parent = startPart
	local target = Instance.new("Attachment")
	target.Parent = endPart

	local outer = Instance.new("Beam")
	outer.Name = "VoidLance"
	outer.Attachment0 = origin
	outer.Attachment1 = target
	outer.FaceCamera = true
	outer.Segments = 1
	local widthScale = options.widthScale or 1
	outer.Width0 = 0.38 * widthScale
	outer.Width1 = 0.07 * widthScale
	outer.LightEmission = 1
	outer.LightInfluence = 0
	outer.Color = ColorSequence.new(profile.primaryColor, profile.secondaryColor)
	outer.Transparency = NumberSequence.new(0.08)
	outer.Parent = startPart

	local core = outer:Clone()
	core.Name = "VoidLanceCore"
	core.Width0 = 0.12 * widthScale
	core.Width1 = 0.025 * widthScale
	core.Color = ColorSequence.new(Color3.fromRGB(245, 238, 255), profile.secondaryColor)
	core.Parent = startPart

	TweenService:Create(endPart, TweenInfo.new(0.11, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		CFrame = CFrame.new(endPosition),
	}):Play()
	task.delay(0.12, function()
		if not outer.Parent then return end
		TweenService:Create(outer, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Width0 = 0,
			Width1 = 0,
		}):Play()
		TweenService:Create(core, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Width0 = 0,
			Width1 = 0,
		}):Play()
	end)
end

local function createFinisherWave(character, profile)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local restrainedCrystal = profile.style == "CrystalCrescent"

	local holder = effectPart("ComboFinisher", workspace)
	holder.CFrame = root.CFrame * CFrame.new(0, 0.45, -3)
	Debris:AddItem(holder, 1.2)

	local attachment = Instance.new("Attachment")
	attachment.Parent = holder

	local ring = Instance.new("ParticleEmitter")
	ring.Name = "FinisherRing"
	ring.Texture = VFX_TEXTURES.Ring
	ring.Enabled = false
	ring.Color = ColorSequence.new(profile.primaryColor, profile.secondaryColor)
	ring.LightEmission = 1
	ring.LightInfluence = 0
	ring.Lifetime = NumberRange.new(0.42)
	ring.Speed = NumberRange.new(0)
	ring.Rotation = NumberRange.new(0, 360)
	ring.RotSpeed = NumberRange.new(-60, 60)
	ring.Size = restrainedCrystal and NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.1),
		NumberSequenceKeypoint.new(0.55, 3.8),
		NumberSequenceKeypoint.new(1, 5.4),
	}) or NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.4),
		NumberSequenceKeypoint.new(0.55, 5.8),
		NumberSequenceKeypoint.new(1, 8.4),
	})
	ring.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.04),
		NumberSequenceKeypoint.new(0.42, 0.18),
		NumberSequenceKeypoint.new(1, 1),
	})
	ring.Parent = attachment
	ring:Emit(restrainedCrystal and 1 or 2)

	local lines = Instance.new("ParticleEmitter")
	lines.Name = "FinisherLines"
	lines.Texture = VFX_TEXTURES.Lines
	lines.Enabled = false
	lines.Color = ColorSequence.new(profile.secondaryColor, profile.primaryColor)
	lines.LightEmission = 1
	lines.LightInfluence = 0
	lines.Lifetime = NumberRange.new(0.24, 0.4)
	lines.Speed = NumberRange.new(8, 15)
	lines.Drag = 4
	lines.SpreadAngle = Vector2.new(150, 150)
	lines.Rotation = NumberRange.new(0, 360)
	lines.RotSpeed = NumberRange.new(-180, 180)
	lines.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.42),
		NumberSequenceKeypoint.new(0.7, 0.18),
		NumberSequenceKeypoint.new(1, 0),
	})
	lines.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.06),
		NumberSequenceKeypoint.new(1, 1),
	})
	lines.Parent = attachment
	lines:Emit(restrainedCrystal
		and math.max(10, math.floor((profile.attackBurst or 18) * 0.7))
		or math.max(18, math.floor((profile.attackBurst or 18) * 1.25)))

	local light = Instance.new("PointLight")
	light.Color = profile.primaryColor
	light.Brightness = restrainedCrystal and 3 or 5
	light.Range = restrainedCrystal and 9 or 13
	light.Shadows = false
	light.Parent = holder
	TweenService:Create(light, TweenInfo.new(0.36, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Brightness = 0,
		Range = 5,
	}):Play()
end

local function emitImpactParticles(folder, profile, position, comboStage)
	local holder = effectPart("ImpactParticles", folder)
	holder.CFrame = CFrame.new(position)
	local attachment = Instance.new("Attachment")
	attachment.Parent = holder

	local flash = Instance.new("ParticleEmitter")
	flash.Name = "HitFlash"
	flash.Texture = VFX_TEXTURES.Hit
	flash.Enabled = false
	flash.Color = ColorSequence.new(Color3.fromRGB(255, 246, 217), profile.primaryColor)
	flash.LightEmission = 1
	flash.LightInfluence = 0
	flash.Lifetime = NumberRange.new(comboStage == 3 and 0.34 or 0.22)
	flash.Speed = NumberRange.new(0)
	flash.Rotation = NumberRange.new(0, 360)
	flash.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, comboStage == 3 and 2.4 or 1.25),
		NumberSequenceKeypoint.new(0.45, comboStage == 3 and 4.8 or 2.5),
		NumberSequenceKeypoint.new(1, 0),
	})
	flash.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.02),
		NumberSequenceKeypoint.new(0.55, 0.18),
		NumberSequenceKeypoint.new(1, 1),
	})
	flash.Parent = attachment
	flash:Emit(1)

	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "ImpactSparks"
	sparks.Texture = VFX_TEXTURES.Spark
	sparks.Enabled = false
	sparks.Color = ColorSequence.new(profile.primaryColor, profile.secondaryColor)
	sparks.LightEmission = 1
	sparks.LightInfluence = 0
	sparks.Lifetime = NumberRange.new(0.25, 0.48)
	sparks.Speed = NumberRange.new(5 + comboStage, 10 + comboStage * 2)
	sparks.Drag = 3
	sparks.Acceleration = Vector3.new(0, -9, 0)
	sparks.SpreadAngle = Vector2.new(140, 140)
	sparks.Rotation = NumberRange.new(0, 360)
	sparks.RotSpeed = NumberRange.new(-220, 220)
	sparks.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.24 + comboStage * 0.04),
		NumberSequenceKeypoint.new(0.72, 0.12),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparks.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.03),
		NumberSequenceKeypoint.new(1, 1),
	})
	sparks.Parent = attachment
	sparks:Emit(9 + comboStage * 5)

	if comboStage == 3 then
		local ring = flash:Clone()
		ring.Name = "ImpactRing"
		ring.Texture = VFX_TEXTURES.Ring
		ring.Color = ColorSequence.new(profile.secondaryColor, profile.primaryColor)
		ring.Lifetime = NumberRange.new(0.42)
		ring.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.6),
			NumberSequenceKeypoint.new(1, 6.5),
		})
		ring.Parent = attachment
		ring:Emit(1)
	end
end

local function createImpact(profile, position, comboStage)
	if typeof(position) ~= "Vector3" then return end
	comboStage = math.clamp(math.floor(tonumber(comboStage) or 1), 1, 3)

	local folder = Instance.new("Folder")
	folder.Name = profile.style .. "Impact"
	folder.Parent = workspace
	Debris:AddItem(folder, 1)

	local core = Instance.new("Part")
	core.Name = "ImpactCore"
	core.Shape = Enum.PartType.Ball
	core.Anchored = true
	core.CanCollide = false
	core.CanTouch = false
	core.CanQuery = false
	core.CastShadow = false
	core.Material = Enum.Material.Neon
	core.Color = profile.primaryColor
	core.Transparency = profile.style == "VoidPierce" and 0.12 or 0.25
	core.Size = profile.style == "HeavyArc" and Vector3.new(0.7, 0.7, 0.7) or Vector3.new(0.42, 0.42, 0.42)
	core.CFrame = CFrame.new(position)
	core.Parent = folder
	emitImpactParticles(folder, profile, position, comboStage)

	local finalSize
	if profile.style == "HeavyArc" then
		finalSize = Vector3.new(3.5, 3.5, 3.5) * (comboStage == 3 and 1.4 or 1)
	elseif profile.style == "CrystalCrescent" then
		finalSize = Vector3.new(2.2, 2.2, 2.2) * (comboStage == 3 and 1.35 or 1)
	else
		core.Size = Vector3.new(1.8, 1.8, 1.8)
		finalSize = Vector3.new(0.05, 0.05, 0.05)
	end
	TweenService:Create(core, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = finalSize,
		Transparency = 1,
	}):Play()

	if profile.style == "CrystalCrescent" then
		for index = 1, 7 do
			local angle = (index / 7) * math.pi * 2
			local shard = Instance.new("Part")
			shard.Name = "CrystalShard"
			shard.Anchored = true
			shard.CanCollide = false
			shard.CanTouch = false
			shard.CanQuery = false
			shard.CastShadow = false
			shard.Material = Enum.Material.Neon
			shard.Color = index % 2 == 0 and profile.primaryColor or profile.secondaryColor
			shard.Size = Vector3.new(0.08, 0.5, 0.08)
			shard.CFrame = CFrame.new(position) * CFrame.Angles(angle, 0, -angle)
			shard.Parent = folder
			local destination = position + Vector3.new(math.cos(angle) * 1.5, math.sin(angle * 2) * 0.55, math.sin(angle) * 1.5)
			TweenService:Create(shard, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				CFrame = CFrame.new(destination) * shard.CFrame.Rotation,
				Transparency = 1,
			}):Play()
		end
	end
end

local cameraImpulseToken = 0
local function playCameraImpulse(comboStage)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	cameraImpulseToken += 1
	local token = cameraImpulseToken
	local origin = humanoid.CameraOffset
	local strength = comboStage == 3 and 0.16 or (comboStage == 2 and 0.075 or 0.03)
	humanoid.CameraOffset = origin + Vector3.new(strength, strength * 0.4, -strength)
	TweenService:Create(humanoid, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		CameraOffset = origin,
	}):Play()
	task.delay(0.18, function()
		if token == cameraImpulseToken and humanoid.Parent then
			humanoid.CameraOffset = origin
		end
	end)
end

local function createAstralBurst(position, profile, strength, terminal)
	if not validVector3(position) then return end
	local holder = effectPart(terminal and "AstralDissolve" or "AstralImpact", workspace)
	holder.CFrame = CFrame.new(position)
	Debris:AddItem(holder, 1.2)
	local attachment = Instance.new("Attachment")
	attachment.Parent = holder
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = terminal and VFX_TEXTURES.Specks or VFX_TEXTURES.Hit
	emitter.Enabled = false
	emitter.Color = ColorSequence.new(profile.secondaryColor, profile.primaryColor)
	emitter.LightEmission = 1
	emitter.LightInfluence = 0
	emitter.Lifetime = NumberRange.new(0.18, 0.42)
	emitter.Speed = NumberRange.new(terminal and 1.2 or 4, terminal and 3.5 or 9)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-120, 120)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.12 + strength * 0.08),
		NumberSequenceKeypoint.new(0.5, 0.32 + strength * 0.2),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.04),
		NumberSequenceKeypoint.new(0.7, 0.26),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Parent = attachment
	emitter:Emit(math.floor((terminal and 7 or 14) + strength * 9))
	local light = Instance.new("PointLight")
	light.Color = profile.primaryColor
	light.Brightness = 1.2 + strength * 2
	light.Range = 5 + strength * 4
	light.Shadows = false
	light.Parent = holder
	TweenService:Create(light, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Brightness = 0,
		Range = 2,
	}):Play()
end

local function createAstralReleaseBurst(position, profile, strength)
	if not validVector3(position) then return end
	local holder = effectPart("AstralBowRelease", workspace)
	holder.CFrame = CFrame.new(position)
	Debris:AddItem(holder, 1)
	local attachment = Instance.new("Attachment")
	attachment.Parent = holder
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = VFX_TEXTURES.Charge
	emitter.Enabled = false
	emitter.Color = ColorSequence.new(profile.secondaryColor, profile.primaryColor)
	emitter.LightEmission = 1
	emitter.LightInfluence = 0
	emitter.Lifetime = NumberRange.new(0.16, 0.32)
	emitter.Speed = NumberRange.new(2 + strength * 2, 6 + strength * 5)
	emitter.SpreadAngle = Vector2.new(32, 32)
	emitter.EmissionDirection = Enum.NormalId.Front
	emitter.Orientation = Enum.ParticleOrientation.VelocityParallel
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2 + strength * 0.12),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Parent = attachment
	emitter:Emit(math.floor(12 + strength * 18))
end

local function createAstralProjectile(profile, projectile, chargeAlpha, patternName)
	if type(projectile) ~= "table"
		or not validVector3(projectile.origin)
		or not validVector3(projectile.targetPosition) then
		return
	end
	local origin = projectile.origin
	local target = projectile.targetPosition
	local displacement = target - origin
	local distance = displacement.Magnitude
	if distance < 0.1 then return end
	local direction = displacement.Unit
	local speed = math.clamp(tonumber(projectile.speed) or 150, 60, 260)
	local duration = math.max(0.04, distance / speed)
	local strength = math.clamp(tonumber(chargeAlpha) or 0, 0, 1)
	local folder = Instance.new("Folder")
	folder.Name = "AstralArrowProjectile"
	folder.Parent = workspace
	Debris:AddItem(folder, duration + 1.2)

	local arrow = Instance.new("Part")
	arrow.Name = patternName == "Starburst" and "StarburstArrow" or "AstralArrow"
	arrow.Anchored = true
	arrow.CanCollide = false
	arrow.CanTouch = false
	arrow.CanQuery = false
	arrow.CastShadow = false
	arrow.Material = Enum.Material.Neon
	arrow.Color = strength >= 0.82 and Color3.fromRGB(177, 143, 255) or profile.secondaryColor
	local arrowLength = 2.1 + strength * 1.35
	local arrowWidth = 0.075 + strength * 0.055
	arrow.Size = Vector3.new(arrowWidth, arrowWidth, arrowLength)
	arrow.Parent = folder

	local bottom = Instance.new("Attachment")
	bottom.Position = Vector3.new(0, -arrowWidth * 1.35, arrowLength * 0.28)
	bottom.Parent = arrow
	local top = Instance.new("Attachment")
	top.Position = Vector3.new(0, arrowWidth * 1.35, arrowLength * 0.28)
	top.Parent = arrow
	local trail = Instance.new("Trail")
	trail.Attachment0 = bottom
	trail.Attachment1 = top
	trail.FaceCamera = true
	trail.Lifetime = 0.18 + strength * 0.16
	trail.MinLength = 0.03
	trail.LightEmission = 1
	trail.LightInfluence = 0
	trail.Color = ColorSequence.new(profile.secondaryColor, profile.primaryColor)
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.04),
		NumberSequenceKeypoint.new(0.72, 0.32),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.WidthScale = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(0.15, 1),
		NumberSequenceKeypoint.new(1, 0),
	})
	trail.Parent = arrow

	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = VFX_TEXTURES.Lines
	sparks.Color = ColorSequence.new(profile.secondaryColor, profile.primaryColor)
	sparks.LightEmission = 1
	sparks.LightInfluence = 0
	sparks.Rate = 16 + strength * 36
	sparks.Lifetime = NumberRange.new(0.12, 0.28)
	sparks.Speed = NumberRange.new(0.1, 0.8)
	sparks.SpreadAngle = Vector2.new(28, 28)
	sparks.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.09 + strength * 0.08),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparks.Parent = top

	local light = Instance.new("PointLight")
	light.Color = profile.primaryColor
	light.Brightness = 1.4 + strength * 2.8
	light.Range = 5 + strength * 5
	light.Shadows = false
	light.Parent = arrow

	for _, hitPosition in ipairs(type(projectile.hitPositions) == "table" and projectile.hitPositions or {}) do
		if validVector3(hitPosition) then
			local travelDelay = math.clamp((hitPosition - origin):Dot(direction) / speed, 0, duration)
			task.delay(travelDelay, function()
				createAstralBurst(hitPosition, profile, 0.55 + strength * 0.8, false)
			end)
		end
	end

	local startedAt = os.clock()
	local connection
	connection = RunService.RenderStepped:Connect(function()
		if not arrow.Parent then
			connection:Disconnect()
			return
		end
		local alpha = math.clamp((os.clock() - startedAt) / duration, 0, 1)
		local position = origin:Lerp(target, alpha)
		local arcHeight = (1 - strength) * 0.24 + (patternName == "Starburst" and 0.1 or 0)
		position += Vector3.new(0, math.sin(alpha * math.pi) * arcHeight, 0)
		arrow.CFrame = CFrame.lookAt(position, position + direction)
		if alpha >= 1 then
			connection:Disconnect()
			sparks.Enabled = false
			arrow.Transparency = 1
			createAstralBurst(target, profile, 0.25 + strength * 0.35, true)
			Debris:AddItem(folder, trail.Lifetime + 0.12)
		end
	end)
end

local function playAstralVolley(actor, item, attackData)
	if player:GetAttribute("IWSettingCombatVfxEnabled") == false then return end
	if type(attackData) ~= "table" or type(attackData.projectiles) ~= "table" then return end
	local character = actor and actor.Character
	if character then pulseEquippedWeapon(character, item.vfx) end
	local chargeAlpha = math.clamp(tonumber(attackData.chargeAlpha) or 0, 0, 1)
	local firstProjectile = attackData.projectiles[1]
	if firstProjectile and validVector3(firstProjectile.origin) then
		createAstralReleaseBurst(firstProjectile.origin, item.vfx, chargeAlpha)
	end
	for _, projectile in ipairs(attackData.projectiles) do
		createAstralProjectile(item.vfx, projectile, chargeAlpha, attackData.pattern)
	end
end

local playWeaponAttack
local function scheduleWeaponAttack(actor, itemId, comboStage)
	if not actor or not actor:IsA("Player") then return end
	comboStage = math.clamp(math.floor(tonumber(comboStage) or 1), 1, 3)
	local item = getWeaponItem(actor, itemId)
	if not item then return end
	local expectedCharacter = actor.Character
	task.delay(contactDelay(item, comboStage, "trail"), function()
		if actor.Character == expectedCharacter then
			playWeaponAttack(actor, itemId, comboStage)
		end
	end)
end

playWeaponAttack = function(actor, itemId, comboStage)
	if not actor or not actor:IsA("Player") then return end
	if player:GetAttribute("IWSettingCombatVfxEnabled") == false then return end
	comboStage = math.clamp(math.floor(tonumber(comboStage) or 1), 1, 3)
	local now = os.clock()
	if now - (lastEffectAt[actor] or -math.huge) < 0.24 then return end
	lastEffectAt[actor] = now

	local character = actor.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local item = getWeaponItem(actor, itemId)
	if not character or not humanoid or humanoid.Health <= 0 or not item then return end

	local profile = item.vfx
	local trailDuration = math.max(
		profile.trailLifetime or 0.16,
		contactDelay(item, comboStage, "impact") - contactDelay(item, comboStage, "trail") + 0.04
	)
	pulseEquippedWeapon(character, profile, trailDuration)

	if profile.style == "HeavyArc" then
		local reverse = comboStage == 2
		createSweep(character, profile, {
			width = comboStage == 3 and 1.08 or 0.82,
			radius = comboStage == 3 and 3.55 or 3.05,
			height = comboStage == 3 and 1.18 or 0.72,
			lift = comboStage == 3 and -0.6 or 0.58,
			startAngle = reverse and 72 or -115,
			endAngle = reverse and -105 or (comboStage == 3 and 78 or 58),
			duration = comboStage == 3 and 0.32 or 0.27,
			roll = reverse and -18 or (comboStage == 3 and 28 or 0),
		})
		task.delay(0.035, function()
			createSweep(character, profile, {
				width = comboStage == 3 and 0.4 or 0.26,
				radius = comboStage == 3 and 3.35 or 2.85,
				height = comboStage == 3 and 1.35 or 1.02,
				lift = comboStage == 3 and -0.35 or 0.32,
				startAngle = reverse and 66 or -108,
				endAngle = reverse and -98 or (comboStage == 3 and 70 or 50),
				duration = comboStage == 3 and 0.28 or 0.23,
				roll = reverse and -12 or (comboStage == 3 and 24 or 0),
				colorA = profile.secondaryColor,
				colorB = profile.primaryColor,
				brightness = 0.42,
			})
		end)
		createBurst(character, profile, 0.55 + comboStage * 0.16)
	elseif profile.style == "CrystalCrescent" then
		-- The equipped WeaponTrail is attached from hilt to tip, so its ribbon
		-- follows the real blade instead of drawing a separate root-based arc.
		-- Hit shards and the finisher are still emitted at confirmed contact.
	else
		if comboStage == 1 then
			createPierce(character, profile)
		elseif comboStage == 2 then
			createPierce(character, profile, { sideOffset = -0.28, endSideOffset = 0.35 })
			task.delay(0.05, function()
				createPierce(character, profile, { sideOffset = 0.32, endSideOffset = -0.25, widthScale = 0.72 })
			end)
		else
			createPierce(character, profile, { distance = 11.5, widthScale = 1.35 })
			task.delay(0.045, function()
				createPierce(character, profile, { sideOffset = -0.52, endSideOffset = -0.7, distance = 9.8, widthScale = 0.62 })
				createPierce(character, profile, { sideOffset = 0.52, endSideOffset = 0.7, distance = 9.8, widthScale = 0.62 })
			end)
		end
		createBurst(character, profile, 0.72 + comboStage * 0.2)
	end

	if comboStage == 3 then
		local contactWait = math.max(
			0,
			contactDelay(item, comboStage, "impact") - contactDelay(item, comboStage, "trail")
		)
		task.delay(contactWait, function()
			if actor.Character == character and character.Parent then
				createFinisherWave(character, profile)
			end
		end)
	end
end

attackSignal.Event:Connect(function(comboStage)
	lastLocalAttackAt = os.clock()
	local item = getWeaponItem(player, player:GetAttribute("EquippedWeaponId"))
	if not item or item.weaponClass ~= "Bow" then
		scheduleWeaponAttack(player, player:GetAttribute("EquippedWeaponId"), comboStage)
	end
end)

attackBroadcast.OnClientEvent:Connect(function(actor, itemId, comboStage, attackData)
	local item = getWeaponItem(actor, itemId)
	if item and item.weaponClass == "Bow" and type(attackData) == "table" and attackData.kind == "Bow" then
		playAstralVolley(actor, item, attackData)
		return
	end
	if actor ~= player or os.clock() - lastLocalAttackAt > 0.18 then
		scheduleWeaponAttack(actor, itemId, comboStage)
	end
end)

combatStateUpdated.OnClientEvent:Connect(function(state)
	if type(state) ~= "table" or not state.hitConfirmed or not state.enemyPosition then return end
	if player:GetAttribute("IWSettingCombatVfxEnabled") == false then return end
	local item = getWeaponItem(player)
	if item then
		local comboStage = math.clamp(math.floor(tonumber(state.comboStage) or 1), 1, 3)
		local hitPosition = state.enemyPosition
		if state.projectile then
			playCameraImpulse(math.min(comboStage, 2))
			return
		end
		local expectedCharacter = player.Character
		task.delay(contactDelay(item, comboStage, "impact"), function()
			if player.Character == expectedCharacter then
				createImpact(item.vfx, hitPosition, comboStage)
				playCameraImpulse(comboStage)
			end
		end)
	end
end)

RunService.Heartbeat:Connect(updateBowPreview)
