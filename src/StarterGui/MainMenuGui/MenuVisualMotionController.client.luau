local TweenService = game:GetService("TweenService")

local gui = script.Parent
local root = gui:WaitForChild("Root")
local titleBlock = root:WaitForChild("TitleBlock")
local menuPanel = root:WaitForChild("MenuPanel")
local menuFrames = root:WaitForChild("MenuFrames")
local emberLayer = root:WaitForChild("EmberLayer")
local aestheticLayer = root:WaitForChild("AestheticLayer")
local buttonList = menuPanel:WaitForChild("ButtonList")
local buttonLayout = buttonList:WaitForChild("UIListLayout")

-- Capture the authored desktop layout once so resizing the Studio viewport
-- can move cleanly between compact and full compositions.
local function captureGuiLayout(object)
	local snapshot = {
		Position = object.Position,
		Size = object.Size,
		AnchorPoint = object.AnchorPoint,
	}
	if object:IsA("TextLabel") or object:IsA("TextButton") then
		snapshot.TextSize = object.TextSize
	end
	return snapshot
end

local function restoreGuiLayout(object, snapshot)
	object.Position = snapshot.Position
	object.Size = snapshot.Size
	object.AnchorPoint = snapshot.AnchorPoint
	if snapshot.TextSize then
		object.TextSize = snapshot.TextSize
	end
end

local titleDefaults = {}
for _, child in ipairs(titleBlock:GetChildren()) do
	if child:IsA("GuiObject") then
		titleDefaults[child] = captureGuiLayout(child)
	end
end

local buttonListDefaults = {
	Position = buttonList.Position,
	Size = buttonList.Size,
	Padding = buttonLayout.Padding,
}

local buttonDefaults = {}
for _, button in ipairs(buttonList:GetChildren()) do
	if button:IsA("GuiButton") then
		local snapshot = {
			Layout = captureGuiLayout(button),
			Children = {},
		}
		for _, child in ipairs(button:GetChildren()) do
			if child:IsA("GuiObject") then
				snapshot.Children[child] = captureGuiLayout(child)
			end
		end
		buttonDefaults[button] = snapshot
	end
end

local menuFrameDefaults = {}
for _, frame in ipairs(menuFrames:GetChildren()) do
	if frame:IsA("Frame") then
		local constraint = frame:FindFirstChildOfClass("UISizeConstraint")
		menuFrameDefaults[frame] = {
			Layout = captureGuiLayout(frame),
			Constraint = constraint,
			MinSize = constraint and constraint.MinSize,
			MaxSize = constraint and constraint.MaxSize,
		}
	end
end

local function restoreDesktopDetails()
	for object, snapshot in pairs(titleDefaults) do
		if object.Parent then
			restoreGuiLayout(object, snapshot)
		end
	end

	buttonList.Position = buttonListDefaults.Position
	buttonList.Size = buttonListDefaults.Size
	buttonLayout.Padding = buttonListDefaults.Padding

	for button, snapshot in pairs(buttonDefaults) do
		if button.Parent then
			restoreGuiLayout(button, snapshot.Layout)
			for child, childSnapshot in pairs(snapshot.Children) do
				if child.Parent then
					restoreGuiLayout(child, childSnapshot)
				end
			end
		end
	end

	for frame, snapshot in pairs(menuFrameDefaults) do
		if frame.Parent then
			restoreGuiLayout(frame, snapshot.Layout)
			if snapshot.Constraint then
				snapshot.Constraint.MinSize = snapshot.MinSize
				snapshot.Constraint.MaxSize = snapshot.MaxSize
			end
		end
	end
end

local function applyResponsiveLayout()
	local width = root.AbsoluteSize.X
	local height = root.AbsoluteSize.Y
	local compact = width < 760 or height < 520

	if compact then
		local narrowPortrait = width < 520
		local titleSize = narrowPortrait and 26 or 38

		titleBlock.Position = UDim2.new(0.06, 0, 0.055, 0)
		titleBlock.Size = UDim2.new(0.88, 0, 0, 106)

		local eyebrow = titleBlock:FindFirstChild("Eyebrow")
		local title = titleBlock:FindFirstChild("Title")
		local titleShadow = titleBlock:FindFirstChild("TitleShadow")
		local subtitle = titleBlock:FindFirstChild("Subtitle")
		local goldRule = titleBlock:FindFirstChild("GoldRule")
		local seal = titleBlock:FindFirstChild("CinnabarSeal")

		if eyebrow then
			eyebrow.Position = UDim2.fromOffset(0, 0)
			eyebrow.Size = UDim2.new(1, -70, 0, 16)
			eyebrow.TextSize = narrowPortrait and 8 or 10
		end
		if title then
			title.Position = UDim2.fromOffset(0, 16)
			title.Size = UDim2.new(1, -70, 0, 45)
			title.TextSize = titleSize
		end
		if titleShadow then
			titleShadow.Position = UDim2.fromOffset(3, 19)
			titleShadow.Size = UDim2.new(1, -70, 0, 45)
			titleShadow.TextSize = titleSize
		end
		if subtitle then
			subtitle.Position = UDim2.fromOffset(0, 62)
			subtitle.Size = UDim2.new(1, -70, 0, 18)
			subtitle.TextSize = narrowPortrait and 9 or 11
		end
		if goldRule then
			goldRule.Position = UDim2.fromOffset(0, 88)
			goldRule.Size = UDim2.new(0.56, 0, 0, 2)
		end
		if seal then
			seal.AnchorPoint = Vector2.new(1, 0)
			seal.Position = UDim2.new(1, 0, 0, 2)
			seal.Size = UDim2.fromOffset(46, 46)
		end

		menuPanel.AnchorPoint = Vector2.new(0, 0)
		menuPanel.Position = UDim2.new(0.06, 0, 0.34, 0)
		menuPanel.Size = UDim2.new(0.88, 0, 0, 220)

		buttonList.Position = UDim2.fromOffset(12, 12)
		buttonList.Size = UDim2.new(1, -24, 1, -24)
		buttonLayout.Padding = UDim.new(0, 4)

		for button in pairs(buttonDefaults) do
			if button.Parent then
				button.Size = UDim2.new(1, 0, 0, 44)
				local nameLabel = button:FindFirstChild("NameLabel")
				local detailLabel = button:FindFirstChild("DetailLabel")
				local runeLabel = button:FindFirstChild("RuneLabel")
				if nameLabel then
					nameLabel.Position = UDim2.fromOffset(42, 3)
					nameLabel.Size = UDim2.new(1, -96, 0, 20)
					nameLabel.TextSize = 17
				end
				if detailLabel then
					detailLabel.Position = UDim2.fromOffset(42, 23)
					detailLabel.Size = UDim2.new(1, -96, 0, 14)
					detailLabel.TextSize = narrowPortrait and 8 or 9
				end
				if runeLabel then
					runeLabel.Position = UDim2.new(1, -48, 0, 0)
					runeLabel.Size = UDim2.new(0, 36, 1, 0)
					runeLabel.TextSize = 12
				end
			end
		end

		for frame, snapshot in pairs(menuFrameDefaults) do
			if frame.Parent then
				frame.AnchorPoint = Vector2.new(0.5, 0.5)
				frame.Position = UDim2.new(0.5, 0, 0.53, 0)
				frame.Size = UDim2.new(0.88, 0, 0, 214)
				if snapshot.Constraint then
					snapshot.Constraint.MinSize = Vector2.new(280, 180)
					snapshot.Constraint.MaxSize = Vector2.new(620, 260)
				end
			end
		end
	else
		restoreDesktopDetails()

		titleBlock.Position = UDim2.new(0.055, 0, 0.075, 0)
		titleBlock.Size = UDim2.new(0.54, 0, 0, 214)

		menuPanel.AnchorPoint = Vector2.new(0, 0.5)
		menuPanel.Position = UDim2.new(0.055, 0, 0.62, 0)
		menuPanel.Size = UDim2.new(0, 390, 0, 322)

		for frame in pairs(menuFrameDefaults) do
			if frame.Parent then
				frame.AnchorPoint = Vector2.new(0.5, 0.5)
				frame.Position = UDim2.new(0.73, 0, 0.56, 0)
				frame.Size = UDim2.new(0.32, 0, 0.48, 0)
			end
		end
	end
end

root:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyResponsiveLayout)
task.defer(applyResponsiveLayout)

local function animateEmber(ember, index)
	task.spawn(function()
		local random = Random.new(7100 + index * 97)
		while ember.Parent do
			if not gui.Enabled then
				task.wait(0.5)
			else
				local x = random:NextNumber(0.05, 0.96)
				local startY = random:NextNumber(0.78, 1.02)
				local rise = random:NextNumber(0.08, 0.22)
				ember.Position = UDim2.fromScale(x, startY)
				ember.BackgroundTransparency = random:NextNumber(0.42, 0.72)
				ember.Rotation = random:NextNumber(-18, 18)
				local tween = TweenService:Create(
					ember,
					TweenInfo.new(random:NextNumber(6.5, 11), Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{
						Position = UDim2.fromScale(x + random:NextNumber(-0.035, 0.035), startY - rise),
						BackgroundTransparency = 1,
						Rotation = ember.Rotation + random:NextNumber(-22, 22),
					}
				)
				tween:Play()
				tween.Completed:Wait()
				task.wait(random:NextNumber(0.2, 1.6))
			end
		end
	end)
end

for index, ember in ipairs(emberLayer:GetChildren()) do
	if ember:IsA("Frame") then
		animateEmber(ember, index)
	end
end

local function driftBand(name, offset, duration)
	local band = aestheticLayer:FindFirstChild(name, true)
	if not band then return end
	local original = band.Position
	task.spawn(function()
		while band.Parent do
			if gui.Enabled then
				local forward = TweenService:Create(
					band,
					TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ Position = original + offset }
				)
				forward:Play()
				forward.Completed:Wait()
				local backward = TweenService:Create(
					band,
					TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ Position = original }
				)
				backward:Play()
				backward.Completed:Wait()
			else
				task.wait(0.5)
			end
		end
	end)
end

driftBand("DriftBand1", UDim2.fromOffset(18, -5), 12)
driftBand("DriftBand2", UDim2.fromOffset(-14, 7), 15)
