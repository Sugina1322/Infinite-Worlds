-- LoadingScreenController
-- Place: ReplicatedFirst
-- Purpose: Custom animated loading screen that replaces Roblox's default loader.

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

ReplicatedFirst:RemoveDefaultLoadingScreen()

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local TEXT_SCALE = 1.12

local function readableTextSize(size)
	return math.max(size + 1, math.floor(size * TEXT_SCALE + 0.5))
end

-- Customize tips here. Add/remove lines as the game grows.
local tips = {
	"Tip: Roll rare worlds for stronger energy income.",
	"Tip: Higher dimensions unlock stranger world pools.",
	"Tip: Equip your best worlds before grinding upgrades.",
	"Tip: Secret worlds can change your whole build.",
	"Tip: Luck boosts matter most before long roll sessions.",
}

-- Branding background; an ImageLabel can replace this layer when final art is ready.
local gui = Instance.new("ScreenGui")
gui.Name = "CustomLoadingScreen"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 10000
gui.Parent = playerGui

local background = Instance.new("Frame")
background.Name = "Background"
background.Size = UDim2.fromScale(1, 1)
background.BackgroundColor3 = Color3.fromRGB(4, 4, 5)
background.BorderSizePixel = 0
background.Parent = gui

local backgroundGradient = Instance.new("UIGradient")
backgroundGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(3, 3, 4)),
	ColorSequenceKeypoint.new(0.52, Color3.fromRGB(17, 13, 10)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(55, 35, 18)),
})
backgroundGradient.Rotation = 20
backgroundGradient.Parent = background

local title = Instance.new("TextLabel")
title.Name = "Title"
title.AnchorPoint = Vector2.new(0.5, 0.5)
title.Position = UDim2.fromScale(0.5, 0.38)
title.Size = UDim2.fromOffset(760, 70)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.Text = "INFINITE WORLDS RNG"
title.TextColor3 = Color3.fromRGB(247, 231, 205)
title.TextSize = readableTextSize(46)
title.TextStrokeColor3 = Color3.fromRGB(201, 150, 78)
title.TextStrokeTransparency = 0.72
title.Parent = background

local spinner = Instance.new("Frame")
spinner.Name = "Spinner"
spinner.AnchorPoint = Vector2.new(0.5, 0.5)
spinner.Position = UDim2.fromScale(0.5, 0.49)
spinner.Size = UDim2.fromOffset(58, 58)
spinner.BackgroundTransparency = 1
spinner.Parent = background

local spinnerStroke = Instance.new("UIStroke")
spinnerStroke.Name = "SpinnerStroke"
spinnerStroke.Color = Color3.fromRGB(215, 164, 88)
spinnerStroke.Thickness = 4
spinnerStroke.Transparency = 0.05
spinnerStroke.Parent = spinner

local spinnerCorner = Instance.new("UICorner")
spinnerCorner.CornerRadius = UDim.new(1, 0)
spinnerCorner.Parent = spinner

local spinnerCut = Instance.new("Frame")
spinnerCut.Name = "SpinnerCut"
spinnerCut.AnchorPoint = Vector2.new(0.5, 0)
spinnerCut.Position = UDim2.fromScale(0.5, -0.08)
spinnerCut.Size = UDim2.fromOffset(22, 18)
spinnerCut.BackgroundColor3 = Color3.fromRGB(12, 9, 7)
spinnerCut.BorderSizePixel = 0
spinnerCut.Parent = spinner

local loadingLabel = Instance.new("TextLabel")
loadingLabel.Name = "LoadingLabel"
loadingLabel.AnchorPoint = Vector2.new(0.5, 0.5)
loadingLabel.Position = UDim2.fromScale(0.5, 0.57)
loadingLabel.Size = UDim2.fromOffset(320, 30)
loadingLabel.BackgroundTransparency = 1
loadingLabel.Font = Enum.Font.GothamBold
loadingLabel.Text = "Loading."
loadingLabel.TextColor3 = Color3.fromRGB(222, 199, 163)
loadingLabel.TextSize = readableTextSize(18)
loadingLabel.Parent = background

local progressShell = Instance.new("Frame")
progressShell.Name = "ProgressShell"
progressShell.AnchorPoint = Vector2.new(0.5, 0.5)
progressShell.Position = UDim2.fromScale(0.5, 0.63)
progressShell.Size = UDim2.fromOffset(440, 10)
progressShell.BackgroundColor3 = Color3.fromRGB(15, 13, 11)
progressShell.BackgroundTransparency = 0.12
progressShell.BorderSizePixel = 0
progressShell.Parent = background

local shellCorner = Instance.new("UICorner")
shellCorner.CornerRadius = UDim.new(1, 0)
shellCorner.Parent = progressShell

local shellStroke = Instance.new("UIStroke")
shellStroke.Color = Color3.fromRGB(201, 150, 78)
shellStroke.Transparency = 0.42
shellStroke.Thickness = 1
shellStroke.Parent = progressShell

local progressFill = Instance.new("Frame")
progressFill.Name = "ProgressFill"
progressFill.Size = UDim2.fromScale(0, 1)
progressFill.BackgroundColor3 = Color3.fromRGB(215, 164, 88)
progressFill.BorderSizePixel = 0
progressFill.Parent = progressShell

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(1, 0)
fillCorner.Parent = progressFill

local percentLabel = Instance.new("TextLabel")
percentLabel.Name = "PercentLabel"
percentLabel.AnchorPoint = Vector2.new(0.5, 0.5)
percentLabel.Position = UDim2.fromScale(0.5, 0.67)
percentLabel.Size = UDim2.fromOffset(160, 28)
percentLabel.BackgroundTransparency = 1
percentLabel.Font = Enum.Font.GothamMedium
percentLabel.Text = "0%"
percentLabel.TextColor3 = Color3.fromRGB(184, 169, 145)
percentLabel.TextSize = readableTextSize(16)
percentLabel.Parent = background

local tipLabel = Instance.new("TextLabel")
tipLabel.Name = "TipLabel"
tipLabel.AnchorPoint = Vector2.new(0.5, 1)
tipLabel.Position = UDim2.fromScale(0.5, 0.94)
tipLabel.Size = UDim2.new(0.82, 0, 0, 36)
tipLabel.BackgroundTransparency = 1
tipLabel.Font = Enum.Font.GothamMedium
tipLabel.Text = tips[math.random(1, #tips)]
tipLabel.TextColor3 = Color3.fromRGB(176, 153, 120)
tipLabel.TextSize = readableTextSize(16)
tipLabel.TextWrapped = true
tipLabel.Parent = background

local MINIMUM_LOADING_SECONDS = 3.5 -- Increase this if you want the branded loading screen to stay longer.
local startedAt = os.clock()

local currentProgress = 0
local activeProgressTween = nil
local keepAnimating = true

local function setProgress(value)
	currentProgress = math.clamp(value, currentProgress, 1)
	percentLabel.Text = tostring(math.floor(currentProgress * 100 + 0.5)) .. "%"

	if activeProgressTween then
		activeProgressTween:Cancel()
	end
	activeProgressTween = TweenService:Create(
		progressFill,
		TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = UDim2.fromScale(currentProgress, 1) }
	)
	activeProgressTween:Play()
end

local spinnerConnection = RunService.Heartbeat:Connect(function(deltaTime)
	if keepAnimating then
		spinner.Rotation = (spinner.Rotation + deltaTime * 180) % 360
	end
end)

task.spawn(function()
	local dotCount = 1
	while keepAnimating do
		loadingLabel.Text = "Loading" .. string.rep(".", dotCount)
		dotCount = dotCount % 3 + 1
		task.wait(0.35)
	end
end)

task.spawn(function()
	local tipIndex = math.random(1, #tips)
	while keepAnimating do
		task.wait(3)
		if not keepAnimating then break end
		tipIndex = tipIndex % #tips + 1
		TweenService:Create(tipLabel, TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
		task.wait(0.22)
		tipLabel.Text = tips[tipIndex]
		TweenService:Create(tipLabel, TweenInfo.new(0.25), { TextTransparency = 0 }):Play()
	end
end)

-- Preload a curated list of likely visible assets. Add your own folders or UI assets here later.
local assetsToPreload = {}
local preloadRoots = {
	workspace,
	ReplicatedStorage,
}

for _, rootInstance in ipairs(preloadRoots) do
	for _, descendant in ipairs(rootInstance:GetDescendants()) do
		if descendant:IsA("Decal")
			or descendant:IsA("Texture")
			or descendant:IsA("MeshPart")
			or descendant:IsA("SpecialMesh")
			or descendant:IsA("Sound")
			or descendant:IsA("Animation")
			or descendant:IsA("ImageLabel")
			or descendant:IsA("ImageButton") then
			table.insert(assetsToPreload, descendant)
		end
	end
end

local loadComplete = false

task.spawn(function()
	if #assetsToPreload > 0 then
		local batchSize = 25
		for index = 1, #assetsToPreload, batchSize do
			local batch = {}
			for batchIndex = index, math.min(index + batchSize - 1, #assetsToPreload) do
				table.insert(batch, assetsToPreload[batchIndex])
			end
			pcall(function()
				ContentProvider:PreloadAsync(batch)
			end)
			setProgress(math.min(index + batchSize - 1, #assetsToPreload) / #assetsToPreload * 0.85)
		end
	else
		setProgress(0.55)
	end

	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	setProgress(1)
	task.wait(0.45)
	loadComplete = true
end)

-- Gentle fallback progress so empty test places do not feel frozen while game:IsLoaded waits.
task.spawn(function()
	while not loadComplete do
		if currentProgress < 0.9 then
			setProgress(math.min(currentProgress + 0.025, 0.9))
		end
		task.wait(0.25)
	end
end)

repeat task.wait() until loadComplete

local remainingMinimumTime = MINIMUM_LOADING_SECONDS - (os.clock() - startedAt)
if remainingMinimumTime > 0 then
	task.wait(remainingMinimumTime)
end

keepAnimating = false
if spinnerConnection then
	spinnerConnection:Disconnect()
end

local fadeInfo = TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
for _, descendant in ipairs(gui:GetDescendants()) do
	if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
		TweenService:Create(descendant, fadeInfo, {
			TextTransparency = 1,
			BackgroundTransparency = 1,
		}):Play()
	elseif descendant:IsA("Frame") then
		TweenService:Create(descendant, fadeInfo, { BackgroundTransparency = 1 }):Play()
	elseif descendant:IsA("UIStroke") then
		TweenService:Create(descendant, fadeInfo, { Transparency = 1 }):Play()
	elseif descendant:IsA("ImageLabel") or descendant:IsA("ImageButton") then
		TweenService:Create(descendant, fadeInfo, {
			ImageTransparency = 1,
			BackgroundTransparency = 1,
		}):Play()
	end
end

task.wait(0.72)
gui:Destroy()
