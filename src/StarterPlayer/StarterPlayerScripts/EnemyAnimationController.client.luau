local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Modules:WaitForChild("EnemyAnimationConfig"))
local NPCs = workspace:WaitForChild("NPCs")
local states = {}

local function watch(enemy)
	if not enemy:IsA("Model") or enemy:GetAttribute("EnemyRig") ~= "R15Guardian" or states[enemy] then return end
	local root = enemy.PrimaryPart
	if not root then return end
	local motors = {}
	for _, joint in ipairs(enemy:GetDescendants()) do
		if joint:IsA("Motor6D") then motors[joint.Name] = joint end
	end
	states[enemy] = { root = root, motors = motors, base = {}, smooth = root.CFrame }
end

NPCs.ChildAdded:Connect(function(enemy)
	task.defer(watch, enemy)
end)
for _, enemy in ipairs(NPCs:GetChildren()) do watch(enemy) end

-- Restore only our previous layer before Animator evaluates the next frame.
RunService.PreAnimation:Connect(function()
	for enemy, state in pairs(states) do
		for motor, baseline in pairs(state.base) do
			if motor.Parent then motor.Transform = baseline end
		end
		if not enemy.Parent then states[enemy] = nil end
	end
end)

RunService.PreSimulation:Connect(function(dt)
	local now = workspace:GetServerTimeNow()
	for enemy, state in pairs(states) do
		if not enemy:GetAttribute("Alive") or not state.root.Parent then continue end
		local root = state.root
		local alpha = 1 - math.exp(-math.min(dt, 0.1) * 20)
		if (state.smooth.Position - root.Position).Magnitude > 12 then
			state.smooth = root.CFrame
		else
			state.smooth = state.smooth:Lerp(root.CFrame, alpha)
		end
		local elapsed = now - (enemy:GetAttribute("AttackStartedAt") or -100)
		local profile = Config.Attack(enemy:GetAttribute("EnemyId"), enemy:GetAttribute("AttackSerial") or 0)
		local pose, weight = Config.SampleAttack(profile, elapsed)
		local hitTime = now - (enemy:GetAttribute("HitReactAt") or -100)
		local recoil = hitTime >= 0 and hitTime < 0.3 and math.sin(hitTime / 0.3 * math.pi) or 0
		local scale = enemy:GetScale()
		for name, motor in pairs(state.motors) do
			local baseline = motor.Transform
			state.base[motor] = baseline
			local target = pose[name]
			local result = baseline
			if target then
				target = CFrame.new(target.Position * scale) * target.Rotation
				result = baseline:Lerp(target, weight)
			end
			if name == "Waist" then
				result *= CFrame.Angles(math.rad(-7) * recoil * (1 - weight * 0.75), 0, 0)
			elseif name == "Root" then
				-- Visual smoothing never moves the server's authoritative collision root.
				local correction = motor.C0:Inverse() * root.CFrame:ToObjectSpace(state.smooth) * motor.C0
				result = correction * result
			end
			motor.Transform = result
		end
	end
end)
