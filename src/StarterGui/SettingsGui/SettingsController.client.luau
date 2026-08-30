local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local gui = script.Parent
local SettingsConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("SettingsConfig"))
local SettingsAction = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SettingsAction")
local clientSignals = ReplicatedStorage:WaitForChild("ClientSignals")
local OpenSettings = clientSignals:WaitForChild("OpenSettings")
local PlaySFX = clientSignals:WaitForChild("PlaySFX")

gui.IgnoreGuiInset = true
gui.ScreenInsets = Enum.ScreenInsets.None
gui.ResetOnSpawn = false
gui.DisplayOrder = 80
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local oldRoot = gui:FindFirstChild("Root")
if oldRoot then
	oldRoot:Destroy()
end

local COLORS = {
	ink = Color3.fromRGB(7, 9, 9),
	raisedInk = Color3.fromRGB(17, 18, 16),
	warmInk = Color3.fromRGB(29, 25, 20),
	bone = Color3.fromRGB(226, 213, 181),
	muted = Color3.fromRGB(151, 139, 114),
	bronze = Color3.fromRGB(126, 88, 43),
	gold = Color3.fromRGB(205, 157, 75),
	cinnabar = Color3.fromRGB(166, 49, 37),
	jade = Color3.fromRGB(95, 146, 121),
	danger = Color3.fromRGB(204, 78, 61),
}

local TWEEN_INFO = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local activeTweens = {}
local controls = {}
local settings = SettingsConfig.Default()
local draggingSlider = nil
local saveSerial = 0
local closeSerial = 0
local narrowLayout = false
local applySettings
local savePatch

local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

local function addStroke(parent, color, transparency, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Transparency = transparency
	stroke.Thickness = thickness or 1
	stroke.LineJoinMode = Enum.LineJoinMode.Miter
	stroke.Parent = parent
	return stroke
end

local function makeLabel(parent, name, text, font, textSize, color, alignment)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Font = font
	label.Text = text
	label.TextColor3 = color
	label.TextSize = textSize
	label.TextXAlignment = alignment or Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Parent = parent
	return label
end

local function tween(object, goal)
	local current = activeTweens[object]
	if current then
		current:Cancel()
	end
	local nextTween = TweenService:Create(object, TWEEN_INFO, goal)
	activeTweens[object] = nextTween
	nextTween:Play()
	nextTween.Completed:Once(function()
		if activeTweens[object] == nextTween then
			activeTweens[object] = nil
		end
	end)
	return nextTween
end

local function getOrCreateSoundGroup(name)
	local current = SoundService:FindFirstChild(name)
	if current and current:IsA("SoundGroup") then
		return current
	end
	local group = Instance.new("SoundGroup")
	group.Name = name
	group.Parent = SoundService
	return group
end

local musicGroup = getOrCreateSoundGroup("InfiniteWorldsMusic")
local effectsGroup = getOrCreateSoundGroup("InfiniteWorldsEffects")

local function assignSoundGroup(sound)
	if not sound:IsA("Sound") or sound.SoundGroup then
		return
	end
	local isManagedLocation = sound:IsDescendantOf(Workspace)
		or sound:IsDescendantOf(SoundService)
		or sound:IsDescendantOf(ReplicatedStorage)
		or sound:IsDescendantOf(playerGui)
	if not isManagedLocation then
		return
	end

	local category = string.lower(tostring(sound:GetAttribute("IWAudioCategory") or sound.Name))
	local isMusic = string.find(category, "music", 1, true)
		or string.find(category, "theme", 1, true)
		or string.find(category, "ambient", 1, true)
		or string.find(category, "score", 1, true)
	sound.SoundGroup = isMusic and musicGroup or effectsGroup
end

for _, descendant in ipairs(game:GetDescendants()) do
	assignSoundGroup(descendant)
end
game.DescendantAdded:Connect(assignSoundGroup)

local root = Instance.new("Frame")
root.Name = "Root"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = COLORS.ink
root.BackgroundTransparency = 1
root.BorderSizePixel = 0
root.Active = true
root.Visible = false
root.ZIndex = 30
root.Parent = gui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(780, 610)
panel.BackgroundColor3 = COLORS.ink
panel.BackgroundTransparency = 0.02
panel.BorderSizePixel = 0
panel.ZIndex = 31
panel.Parent = root
addCorner(panel, 3)
local panelStroke = addStroke(panel, COLORS.bronze, 0.18, 1.5)

local panelGradient = Instance.new("UIGradient")
panelGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(23, 22, 18)),
	ColorSequenceKeypoint.new(0.5, COLORS.ink),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 17, 15)),
})
panelGradient.Rotation = 115
panelGradient.Parent = panel

local panelScale = Instance.new("UIScale")
panelScale.Name = "PanelScale"
panelScale.Parent = panel

local topRule = Instance.new("Frame")
topRule.Name = "TopRule"
topRule.Size = UDim2.new(1, 0, 0, 3)
topRule.BackgroundColor3 = COLORS.gold
topRule.BorderSizePixel = 0
topRule.ZIndex = 32
topRule.Parent = panel

local kicker = makeLabel(panel, "Kicker", "RITES OF THE WAYFARER", Enum.Font.GothamBold, 10, COLORS.gold)
kicker.ZIndex = 32
local title = makeLabel(panel, "Title", "RITUAL SETTINGS", Enum.Font.Antique, 31, COLORS.bone)
title.ZIndex = 32
local subtitle = makeLabel(panel, "Subtitle", "CHANGES ARE SAVED TO YOUR CHRONICLE", Enum.Font.GothamMedium, 10, COLORS.jade)
subtitle.ZIndex = 32

local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.AnchorPoint = Vector2.new(1, 0)
closeButton.Size = UDim2.fromOffset(42, 42)
closeButton.BackgroundColor3 = COLORS.warmInk
closeButton.BackgroundTransparency = 0.06
closeButton.BorderSizePixel = 0
closeButton.AutoButtonColor = false
closeButton.Font = Enum.Font.GothamBold
closeButton.Text = "X"
closeButton.TextColor3 = COLORS.bone
closeButton.TextSize = 15
closeButton.ZIndex = 34
closeButton.Parent = panel
addCorner(closeButton, 3)
local closeStroke = addStroke(closeButton, COLORS.bronze, 0.25, 1)

local headerRule = Instance.new("Frame")
headerRule.Name = "HeaderRule"
headerRule.BackgroundColor3 = COLORS.bronze
headerRule.BackgroundTransparency = 0.42
headerRule.BorderSizePixel = 0
headerRule.ZIndex = 32
headerRule.Parent = panel

local settingsList = Instance.new("ScrollingFrame")
settingsList.Name = "SettingsList"
settingsList.BackgroundTransparency = 1
settingsList.BorderSizePixel = 0
settingsList.ScrollBarImageColor3 = COLORS.bronze
settingsList.ScrollBarThickness = 3
settingsList.CanvasSize = UDim2.new()
settingsList.AutomaticCanvasSize = Enum.AutomaticSize.Y
settingsList.ScrollingDirection = Enum.ScrollingDirection.Y
settingsList.ZIndex = 32
settingsList.Parent = panel

local listPadding = Instance.new("UIPadding")
listPadding.PaddingRight = UDim.new(0, 8)
listPadding.Parent = settingsList

local listLayout = Instance.new("UIListLayout")
listLayout.Name = "ListLayout"
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0, 0)
listLayout.Parent = settingsList

local footerRule = Instance.new("Frame")
footerRule.Name = "FooterRule"
footerRule.BackgroundColor3 = COLORS.bronze
footerRule.BackgroundTransparency = 0.48
footerRule.BorderSizePixel = 0
footerRule.ZIndex = 32
footerRule.Parent = panel

local statusLabel = makeLabel(panel, "Status", "READY", Enum.Font.GothamBold, 10, COLORS.jade)
statusLabel.ZIndex = 32

local resetButton = Instance.new("TextButton")
resetButton.Name = "ResetButton"
resetButton.AnchorPoint = Vector2.new(1, 0.5)
resetButton.BackgroundColor3 = COLORS.warmInk
resetButton.BackgroundTransparency = 0.08
resetButton.BorderSizePixel = 0
resetButton.AutoButtonColor = false
resetButton.Font = Enum.Font.GothamBold
resetButton.Text = "RESTORE DEFAULTS"
resetButton.TextColor3 = COLORS.bone
resetButton.TextSize = 11
resetButton.ZIndex = 33
resetButton.Parent = panel
addCorner(resetButton, 3)
local resetStroke = addStroke(resetButton, COLORS.bronze, 0.34, 1)

local layoutObjects = {}
local layoutOrder = 0

local function createSection(text)
	layoutOrder += 1
	local section = makeLabel(settingsList, text .. "Section", text, Enum.Font.GothamBold, 10, COLORS.gold)
	section.LayoutOrder = layoutOrder
	section.Size = UDim2.new(1, 0, 0, 34)
	section.TextYAlignment = Enum.TextYAlignment.Bottom
	section.ZIndex = 33
	table.insert(layoutObjects, { object = section, kind = "Section" })
	return section
end

local function formatSliderValue(definition, value)
	if definition.format == "Scale" then
		return tostring(math.floor(value * 100 + 0.5)) .. "%"
	end
	return tostring(math.floor(value * 100 + 0.5)) .. "%"
end

local function createSettingRow(definition)
	if definition.section then
		createSection(definition.section)
	end

	layoutOrder += 1
	local row = Instance.new("Frame")
	row.Name = definition.key .. "Row"
	row.LayoutOrder = layoutOrder
	row.Size = UDim2.new(1, 0, 0, 70)
	row.BackgroundColor3 = COLORS.raisedInk
	row.BackgroundTransparency = 0.75
	row.BorderSizePixel = 0
	row.ZIndex = 32
	row.Parent = settingsList

	local divider = Instance.new("Frame")
	divider.Name = "Divider"
	divider.AnchorPoint = Vector2.new(0, 1)
	divider.Position = UDim2.new(0, 0, 1, 0)
	divider.Size = UDim2.new(1, 0, 0, 1)
	divider.BackgroundColor3 = COLORS.bronze
	divider.BackgroundTransparency = 0.68
	divider.BorderSizePixel = 0
	divider.ZIndex = 33
	divider.Parent = row

	local nameLabel = makeLabel(row, "Name", definition.label, Enum.Font.Antique, 18, COLORS.bone)
	nameLabel.ZIndex = 33
	local description = makeLabel(row, "Description", definition.description, Enum.Font.GothamMedium, 10, COLORS.muted)
	description.TextTruncate = Enum.TextTruncate.AtEnd
	description.ZIndex = 33

	local control = {
		definition = definition,
		row = row,
		nameLabel = nameLabel,
		description = description,
	}

	if definition.kind == "Slider" then
		local holder = Instance.new("Frame")
		holder.Name = "Slider"
		holder.BackgroundTransparency = 1
		holder.BorderSizePixel = 0
		holder.ZIndex = 33
		holder.Parent = row

		local track = Instance.new("TextButton")
		track.Name = "Track"
		track.AnchorPoint = Vector2.new(0, 0.5)
		track.BackgroundTransparency = 1
		track.BorderSizePixel = 0
		track.AutoButtonColor = false
		track.Text = ""
		track.ZIndex = 34
		track.Parent = holder

		local rail = Instance.new("Frame")
		rail.Name = "Rail"
		rail.AnchorPoint = Vector2.new(0, 0.5)
		rail.Position = UDim2.fromScale(0, 0.5)
		rail.Size = UDim2.new(1, 0, 0, 8)
		rail.BackgroundColor3 = Color3.fromRGB(45, 42, 35)
		rail.BackgroundTransparency = 0.08
		rail.BorderSizePixel = 0
		rail.ZIndex = 34
		rail.Parent = track
		addCorner(rail, 4)
		addStroke(rail, COLORS.bronze, 0.5, 1)

		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.Size = UDim2.fromScale(0, 1)
		fill.BackgroundColor3 = COLORS.gold
		fill.BorderSizePixel = 0
		fill.ZIndex = 35
		fill.Parent = rail
		addCorner(fill, 4)

		local knob = Instance.new("Frame")
		knob.Name = "Knob"
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Position = UDim2.fromScale(0, 0.5)
		knob.Size = UDim2.fromOffset(16, 16)
		knob.BackgroundColor3 = COLORS.bone
		knob.BorderSizePixel = 0
		knob.ZIndex = 36
		knob.Parent = rail
		addCorner(knob, 8)
		addStroke(knob, COLORS.gold, 0.08, 1.5)

		local valueLabel = makeLabel(holder, "Value", "", Enum.Font.GothamBold, 11, COLORS.gold, Enum.TextXAlignment.Right)
		valueLabel.ZIndex = 34

		control.holder = holder
		control.track = track
		control.rail = rail
		control.fill = fill
		control.knob = knob
		control.valueLabel = valueLabel

		local function beginSliderAt(screenX, input)
			draggingSlider = { control = control, input = input }
			local width = math.max(1, track.AbsoluteSize.X)
			local alpha = math.clamp((screenX - track.AbsolutePosition.X) / width, 0, 1)
			local rawValue = definition.minimum + (definition.maximum - definition.minimum) * alpha
			settings[definition.key] = SettingsConfig.NormalizeValue(definition.key, rawValue)
			applySettings(settings, true)
		end

		track.MouseButton1Down:Connect(function(screenX)
			beginSliderAt(screenX, nil)
		end)

		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then
				beginSliderAt(input.Position.X, input)
			end
		end)
	else
		local holder = Instance.new("Frame")
		holder.Name = "Toggle"
		holder.BackgroundTransparency = 1
		holder.BorderSizePixel = 0
		holder.ZIndex = 33
		holder.Parent = row

		local toggle = Instance.new("TextButton")
		toggle.Name = "Switch"
		toggle.AnchorPoint = Vector2.new(0, 0.5)
		toggle.Size = UDim2.fromOffset(58, 28)
		toggle.BackgroundColor3 = COLORS.warmInk
		toggle.BackgroundTransparency = 0.04
		toggle.BorderSizePixel = 0
		toggle.AutoButtonColor = false
		toggle.Text = ""
		toggle.ZIndex = 34
		toggle.Parent = holder
		addCorner(toggle, 14)
		local toggleStroke = addStroke(toggle, COLORS.bronze, 0.35, 1)

		local knob = Instance.new("Frame")
		knob.Name = "Knob"
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Position = UDim2.fromOffset(15, 14)
		knob.Size = UDim2.fromOffset(20, 20)
		knob.BackgroundColor3 = COLORS.muted
		knob.BorderSizePixel = 0
		knob.ZIndex = 35
		knob.Parent = toggle
		addCorner(knob, 10)

		local valueLabel = makeLabel(holder, "Value", "OFF", Enum.Font.GothamBold, 10, COLORS.muted)
		valueLabel.ZIndex = 34

		control.holder = holder
		control.toggle = toggle
		control.toggleStroke = toggleStroke
		control.knob = knob
		control.valueLabel = valueLabel

		toggle.MouseButton1Click:Connect(function()
			settings[definition.key] = not settings[definition.key]
			applySettings(settings, false)
			savePatch({ [definition.key] = settings[definition.key] })
		end)
	end

	controls[definition.key] = control
	table.insert(layoutObjects, { object = row, kind = "Row", control = control })
	return control
end

for _, definition in ipairs(SettingsConfig.Definitions) do
	createSettingRow(definition)
end

local function updateControl(control, instant)
	local definition = control.definition
	local value = settings[definition.key]
	if definition.kind == "Slider" then
		local alpha = math.clamp((value - definition.minimum) / (definition.maximum - definition.minimum), 0, 1)
		control.valueLabel.Text = formatSliderValue(definition, value)
		if instant then
			control.fill.Size = UDim2.fromScale(alpha, 1)
			control.knob.Position = UDim2.fromScale(alpha, 0.5)
		else
			tween(control.fill, { Size = UDim2.fromScale(alpha, 1) })
			tween(control.knob, { Position = UDim2.fromScale(alpha, 0.5) })
		end
	else
		local enabled = value == true
		control.valueLabel.Text = enabled and "ON" or "OFF"
		control.valueLabel.TextColor3 = enabled and COLORS.jade or COLORS.muted
		local position = enabled and UDim2.fromOffset(43, 14) or UDim2.fromOffset(15, 14)
		local background = enabled and COLORS.jade or COLORS.warmInk
		local knobColor = enabled and COLORS.bone or COLORS.muted
		if instant then
			control.toggle.BackgroundColor3 = background
			control.knob.Position = position
			control.knob.BackgroundColor3 = knobColor
			control.toggleStroke.Color = enabled and COLORS.gold or COLORS.bronze
		else
			tween(control.toggle, { BackgroundColor3 = background })
			tween(control.knob, { Position = position, BackgroundColor3 = knobColor })
			tween(control.toggleStroke, { Color = enabled and COLORS.gold or COLORS.bronze })
		end
	end
end

applySettings = function(nextSettings, instant)
	settings = SettingsConfig.Sanitize(nextSettings)
	for _, definition in ipairs(SettingsConfig.Definitions) do
		player:SetAttribute(definition.attribute, settings[definition.key])
	end
	musicGroup.Volume = settings.MasterVolume * settings.MusicVolume
	effectsGroup.Volume = settings.MasterVolume * settings.EffectsVolume
	for _, control in pairs(controls) do
		updateControl(control, instant)
	end
end

savePatch = function(patch)
	saveSerial += 1
	local serial = saveSerial
	statusLabel.Text = "SAVING..."
	statusLabel.TextColor3 = COLORS.gold
	task.spawn(function()
		local ok, response = pcall(function()
			return SettingsAction:InvokeServer("Update", patch)
		end)
		if serial ~= saveSerial then return end
		if ok and type(response) == "table" and response.ok then
			applySettings(response.settings, false)
			statusLabel.Text = "SAVED"
			statusLabel.TextColor3 = COLORS.jade
		else
			statusLabel.Text = "SAVE FAILED"
			statusLabel.TextColor3 = COLORS.danger
			PlaySFX:Fire("UIError")
		end
	end)
end

local function updateDraggedSlider(screenX)
	local drag = draggingSlider
	if not drag then return end
	local control = drag.control
	local definition = control.definition
	local track = control.track
	local width = math.max(1, track.AbsoluteSize.X)
	local alpha = math.clamp((screenX - track.AbsolutePosition.X) / width, 0, 1)
	local rawValue = definition.minimum + (definition.maximum - definition.minimum) * alpha
	settings[definition.key] = SettingsConfig.NormalizeValue(definition.key, rawValue)
	applySettings(settings, true)
end

UserInputService.InputChanged:Connect(function(input)
	if not draggingSlider then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		updateDraggedSlider(UserInputService:GetMouseLocation().X)
	elseif input.UserInputType == Enum.UserInputType.Touch and input == draggingSlider.input then
		updateDraggedSlider(input.Position.X)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if not draggingSlider then return end
	local isMouseRelease = input.UserInputType == Enum.UserInputType.MouseButton1
	local isTouchRelease = input.UserInputType == Enum.UserInputType.Touch and input == draggingSlider.input
	if not isMouseRelease and not isTouchRelease then return end
	local key = draggingSlider.control.definition.key
	draggingSlider = nil
	savePatch({ [key] = settings[key] })
end)

local function applyResponsiveLayout()
	local width = math.max(1, root.AbsoluteSize.X)
	local height = math.max(1, root.AbsoluteSize.Y)
	local compact = width < 840 or height < 650
	narrowLayout = width < 620

	if compact then
		panel.Size = UDim2.new(1, -16, 1, -16)
		kicker.Visible = false
		title.Position = UDim2.fromOffset(16, 8)
		title.Size = UDim2.new(1, -76, 0, 34)
		title.TextSize = narrowLayout and 22 or 25
		subtitle.Position = UDim2.fromOffset(17, 39)
		subtitle.Size = UDim2.new(1, -78, 0, 16)
		subtitle.TextSize = narrowLayout and 8 or 9
		closeButton.Position = UDim2.new(1, -10, 0, 9)
		closeButton.Size = UDim2.fromOffset(38, 38)
		headerRule.Position = UDim2.fromOffset(14, 62)
		headerRule.Size = UDim2.new(1, -28, 0, 1)
		settingsList.Position = UDim2.fromOffset(14, 68)
		settingsList.Size = UDim2.new(1, -28, 1, -122)
		footerRule.Position = UDim2.new(0, 14, 1, -49)
		footerRule.Size = UDim2.new(1, -28, 0, 1)
		statusLabel.Position = UDim2.new(0, 16, 1, -43)
		statusLabel.Size = UDim2.new(0.45, -16, 0, 34)
		resetButton.Position = UDim2.new(1, -14, 1, -27)
		resetButton.Size = UDim2.fromOffset(narrowLayout and 148 or 170, 34)
	else
		panel.Size = UDim2.fromOffset(math.min(780, width - 48), math.min(610, height - 48))
		kicker.Visible = true
		kicker.Position = UDim2.fromOffset(24, 12)
		kicker.Size = UDim2.fromOffset(420, 18)
		title.Position = UDim2.fromOffset(24, 29)
		title.Size = UDim2.new(1, -96, 0, 42)
		title.TextSize = 31
		subtitle.Position = UDim2.fromOffset(25, 69)
		subtitle.Size = UDim2.new(1, -100, 0, 18)
		subtitle.TextSize = 10
		closeButton.Position = UDim2.new(1, -20, 0, 20)
		closeButton.Size = UDim2.fromOffset(42, 42)
		headerRule.Position = UDim2.fromOffset(24, 96)
		headerRule.Size = UDim2.new(1, -48, 0, 1)
		settingsList.Position = UDim2.fromOffset(24, 104)
		settingsList.Size = UDim2.new(1, -48, 1, -166)
		footerRule.Position = UDim2.new(0, 24, 1, -55)
		footerRule.Size = UDim2.new(1, -48, 0, 1)
		statusLabel.Position = UDim2.new(0, 25, 1, -48)
		statusLabel.Size = UDim2.new(0.5, -25, 0, 38)
		resetButton.Position = UDim2.new(1, -24, 1, -31)
		resetButton.Size = UDim2.fromOffset(184, 38)
	end

	for _, entry in ipairs(layoutObjects) do
		if entry.kind == "Section" then
			entry.object.Size = UDim2.new(1, 0, 0, narrowLayout and 30 or 34)
		else
			local control = entry.control
			local row = control.row
			if narrowLayout then
				row.Size = UDim2.new(1, 0, 0, 98)
				control.nameLabel.Position = UDim2.fromOffset(12, 7)
				control.nameLabel.Size = UDim2.new(1, -24, 0, 25)
				control.nameLabel.TextSize = 16
				control.description.Position = UDim2.fromOffset(12, 31)
				control.description.Size = UDim2.new(1, -24, 0, 18)
				control.description.TextSize = 9
				control.holder.AnchorPoint = Vector2.zero
				control.holder.Position = UDim2.fromOffset(12, 55)
				control.holder.Size = control.definition.kind == "Slider"
					and UDim2.new(1, -24, 0, 34)
					or UDim2.fromOffset(130, 34)
			else
				row.Size = UDim2.new(1, 0, 0, 70)
				control.nameLabel.Position = UDim2.fromOffset(16, 7)
				control.nameLabel.Size = UDim2.new(0.5, -20, 0, 28)
				control.nameLabel.TextSize = 18
				control.description.Position = UDim2.fromOffset(16, 34)
				control.description.Size = UDim2.new(0.56, -20, 0, 19)
				control.description.TextSize = 10
				control.holder.AnchorPoint = Vector2.new(1, 0.5)
				control.holder.Position = UDim2.new(1, -16, 0.5, 0)
				control.holder.Size = control.definition.kind == "Slider"
					and UDim2.fromOffset(compact and 250 or 300, 36)
					or UDim2.fromOffset(126, 36)
			end

			if control.definition.kind == "Slider" then
				control.track.Position = UDim2.new(0, 0, 0.5, 0)
				control.track.Size = UDim2.new(1, -66, 0, 34)
				control.valueLabel.Position = UDim2.new(1, -58, 0, 0)
				control.valueLabel.Size = UDim2.fromOffset(58, 36)
			else
				control.toggle.Position = UDim2.new(0, 0, 0.5, 0)
				control.valueLabel.Position = UDim2.fromOffset(68, 0)
				control.valueLabel.Size = UDim2.fromOffset(52, 36)
			end
		end
	end
end

local function setOpen(open)
	closeSerial += 1
	local serial = closeSerial
	if open then
		root.Visible = true
		root.BackgroundTransparency = 1
		panelScale.Scale = 0.95
		panel.Position = UDim2.fromScale(0.5, 0.53)
		panelStroke.Transparency = 1
		applyResponsiveLayout()
		panel.Position = UDim2.fromScale(0.5, 0.53)
		tween(root, { BackgroundTransparency = 0.24 })
		tween(panelScale, { Scale = 1 })
		tween(panel, { Position = UDim2.fromScale(0.5, 0.5) })
		tween(panelStroke, { Transparency = 0.18 })
	else
		draggingSlider = nil
		tween(root, { BackgroundTransparency = 1 })
		tween(panelScale, { Scale = 0.96 })
		tween(panel, { Position = UDim2.fromScale(0.5, 0.53) })
		task.delay(0.34, function()
			if closeSerial == serial then
				root.Visible = false
			end
		end)
	end
end

closeButton.MouseEnter:Connect(function()
	tween(closeButton, { BackgroundColor3 = COLORS.cinnabar })
	tween(closeStroke, { Color = COLORS.gold, Transparency = 0.08 })
end)

closeButton.MouseLeave:Connect(function()
	tween(closeButton, { BackgroundColor3 = COLORS.warmInk })
	tween(closeStroke, { Color = COLORS.bronze, Transparency = 0.25 })
end)

closeButton.MouseButton1Click:Connect(function()
	setOpen(false)
end)

resetButton.MouseEnter:Connect(function()
	tween(resetButton, { BackgroundColor3 = COLORS.cinnabar })
	tween(resetStroke, { Color = COLORS.gold, Transparency = 0.08 })
end)

resetButton.MouseLeave:Connect(function()
	tween(resetButton, { BackgroundColor3 = COLORS.warmInk })
	tween(resetStroke, { Color = COLORS.bronze, Transparency = 0.34 })
end)

resetButton.MouseButton1Click:Connect(function()
	local defaults = SettingsConfig.Default()
	applySettings(defaults, false)
	savePatch(defaults)
end)

OpenSettings.Event:Connect(function()
	setOpen(true)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or not root.Visible then return end
	if input.KeyCode == Enum.KeyCode.Escape then
		setOpen(false)
	end
end)

root:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyResponsiveLayout)

applySettings(settings, true)
applyResponsiveLayout()

task.spawn(function()
	local deadline = os.clock() + 10
	while player:GetAttribute("PlayerDataLoaded") ~= true and os.clock() < deadline do
		task.wait(0.1)
	end
	local ok, response = pcall(function()
		return SettingsAction:InvokeServer("Get")
	end)
	if ok and type(response) == "table" and response.ok then
		applySettings(response.settings, true)
		statusLabel.Text = "READY"
		statusLabel.TextColor3 = COLORS.jade
	else
		statusLabel.Text = "SESSION SETTINGS"
		statusLabel.TextColor3 = COLORS.muted
	end
end)
