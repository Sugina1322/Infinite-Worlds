local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Modules:WaitForChild("EnemyAnimationConfig"))
local NPCs = workspace:WaitForChild("NPCs")
local states = {}

local function watch(enemy)
	if not enemy:IsA("Model") or enemy:GetAttribute("EnemyRig") ~= "R15Guardian" or states[enemy] then return end
	local humanoid = enemy:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	local function load(id, priority)
		local animation = Instance.new("Animation")
		animation.AnimationId = id
		local track = animator:LoadAnimation(animation)
		animation:Destroy()
		track.Looped = true
		track.Priority = priority
		return track
	end
	local idle = load(Config.IdleAnimation, Enum.AnimationPriority.Idle)
	local walk = load(Config.WalkAnimation, Enum.AnimationPriority.Movement)
	idle:Play(Config.FadeTime)
	states[enemy] = { idle = idle, walk = walk, moving = false }
end

NPCs.ChildAdded:Connect(watch)
for _, enemy in ipairs(NPCs:GetChildren()) do watch(enemy) end

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 0.08 then return end
	elapsed = 0
	for enemy, state in pairs(states) do
		if not enemy.Parent or not enemy:GetAttribute("Alive") then
			state.idle:Stop(0.15)
			state.walk:Stop(0.15)
			state.idle:Destroy()
			state.walk:Destroy()
			states[enemy] = nil
		else
			local speed = enemy:GetAttribute("LocomotionSpeed") or 0
			local moving = speed > 0.25 and not enemy:GetAttribute("IsAttacking")
			if moving ~= state.moving then
				state.moving = moving
				if moving then
					state.walk:Play(Config.FadeTime)
				else
					state.walk:Stop(Config.FadeTime)
				end
			end
			if moving then
				state.walk:AdjustSpeed(math.clamp(speed / (5.2 * enemy:GetScale()), 0.35, 1.8))
			end
		end
	end
end)
