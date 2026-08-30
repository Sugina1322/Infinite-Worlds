local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local WorldInteraction = Remotes:WaitForChild("WorldInteraction")
local TutorialCutsceneStage = Remotes:WaitForChild("TutorialCutsceneStage")
local PlaySFX = ReplicatedStorage:WaitForChild("ClientSignals"):WaitForChild("PlaySFX")

local PROFILES = {
	void_needle = {
		title = "VOID NEEDLE",
		subtitle = "THE FIRST WOUND REMEMBERS",
		primary = Color3.fromRGB(190, 78, 255),
		secondary = Color3.fromRGB(64, 235, 255),
		sparkTexture = "rbxassetid://7845168136",
		ringTexture = "rbxassetid://6900421398",
		burstTexture = "rbxassetid://12800312727",
		startFov = 62,
		middleFov = 54,
		finalFov = 58,
	},
	riftwing_crest = {
		title = "RIFTWING CREST",
		subtitle = "THE SKY BETWEEN WORLDS ANSWERS",
		primary = Color3.fromRGB(229, 220, 177),
		secondary = Color3.fromRGB(92, 225, 179),
		sparkTexture = "rbxassetid://8710671751",
		ringTexture = "rbxassetid://5726444189",
		burstTexture = "rbxassetid://11745872910",
		startFov = 64,
		middleFov = 56,
		finalFov = 60,
	},
}

local oldGui = playerGui:FindFirstChild("TutorialEquipCutsceneGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "TutorialEquipCutsceneGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 110
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Enabled = false
gui.Parent = playerGui

local rootGui = Instance.new("Frame")
rootGui.Name = "Root"
rootGui.Size = UDim2.fromScale(1, 1)
rootGui.BackgroundTransparency = 1
rootGui.BorderSizePixel = 0
rootGui.Parent = gui

local curtain = Instance.new("Frame")
curtain.Name = "Curtain"
curtain.Size = UDim2.fromScale(1, 1)
curtain.BackgroundColor3 = Color3.new(0, 0, 0)
curtain.BackgroundTransparency = 1
curtain.BorderSizePixel = 0
curtain.ZIndex = 20
curtain.Parent = rootGui

local colorFlash = Instance.new("Frame")
colorFlash.Name = "PowerFlash"
colorFlash.Size = UDim2.fromScale(1, 1)
colorFlash.BackgroundColor3 = Color3.new(1, 1, 1)
colorFlash.BackgroundTransparency = 1
colorFlash.BorderSizePixel = 0
colorFlash.ZIndex = 8
colorFlash.Parent = rootGui

local topBar = Instance.new("Frame")
topBar.Name = "TopLetterbox"
topBar.Size = UDim2.fromScale(1, 0)
topBar.BackgroundColor3 = Color3.fromRGB(5, 6, 5)
topBar.BorderSizePixel = 0
topBar.ZIndex = 10
topBar.Parent = rootGui

local bottomBar = Instance.new("Frame")
bottomBar.Name = "BottomLetterbox"
bottomBar.AnchorPoint = Vector2.new(0, 1)
bottomBar.Position = UDim2.fromScale(0, 1)
bottomBar.Size = UDim2.fromScale(1, 0)
bottomBar.BackgroundColor3 = Color3.fromRGB(5, 6, 5)
bottomBar.BorderSizePixel = 0
bottomBar.ZIndex = 10
bottomBar.Parent = rootGui

local titleGroup = Instance.new("CanvasGroup")
titleGroup.Name = "ItemTitle"
titleGroup.AnchorPoint = Vector2.new(0.5, 0.5)
titleGroup.Position = UDim2.fromScale(0.5, 0.75)
titleGroup.Size = UDim2.new(0.84, 0, 0, 96)
titleGroup.BackgroundTransparency = 1
titleGroup.GroupTransparency = 1
titleGroup.ZIndex = 12
titleGroup.Parent = rootGui

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 51)
titleLabel.BackgroundTransparency = 1
titleLabel.BorderSizePixel = 0
titleLabel.Font = Enum.Font.Antique
titleLabel.Text = "VOID NEEDLE"
titleLabel.TextColor3 = Color3.fromRGB(242, 230, 204)
titleLabel.TextSize = 38
titleLabel.TextStrokeColor3 = Color3.fromRGB(8, 8, 7)
titleLabel.TextStrokeTransparency = 0.2
titleLabel.TextXAlignment = Enum.TextXAlignment.Center
titleLabel.ZIndex = 12
titleLabel.Parent = titleGroup

local titleRule = Instance.new("Frame")
titleRule.Name = "Rule"
titleRule.AnchorPoint = Vector2.new(0.5, 0)
titleRule.Position = UDim2.new(0.5, 0, 0, 53)
titleRule.Size = UDim2.fromOffset(230, 2)
titleRule.BackgroundColor3 = Color3.fromRGB(190, 78, 255)
titleRule.BorderSizePixel = 0
titleRule.ZIndex = 12
titleRule.Parent = titleGroup

local subtitleLabel = Instance.new("TextLabel")
subtitleLabel.Name = "Subtitle"
subtitleLabel.Position = UDim2.fromOffset(0, 60)
subtitleLabel.Size = UDim2.new(1, 0, 0, 25)
subtitleLabel.BackgroundTransparency = 1
subtitleLabel.BorderSizePixel = 0
subtitleLabel.Font = Enum.Font.GothamBold
subtitleLabel.Text = "THE FIRST WOUND REMEMBERS"
subtitleLabel.TextColor3 = Color3.fromRGB(190, 171, 138)
subtitleLabel.TextSize = 13
subtitleLabel.TextXAlignment = Enum.TextXAlignment.Center
subtitleLabel.ZIndex = 12
subtitleLabel.Parent = titleGroup

local skipButton = Instance.new("TextButton")
skipButton.Name = "SkipButton"
skipButton.AnchorPoint = Vector2.new(1, 0)
skipButton.Position = UDim2.new(1, -24, 0, 22)
skipButton.Size = UDim2.fromOffset(82, 34)
skipButton.BackgroundColor3 = Color3.fromRGB(15, 15, 13)
skipButton.BackgroundTransparency = 0.22
skipButton.BorderSizePixel = 0
skipButton.AutoButtonColor = false
skipButton.Font = Enum.Font.GothamBold
skipButton.Text = "SKIP"
skipButton.TextColor3 = Color3.fromRGB(206, 193, 166)
skipButton.TextSize = 11
skipButton.TextTransparency = 1
skipButton.ZIndex = 15
skipButton.Parent = rootGui

local skipStroke = Instance.new("UIStroke")
skipStroke.Color = Color3.fromRGB(151, 105, 50)
skipStroke.Transparency = 0.32
skipStroke.Thickness = 1
skipStroke.Parent = skipButton

local activeToken = nil
local activeCameraTween = nil
local playedIds = {}

local function tween(instance, duration, style, direction, goal)
	local animation = TweenService:Create(
		instance,
		TweenInfo.new(duration, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out),
		goal
	)
	animation:Play()
	return animation
end

local function waitFor(seconds, token)
	local deadline = os.clock() + seconds
	repeat
		task.wait()
	until token.cancelled or os.clock() >= deadline
	return not token.cancelled
end

local function tweenCamera(camera, token, duration, targetCFrame, targetFov)
	if token.cancelled then return false end
	if activeCameraTween then activeCameraTween:Cancel() end
	activeCameraTween = tween(camera, duration, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut, {
		CFrame = targetCFrame,
		FieldOfView = targetFov,
	})
	local completed = false
	local connection = activeCameraTween.Completed:Connect(function()
		completed = true
	end)
	while not completed and not token.cancelled do
		task.wait()
	end
	connection:Disconnect()
	if token.cancelled and activeCameraTween then
		activeCameraTween:Cancel()
	end
	activeCameraTween = nil
	return not token.cancelled
end

local function waitForItemVisual(character, itemId)
	local visualName = itemId == "riftwing_crest" and "RelicVisual" or "WeaponVisual"
	local deadline = os.clock() + 0.7
	repeat
		local visuals = character:FindFirstChild("EquippedItemVisuals")
		local visual = visuals and visuals:FindFirstChild(visualName)
		if visual then
			task.wait(0.05)
			return visual
		end
		task.wait()
	until os.clock() >= deadline
	return nil
end

local function invokeStage(action, payload)
	local ok, response = pcall(function()
		return TutorialCutsceneStage:InvokeServer(action, payload.id, payload.itemId)
	end)
	if not ok then
		warn("[TutorialEquipCutscene] Stage request failed: " .. tostring(response))
		return nil
	end
	if type(response) ~= "table" or response.ok ~= true then
		warn("[TutorialEquipCutscene] " .. tostring(response and response.message or "Stage request was refused."))
		return response
	end
	return response
end

local function waitForRootPosition(rootPart, targetPosition, timeout)
	if typeof(targetPosition) ~= "Vector3" then return end
	local deadline = os.clock() + (timeout or 0.8)
	while rootPart.Parent and (rootPart.Position - targetPosition).Magnitude > 8 and os.clock() < deadline do
		task.wait()
	end
end

local function cameraPoints(rootPart, itemId)
	local forward = rootPart.CFrame.LookVector
	local right = rootPart.CFrame.RightVector
	local up = Vector3.new(0, 1, 0)
	local target = rootPart.Position + up * 1.25

	if itemId == "void_needle" then
		local visuals = rootPart.Parent and rootPart.Parent:FindFirstChild("EquippedItemVisuals")
		local weapon = visuals and visuals:FindFirstChild("WeaponVisual")
		if weapon and weapon:IsA("Model") then
			local weaponCFrame = weapon:GetBoundingBox()
			target = target:Lerp(weaponCFrame.Position + up * 0.35, 0.4)
		else
			target += right * 0.75 - up * 0.25
		end
	end

	local positions
	if itemId == "riftwing_crest" then
		positions = {
			target + forward * 10.5 - right * 6 - up * 0.4,
			target + forward * 8 + right * 5 + up * 1.8,
			target - forward * 10 + right * 3.5 + up * 3,
		}
	else
		positions = {
			target + forward * 10 + right * 6 + up * 2.2,
			target + forward * 8 + right * 4 + up * 1,
			target + forward * 9 - right * 5 + up * 2,
		}
	end
	return {
		CFrame.lookAt(positions[1], target),
		CFrame.lookAt(positions[2], target + Vector3.new(0, 0.2, 0)),
		CFrame.lookAt(positions[3], target + Vector3.new(0, 0.55, 0)),
	}
end

local function makeEmitter(parent, name, texture, color, lifetime, speed, size)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = name
	emitter.Texture = texture
	emitter.Color = color
	emitter.LightEmission = 1
	emitter.LightInfluence = 0
	emitter.Lifetime = lifetime
	emitter.Speed = speed
	emitter.Drag = 1.5
	emitter.Rate = 0
	emitter.Rotation = NumberRange.new(-180, 180)
	emitter.RotSpeed = NumberRange.new(-120, 120)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Size = size
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(0.7, 0.18),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Parent = parent
	return emitter
end

local function createPowerVfx(character, rootPart, profile, itemId)
	local folder = Instance.new("Folder")
	folder.Name = "_LocalTutorialEquipCutsceneVFX"
	folder.Parent = character

	local attachment = Instance.new("Attachment")
	attachment.Name = "PowerReveal"
	attachment.Position = Vector3.new(0, 1.35, 0)
	attachment.Parent = rootPart

	local sparks = makeEmitter(
		attachment,
		"MemoryShards",
		profile.sparkTexture,
		ColorSequence.new(profile.primary, profile.secondary),
		NumberRange.new(0.65, 1.2),
		NumberRange.new(7, 15),
		NumberSequence.new({
			NumberSequenceKeypoint.new(0, itemId == "riftwing_crest" and 0.75 or 0.34),
			NumberSequenceKeypoint.new(0.55, itemId == "riftwing_crest" and 0.48 or 0.2),
			NumberSequenceKeypoint.new(1, 0),
		})
	)
	sparks.Acceleration = itemId == "riftwing_crest" and Vector3.new(0, 5.5, 0) or Vector3.new(0, 1.2, 0)

	local rings = makeEmitter(
		attachment,
		"MemoryRings",
		profile.ringTexture,
		ColorSequence.new(profile.secondary, profile.primary),
		NumberRange.new(0.8, 1.05),
		NumberRange.new(0.2, 0.6),
		NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.2),
			NumberSequenceKeypoint.new(0.7, 7.5),
			NumberSequenceKeypoint.new(1, 10.5),
		})
	)
	rings.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
	rings.SpreadAngle = Vector2.new(10, 10)

	local burst = makeEmitter(
		attachment,
		"PowerBurst",
		profile.burstTexture,
		ColorSequence.new(profile.primary, Color3.new(1, 1, 1)),
		NumberRange.new(0.35, 0.7),
		NumberRange.new(11, 22),
		NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.42),
			NumberSequenceKeypoint.new(0.45, 0.95),
			NumberSequenceKeypoint.new(1, 0),
		})
	)

	local light = Instance.new("PointLight")
	light.Name = "PowerLight"
	light.Color = profile.primary
	light.Brightness = 0
	light.Range = 24
	light.Shadows = true
	light.Parent = rootPart

	local highlight = Instance.new("Highlight")
	highlight.Name = "PowerHighlight"
	highlight.Adornee = character
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillColor = profile.primary
	highlight.FillTransparency = 1
	highlight.OutlineColor = profile.secondary
	highlight.OutlineTransparency = 1
	highlight.Parent = folder

	return {
		folder = folder,
		attachment = attachment,
		sparks = sparks,
		rings = rings,
		burst = burst,
		light = light,
		highlight = highlight,
	}
end

local function emitPower(vfx, profile, itemId, strong)
	if not vfx or not vfx.folder.Parent then return end
	vfx.sparks:Emit(strong and (itemId == "riftwing_crest" and 54 or 68) or 28)
	vfx.rings:Emit(strong and 4 or 2)
	vfx.burst:Emit(strong and 34 or 16)
	tween(vfx.light, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
		Brightness = strong and 4.2 or 2.4,
		Range = strong and 27 or 21,
	})
	tween(vfx.highlight, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
		FillTransparency = strong and 0.65 or 0.78,
		OutlineTransparency = 0.05,
	})
	task.delay(0.18, function()
		if not vfx.folder.Parent then return end
		tween(vfx.light, 0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
			Brightness = 0.35,
			Range = 18,
		})
		tween(vfx.highlight, 0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
			FillTransparency = 0.92,
			OutlineTransparency = 0.72,
		})
	end)
end

local function pulseScreen(profile)
	colorFlash.BackgroundColor3 = profile.primary
	colorFlash.BackgroundTransparency = 1
	local flashIn = tween(colorFlash, 0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
		BackgroundTransparency = 0.68,
	})
	flashIn.Completed:Once(function()
		tween(colorFlash, 0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
			BackgroundTransparency = 1,
		})
	end)
end

local function shakeCamera(camera, token)
	local base = camera.CFrame
	for index = 1, 7 do
		if token.cancelled then break end
		local direction = index % 2 == 0 and 1 or -1
		local strength = (8 - index) * 0.008
		camera.CFrame = base * CFrame.new(direction * strength, -direction * strength * 0.45, 0)
		task.wait(0.025)
	end
	if not token.cancelled then camera.CFrame = base end
end

local function closeModalRoots()
	for _, guiName in ipairs({ "InventoryGui", "ShopGui", "SettingsGui" }) do
		local screenGui = playerGui:FindFirstChild(guiName)
		local modalRoot = screenGui and screenGui:FindFirstChild("Root")
		if modalRoot and modalRoot:IsA("GuiObject") then
			modalRoot.Visible = false
		end
	end
end

local function hideGameplayGui()
	local states = {}
	for _, guiName in ipairs({
		"CombatHudGui",
		"InGameMenuGui",
		"InventoryGui",
		"ShopGui",
		"SettingsGui",
		"WorldObjectiveGui",
		"TutorialDirectionGui",
		"TutorialStoryGui",
	}) do
		local screenGui = playerGui:FindFirstChild(guiName)
		if screenGui and screenGui:IsA("ScreenGui") then
			states[screenGui] = screenGui.Enabled
			screenGui.Enabled = false
		end
	end
	return states
end

local function restoreGameplayGui(states)
	for screenGui, wasEnabled in pairs(states or {}) do
		if screenGui.Parent then
			screenGui.Enabled = wasEnabled
		end
	end
end

local function attenuateEquippedAura(character)
	local states = {}
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("ParticleEmitter") then
			local fullName = descendant:GetFullName()
			local isVoidHyper = string.find(fullName, "VoidNeedleHyperAura", 1, true) ~= nil
			local isVoidBody = string.find(fullName, "EquipmentAuraBodyWeaponNullVeil", 1, true) ~= nil
			local isRiftCircle = string.find(descendant.Name, "RiftwingCircle", 1, true) ~= nil
			if isVoidHyper or isVoidBody or isRiftCircle then
				table.insert(states, {
					instance = descendant,
					rate = descendant.Rate,
					brightness = descendant.Brightness,
				})
				local rateScale = isVoidHyper and 0.08 or (isVoidBody and 0.3 or 0.55)
				descendant.Rate *= rateScale
				descendant.Brightness = math.min(descendant.Brightness, isVoidHyper and 0.85 or 1.4)
				if isVoidHyper then
					descendant:Clear()
				end
			end
		elseif descendant:IsA("Light") then
			local fullName = descendant:GetFullName()
			if string.find(fullName, "VoidNeedleHyperAura", 1, true)
				or string.find(fullName, "EquipmentAura", 1, true)
				or string.find(fullName, "Riftwing", 1, true)
			then
				table.insert(states, {
					instance = descendant,
					brightness = descendant.Brightness,
				})
				descendant.Brightness *= 0.45
			end
		end
	end
	return states
end

local function restoreEquippedAura(states)
	for _, state in ipairs(states or {}) do
		local instance = state.instance
		if instance and instance.Parent then
			instance.Brightness = state.brightness
			if state.rate ~= nil and instance:IsA("ParticleEmitter") then
				instance.Rate = state.rate
			end
		end
	end
end

local function getControls()
	local playerScripts = player:FindFirstChild("PlayerScripts")
	local playerModule = playerScripts and playerScripts:FindFirstChild("PlayerModule")
	if not playerModule then return nil end
	local ok, module = pcall(require, playerModule)
	if not ok or type(module) ~= "table" then return nil end
	local controlsOk, controls = pcall(function()
		return module:GetControls()
	end)
	return controlsOk and controls or nil
end

local function resetOverlay()
	topBar.Size = UDim2.fromScale(1, 0)
	bottomBar.Size = UDim2.fromScale(1, 0)
	titleGroup.GroupTransparency = 1
	skipButton.TextTransparency = 1
	colorFlash.BackgroundTransparency = 1
	curtain.BackgroundTransparency = 1
end

local function clearCinematicPose()
	player:SetAttribute("IWTutorialCutsceneItemId", nil)
	player:SetAttribute("IWTutorialCutscenePoseStartedAt", nil)
end

local function runCutscene(payload, profile, token)
	local character = player.Character or player.CharacterAdded:Wait()
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	local camera = Workspace.CurrentCamera
	if not humanoid or not rootPart or not camera then return end

	player:SetAttribute("IWTutorialCutsceneActive", true)
	closeModalRoots()
	local guiStates = hideGameplayGui()
	local controls = getControls()
	if controls then controls:Disable() end

	local savedMovement = {
		walkSpeed = humanoid.WalkSpeed,
		jumpPower = humanoid.JumpPower,
		jumpHeight = humanoid.JumpHeight,
		autoRotate = humanoid.AutoRotate,
	}
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	humanoid.AutoRotate = false
	waitForItemVisual(character, payload.itemId)

	local savedCamera = {
		type = camera.CameraType,
		subject = camera.CameraSubject,
		fieldOfView = camera.FieldOfView,
	}
	local auraStates = attenuateEquippedAura(character)
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "TutorialEquipBloom"
	bloom.Intensity = 0
	bloom.Size = 30
	bloom.Threshold = 0.9
	bloom.Parent = Lighting
	local colorEffect = Instance.new("ColorCorrectionEffect")
	colorEffect.Name = "TutorialEquipColor"
	colorEffect.Brightness = 0
	colorEffect.Contrast = 0
	colorEffect.Saturation = 0
	colorEffect.TintColor = Color3.new(1, 1, 1)
	colorEffect.Parent = Lighting
	local cleaned = false
	local function restoreState()
		if cleaned then return end
		cleaned = true
		if activeCameraTween then
			activeCameraTween:Cancel()
			activeCameraTween = nil
		end
		if token.staged then
			local exitResponse = invokeStage("exit", payload)
			if exitResponse and exitResponse.ok then
				waitForRootPosition(rootPart, exitResponse.returnPosition, 1)
			end
			token.staged = false
		end
		clearCinematicPose()
		if camera.Parent then
			camera.FieldOfView = savedCamera.fieldOfView
			camera.CameraSubject = savedCamera.subject and savedCamera.subject.Parent and savedCamera.subject or humanoid
			camera.CameraType = savedCamera.type == Enum.CameraType.Scriptable and Enum.CameraType.Custom or savedCamera.type
		end
		if humanoid.Parent then
			humanoid.WalkSpeed = savedMovement.walkSpeed
			humanoid.JumpPower = savedMovement.jumpPower
			humanoid.JumpHeight = savedMovement.jumpHeight
			humanoid.AutoRotate = savedMovement.autoRotate
		end
		if controls then controls:Enable() end
		restoreGameplayGui(guiStates)
		if token.vfx then
			if token.vfx.attachment.Parent then token.vfx.attachment:Destroy() end
			if token.vfx.folder.Parent then token.vfx.folder:Destroy() end
			if token.vfx.light.Parent then token.vfx.light:Destroy() end
			token.vfx = nil
		end
		restoreEquippedAura(auraStates)
		if bloom.Parent then bloom:Destroy() end
		if colorEffect.Parent then colorEffect:Destroy() end
	end
	token.cleanup = restoreState

	gui.Enabled = true
	resetOverlay()
	titleLabel.Text = payload.title or profile.title
	subtitleLabel.Text = payload.subtitle or profile.subtitle
	titleRule.BackgroundColor3 = profile.primary
	skipStroke.Color = profile.secondary
	local compact = camera.ViewportSize.X < 700 or camera.ViewportSize.Y < 480
	titleLabel.TextSize = compact and 27 or 38
	subtitleLabel.TextSize = compact and 10 or 13
	titleGroup.Position = compact and UDim2.fromScale(0.5, 0.72) or UDim2.fromScale(0.5, 0.8)

	local blinkIn = tween(curtain, 0.14, Enum.EasingStyle.Exponential, Enum.EasingDirection.In, {
		BackgroundTransparency = 0,
	})
	blinkIn.Completed:Wait()
	PlaySFX:Fire("Portal", {
		volumeScale = 0.42,
		playbackSpeed = 0.82,
		cooldownKey = "CutsceneBlink:" .. tostring(payload.itemId),
	})

	local enterResponse = invokeStage("enter", payload)
	if enterResponse and enterResponse.ok then
		token.staged = true
		waitForRootPosition(rootPart, enterResponse.stagePosition, 1)
	end
	player:SetAttribute("IWTutorialCutsceneItemId", payload.itemId)
	player:SetAttribute("IWTutorialCutscenePoseStartedAt", os.clock())

	local points = cameraPoints(rootPart, payload.itemId)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = profile.startFov
	camera.CFrame = points[1]
	local blinkOut = tween(curtain, 0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
		BackgroundTransparency = 1,
	})
	blinkOut.Completed:Wait()

	task.wait(0.12)
	if token.cancelled then
		-- Cleanup below still restores every captured state.
	else
		local vfx = createPowerVfx(character, rootPart, profile, payload.itemId)
		token.vfx = vfx
		PlaySFX:Fire(payload.itemId == "void_needle" and "PowerCharge" or "Portal", {
			volumeScale = payload.itemId == "void_needle" and 0.92 or 0.78,
			cooldownKey = "CutsceneCharge:" .. tostring(payload.itemId),
		})
		tween(topBar, 0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { Size = UDim2.fromScale(1, 0.105) })
		tween(bottomBar, 0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { Size = UDim2.fromScale(1, 0.105) })
		tween(skipButton, 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { TextTransparency = 0 })
		tween(bloom, 0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Intensity = 0.62 })
		tween(colorEffect, 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
			Brightness = -0.035,
			Contrast = 0.1,
			Saturation = payload.itemId == "riftwing_crest" and -0.08 or 0.1,
			TintColor = profile.secondary:Lerp(Color3.new(1, 1, 1), 0.62),
		})

		if waitFor(0.32, token) then
			emitPower(vfx, profile, payload.itemId, true)
			PlaySFX:Fire(payload.itemId == "void_needle" and "VoidAwakenBurst" or "RiftAwakenBurst", {
				cooldownKey = "CutsceneBurst:" .. tostring(payload.itemId),
			})
			pulseScreen(profile)
			task.spawn(shakeCamera, camera, token)
			tween(titleGroup, 0.48, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { GroupTransparency = 0 })
		end

		if not token.cancelled then
			tweenCamera(camera, token, 1.25, points[2], profile.middleFov)
		end
		if not token.cancelled then
			emitPower(vfx, profile, payload.itemId, false)
			PlaySFX:Fire("MagicSparkle", {
				volumeScale = 0.55,
				cooldownKey = "CutsceneEcho:" .. tostring(payload.itemId),
			})
			tweenCamera(camera, token, payload.itemId == "riftwing_crest" and 1.65 or 1.45, points[3], profile.finalFov)
		end
		if not token.cancelled then
			waitFor(payload.itemId == "riftwing_crest" and 0.8 or 0.65, token)
		end
	end

	local curtainIn = tween(curtain, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
		BackgroundTransparency = 0,
	})
	curtainIn.Completed:Wait()
	restoreState()

	local curtainOut = tween(curtain, 0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
		BackgroundTransparency = 1,
	})
	curtainOut.Completed:Wait()
	gui.Enabled = false
	resetOverlay()
	player:SetAttribute("IWTutorialCutsceneActive", false)
end

local function playCutscene(payload)
	if activeToken or type(payload) ~= "table" then return end
	if player:GetAttribute("IWGameplayStarted") ~= true then return end
	local profile = PROFILES[payload.itemId]
	if not profile then return end
	local cutsceneId = tostring(payload.id or payload.itemId)
	if playedIds[cutsceneId] then return end
	playedIds[cutsceneId] = true

	local token = { cancelled = false, vfx = nil, staged = false, cleanup = nil }
	activeToken = token
	task.spawn(function()
		local ok, message = xpcall(function()
			runCutscene(payload, profile, token)
		end, debug.traceback)
		if not ok then
			warn("[TutorialEquipCutscene] " .. tostring(message))
			curtain.BackgroundTransparency = 0
			if token.cleanup then
				local cleanupOk, cleanupMessage = pcall(token.cleanup)
				if not cleanupOk then
					warn("[TutorialEquipCutscene] Cleanup failed: " .. tostring(cleanupMessage))
				end
			elseif token.staged then
				invokeStage("exit", payload)
			end
			gui.Enabled = false
			resetOverlay()
			clearCinematicPose()
			player:SetAttribute("IWTutorialCutsceneActive", false)
		end
		activeToken = nil
	end)
end

skipButton.MouseButton1Click:Connect(function()
	if activeToken then
		activeToken.cancelled = true
		if activeCameraTween then activeCameraTween:Cancel() end
	end
end)

skipButton.MouseEnter:Connect(function()
	tween(skipButton, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
		BackgroundTransparency = 0.02,
		TextColor3 = Color3.fromRGB(247, 229, 190),
	})
end)
skipButton.MouseLeave:Connect(function()
	tween(skipButton, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
		BackgroundTransparency = 0.22,
		TextColor3 = Color3.fromRGB(206, 193, 166),
	})
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or not activeToken then return end
	if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
		activeToken.cancelled = true
		if activeCameraTween then activeCameraTween:Cancel() end
	end
end)

WorldInteraction.OnClientEvent:Connect(function(payload)
	if type(payload) == "table" and payload.kind == "TutorialCutscene" then
		playCutscene(payload)
	end
end)
