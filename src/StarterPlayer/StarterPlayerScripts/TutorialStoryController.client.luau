local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local LootDropped = remotes:WaitForChild("LootDropped")
local WorldInteraction = remotes:WaitForChild("WorldInteraction")
local WorldProgressUpdated = remotes:WaitForChild("WorldProgressUpdated")

local COLORS = {
	ink = Color3.fromRGB(11, 12, 11),
	gold = Color3.fromRGB(224, 180, 91),
	ivory = Color3.fromRGB(250, 247, 238),
	muted = Color3.fromRGB(207, 203, 192),
	jade = Color3.fromRGB(86, 166, 123),
}

local RARITY_COLORS = {
	Common = Color3.fromRGB(174, 170, 157),
	Uncommon = Color3.fromRGB(91, 178, 120),
	Rare = Color3.fromRGB(74, 165, 199),
	Epic = Color3.fromRGB(167, 91, 194),
	Legendary = Color3.fromRGB(224, 151, 55),
	Mythic = Color3.fromRGB(208, 64, 65),
	Secret = Color3.fromRGB(238, 215, 145),
}

local oldGui = playerGui:FindFirstChild("TutorialStoryGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "TutorialStoryGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 76
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "ChroniclePanel"
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.BackgroundColor3 = COLORS.ink
panel.BackgroundTransparency = 1
panel.BorderSizePixel = 0
panel.ClipsDescendants = true
panel.Visible = false
panel.Parent = gui

local opacity = Instance.new("NumberValue")
opacity.Name = "DialogueOpacity"
opacity.Value = 1
opacity.Parent = panel

local subtitleFade = Instance.new("Frame")
subtitleFade.Name = "SubtitleFade"
subtitleFade.Size = UDim2.fromScale(1, 1)
subtitleFade.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
subtitleFade.BorderSizePixel = 0
subtitleFade.Active = false
subtitleFade.ZIndex = 0
subtitleFade.Parent = panel

local fadeGradient = Instance.new("UIGradient")
fadeGradient.Rotation = 90
fadeGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.2, 0.55),
	NumberSequenceKeypoint.new(0.4, 0.32),
	NumberSequenceKeypoint.new(0.68, 0.32),
	NumberSequenceKeypoint.new(1, 1),
})
fadeGradient.Parent = subtitleFade

local function makeLabel(name, position, size, font, textSize, color)
	local object = Instance.new("TextLabel")
	object.Name = name
	object.BackgroundTransparency = 1
	object.Position = position
	object.Size = size
	object.BorderSizePixel = 0
	object.Font = font
	object.Text = ""
	object.TextColor3 = color
	object.TextStrokeColor3 = COLORS.ink
	object.TextStrokeTransparency = 0.78
	object.TextSize = textSize
	object.TextXAlignment = Enum.TextXAlignment.Left
	object.TextYAlignment = Enum.TextYAlignment.Center
	object.ZIndex = 2
	object.Parent = panel
	return object
end

local speakerLabel = makeLabel(
	"Speaker",
	UDim2.fromOffset(22, 7),
	UDim2.new(0.5, -22, 0, 18),
	Enum.Font.GothamBold,
	12,
	COLORS.jade
)

local categoryLabel = makeLabel(
	"Category",
	UDim2.new(0.5, 0, 0, 7),
	UDim2.new(0.5, -28, 0, 18),
	Enum.Font.GothamBold,
	11,
	COLORS.gold
)
categoryLabel.TextXAlignment = Enum.TextXAlignment.Right
speakerLabel.TextTruncate = Enum.TextTruncate.AtEnd
categoryLabel.TextTruncate = Enum.TextTruncate.AtEnd

local titleLabel = makeLabel(
	"Title",
	UDim2.fromOffset(22, 38),
	UDim2.new(1, -44, 0, 29),
	Enum.Font.Antique,
	22,
	COLORS.ivory
)
titleLabel.TextWrapped = true
titleLabel.TextXAlignment = Enum.TextXAlignment.Center
titleLabel.TextStrokeTransparency = 1

local bodyLabel = makeLabel(
	"Story",
	UDim2.fromOffset(22, 70),
	UDim2.new(1, -44, 0, 61),
	Enum.Font.GothamMedium,
	20,
	COLORS.ivory
)
bodyLabel.TextWrapped = true
bodyLabel.TextXAlignment = Enum.TextXAlignment.Center
bodyLabel.TextYAlignment = Enum.TextYAlignment.Top
bodyLabel.LineHeight = 1.12
bodyLabel.TextStrokeTransparency = 1

local function addTextShadow(label)
	local shadow = label:Clone()
	shadow.Name = label.Name .. "Shadow"
	shadow.TextColor3 = Color3.fromRGB(0, 0, 0)
	shadow.TextTransparency = 0.25
	shadow.TextStrokeTransparency = 0.85
	shadow.ZIndex = 1
	shadow:SetAttribute("IWKeepTextSize", true)
	shadow.Parent = panel
	local function syncPosition()
		shadow.Position = label.Position + UDim2.fromOffset(1, 2)
	end
	syncPosition()
	label:GetPropertyChangedSignal("Position"):Connect(syncPosition)
	for _, property in { "Text", "Size", "TextSize", "MaxVisibleGraphemes" } do
		label:GetPropertyChangedSignal(property):Connect(function()
			shadow[property] = label[property]
		end)
	end
end

addTextShadow(titleLabel)
addTextShadow(bodyLabel)

local continueButton = Instance.new("TextButton")
continueButton.Name = "ContinueButton"
continueButton.AnchorPoint = Vector2.new(1, 1)
continueButton.Position = UDim2.new(1, -19, 1, -11)
continueButton.Size = UDim2.fromOffset(116, 27)
continueButton.BackgroundTransparency = 1
continueButton.BorderSizePixel = 0
continueButton.AutoButtonColor = false
continueButton.Font = Enum.Font.GothamBold
continueButton.Text = "CONTINUE  >"
continueButton.TextColor3 = COLORS.ivory
continueButton.TextStrokeColor3 = COLORS.ink
continueButton.TextStrokeTransparency = 0.78
continueButton.TextSize = 12
continueButton.ZIndex = 2
continueButton.Parent = panel

local dismissButton = Instance.new("TextButton")
dismissButton.Name = "DismissButton"
dismissButton.AnchorPoint = Vector2.new(0, 1)
dismissButton.Position = UDim2.new(0, 22, 1, -11)
dismissButton.Size = UDim2.fromOffset(72, 27)
dismissButton.BackgroundTransparency = 1
dismissButton.BorderSizePixel = 0
dismissButton.AutoButtonColor = false
dismissButton.Font = Enum.Font.GothamBold
dismissButton.Text = "DISMISS"
dismissButton.TextColor3 = COLORS.muted
dismissButton.TextStrokeColor3 = COLORS.ink
dismissButton.TextStrokeTransparency = 0.78
dismissButton.TextSize = 11
dismissButton.ZIndex = 2
dismissButton.TextXAlignment = Enum.TextXAlignment.Left
dismissButton.Parent = panel

local pageLabel = makeLabel(
	"Page",
	UDim2.new(0.5, -45, 1, -38),
	UDim2.fromOffset(90, 24),
	Enum.Font.GothamBold,
	11,
	COLORS.gold
)
pageLabel.TextXAlignment = Enum.TextXAlignment.Center

-- Fade native text directly; CanvasGroup can downsample lettering on lower graphics settings.
local textOpacity = {}
for _, object in panel:GetChildren() do
	if object:IsA("TextLabel") or object:IsA("TextButton") then
		textOpacity[object] = { text = object.TextTransparency, stroke = object.TextStrokeTransparency }
	end
end
local function applyOpacity()
	local amount = opacity.Value
	subtitleFade.BackgroundTransparency = amount
	for object, base in pairs(textOpacity) do
		object.TextTransparency = base.text + (1 - base.text) * amount
		object.TextStrokeTransparency = base.stroke + (1 - base.stroke) * amount
	end
end
opacity.Changed:Connect(applyOpacity)
applyOpacity()

local shownPosition = UDim2.new(0.5, 0, 1, -108)
local hiddenPosition = UDim2.new(0.5, 0, 1, -76)
local queue = {}
local shownEntries = {}
local activeEntry = nil
local activeLine = 1
local activeSerial = 0
local typing = false
local revealRequested = false
local closing = false
local tryPresent
local advanceCurrent

local function applyResponsiveLayout()
	local camera = Workspace.CurrentCamera
	if not camera then return end
	local viewport = camera.ViewportSize
	local width = math.max(200, math.min(700, viewport.X - 40))
	local titleBounds = TextService:GetTextSize(titleLabel.Text, titleLabel.TextSize, titleLabel.Font, Vector2.new(width, 10000))
	local storyBounds = TextService:GetTextSize(bodyLabel.Text, bodyLabel.TextSize, bodyLabel.Font, Vector2.new(width, 10000))
	local titleHeight = math.max(28, titleBounds.Y + 4)
	local storyHeight = math.max(52, math.ceil(storyBounds.Y * bodyLabel.LineHeight) + 4)
	local storyY = 40 + titleHeight + 10
	local bottomInset = viewport.Y < 500 and 72 or 96
	panel.Size = UDim2.new(1, 0, 0, storyY + storyHeight + 62)
	shownPosition = UDim2.new(0.5, 0, 1, -bottomInset)
	hiddenPosition = UDim2.new(0.5, 0, 1, -bottomInset + 24)
	speakerLabel.Position = UDim2.new(0.5, -width / 2, 0, 18)
	speakerLabel.Size = UDim2.fromOffset(width / 2 - 8, 18)
	categoryLabel.Position = UDim2.new(0.5, 8, 0, 18)
	categoryLabel.Size = UDim2.fromOffset(width / 2 - 8, 18)
	titleLabel.Position = UDim2.new(0.5, -width / 2, 0, 40)
	titleLabel.Size = UDim2.fromOffset(width, titleHeight)
	bodyLabel.Position = UDim2.new(0.5, -width / 2, 0, storyY)
	bodyLabel.Size = UDim2.fromOffset(width, storyHeight)
	continueButton.Position = UDim2.new(0.5, width / 2, 1, -18)
	continueButton.Size = UDim2.fromOffset(116, 40)
	dismissButton.Position = UDim2.new(0.5, -width / 2, 1, -18)
	dismissButton.Size = UDim2.fromOffset(78, 40)
	pageLabel.Position = UDim2.new(0.5, -28, 1, -50)
	pageLabel.Size = UDim2.fromOffset(56, 24)
	panel.Position = panel.Visible and shownPosition or hiddenPosition
end

bodyLabel:GetPropertyChangedSignal("Text"):Connect(applyResponsiveLayout)
titleLabel:GetPropertyChangedSignal("Text"):Connect(applyResponsiveLayout)
bodyLabel:GetPropertyChangedSignal("TextSize"):Connect(applyResponsiveLayout)
titleLabel:GetPropertyChangedSignal("TextSize"):Connect(applyResponsiveLayout)

local function gameplayIsVisible()
	if player:GetAttribute("IWGameplayStarted") ~= true then
		return false
	end
	if player:GetAttribute("IWTutorialCutsceneActive") == true then
		return false
	end
	local mainMenu = playerGui:FindFirstChild("MainMenuGui")
	if mainMenu and mainMenu:IsA("ScreenGui") and mainMenu.Enabled then
		return false
	end
	local combatGui = playerGui:FindFirstChild("CombatHudGui")
	return combatGui ~= nil and combatGui:IsA("ScreenGui") and combatGui.Enabled
end

local function normalizeStory(payload)
	if type(payload) ~= "table" then return nil end
	local rawStory = payload.story
	if type(rawStory) == "string" then
		rawStory = { rawStory }
	end
	if type(rawStory) ~= "table" then return nil end

	local lines = {}
	for _, line in ipairs(rawStory) do
		if type(line) == "string" and line ~= "" then
			table.insert(lines, line)
		end
	end
	if #lines == 0 then return nil end

	return {
		id = tostring(payload.id or payload.title or lines[1]),
		category = tostring(payload.category or "CHRONICLE"),
		speaker = tostring(payload.speaker or "THE CHRONICLE"),
		title = tostring(payload.title or "A MEMORY STIRS"),
		story = lines,
		rarity = type(payload.rarity) == "string" and payload.rarity or nil,
	}
end

local function typeCurrentLine(serial)
	local entry = activeEntry
	if not entry or serial ~= activeSerial then return end
	local line = entry.story[activeLine]
	bodyLabel.Text = line
	bodyLabel.MaxVisibleGraphemes = 0
	typing = true
	revealRequested = false

	local graphemeCount = utf8.len(line) or #line
	for visible = 2, graphemeCount, 2 do
		if serial ~= activeSerial or revealRequested then break end
		bodyLabel.MaxVisibleGraphemes = visible
		task.wait(0.018)
	end
	if serial ~= activeSerial then return end
	bodyLabel.MaxVisibleGraphemes = -1
	typing = false

	task.delay(7.5, function()
		if activeEntry == entry and activeSerial == serial and not typing and not closing then
			advanceCurrent()
		end
	end)
end

local function showLine()
	if not activeEntry then return end
	pageLabel.Text = #activeEntry.story > 1
		and string.format("%02d / %02d", activeLine, #activeEntry.story)
		or ""
	continueButton.Text = activeLine < #activeEntry.story and "CONTINUE  >" or "CONTINUE  >"
	activeSerial += 1
	local serial = activeSerial
	task.spawn(typeCurrentLine, serial)
end

local function closeCurrent()
	if not activeEntry or closing then return end
	closing = true
	activeSerial += 1
	typing = false
	revealRequested = false
	local tween = TweenService:Create(panel, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Position = hiddenPosition,
	})
	TweenService:Create(opacity, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Value = 1 }):Play()
	tween:Play()
	tween.Completed:Wait()
	panel.Visible = false
	activeEntry = nil
	activeLine = 1
	closing = false
	task.delay(0.16, function()
		tryPresent()
	end)
end

advanceCurrent = function()
	if not activeEntry or closing then return end
	if typing then
		revealRequested = true
		bodyLabel.MaxVisibleGraphemes = -1
		return
	end
	if activeLine < #activeEntry.story then
		activeLine += 1
		showLine()
	else
		task.spawn(closeCurrent)
	end
end

local function showEntry(entry)
	activeEntry = entry
	activeLine = 1
	local rarityColor = entry.rarity and RARITY_COLORS[entry.rarity] or COLORS.jade
	speakerLabel.TextColor3 = rarityColor
	speakerLabel.Text = string.upper(entry.speaker)
	categoryLabel.Text = string.upper(entry.category .. (entry.rarity and ("  /  " .. entry.rarity) or ""))
	titleLabel.Text = string.upper(entry.title)
	bodyLabel.Text = ""
	bodyLabel.MaxVisibleGraphemes = -1
	panel.Position = hiddenPosition
	opacity.Value = 1
	panel.Visible = true
	TweenService:Create(panel, TweenInfo.new(0.52, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Position = shownPosition,
	}):Play()
	TweenService:Create(opacity, TweenInfo.new(0.52, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Value = 0 }):Play()
	task.delay(0.16, showLine)
end

tryPresent = function()
	if activeEntry or closing or #queue == 0 or not gameplayIsVisible() then return end
	showEntry(table.remove(queue, 1))
end

local function syncPresentation()
	if gameplayIsVisible() then
		task.delay(0.18, tryPresent)
		return
	end
	if not activeEntry or closing then return end

	activeSerial += 1
	typing = false
	revealRequested = false
	table.insert(queue, 1, activeEntry)
	activeEntry = nil
	activeLine = 1
	panel.Visible = false
	opacity.Value = 1
	panel.Position = hiddenPosition
end

local function enqueueStory(payload, prioritize)
	local entry = normalizeStory(payload)
	if not entry or shownEntries[entry.id] then return end
	shownEntries[entry.id] = true
	if prioritize then
		table.insert(queue, 1, entry)
	else
		table.insert(queue, entry)
	end
	while #queue > 6 do
		table.remove(queue)
	end
	tryPresent()
end

local function watchGui(screenGui)
	if not screenGui or not screenGui:IsA("ScreenGui") then return end
	if screenGui.Name ~= "MainMenuGui" and screenGui.Name ~= "CombatHudGui" then return end
	screenGui:GetPropertyChangedSignal("Enabled"):Connect(syncPresentation)
end

continueButton.MouseButton1Click:Connect(advanceCurrent)
dismissButton.MouseButton1Click:Connect(function()
	if activeEntry and not closing then
		task.spawn(closeCurrent)
	end
end)

continueButton.MouseEnter:Connect(function()
	TweenService:Create(continueButton, TweenInfo.new(0.16), {
		TextColor3 = Color3.fromRGB(255, 242, 213),
	}):Play()
end)
continueButton.MouseLeave:Connect(function()
	TweenService:Create(continueButton, TweenInfo.new(0.16), {
		TextColor3 = COLORS.ivory,
	}):Play()
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or not panel.Visible then return end
	if input.KeyCode == Enum.KeyCode.Space
		or input.KeyCode == Enum.KeyCode.Return
		or input.KeyCode == Enum.KeyCode.ButtonA then
		advanceCurrent()
	end
end)

WorldProgressUpdated.OnClientEvent:Connect(function(snapshot)
	local tutorial = type(snapshot) == "table" and snapshot.tutorial or nil
	if type(tutorial) ~= "table" or not tutorial.active or type(tutorial.story) ~= "table" then return end
	enqueueStory({
		id = "stage_" .. tostring(tutorial.id),
		category = string.format("MEMORY %02d / %02d", tutorial.stage or 1, tutorial.total or 1),
		speaker = tutorial.speaker,
		title = tutorial.title,
		story = tutorial.story,
	})
end)

LootDropped.OnClientEvent:Connect(function(drop)
	local discovery = type(drop) == "table" and drop.discovery or nil
	if type(discovery) ~= "table" then return end
	-- Let the loot reveal land first, then explain the discovered system.
	task.delay(1.15, function()
		enqueueStory(discovery, true)
	end)
end)

WorldInteraction.OnClientEvent:Connect(function(payload)
	if type(payload) == "table" and payload.kind == "Story" then
		enqueueStory(payload, true)
	end
end)

for _, child in ipairs(playerGui:GetChildren()) do
	watchGui(child)
end
playerGui.ChildAdded:Connect(watchGui)
player:GetAttributeChangedSignal("IWGameplayStarted"):Connect(syncPresentation)
player:GetAttributeChangedSignal("IWTutorialCutsceneActive"):Connect(syncPresentation)

local camera = Workspace.CurrentCamera
if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsiveLayout)
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	applyResponsiveLayout()
end)

applyResponsiveLayout()
task.delay(0.8, function()
	WorldProgressUpdated:FireServer("Request")
end)
