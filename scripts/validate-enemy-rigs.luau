-- Run in Studio Edit mode through execute_luau or the Command Bar.
local Config = require(game.ReplicatedStorage.Modules.EnemyAnimationConfig)
local template = game.ServerStorage.EnemyRigs.WorldlingR15
local root = template.PrimaryPart
assert(root and root.Name == "HumanoidRootPart", "Missing authoritative root")
assert(root.PivotOffset == CFrame.identity, "Imported root pivot must be normalized")
assert(template.Humanoid.RigType == Enum.HumanoidRigType.R15, "Expected an R15 rig")

local joints, parts = {}, 0
for _, instance in template:GetDescendants() do
	assert(not instance:IsA("LuaSourceContainer"), "Rig templates must not contain executable code")
	if instance:IsA("BasePart") then
		parts += 1
	elseif instance:IsA("Motor6D") then
		assert(not joints[instance.Name], "Duplicate joint " .. instance.Name)
		assert(instance.Part0 and instance.Part1, "Disconnected joint " .. instance.Name)
		assert(instance.Part0:IsDescendantOf(template) and instance.Part1:IsDescendantOf(template), "External joint reference")
		joints[instance.Name] = true
	end
end
assert(parts == 16, "Expected 15 body parts plus the root")
for _, name in { "Root", "Waist", "Neck", "LeftShoulder", "LeftElbow", "LeftWrist", "RightShoulder", "RightElbow", "RightWrist", "LeftHip", "LeftKnee", "LeftAnkle", "RightHip", "RightKnee", "RightAnkle" } do
	assert(joints[name], "Missing joint " .. name)
end

local cases, maxWeightStep = 0, 0
for _, enemyId in { "Worldling", "MossboundWorldling", "RiftfangWorldling", "StonebarkWorldling", "GroveWarden" } do
	for serial = 1, 3 do
		local profile = Config.Attack(enemyId, serial)
		assert(profile.windup > 0 and profile.windup < profile.hitTime and profile.hitTime < profile.duration, "Invalid strike timing")
		for _, time in { -1, 0, profile.duration, profile.duration + 1 } do
			local _, weight = Config.SampleAttack(profile, time)
			assert(weight == 0, "Pose must release at the animation boundaries")
		end
		local previousWeight = 0
		for step = 0, math.ceil(profile.duration * 1000) do
			local pose, weight = Config.SampleAttack(profile, step / 1000)
			assert(weight >= 0 and weight <= 1, "Invalid blend weight")
			maxWeightStep = math.max(maxWeightStep, math.abs(weight - previousWeight))
			previousWeight = weight
			for name, transform in pose do
				assert(joints[name], "Unknown animation joint " .. name)
				for _, value in { transform:GetComponents() } do
					assert(value == value and math.abs(value) < 10000, "Non-finite pose")
				end
			end
		end
		cases += 1
	end
end
assert(maxWeightStep < 0.01, "Abrupt attack blend transition")
return { passed = true, parts = parts, attackCases = cases, maxWeightStep = maxWeightStep }
