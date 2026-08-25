local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local COLORS = {
	ink = Color3.fromRGB(12, 12, 10),
	raised = Color3.fromRGB(25, 23, 19),
	bronze = Color3.fromRGB(151, 105, 50),
	gold = Color3.fromRGB(230, 188, 103),
	ivory = Color3.fromRGB(238, 226, 203),
	muted = Color3.fromRGB(151, 137, 113),
	jade = Color3.fromRGB(87, 174, 124),
	red = Color3.fromRGB(176, 63, 50),
}

local oldGui = playerGui:FindFirstChild("WorldChronicleGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "WorldChronicleGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 26
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local scrim = Instance.new("Frame")
scrim.Name = "Scrim"
scrim.Size = UDim2.fromScale(1, 1)
scrim.BackgroundColor3 = COLORS.ink
scrim.BackgroundTransparency = 1
scrim.BorderSizePixel = 0
scrim.Active = true
scrim.Visible = false
scrim.Parent = gui

local content = Instance.new("CanvasGroup")
content.Name = "Chronicle"
content.AnchorPoint = Vector2.new(0.5, 0.5)
content.Position = UDim2.new(0.5, 0, 0.5, 24)
content.Size = UDim2.fromOffset(820, 470)
content.BackgroundTransparency = 1
content.GroupTransparency = 1
content.Parent = scrim

local eyebrow = Instance.new("TextLabel")
eyebrow.Name = "Eyebrow"
eyebrow.BackgroundTransparency = 1
eyebrow.Position = UDim2.fromOffset(0, 0)
eyebrow.Size = UDim2.new(1, -56, 0, 20)
eyebrow.Font = Enum.Font.GothamBold
eyebrow.Text = "THRESHOLDS DISCOVERED"
eyebrow.TextColor3 = COLORS.bronze
eyebrow.TextSize = 10
eyebrow.TextXAlignment = Enum.TextXAlignment.Left
eyebrow.Parent = content

local title = Instance.new("TextLabel")
title.Name = "Title"
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(0, 20)
title.Size = UDim2.new(1, -56, 0, 42)
title.Font = Enum.Font.Antique
title.Text = "WORLD CHRONICLE"
title.TextColor3 = COLORS.ivory
title.TextSize = 34
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = content

local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.AnchorPoint = Vector2.new(1, 0)
closeButton.Position = UDim2.new(1, 0, 0, 8)
closeButton.Size = UDim2.fromOffset(38, 38)
closeButton.BackgroundColor3 = COLORS.raised
closeButton.BackgroundTransparency = 0.05
closeButton.BorderSizePixel = 0
closeButton.AutoButtonColor = false
closeButton.Font = Enum.Font.GothamBold
closeButton.Text = "X"
closeButton.TextColor3 = COLORS.ivory
closeButton.TextSize = 15
closeButton.Parent = content

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 3)
closeCorner.Parent = closeButton
local closeStroke = Instance.new("UIStroke")
closeStroke.Color = COLORS.bronze
closeStroke.Transparency = 0.45
closeStroke.Parent = closeButton

local rule = Instance.new("Frame")
rule.Name = "Rule"
rule.Position = UDim2.fromOffset(0, 74)
rule.Size = UDim2.new(1, 0, 0, 1)
rule.BackgroundColor3 = COLORS.bronze
rule.BackgroundTransparency = 0.42
rule.BorderSizePixel = 0
rule.Parent = content

local worldList = Instance.new("Frame")
worldList.Name = "WorldList"
worldList.Position = UDim2.fromOffset(0, 96)
worldList.Size = UDim2.new(1, 0, 0, 286)
worldList.BackgroundTransparency = 1
worldList.Parent = content

local listLayout = Instance.new("UIListLayout")
listLayout.FillDirection = Enum.FillDirection.Horizontal
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
listLayout.Padding = UDim.new(0, 16)
listLayout.Parent = worldList

local function makeWorldCard(order, numeral, name, status, details, accent, muted)
	local card = Instance.new("Frame")
	card.Name = "World" .. numeral
	card.LayoutOrder = order
	card.Size = UDim2.new(0.5, -8, 1, 0)
	card.BackgroundColor3 = muted and Color3.fromRGB(18, 18, 16) or COLORS.raised
	card.BackgroundTransparency = muted and 0.2 or 0.04
	card.BorderSizePixel = 0
	card.Parent = worldList

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Color = accent
	stroke.Transparency = muted and 0.72 or 0.24
	stroke.Thickness = muted and 1 or 1.3
	stroke.Parent = card

	local edge = Instance.new("Frame")
	edge.Name = "Accent"
	edge.Size = UDim2.new(0, 4, 1, 0)
	edge.BackgroundColor3 = accent
	edge.BackgroundTransparency = muted and 0.55 or 0
	edge.BorderSizePixel = 0
	edge.Parent = card

	local number = Instance.new("TextLabel")
	number.Name = "Numeral"
	number.BackgroundTransparency = 1
	number.Position = UDim2.fromOffset(22, 16)
	number.Size = UDim2.fromOffset(42, 42)
	number.Font = Enum.Font.Antique
	number.Text = numeral
	number.TextColor3 = accent
	number.TextSize = 33
	number.TextXAlignment = Enum.TextXAlignment.Left
	number.Parent = card

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Name = "Status"
	statusLabel.AnchorPoint = Vector2.new(1, 0)
	statusLabel.Position = UDim2.new(1, -18, 0, 20)
	statusLabel.Size = UDim2.fromOffset(100, 22)
	statusLabel.BackgroundColor3 = muted and COLORS.ink or Color3.fromRGB(36, 53, 42)
	statusLabel.BackgroundTransparency = 0.12
	statusLabel.BorderSizePixel = 0
	statusLabel.Font = Enum.Font.GothamBold
	statusLabel.Text = status
	statusLabel.TextColor3 = muted and COLORS.muted or COLORS.jade
	statusLabel.TextSize = 9
	statusLabel.Parent = card
	local statusCorner = Instance.new("UICorner")
	statusCorner.CornerRadius = UDim.new(0, 2)
	statusCorner.Parent = statusLabel

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "Name"
	nameLabel.BackgroundTransparency = 1
	nameLabel.Position = UDim2.fromOffset(22, 70)
	nameLabel.Size = UDim2.new(1, -44, 0, 58)
	nameLabel.Font = Enum.Font.Antique
	nameLabel.Text = name
	nameLabel.TextColor3 = muted and COLORS.muted or COLORS.ivory
	nameLabel.TextSize = 23
	nameLabel.TextWrapped = true
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.TextYAlignment = Enum.TextYAlignment.Top
	nameLabel.Parent = card

	local cardRule = Instance.new("Frame")
	cardRule.Position = UDim2.fromOffset(22, 136)
	cardRule.Size = UDim2.new(1, -44, 0, 1)
	cardRule.BackgroundColor3 = accent
	cardRule.BackgroundTransparency = 0.62
	cardRule.BorderSizePixel = 0
	cardRule.Parent = card

	local detailLabel = Instance.new("TextLabel")
	detailLabel.Name = "Details"
	detailLabel.BackgroundTransparency = 1
	detailLabel.Position = UDim2.fromOffset(22, 151)
	detailLabel.Size = UDim2.new(1, -44, 1, -166)
	detailLabel.Font = Enum.Font.GothamMedium
	detailLabel.Text = details
	detailLabel.TextColor3 = muted and Color3.fromRGB(108, 102, 91) or COLORS.muted
	detailLabel.TextSize = 11
	detailLabel.TextWrapped = true
	detailLabel.TextXAlignment = Enum.TextXAlignment.Left
	detailLabel.TextYAlignment = Enum.TextYAlignment.Top
	detailLabel.Parent = card

	return card
end

makeWorldCard(
	1,
	"I",
	"THE FRACTURED GROVE",
	"CURRENT WORLD",
	"WORLDLING CAMPS  /  RANDOM ITEM DROPS\nLUCK  /  +1 PER NPC DEFEAT\nGUARDIAN  /  GROVE WARDEN\nTHRESHOLD  /  WORLD II",
	COLORS.gold,
	false
)

makeWorldCard(
	2,
	"II",
	"UNCHARTED THRESHOLD",
	"SEALED",
	"BIOME  /  UNKNOWN\nLOOT POOL  /  UNDISCOVERED\nGUARDIAN  /  UNKNOWN",
	COLORS.jade,
	true
)

local footer = Instance.new("TextLabel")
footer.Name = "Footer"
footer.Position = UDim2.new(0, 0, 1, -54)
footer.Size = UDim2.new(1, 0, 0, 42)
footer.BackgroundColor3 = COLORS.ink
footer.BackgroundTransparency = 0.22
footer.BorderSizePixel = 0
footer.Font = Enum.Font.GothamBold
footer.Text = "WORLDLING ITEM DROPS ARE RANDOM  |  EVERY NPC KILL GRANTS +1 LUCK"
footer.TextColor3 = COLORS.gold
footer.TextSize = 10
footer.Parent = content
local footerCorner = Instance.new("UICorner")
footerCorner.CornerRadius = UDim.new(0, 3)
footerCorner.Parent = footer

local isOpen = false
local transitionSerial = 0

local function applyResponsiveLayout()
	local camera = Workspace.CurrentCamera
	if not camera then return end
	local viewport = camera.ViewportSize
	if viewport.X < 760 or viewport.Y < 560 then
		content.Size = UDim2.new(1, -24, 1, -70)
		title.TextSize = 25
		worldList.Position = UDim2.fromOffset(0, 82)
		worldList.Size = UDim2.new(1, 0, 1, -152)
		listLayout.FillDirection = Enum.FillDirection.Vertical
		listLayout.Padding = UDim.new(0, 10)
		for _, card in ipairs(worldList:GetChildren()) do
			if card:IsA("Frame") then
				card.Size = UDim2.new(1, 0, 0.5, -5)
				local nameLabel = card:FindFirstChild("Name")
				local details = card:FindFirstChild("Details")
				if nameLabel then nameLabel.TextSize = 17 end
				if details then details.TextSize = 9 end
			end
		end
		footer.TextSize = 8
	else
		content.Size = UDim2.fromOffset(820, 470)
		title.TextSize = 34
		worldList.Position = UDim2.fromOffset(0, 96)
		worldList.Size = UDim2.new(1, 0, 0, 286)
		listLayout.FillDirection = Enum.FillDirection.Horizontal
		listLayout.Padding = UDim.new(0, 16)
		for _, card in ipairs(worldList:GetChildren()) do
			if card:IsA("Frame") then
				card.Size = UDim2.new(0.5, -8, 1, 0)
				local nameLabel = card:FindFirstChild("Name")
				local details = card:FindFirstChild("Details")
				if nameLabel then nameLabel.TextSize = 23 end
				if details then details.TextSize = 11 end
			end
		end
		footer.TextSize = 10
	end
end

local function setOpen(open)
	if isOpen == open then return end
	isOpen = open
	transitionSerial += 1
	local serial = transitionSerial
	if open then
		scrim.Visible = true
		scrim.BackgroundTransparency = 1
		content.GroupTransparency = 1
		content.Position = UDim2.new(0.5, 0, 0.5, 24)
		TweenService:Create(scrim, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.2,
		}):Play()
		TweenService:Create(content, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			GroupTransparency = 0,
			Position = UDim2.fromScale(0.5, 0.5),
		}):Play()
	else
		TweenService:Create(scrim, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
		}):Play()
		local tween = TweenService:Create(content, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			GroupTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 18),
		})
		tween:Play()
		tween.Completed:Connect(function()
			if transitionSerial == serial and not isOpen then
				scrim.Visible = false
			end
		end)
	end
end

closeButton.MouseButton1Click:Connect(function()
	setOpen(false)
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Name == "WorldChroniclePrompt" then
		setOpen(true)
	end
end)

UserInputService.InputBegan:Connect(function(input)
	if isOpen and input.KeyCode == Enum.KeyCode.Escape then
		setOpen(false)
	end
end)

local camera = Workspace.CurrentCamera
if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsiveLayout)
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(applyResponsiveLayout)

applyResponsiveLayout()
