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

local function easeOutQuart(value)
	return 1 - (1 - math.clamp(value, 0, 1)) ^ 4
end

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

local function getWeaponItem(actor, itemId)
	itemId = itemId or actor:GetAttribute("EquippedWeaponId")
	local item = ItemDatabase.GetById(itemId)
	if item and item.type == "Weapon" and item.vfx then
		return item
	end
end

local function getWeaponVisual(character)
	local container = character and character:FindFirstChild("EquippedItemVisuals")
	return container and container:FindFirstChild("WeaponVisual")
end

local function pulseEquippedWeapon(character, profile)
	local model = getWeaponVisual(character)
	if not model then return end

	local trail = model:FindFirstChild("WeaponTrail", true)
	if trail and trail:IsA("Trail") then
		local disableAt = os.clock() + math.max(profile.trailLifetime or 0.16, 0.12)
		trail:SetAttribute("DisableAt", disableAt)
		trail.Enabled = true
		task.delay(math.max(profile.trailLifetime or 0.16, 0.12), function()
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
	emitter.Texture = profile.style == "HeavyArc"
		and "rbxasset://textures/particles/smoke_main.dds"
		or "rbxasset://textures/particles/sparkles_main.dds"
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
	trail.LightEmission = 1
	trail.LightInfluence = 0
	trail.Color = ColorSequence.new(options.colorA or profile.primaryColor, options.colorB or profile.secondaryColor)
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.03),
		NumberSequenceKeypoint.new(0.7, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.WidthScale = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.72, 0.78),
		NumberSequenceKeypoint.new(1, 0),
	})
	trail.Parent = anchor

	local light = Instance.new("PointLight")
	light.Color = options.colorA or profile.primaryColor
	light.Brightness = options.brightness or 1.2
	light.Range = 5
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

local function createPierce(character, profile)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local folder = Instance.new("Folder")
	folder.Name = "VoidPierce"
	folder.Parent = workspace
	Debris:AddItem(folder, 0.65)

	local startPart = effectPart("PierceOrigin", folder)
	local endPart = effectPart("PiercePoint", folder)
	local startPosition = root.CFrame:PointToWorldSpace(Vector3.new(0.45, 0.95, -1.2))
	local endPosition = root.CFrame:PointToWorldSpace(Vector3.new(0.15, 0.92, -8.6))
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
	outer.Width0 = 0.38
	outer.Width1 = 0.07
	outer.LightEmission = 1
	outer.LightInfluence = 0
	outer.Color = ColorSequence.new(profile.primaryColor, profile.secondaryColor)
	outer.Transparency = NumberSequence.new(0.08)
	outer.Parent = startPart

	local core = outer:Clone()
	core.Name = "VoidLanceCore"
	core.Width0 = 0.12
	core.Width1 = 0.025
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

local function createImpact(profile, position)
	if typeof(position) ~= "Vector3" then return end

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

	local finalSize
	if profile.style == "HeavyArc" then
		finalSize = Vector3.new(3.5, 3.5, 3.5)
	elseif profile.style == "CrystalCrescent" then
		finalSize = Vector3.new(2.2, 2.2, 2.2)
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

local function playWeaponAttack(actor, itemId)
	if not actor or not actor:IsA("Player") then return end
	local now = os.clock()
	if now - (lastEffectAt[actor] or -math.huge) < 0.32 then return end
	lastEffectAt[actor] = now

	local character = actor.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local item = getWeaponItem(actor, itemId)
	if not character or not humanoid or humanoid.Health <= 0 or not item then return end

	local profile = item.vfx
	pulseEquippedWeapon(character, profile)

	if profile.style == "HeavyArc" then
		createSweep(character, profile, {
			width = 1.25,
			radius = 3.25,
			height = 0.72,
			lift = 0.58,
			startAngle = -115,
			endAngle = 58,
			duration = 0.27,
		})
		task.delay(0.035, function()
			createSweep(character, profile, {
				width = 0.42,
				radius = 2.85,
				height = 1.02,
				lift = 0.32,
				startAngle = -108,
				endAngle = 50,
				duration = 0.23,
				colorA = profile.secondaryColor,
				colorB = profile.primaryColor,
				brightness = 0.7,
			})
		end)
		createBurst(character, profile, 0.65)
	elseif profile.style == "CrystalCrescent" then
		createSweep(character, profile, {
			width = 0.68,
			radius = 3,
			height = 1.05,
			lift = 0.72,
			startAngle = -92,
			endAngle = 72,
			duration = 0.18,
		})
		task.delay(0.055, function()
			createSweep(character, profile, {
				width = 0.3,
				radius = 2.55,
				height = 1.42,
				lift = -0.35,
				startAngle = 78,
				endAngle = -48,
				duration = 0.16,
				colorA = Color3.fromRGB(235, 252, 255),
				colorB = profile.secondaryColor,
				brightness = 0.9,
			})
		end)
		createBurst(character, profile, 0.78)
	else
		createPierce(character, profile)
		createBurst(character, profile, 0.9)
	end
end

attackSignal.Event:Connect(function()
	lastLocalAttackAt = os.clock()
	playWeaponAttack(player, player:GetAttribute("EquippedWeaponId"))
end)

attackBroadcast.OnClientEvent:Connect(function(actor, itemId)
	if actor ~= player or os.clock() - lastLocalAttackAt > 0.18 then
		playWeaponAttack(actor, itemId)
	end
end)

combatStateUpdated.OnClientEvent:Connect(function(state)
	if type(state) ~= "table" or not state.hitConfirmed or not state.enemyPosition then return end
	local item = getWeaponItem(player)
	if item then
		createImpact(item.vfx, state.enemyPosition)
	end
end)
