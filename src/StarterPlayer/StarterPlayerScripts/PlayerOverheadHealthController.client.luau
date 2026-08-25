local StarterGui = game:GetService("StarterGui")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
end)

local player = Players.LocalPlayer
local overheadGui = nil
local overheadFill = nil
local overheadLabel = nil
local currentHumanoid = nil
local lastHealth = nil
local hideToken = 0

local function updateHealth()
	if not currentHumanoid or not overheadFill or not overheadLabel then return end
	local health = math.max(0, math.floor(currentHumanoid.Health + 0.5))
	local maxHealth = math.max(1, math.floor(currentHumanoid.MaxHealth + 0.5))
	overheadLabel.Text = "HP " .. health .. " / " .. maxHealth
	TweenService:Create(overheadFill, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(math.clamp(health / maxHealth, 0, 1), 1),
	}):Play()
end

local function showHealth()
	if not overheadGui then return end
	hideToken += 1
	local token = hideToken
	overheadGui.Enabled = true
	updateHealth()
	task.delay(3, function()
		if token == hideToken and overheadGui then
			overheadGui.Enabled = false
		end
	end)
end

local function createBillboard(character)
	local head = character:WaitForChild("Head", 6) or character:WaitForChild("HumanoidRootPart", 6)
	if not head then return end

	local oldGui = head:FindFirstChild("PlayerOverheadHealth")
	if oldGui then oldGui:Destroy() end

	overheadGui = Instance.new("BillboardGui")
	overheadGui.Name = "PlayerOverheadHealth"
	overheadGui.AlwaysOnTop = true
	overheadGui.Enabled = false
	overheadGui.Size = UDim2.fromOffset(150, 34)
	overheadGui.StudsOffset = Vector3.new(0, 2.35, 0)
	overheadGui.Parent = head

	overheadLabel = Instance.new("TextLabel")
	overheadLabel.Name = "HealthText"
	overheadLabel.BackgroundTransparency = 1
	overheadLabel.Size = UDim2.new(1, 0, 0, 16)
	overheadLabel.Font = Enum.Font.GothamBlack
	overheadLabel.Text = "HP"
	overheadLabel.TextColor3 = Color3.fromRGB(255, 232, 216)
	overheadLabel.TextSize = 13
	overheadLabel.TextStrokeTransparency = 0.35
	overheadLabel.Parent = overheadGui

	local shell = Instance.new("Frame")
	shell.Name = "HealthShell"
	shell.Position = UDim2.fromOffset(10, 19)
	shell.Size = UDim2.new(1, -20, 0, 8)
	shell.BackgroundColor3 = Color3.fromRGB(14, 10, 9)
	shell.BorderSizePixel = 0
	shell.Parent = overheadGui

	local shellCorner = Instance.new("UICorner")
	shellCorner.CornerRadius = UDim.new(1, 0)
	shellCorner.Parent = shell

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 106, 87)
	stroke.Transparency = 0.18
	stroke.Thickness = 1
	stroke.Parent = shell

	overheadFill = Instance.new("Frame")
	overheadFill.Name = "HealthFill"
	overheadFill.Size = UDim2.fromScale(1, 1)
	overheadFill.BackgroundColor3 = Color3.fromRGB(230, 70, 62)
	overheadFill.BorderSizePixel = 0
	overheadFill.Parent = shell

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = overheadFill
end

local function bindCharacter(character)
	currentHumanoid = character:WaitForChild("Humanoid", 6)
	createBillboard(character)
	if currentHumanoid then
		lastHealth = currentHumanoid.Health
		currentHumanoid.HealthChanged:Connect(function(newHealth)
			updateHealth()
			if lastHealth and newHealth < lastHealth then
				showHealth()
			end
			lastHealth = newHealth
		end)
		currentHumanoid:GetPropertyChangedSignal("MaxHealth"):Connect(updateHealth)
		updateHealth()
	end
end

if player.Character then
	task.defer(bindCharacter, player.Character)
end
player.CharacterAdded:Connect(bindCharacter)
