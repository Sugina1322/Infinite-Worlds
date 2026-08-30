local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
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
	raisedInk = Color3.fromRGB(24, 24, 20),
	bronze = Color3.fromRGB(151, 105, 50),
	gold = Color3.fromRGB(224, 180, 91),
	ivory = Color3.fromRGB(238, 226, 203),
	muted = Color3.fromRGB(168, 153, 127),
	jade = Color3.fromRGB(86, 166, 123),
	red = Color3.fromRGB(154, 48, 39),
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

local panel = Instance.new("CanvasGroup")
panel.Name = "ChroniclePanel"
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.BackgroundColor3 = COLORS.ink
panel.BackgroundTransparency = 1
panel.BorderSizePixel = 0
panel.ClipsDescendants = true
panel.GroupTransparency = 1
panel.Visible = false
panel.Parent = gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 4)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Name = "CarvedBorder"
panelStroke.Color = COLORS.bronze
panelStroke.Transparency = 0.12
panelStroke.Thickness = 1.5
panelStroke.LineJoinMode = Enum.LineJoinMode.Miter
panelStroke.Parent = panel

local washBackground = Instance.new("Frame")
washBackground.Name = "InkWash"
washBackground.Size = UDim2.fromScale(1, 1)
washBackground.BackgroundColor3 = COLORS.ink
washBackground.BackgroundTransparency = 0.05
washBackground.BorderSizePixel = 0
washBackground.ZIndex = 0
washBackground.Parent = panel

local washCorner = Instance.new("UICorner")
washCorner.CornerRadius = UDim.new(0, 4)
washCorner.Parent = washBackground

local wash = Instance.new("UIGradient")
wash.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(9, 10, 9)),
	ColorSequenceKeypoint.new(0.58, COLORS.raisedInk),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 22, 18)),
})
wash.Rotation = 5
wash.Parent = washBackground

local accent = Instance.new("Frame")
accent.Name = "MemoryAccent"
accent.Position = UDim2.fromOffset(0, 0)
accent.Size = UDim2.new(0, 5, 1, 0)
accent.BackgroundColor3 = COLORS.jade
accent.BorderSizePixel = 0
accent.Parent = panel

local topRule = Instance.new("Frame")
topRule.Name = "TopRule"
topRule.Position = UDim2.fromOffset(22, 31)
topRule.Size = UDim2.new(1, -44, 0, 1)
topRule.BackgroundColor3 = COLORS.bronze
topRule.BackgroundTransparency = 0.38
topRule.BorderSizePixel = 0
topRule.Parent = panel

local seal = Instance.new("Frame")
seal.Name = "Seal"
seal.AnchorPoint = Vector2.new(0.5, 0.5)
seal.Position = UDim2.new(1, -19, 0, 18)
seal.Size = UDim2.fromOffset(11, 11)
seal.Rotation = 45
seal.BackgroundColor3 = COLORS.red
seal.BorderSizePixel = 0
seal.Parent = panel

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
	object.TextSize = textSize
	object.TextXAlignment = Enum.TextXAlignment.Left
	object.TextYAlignment = Enum.TextYAlignment.Center
	object.Parent = panel
	return object
end

local speakerLabel = makeLabel(
	"Speaker",
	UDim2.fromOffset(22, 7),
	UDim2.new(0.5, -22, 0, 18),
	Enum.Font.GothamBold,
	11,
	COLORS.jade
)

local categoryLabel = makeLabel(
	"Category",
	UDim2.new(0.5, 0, 0, 7),
	UDim2.new(0.5, -28, 0, 18),
	Enum.Font.GothamBold,
	10,
	COLORS.bronze
)
categoryLabel.TextXAlignment = Enum.TextXAlignment.Right

local titleLabel = makeLabel(
	"Title",
	UDim2.fromOffset(22, 38),
	UDim2.new(1, -44, 0, 29),
	Enum.Font.Antique,
	23,
	COLORS.ivory
)
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd

local bodyLabel = makeLabel(
	"Story",
	UDim2.fromOffset(22, 70),
	UDim2.new(1, -44, 0, 61),
	Enum.Font.GothamMedium,
	15,
	COLORS.muted
)
bodyLabel.TextWrapped = true
bodyLabel.TextYAlignment = Enum.TextYAlignment.Top

local continueButton = Instance.new("TextButton")
continueButton.Name = "ContinueButton"
continueButton.AnchorPoint = Vector2.new(1, 1)
continueButton.Position = UDim2.new(1, -19, 1, -11)
continueButton.Size = UDim2.fromOffset(116, 27)
continueButton.BackgroundColor3 = COLORS.raisedInk
continueButton.BackgroundTransparency = 0.18
continueButton.BorderSizePixel = 0
continueButton.AutoButtonColor = false
continueButton.Font = Enum.Font.GothamBold
continueButton.Text = "CONTINUE  >"
continueButton.TextColor3 = COLORS.ivory
continueButton.TextSize = 11
continueButton.Parent = panel

local continueStroke = Instance.new("UIStroke")
continueStroke.Color = COLORS.bronze
continueStroke.Transparency = 0.32
continueStroke.Thickness = 1
continueStroke.Parent = continueButton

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
dismissButton.TextSize = 10
dismissButton.TextXAlignment = Enum.TextXAlignment.Left
dismissButton.Parent = panel

local pageLabel = makeLabel(
	"Page",
	UDim2.new(0.5, -45, 1, -38),
	UDim2.fromOffset(90, 24),
	Enum.Font.GothamBold,
	9,
	COLORS.bronze
)
pageLabel.TextXAlignment = Enum.TextXAlignment.Center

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
	local compact = viewport.X < 700 or viewport.Y < 500
	if compact then
		panel.Size = UDim2.new(1, -24, 0, 176)
		shownPosition = UDim2.new(0.5, 0, 1, -88)
		hiddenPosition = UDim2.new(0.5, 0, 1, -60)
		titleLabel.TextSize = 19
		bodyLabel.TextSize = 13
		bodyLabel.Size = UDim2.new(1, -44, 0, 54)
		continueButton.Size = UDim2.fromOffset(116, 36)
		dismissButton.Size = UDim2.fromOffset(78, 36)
	else
		panel.Size = UDim2.fromOffset(math.min(780, viewport.X - 48), 176)
		shownPosition = UDim2.new(0.5, 0, 1, -112)
		hiddenPosition = UDim2.new(0.5, 0, 1, -80)
		titleLabel.TextSize = 23
		bodyLabel.TextSize = 15
		bodyLabel.Size = UDim2.new(1, -44, 0, 61)
		continueButton.Size = UDim2.fromOffset(116, 27)
		dismissButton.Size = UDim2.fromOffset(72, 27)
	end
	panel.Position = panel.Visible and shownPosition or hiddenPosition
end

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
		GroupTransparency = 1,
		Position = hiddenPosition,
	})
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
	accent.BackgroundColor3 = rarityColor
	panelStroke.Color = rarityColor
	speakerLabel.TextColor3 = rarityColor
	speakerLabel.Text = string.upper(entry.speaker)
	categoryLabel.Text = string.upper(entry.category .. (entry.rarity and ("  /  " .. entry.rarity) or ""))
	titleLabel.Text = string.upper(entry.title)
	bodyLabel.Text = ""
	bodyLabel.MaxVisibleGraphemes = -1
	panel.Position = hiddenPosition
	panel.GroupTransparency = 1
	panel.Visible = true
	TweenService:Create(panel, TweenInfo.new(0.52, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		GroupTransparency = 0,
		Position = shownPosition,
	}):Play()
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
	panel.GroupTransparency = 1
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
		BackgroundColor3 = COLORS.bronze,
		TextColor3 = Color3.fromRGB(255, 242, 213),
	}):Play()
end)
continueButton.MouseLeave:Connect(function()
	TweenService:Create(continueButton, TweenInfo.new(0.16), {
		BackgroundColor3 = COLORS.raisedInk,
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
