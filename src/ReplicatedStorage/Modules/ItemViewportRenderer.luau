local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ItemModels = ReplicatedStorage:WaitForChild("ItemModels")
local Renderer = {}
local activeRenders = {}

local function disconnect(viewport)
	local state = activeRenders[viewport]
	if state and state.connection then
		state.connection:Disconnect()
	end
	activeRenders[viewport] = nil
end

function Renderer.Clear(viewport)
	if not viewport then
		return
	end
	disconnect(viewport)
	viewport.CurrentCamera = nil
	for _, child in ipairs(viewport:GetChildren()) do
		if child:IsA("WorldModel") or child:IsA("Camera") then
			child:Destroy()
		end
	end
end

function Renderer.Render(viewport, itemId, options)
	if not viewport or not viewport:IsA("ViewportFrame") then
		return false
	end

	Renderer.Clear(viewport)
	local template = ItemModels:FindFirstChild(itemId)
	if not template or not template:IsA("Model") or not template.PrimaryPart then
		return false
	end

	options = options or {}
	viewport.Ambient = options.ambient or Color3.fromRGB(95, 84, 68)
	viewport.LightColor = options.lightColor or Color3.fromRGB(255, 226, 173)
	viewport.LightDirection = options.lightDirection or Vector3.new(-0.8, -1, -0.65)
	viewport.BackgroundColor3 = options.backgroundColor or Color3.fromRGB(10, 9, 8)
	viewport.BackgroundTransparency = options.backgroundTransparency == nil and 1 or options.backgroundTransparency

	local world = Instance.new("WorldModel")
	world.Name = "ItemWorld"
	world.Parent = viewport

	local model = template:Clone()
	model.Name = "PreviewModel"
	model.Parent = world
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
		end
	end

	local camera = Instance.new("Camera")
	camera.Name = "ItemCamera"
	camera.FieldOfView = options.fieldOfView or 30
	camera.Parent = viewport
	viewport.CurrentCamera = camera

	local boxCFrame, boxSize = model:GetBoundingBox()
	local center = boxCFrame.Position
	local maxDimension = math.max(boxSize.X, boxSize.Y, boxSize.Z)
	local distance = ((maxDimension * 0.5) / math.tan(math.rad(camera.FieldOfView * 0.5))) * (options.padding or 1.3)
	local cameraOffset = Vector3.new(distance * 0.58, maxDimension * 0.06, distance)
	camera.CFrame = CFrame.lookAt(center + cameraOffset, center)

	local basePivot = model:GetPivot()
	local elapsed = options.startAngle or 0
	local speed = options.rotationSpeed or 0.22
	local connection
	connection = RunService.RenderStepped:Connect(function(deltaTime)
		if not viewport.Parent or model.Parent ~= world then
			if connection then connection:Disconnect() end
			activeRenders[viewport] = nil
			return
		end
		elapsed += deltaTime * speed
		model:PivotTo(
			CFrame.new(center)
				* CFrame.Angles(0, elapsed, 0)
				* CFrame.new(-center)
				* basePivot
		)
	end)

	activeRenders[viewport] = {
		connection = connection,
		model = model,
		camera = camera,
	}
	return true
end

return Renderer
