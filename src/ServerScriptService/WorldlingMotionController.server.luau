local RunService = game:GetService("RunService")

local NPCs = workspace:WaitForChild("NPCs")
local motionStates = setmetatable({}, { __mode = "k" })

local function getMotor(enemy, name)
	local found = enemy:FindFirstChild(name, true)
	return found and found:IsA("Motor6D") and found or nil
end

local function blendMotor(motor, target, alpha)
	if motor and motor.Parent then
		motor.Transform = motor.Transform:Lerp(target, alpha)
	end
end

RunService.Heartbeat:Connect(function(deltaTime)
	local now = os.clock()
	local alpha = 1 - math.exp(-deltaTime * 14)

	for _, enemy in ipairs(NPCs:GetChildren()) do
		if enemy:IsA("Model") and enemy.Name == "Worldling" and enemy.PrimaryPart and enemy:GetAttribute("Alive") then
			local state = motionStates[enemy]
			if not state then
				state = {
					lastPosition = enemy.PrimaryPart.Position,
					movingUntil = 0,
					phase = 0,
				}
				motionStates[enemy] = state
			end

			local position = enemy.PrimaryPart.Position
			local moved = (position - state.lastPosition).Magnitude
			state.lastPosition = position
			if moved > 0.025 then
				state.movingUntil = now + 0.24
			end

			local moving = now < state.movingUntil
			state.phase += deltaTime * (moving and 8.6 or 2.1)
			local stride = moving and math.sin(state.phase) or 0
			local opposite = moving and math.sin(state.phase + math.pi) or 0
			local idleBreath = math.sin(now * 2.1)
			local isAttacking = enemy:GetAttribute("IsAttacking") == true

			local bodyMotor = getMotor(enemy, "BodyMotor")
			local leftClawMotor = getMotor(enemy, "LeftClawMotor")
			local rightClawMotor = getMotor(enemy, "RightClawMotor")
			local leftFootMotor = getMotor(enemy, "LeftFootMotor")
			local rightFootMotor = getMotor(enemy, "RightFootMotor")

			local bodyTarget
			if moving then
				bodyTarget = CFrame.new(0, math.abs(math.cos(state.phase)) * 0.1, 0)
					* CFrame.Angles(math.rad(-3.5), stride * 0.025, stride * 0.035)
			else
				bodyTarget = CFrame.new(0, idleBreath * 0.035, 0)
					* CFrame.Angles(0, idleBreath * 0.012, idleBreath * 0.008)
			end
			blendMotor(bodyMotor, bodyTarget, alpha)

			local leftArmTarget = isAttacking and CFrame.identity
				or CFrame.Angles(stride * 0.19, 0, opposite * 0.035)
			local rightArmTarget = isAttacking and CFrame.identity
				or CFrame.Angles(opposite * 0.19, 0, stride * 0.035)
			blendMotor(leftClawMotor, leftArmTarget, alpha)
			blendMotor(rightClawMotor, rightArmTarget, alpha)

			local leftLift = moving and math.max(0, stride) * 0.16 or 0
			local rightLift = moving and math.max(0, opposite) * 0.16 or 0
			local leftFootTarget = CFrame.new(0, leftLift, stride * 0.22) * CFrame.Angles(-stride * 0.16, 0, 0)
			local rightFootTarget = CFrame.new(0, rightLift, opposite * 0.22) * CFrame.Angles(-opposite * 0.16, 0, 0)
			blendMotor(leftFootMotor, leftFootTarget, alpha)
			blendMotor(rightFootMotor, rightFootTarget, alpha)
		end
	end
end)
