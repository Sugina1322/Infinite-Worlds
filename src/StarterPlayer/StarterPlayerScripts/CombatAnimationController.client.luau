local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local ItemDatabase = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("ItemDatabase"))
local player = Players.LocalPlayer
local hookedButtons = setmetatable({}, { __mode = "k" })

local IDENTITY = CFrame.identity
local ATTACK_COOLDOWN = 0.6
local STANCE_RESPONSE = 9
local LOCOMOTION_RESPONSE = 11
local RUN_BLEND_START_SPEED = 9
local FULL_RUN_SPEED = 15

local Profiles = {
	BareHands = {
		timings = { windup = 0.13, strike = 0.24, finish = 0.52 },
		stance = {},
		windup = {
			rightShoulder = CFrame.Angles(math.rad(-34), math.rad(12), math.rad(54)),
			leftShoulder = CFrame.Angles(math.rad(-12), math.rad(-8), math.rad(-22)),
			waist = CFrame.new(0, -0.04, 0.07) * CFrame.Angles(0, math.rad(-24), math.rad(-4)),
			neck = CFrame.Angles(0, math.rad(12), 0),
		},
		strike = {
			rightShoulder = CFrame.Angles(math.rad(42), math.rad(-28), math.rad(-72)),
			leftShoulder = CFrame.Angles(math.rad(12), math.rad(8), math.rad(20)),
			waist = CFrame.new(0, 0, -0.12) * CFrame.Angles(math.rad(-5), math.rad(34), math.rad(6)),
			neck = CFrame.Angles(0, math.rad(-17), 0),
		},
	},
	Greatblade = {
		timings = { windup = 0.18, strike = 0.34, finish = 0.6 },
		stance = {
			rightShoulder = CFrame.Angles(math.rad(-7), math.rad(-4), math.rad(10)),
			rightElbow = CFrame.Angles(math.rad(-12), math.rad(1), math.rad(-4)),
			rightWrist = CFrame.Angles(math.rad(2), 0, math.rad(-3)),
			leftShoulder = CFrame.Angles(math.rad(-2), math.rad(2), math.rad(-4)),
			leftElbow = CFrame.Angles(math.rad(-6), 0, math.rad(2)),
			leftWrist = CFrame.Angles(0, 0, math.rad(2)),
			waist = CFrame.Angles(0, math.rad(-1), 0),
			neck = CFrame.Angles(0, math.rad(1), 0),
		},
		windup = {
			rightShoulder = CFrame.Angles(math.rad(-40), math.rad(8), math.rad(48)),
			rightElbow = CFrame.Angles(math.rad(-32), 0, math.rad(-12)),
			rightWrist = CFrame.Angles(math.rad(6), 0, math.rad(-9)),
			leftShoulder = CFrame.Angles(math.rad(-17), math.rad(-6), math.rad(-18)),
			leftElbow = CFrame.Angles(math.rad(-28), math.rad(3), math.rad(10)),
			waist = CFrame.Angles(0, math.rad(-14), math.rad(-3)),
			neck = CFrame.Angles(0, math.rad(7), 0),
		},
		strike = {
			rightShoulder = CFrame.Angles(math.rad(38), math.rad(-24), math.rad(-50)),
			rightElbow = CFrame.Angles(math.rad(8), 0, math.rad(-11)),
			rightWrist = CFrame.Angles(math.rad(-5), math.rad(-5), math.rad(8)),
			leftShoulder = CFrame.Angles(math.rad(10), math.rad(7), math.rad(14)),
			leftElbow = CFrame.Angles(math.rad(-8), 0, math.rad(-4)),
			waist = CFrame.Angles(math.rad(-3), math.rad(21), math.rad(4)),
			neck = CFrame.Angles(0, math.rad(-8), 0),
		},
	},
	Fangblade = {
		timings = { windup = 0.1, strike = 0.21, finish = 0.48 },
		stance = {
			rightShoulder = CFrame.Angles(math.rad(-11), math.rad(-5), math.rad(14)),
			rightElbow = CFrame.Angles(math.rad(-25), 0, math.rad(-6)),
			rightWrist = CFrame.Angles(0, math.rad(3), math.rad(7)),
			leftShoulder = CFrame.Angles(math.rad(1), math.rad(-1), math.rad(-4)),
			leftElbow = CFrame.Angles(math.rad(-6), 0, math.rad(2)),
			waist = CFrame.Angles(0, math.rad(1), 0),
			neck = CFrame.Angles(0, math.rad(-1), 0),
		},
		windup = {
			rightShoulder = CFrame.Angles(math.rad(-38), math.rad(18), math.rad(50)),
			rightElbow = CFrame.Angles(math.rad(-52), math.rad(-2), math.rad(-14)),
			rightWrist = CFrame.Angles(0, math.rad(8), math.rad(18)),
			leftShoulder = CFrame.Angles(math.rad(-6), math.rad(-5), math.rad(-12)),
			leftElbow = CFrame.Angles(math.rad(-15), 0, math.rad(6)),
			waist = CFrame.Angles(0, math.rad(-10), math.rad(-2)),
			neck = CFrame.Angles(0, math.rad(5), 0),
		},
		strike = {
			rightShoulder = CFrame.Angles(math.rad(37), math.rad(-30), math.rad(-52)),
			rightElbow = CFrame.Angles(math.rad(5), math.rad(2), math.rad(-8)),
			rightWrist = CFrame.Angles(math.rad(-8), math.rad(-7), math.rad(-10)),
			leftShoulder = CFrame.Angles(math.rad(7), math.rad(4), math.rad(10)),
			leftElbow = CFrame.Angles(math.rad(-5), 0, math.rad(-3)),
			waist = CFrame.Angles(math.rad(-3), math.rad(19), math.rad(4)),
			neck = CFrame.Angles(0, math.rad(-7), 0),
		},
	},
	Needle = {
		timings = { windup = 0.08, strike = 0.17, finish = 0.43 },
		stance = {
			rightShoulder = CFrame.Angles(math.rad(-10), math.rad(4), math.rad(12)),
			rightElbow = CFrame.Angles(math.rad(-22), math.rad(-1), math.rad(-6)),
			rightWrist = CFrame.Angles(0, math.rad(4), math.rad(8)),
			leftShoulder = CFrame.Angles(0, math.rad(-1), math.rad(-3)),
			leftElbow = CFrame.Angles(math.rad(-6), 0, math.rad(2)),
			waist = CFrame.Angles(0, math.rad(-1), 0),
			neck = CFrame.Angles(0, math.rad(1), 0),
		},
		windup = {
			rightShoulder = CFrame.Angles(math.rad(-37), math.rad(14), math.rad(34)),
			rightElbow = CFrame.Angles(math.rad(-61), math.rad(-3), math.rad(-16)),
			rightWrist = CFrame.Angles(math.rad(3), math.rad(10), math.rad(20)),
			leftShoulder = CFrame.Angles(math.rad(-6), math.rad(-5), math.rad(-12)),
			leftElbow = CFrame.Angles(math.rad(-16), 0, math.rad(7)),
			waist = CFrame.Angles(math.rad(-2), math.rad(-7), math.rad(-2)),
			neck = CFrame.Angles(0, math.rad(5), 0),
		},
		strike = {
			rightShoulder = CFrame.Angles(math.rad(-4), math.rad(-31), math.rad(-15)),
			rightElbow = CFrame.Angles(math.rad(-5), math.rad(-2), math.rad(-3)),
			rightWrist = CFrame.Angles(math.rad(-2), math.rad(-9), math.rad(-2)),
			leftShoulder = CFrame.Angles(math.rad(4), math.rad(3), math.rad(7)),
			leftElbow = CFrame.Angles(math.rad(-7), 0, math.rad(-3)),
			waist = CFrame.Angles(math.rad(-4), math.rad(11), math.rad(2)),
			neck = CFrame.Angles(0, math.rad(-5), 0),
		},
	},
}

local character
local humanoid
local rootPart
local joints = {}
local basePose = {}
local smoothedStance = {}
local walkPhase = 0
local moveBlend = 0
local runBlend = 0
local locomotionState = "Idle"
local attackStartedAt = -math.huge
local lastAttackAt = -math.huge
local activeAttackProfile = Profiles.BareHands
local bareTrailPlayed = false

local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end

local function setLocomotionState(nextState)
	if locomotionState == nextState then return end
	locomotionState = nextState
	if character and character.Parent then
		character:SetAttribute("LocomotionState", nextState)
	end
end

local function isAnimationJoint(instance)
	return instance:IsA("Motor6D") or instance:IsA("AnimationConstraint")
end

local function jointLabel(joint)
	if joint:IsA("Motor6D") then
		return joint.Part1 and joint.Part1.Name or ""
	end
	return joint.Parent and joint.Parent.Name or ""
end

local function findJoint(rig, names)
	for _, wanted in ipairs(names) do
		for _, descendant in ipairs(rig:GetDescendants()) do
			if isAnimationJoint(descendant) and (descendant.Name == wanted or jointLabel(descendant) == wanted) then
				return descendant
			end
		end
	end
end

local function getJointPose(joint)
	if joint:IsA("Motor6D") then
		return joint.C0
	end
	-- AnimationConstraint.Transform is a live animation result; its neutral additive pose is identity.
	return IDENTITY
end

local function setJointPose(joint, base, offset)
	if joint:IsA("Motor6D") then
		joint.C0 = base * offset
	else
		joint.Transform = base * offset
	end
end

local function remember(name, joint)
	joints[name] = joint
	smoothedStance[name] = IDENTITY
	if joint then
		basePose[joint] = getJointPose(joint)
	end
end

local function restoreRig()
	for joint, original in pairs(basePose) do
		if joint.Parent then
			if joint:IsA("Motor6D") then
				joint.C0 = original
			else
				joint.Transform = original
			end
		end
	end
	table.clear(joints)
	table.clear(basePose)
	table.clear(smoothedStance)
end

local function currentProfile()
	local item = ItemDatabase.GetById(player:GetAttribute("EquippedWeaponId"))
	return item and Profiles[item.animationProfile or item.weaponClass] or Profiles.BareHands
end

local function bindCharacter(newCharacter)
	restoreRig()
	character = newCharacter
	humanoid = newCharacter:WaitForChild("Humanoid", 8)
	rootPart = newCharacter:WaitForChild("HumanoidRootPart", 8)
	if not humanoid or not rootPart then return end
	task.wait(0.15)

	remember("rightShoulder", findJoint(newCharacter, { "RightShoulder", "Right Shoulder", "RightUpperArm", "Right Arm" }))
	remember("leftShoulder", findJoint(newCharacter, { "LeftShoulder", "Left Shoulder", "LeftUpperArm", "Left Arm" }))
	remember("rightElbow", findJoint(newCharacter, { "RightElbow", "Right Elbow", "RightLowerArm" }))
	remember("leftElbow", findJoint(newCharacter, { "LeftElbow", "Left Elbow", "LeftLowerArm" }))
	remember("rightWrist", findJoint(newCharacter, { "RightWrist", "Right Wrist", "RightHand" }))
	remember("leftWrist", findJoint(newCharacter, { "LeftWrist", "Left Wrist", "LeftHand" }))
	-- Leave hips, knees, and ankles entirely to Roblox locomotion so weapon stances cannot crouch the rig.
	remember("waist", findJoint(newCharacter, { "Waist", "RootJoint", "Root" }))
	remember("neck", findJoint(newCharacter, { "Neck", "Head" }))

	walkPhase = 0
	moveBlend = 0
	runBlend = 0
	locomotionState = "Idle"
	newCharacter:SetAttribute("LocomotionState", locomotionState)
	attackStartedAt = -math.huge
	activeAttackProfile = currentProfile()
	bareTrailPlayed = false
end

local function makeBareAttackTrail()
	if not rootPart or not rootPart.Parent then return end
	local folder = Instance.new("Folder")
	folder.Name = "BareHandMotionTrail"
	folder.Parent = workspace
	Debris:AddItem(folder, 0.38)

	for index = 1, 2 do
		local slash = Instance.new("Part")
		slash.Name = "MotionArc" .. index
		slash.Anchored = true
		slash.CanCollide = false
		slash.CanTouch = false
		slash.CanQuery = false
		slash.CastShadow = false
		slash.Material = Enum.Material.Neon
		slash.Color = index == 1 and Color3.fromRGB(231, 181, 91) or Color3.fromRGB(126, 203, 184)
		slash.Transparency = 0.35
		slash.Size = Vector3.new(0.04, 0.08, 2.5 + index * 0.4)
		slash.CFrame = rootPart.CFrame * CFrame.new(0.45 - index * 0.35, 0.4 + index * 0.28, -2.1)
			* CFrame.Angles(math.rad(-8), math.rad(-28), math.rad(38 + index * 18))
		slash.Parent = folder
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = slash
		TweenService:Create(slash, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			CFrame = slash.CFrame * CFrame.new(0, 0, -1.1) * CFrame.Angles(0, 0, math.rad(18)),
			Size = Vector3.new(0.02, 0.03, 4.4),
			Transparency = 1,
		}):Play()
	end
end

local function attackOffset(profile, name, elapsed)
	local timings = profile.timings
	if elapsed < 0 or elapsed >= timings.finish then
		return IDENTITY, 0
	end
	local windup = profile.windup[name] or IDENTITY
	local strike = profile.strike[name] or IDENTITY
	if elapsed < timings.windup then
		local alpha = smooth(elapsed / timings.windup)
		return IDENTITY:Lerp(windup, alpha), alpha
	elseif elapsed < timings.strike then
		local alpha = smooth((elapsed - timings.windup) / (timings.strike - timings.windup))
		return windup:Lerp(strike, alpha), 1
	else
		local alpha = smooth((elapsed - timings.strike) / (timings.finish - timings.strike))
		return strike:Lerp(IDENTITY, alpha), 1 - alpha
	end
end

local function beginAttack()
	if not humanoid or humanoid.Health <= 0 then return end
	local now = os.clock()
	if now - lastAttackAt < ATTACK_COOLDOWN then return end
	lastAttackAt = now
	activeAttackProfile = currentProfile()
	attackStartedAt = now
	bareTrailPlayed = false
end

local function hookButton(button)
	if hookedButtons[button] or not button:IsA("GuiButton") then return end
	local text = button:IsA("TextButton") and button.Text or ""
	local isAttack = string.find(string.lower(button.Name), "attack", 1, true)
		or string.find(string.lower(text), "attack", 1, true)
	if not isAttack then return end
	hookedButtons[button] = true
	button.Activated:Connect(beginAttack)
end

local function scanGui()
	for _, descendant in ipairs(player.PlayerGui:GetDescendants()) do
		hookButton(descendant)
	end
end

RunService.PreSimulation:Connect(function(deltaTime)
	if not character or not character.Parent or not humanoid or humanoid.Health <= 0 then return end

	local profile = currentProfile()
	local equipped = profile ~= Profiles.BareHands
	local horizontalVelocity = Vector3.new(rootPart.AssemblyLinearVelocity.X, 0, rootPart.AssemblyLinearVelocity.Z)
	local horizontalSpeed = horizontalVelocity.Magnitude
	local grounded = humanoid.FloorMaterial ~= Enum.Material.Air
	local moving = grounded and humanoid.MoveDirection.Magnitude > 0.08 and horizontalSpeed > 0.45
	local targetMoveBlend = moving and 1 or 0
	local targetRunBlend = moving and smooth((horizontalSpeed - RUN_BLEND_START_SPEED) / (FULL_RUN_SPEED - RUN_BLEND_START_SPEED)) or 0
	local locomotionAlpha = 1 - math.exp(-LOCOMOTION_RESPONSE * deltaTime)
	moveBlend += (targetMoveBlend - moveBlend) * locomotionAlpha
	runBlend += (targetRunBlend - runBlend) * locomotionAlpha

	local phaseRate = 7 + (10.2 - 7) * runBlend
	local expectedSpeed = 8 + 8 * runBlend
	if moving then
		phaseRate *= math.clamp(horizontalSpeed / expectedSpeed, 0.72, 1.35)
		walkPhase += deltaTime * phaseRate
	else
		walkPhase += deltaTime * 2
	end

	local stride = math.sin(walkPhase) * moveBlend
	local counterStride = math.sin(walkPhase + math.pi) * moveBlend
	local bobAmplitude = 0.024 + (0.064 - 0.024) * runBlend
	local bob = moving and math.cos(walkPhase * 2) * bobAmplitude * moveBlend or math.sin(os.clock() * 2) * 0.008
	local breathe = math.sin(os.clock() * 1.7)
	local attackElapsed = os.clock() - attackStartedAt
	local timings = activeAttackProfile.timings

	if not grounded then
		setLocomotionState("Airborne")
	elseif moving then
		setLocomotionState(runBlend >= 0.5 and "Run" or "Walk")
	else
		setLocomotionState("Idle")
	end

	if activeAttackProfile == Profiles.BareHands
		and attackElapsed >= timings.windup
		and not bareTrailPlayed
		and attackElapsed < timings.finish
	then
		bareTrailPlayed = true
		makeBareAttackTrail()
	end

	local rightArmSwing
	local leftArmSwing
	local rightElbowBend
	local leftElbowBend
	if equipped then
		rightArmSwing = 0.05 + (0.11 - 0.05) * runBlend
		leftArmSwing = 0.18 + (0.36 - 0.18) * runBlend
		rightElbowBend = math.rad(2 + 4 * runBlend)
		leftElbowBend = math.rad(4 + 18 * runBlend)
	else
		rightArmSwing = 0.2 + (0.46 - 0.2) * runBlend
		leftArmSwing = rightArmSwing
		rightElbowBend = math.rad(3 + 22 * runBlend)
		leftElbowBend = rightElbowBend
	end

	local shoulderRoll = 0.022 + 0.026 * runBlend
	local waistYaw = 0.035 + 0.045 * runBlend
	local waistRoll = 0.018 + 0.032 * runBlend
	local forwardLean = math.rad(2.5 + 5.5 * runBlend) * moveBlend
	local walkOffsets = {
		rightShoulder = CFrame.Angles(stride * rightArmSwing, 0, stride * shoulderRoll),
		leftShoulder = CFrame.Angles(counterStride * leftArmSwing, 0, counterStride * shoulderRoll),
		rightElbow = CFrame.Angles(-rightElbowBend * moveBlend, 0, stride * 0.012),
		leftElbow = CFrame.Angles(-leftElbowBend * moveBlend, 0, counterStride * 0.012),
		rightWrist = CFrame.Angles(0, 0, counterStride * 0.016),
		leftWrist = CFrame.Angles(0, 0, stride * 0.016),
		waist = CFrame.new(0, bob, 0) * CFrame.Angles(-forwardLean, stride * waistYaw, stride * waistRoll),
		neck = CFrame.Angles(forwardLean * 0.45, counterStride * (0.022 + 0.018 * runBlend), -stride * 0.012),
	}

	local stanceAlpha = 1 - math.exp(-STANCE_RESPONSE * deltaTime)
	for name, joint in pairs(joints) do
		local base = joint and basePose[joint]
		if joint and joint.Parent and base then
			local targetStance = profile.stance[name] or IDENTITY
			if equipped and name == "rightWrist" then
				targetStance *= CFrame.Angles(0, 0, breathe * 0.018)
			elseif equipped and name == "waist" then
				targetStance *= CFrame.Angles(0, breathe * 0.012, 0)
			end

			local stance = (smoothedStance[name] or IDENTITY):Lerp(targetStance, stanceAlpha)
			smoothedStance[name] = stance

			local walkOffset = walkOffsets[name] or IDENTITY
			local attackPose, attackWeight = attackOffset(activeAttackProfile, name, attackElapsed)
			local isUpperBody = name == "rightShoulder" or name == "leftShoulder"
				or name == "rightElbow" or name == "leftElbow"
				or name == "rightWrist" or name == "leftWrist"
				or name == "waist" or name == "neck"

			if attackWeight > 0 and isUpperBody then
				walkOffset = walkOffset:Lerp(IDENTITY, math.clamp(attackWeight * 0.9, 0, 1))
				* stance:Lerp(IDENTITY, attackWeight)
			else
				walkOffset *= stance
			end
			setJointPose(joint, base, walkOffset * attackPose)
		end
	end
end)

local clientSignals = ReplicatedStorage:WaitForChild("ClientSignals")
local attackAnimationSignal = clientSignals:WaitForChild("CombatAttackAnimation")
local attackBroadcast = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("WeaponAttackBroadcast")
attackAnimationSignal.Event:Connect(beginAttack)
attackBroadcast.OnClientEvent:Connect(function(actor)
	if actor == player then
		beginAttack()
	end
end)

player.PlayerGui.DescendantAdded:Connect(hookButton)
player.CharacterAdded:Connect(bindCharacter)
player.CharacterRemoving:Connect(function()
	restoreRig()
	character = nil
	humanoid = nil
	rootPart = nil
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.F then
		beginAttack()
	end
end)

if player.Character then task.spawn(bindCharacter, player.Character) end
scanGui()
