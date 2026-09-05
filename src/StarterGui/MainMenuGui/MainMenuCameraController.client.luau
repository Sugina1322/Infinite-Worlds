-- MainMenuCameraController
-- Scriptable menu camera with transparent cinematic UI overlay.

local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local gui = script.Parent
local playerGui = gui.Parent
local inGameMenuGui = playerGui:WaitForChild("InGameMenuGui")
local combatHudGui = playerGui:WaitForChild("CombatHudGui")
local inventoryGui = playerGui:WaitForChild("InventoryGui")
local inventoryRoot = inventoryGui:WaitForChild("Root")
local shopGui = playerGui:WaitForChild("ShopGui")
local shopRoot = shopGui:WaitForChild("Root")
local settingsGui = playerGui:WaitForChild("SettingsGui")
local settingsRoot = settingsGui:WaitForChild("Root")
local OpenInventory = ReplicatedStorage:WaitForChild("ClientSignals"):WaitForChild("OpenInventory")
local OpenShop = ReplicatedStorage:WaitForChild("ClientSignals"):WaitForChild("OpenShop")
local OpenSettings = ReplicatedStorage:WaitForChild("ClientSignals"):WaitForChild("OpenSettings")
local root = gui:WaitForChild("Root")
local menuPanel = root:WaitForChild("MenuPanel")
local buttonList = menuPanel:WaitForChild("ButtonList")
local menuFrames = root:WaitForChild("MenuFrames")

local CAMERA_TWEEN_INFO = TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local UI_TWEEN_INFO = TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

-- Camera presets are intentionally separate from the menu logic.
-- Replace these Vector3 values with your own coordinates from Studio.
-- Format: CFrame.lookAt(cameraPosition, pointTheCameraLooksAt)
local CameraPresets = {
	Default = CFrame.lookAt(
		Vector3.new(0, 16, 38), -- Tweak the main-menu camera position here.
		Vector3.new(0, 5, 0)    -- Tweak the main-menu look target here.
	),

	Play = CFrame.lookAt(
		Vector3.new(0, 10, 24), -- Tweak the Play camera position here.
		Vector3.new(0, 4, 0)    -- Tweak the Play look target here.
	),

	Shop = CFrame.lookAt(
		Vector3.new(21, 10, 19), -- Tweak the Shop camera position here.
		Vector3.new(36, 5.4, 2)  -- Tweak the Shop landmark look target here.
	),

	Inventory = CFrame.lookAt(
		Vector3.new(22, 12, 20), -- Tweak the Inventory camera position here.
		Vector3.new(5, 4, 0)     -- Tweak the Inventory look target here.
	),

	Settings = CFrame.lookAt(
		Vector3.new(0, 24, 24), -- Tweak the Settings camera position here.
		Vector3.new(0, 4, 0)    -- Tweak the Settings look target here.
	),
}

-- Optional closer click positions. If omitted, the button uses CameraPresets[buttonName].
local ClickCameraPresets = {
	Shop = CFrame.lookAt(
		Vector3.new(25, 8.2, 13), -- Tweak the opened Shop camera position here.
		Vector3.new(36, 5, 2)     -- Tweak the opened Shop landmark look target here.
	),

	Inventory = CFrame.lookAt(
		Vector3.new(14, 8, 14), -- Tweak the opened Inventory camera position here.
		Vector3.new(4, 4, 0)    -- Tweak the opened Inventory look target here.
	),

	Settings = CFrame.lookAt(
		Vector3.new(0, 18, 15), -- Tweak the opened Settings camera position here.
		Vector3.new(0, 4, 0)    -- Tweak the opened Settings look target here.
	),
}

local worldOne = workspace:FindFirstChild("World1_FracturedGrove")
if worldOne and worldOne:GetAttribute("HasCustomChronicleSanctuary") then
	CameraPresets.Default = CFrame.lookAt(Vector3.new(0, 18, 46), Vector3.new(0, 14, -3))
	CameraPresets.Play = CFrame.lookAt(Vector3.new(0, 10, 20), Vector3.new(0, 7.5, -12.38))
	CameraPresets.Inventory = CFrame.lookAt(Vector3.new(12, 8, 26), Vector3.new(0, 4, 14))
	CameraPresets.Settings = CFrame.lookAt(Vector3.new(0, 30, 42), Vector3.new(0, 12, -3))
	ClickCameraPresets.Inventory = CFrame.lookAt(Vector3.new(8, 6, 23), Vector3.new(0, 4, 14))
	ClickCameraPresets.Settings = CameraPresets.Settings
end

local currentCameraTween = nil
local activeUiTweens = {}
local menuActive = true
local selectedMenu = nil
player:SetAttribute("IWGameplayStarted", false)

local function applyTransparentWorldOverlay()
	root.BackgroundTransparency = 1

	local background = root:FindFirstChild("CinematicBackdrop")
	if background and background:IsA("Frame") then
		background.BackgroundTransparency = 0.78
	end

	local leftVignette = root:FindFirstChild("LeftVignette")
	if leftVignette and leftVignette:IsA("Frame") then
		leftVignette.BackgroundTransparency = 0.2
	end

	local topShade = root:FindFirstChild("TopShade")
	if topShade and topShade:IsA("Frame") then
		topShade.BackgroundTransparency = 0.38
	end
end

local function cancelUiTween(instance)
	local tween = activeUiTweens[instance]
	if tween then
		tween:Cancel()
		activeUiTweens[instance] = nil
	end
end

local function tweenUi(instance, goal)
	cancelUiTween(instance)
	local tween = TweenService:Create(instance, UI_TWEEN_INFO, goal)
	activeUiTweens[instance] = tween
	tween:Play()
	tween.Completed:Once(function()
		if activeUiTweens[instance] == tween then
			activeUiTweens[instance] = nil
		end
	end)
end

local function tweenCamera(targetCFrame)
	if not menuActive then
		return
	end

	if currentCameraTween then
		currentCameraTween:Cancel()
		currentCameraTween = nil
	end
	if player:GetAttribute("IWSettingMenuMotionEnabled") == false then
		camera.CFrame = targetCFrame
		return
	end

	currentCameraTween = TweenService:Create(camera, CAMERA_TWEEN_INFO, { CFrame = targetCFrame })
	currentCameraTween:Play()
	currentCameraTween.Completed:Once(function()
		currentCameraTween = nil
	end)
end

local function setCameraModeForMenu()
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CameraPresets.Default
end

local function restoreGameplayCamera()
	menuActive = false

	if currentCameraTween then
		currentCameraTween:Cancel()
		currentCameraTween = nil
	end

	camera.CameraType = Enum.CameraType.Custom
	gui.Enabled = false
	inGameMenuGui.Enabled = true
	combatHudGui.Enabled = true
	player:SetAttribute("IWGameplayStarted", true)
end

local function hideMenuFrames()
	for _, child in ipairs(menuFrames:GetChildren()) do
		if child:IsA("Frame") then
			child.Visible = false
		end
	end
end

local function openMenuFrame(menuName)
	hideMenuFrames()
	local frame = menuFrames:FindFirstChild(menuName .. "Frame")
	if frame and frame:IsA("Frame") then
		local openPosition = frame.Position
		frame.Position = openPosition + UDim2.fromOffset(30, 0)
		frame.BackgroundTransparency = 1
		frame.Visible = true
		selectedMenu = menuName

		local stroke = frame:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Transparency = 1
			tweenUi(stroke, { Transparency = 0.32 })
		end

		for _, descendant in ipairs(frame:GetDescendants()) do
			if descendant:IsA("TextLabel") then
				descendant.TextTransparency = 1
				tweenUi(descendant, { TextTransparency = 0 })
			end
		end

		tweenUi(frame, {
			Position = openPosition,
			BackgroundTransparency = 0.16,
		})
	end
end
local function setButtonHighlighted(button, isHighlighted)
	local stroke = button:FindFirstChild("HoverStroke")
	local accent = button:FindFirstChild("Accent")
	local nameLabel = button:FindFirstChild("NameLabel")
	local detailLabel = button:FindFirstChild("DetailLabel")
	local runeLabel = button:FindFirstChild("RuneLabel")
	local bottomEtch = button:FindFirstChild("BottomEtch")

	tweenUi(button, {
		BackgroundTransparency = isHighlighted and 0.08 or 0.32,
		BackgroundColor3 = isHighlighted and Color3.fromRGB(31, 27, 21) or Color3.fromRGB(16, 17, 16),
	})

	if stroke and stroke:IsA("UIStroke") then
		tweenUi(stroke, {
			Transparency = isHighlighted and 0.06 or 0.68,
			Thickness = isHighlighted and 2 or 1,
			Color = isHighlighted and Color3.fromRGB(205, 157, 75) or Color3.fromRGB(94, 67, 35),
		})
	end

	if accent and accent:IsA("Frame") then
		tweenUi(accent, {
			Size = isHighlighted and UDim2.new(0, 8, 1, 0) or UDim2.new(0, 4, 1, 0),
			BackgroundTransparency = isHighlighted and 0 or 0.18,
			BackgroundColor3 = isHighlighted and Color3.fromRGB(166, 49, 37) or Color3.fromRGB(143, 105, 53),
		})
	end

	if nameLabel and nameLabel:IsA("TextLabel") then
		tweenUi(nameLabel, {
			TextColor3 = isHighlighted and Color3.fromRGB(238, 218, 170) or Color3.fromRGB(224, 211, 179),
			Position = isHighlighted and UDim2.fromOffset(30, 7) or UDim2.fromOffset(22, 7),
		})
	end

	if detailLabel and detailLabel:IsA("TextLabel") then
		tweenUi(detailLabel, {
			TextColor3 = isHighlighted and Color3.fromRGB(111, 158, 130) or Color3.fromRGB(151, 137, 111),
			Position = isHighlighted and UDim2.fromOffset(30, 36) or UDim2.fromOffset(22, 36),
		})
	end

	if runeLabel and runeLabel:IsA("TextLabel") then
		tweenUi(runeLabel, {
			TextTransparency = isHighlighted and 0 or 0.28,
			TextColor3 = isHighlighted and Color3.fromRGB(205, 157, 75) or Color3.fromRGB(111, 158, 130),
		})
	end

	if bottomEtch and bottomEtch:IsA("Frame") then
		tweenUi(bottomEtch, {
			BackgroundTransparency = isHighlighted and 0.14 or 0.62,
		})
	end
end
local function connectButton(buttonName)
	local button = buttonList:WaitForChild(buttonName .. "Button")

	button.MouseEnter:Connect(function()
		setButtonHighlighted(button, true)
		tweenCamera(CameraPresets[buttonName] or CameraPresets.Default)
	end)

	button.MouseLeave:Connect(function()
		setButtonHighlighted(button, false)
		if selectedMenu == nil then
			tweenCamera(CameraPresets.Default)
		end
	end)

	button.MouseButton1Click:Connect(function()
		if buttonName == "Play" then
			restoreGameplayCamera()
			return
		end
		if buttonName == "Inventory" then
			hideMenuFrames()
			selectedMenu = "Inventory"
			tweenCamera(ClickCameraPresets.Inventory or CameraPresets.Inventory or CameraPresets.Default)
			OpenInventory:Fire(nil, "All", "MainMenu")
			return
		end
		if buttonName == "Shop" then
			hideMenuFrames()
			selectedMenu = "Shop"
			tweenCamera(ClickCameraPresets.Shop or CameraPresets.Shop or CameraPresets.Default)
			OpenShop:Fire("MainMenu")
			return
		end
		if buttonName == "Settings" then
			hideMenuFrames()
			selectedMenu = "Settings"
			tweenCamera(ClickCameraPresets.Settings or CameraPresets.Settings or CameraPresets.Default)
			OpenSettings:Fire("MainMenu")
			return
		end

		openMenuFrame(buttonName)
		tweenCamera(ClickCameraPresets[buttonName] or CameraPresets[buttonName] or CameraPresets.Default)
	end)
end

inventoryRoot:GetPropertyChangedSignal("Visible"):Connect(function()
	if menuActive and not inventoryRoot.Visible and selectedMenu == "Inventory" then
		selectedMenu = nil
		tweenCamera(CameraPresets.Default)
	end
end)

shopRoot:GetPropertyChangedSignal("Visible"):Connect(function()
	if menuActive and not shopRoot.Visible and selectedMenu == "Shop" then
		selectedMenu = nil
		tweenCamera(CameraPresets.Default)
	end
end)

settingsRoot:GetPropertyChangedSignal("Visible"):Connect(function()
	if menuActive and not settingsRoot.Visible and selectedMenu == "Settings" then
		selectedMenu = nil
		tweenCamera(CameraPresets.Default)
	end
end)

applyTransparentWorldOverlay()
setCameraModeForMenu()
hideMenuFrames()

connectButton("Play")
connectButton("Shop")
connectButton("Inventory")
connectButton("Settings")
