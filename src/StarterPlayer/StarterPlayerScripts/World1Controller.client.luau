local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local WorldProgressUpdated = remotes:WaitForChild("WorldProgressUpdated")
local WorldInteraction = remotes:WaitForChild("WorldInteraction")
local OpenInventory = ReplicatedStorage:WaitForChild("ClientSignals"):WaitForChild("OpenInventory")
local OpenShop = ReplicatedStorage:WaitForChild("ClientSignals"):WaitForChild("OpenShop")

local COLORS = {
	ink = Color3.fromRGB(14, 13, 11),
	raisedInk = Color3.fromRGB(27, 24, 20),
	bronze = Color3.fromRGB(151, 105, 50),
	gold = Color3.fromRGB(230, 188, 103),
	ivory = Color3.fromRGB(238, 226, 203),
	muted = Color3.fromRGB(148, 132, 105),
	jade = Color3.fromRGB(87, 174, 124),
	red = Color3.fromRGB(176, 63, 50),
}

local oldGui = playerGui:FindFirstChild("WorldObjectiveGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "WorldObjectiveGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 8
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "ObjectivePanel"
panel.AnchorPoint = Vector2.new(1, 0)
panel.BackgroundColor3 = COLORS.ink
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Parent = gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 4)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = COLORS.bronze
panelStroke.Transparency = 0.38
panelStroke.Thickness = 1
panelStroke.Parent = panel

local edge = Instance.new("Frame")
edge.Name = "GoldEdge"
edge.Size = UDim2.new(0, 3, 1, 0)
edge.BackgroundColor3 = COLORS.gold
edge.BorderSizePixel = 0
edge.Parent = panel

local function label(name, text, position, size, font, textSize, color)
	local object = Instance.new("TextLabel")
	object.Name = name
	object.BackgroundTransparency = 1
	object.Position = position
	object.Size = size
	object.Font = font
	object.Text = text
	object.TextSize = textSize
	object.TextColor3 = color
	object.TextXAlignment = Enum.TextXAlignment.Left
	object.TextYAlignment = Enum.TextYAlignment.Center
	object.BorderSizePixel = 0
	object.Parent = panel
	return object
end

local chapter = label("Chapter", "WORLD I", UDim2.fromOffset(16, 8), UDim2.new(1, -32, 0, 16), Enum.Font.GothamBold, 9, COLORS.bronze)
local title = label("Title", "THE FRACTURED GROVE", UDim2.fromOffset(16, 24), UDim2.new(1, -32, 0, 25), Enum.Font.Antique, 19, COLORS.ivory)
local objective = label("Objective", "Follow the marked objective", UDim2.fromOffset(16, 51), UDim2.new(1, -32, 0, 38), Enum.Font.GothamBold, 12, COLORS.ivory)
objective.TextWrapped = true
objective.TextYAlignment = Enum.TextYAlignment.Top

local instruction = label("Instruction", "Follow the gold arrow to begin.", UDim2.fromOffset(16, 92), UDim2.new(1, -32, 0, 39), Enum.Font.GothamMedium, 10, COLORS.muted)
instruction.TextWrapped = true
instruction.TextYAlignment = Enum.TextYAlignment.Top

local actionBand = Instance.new("Frame")
actionBand.Name = "ActionBand"
actionBand.Position = UDim2.fromOffset(16, 135)
actionBand.Size = UDim2.new(1, -32, 0, 24)
actionBand.BackgroundColor3 = COLORS.raisedInk
actionBand.BackgroundTransparency = 0.08
actionBand.BorderSizePixel = 0
actionBand.Parent = panel

local actionEdge = Instance.new("Frame")
actionEdge.Name = "Edge"
actionEdge.Size = UDim2.new(0, 2, 1, 0)
actionEdge.BackgroundColor3 = COLORS.jade
actionEdge.BorderSizePixel = 0
actionEdge.Parent = actionBand

local actionHint = Instance.new("TextLabel")
actionHint.Name = "Action"
actionHint.BackgroundTransparency = 1
actionHint.Position = UDim2.fromOffset(9, 0)
actionHint.Size = UDim2.new(1, -14, 1, 0)
actionHint.Font = Enum.Font.GothamBold
actionHint.Text = "FOLLOW THE OBJECTIVE ARROW"
actionHint.TextColor3 = COLORS.gold
actionHint.TextSize = 9
actionHint.TextXAlignment = Enum.TextXAlignment.Left
actionHint.Parent = actionBand

local rule = Instance.new("Frame")
rule.Name = "Rule"
rule.Position = UDim2.fromOffset(16, 166)
rule.Size = UDim2.new(1, -32, 0, 1)
rule.BackgroundColor3 = COLORS.bronze
rule.BackgroundTransparency = 0.56
rule.BorderSizePixel = 0
rule.Parent = panel

local progressLabel = label("Progress", "LESSON  1 / 10", UDim2.fromOffset(16, 172), UDim2.new(1, -32, 0, 18), Enum.Font.GothamBold, 10, COLORS.gold)

local campRows = {}
local campShortNames = {
	Mossbound = "MOSS",
	Riftfang = "RIFT",
	Stonebark = "BARK",
}
for index, campId in ipairs({ "Mossbound", "Riftfang", "Stonebark" }) do
	local row = Instance.new("Frame")
	row.Name = campId .. "Row"
	row.BackgroundTransparency = 1
	row.Position = UDim2.fromOffset(16 + (index - 1) * 96, 195)
	row.Size = UDim2.fromOffset(78, 18)
	row.Parent = panel

	local sigil = Instance.new("Frame")
	sigil.Name = "Sigil"
	sigil.AnchorPoint = Vector2.new(0, 0.5)
	sigil.Position = UDim2.fromOffset(0, 9)
	sigil.Size = UDim2.fromOffset(7, 7)
	sigil.BackgroundColor3 = COLORS.muted
	sigil.BorderSizePixel = 0
	sigil.Rotation = 45
	sigil.Parent = row

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "Name"
	nameLabel.BackgroundTransparency = 1
	nameLabel.Position = UDim2.fromOffset(12, 0)
	nameLabel.Size = UDim2.new(1, -12, 1, 0)
	nameLabel.Font = Enum.Font.GothamMedium
	nameLabel.Text = campShortNames[campId]
	nameLabel.TextSize = 8
	nameLabel.TextColor3 = COLORS.muted
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = row

	campRows[campId] = { row = row, sigil = sigil, label = nameLabel }
end

local bossStatus = label("BossStatus", "PATH OF INITIATION", UDim2.fromOffset(16, 219), UDim2.new(1, -32, 0, 17), Enum.Font.GothamBold, 10, COLORS.red)

local toast = Instance.new("Frame")
toast.Name = "WorldToast"
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, -110)
toast.Size = UDim2.fromOffset(430, 82)
toast.BackgroundColor3 = COLORS.ink
toast.BackgroundTransparency = 0.04
toast.BorderSizePixel = 0
toast.Visible = false
toast.Parent = gui

local toastCorner = Instance.new("UICorner")
toastCorner.CornerRadius = UDim.new(0, 4)
toastCorner.Parent = toast
local toastStroke = Instance.new("UIStroke")
toastStroke.Color = COLORS.gold
toastStroke.Transparency = 0.18
toastStroke.Thickness = 1.2
toastStroke.Parent = toast
local toastEdge = Instance.new("Frame")
toastEdge.Size = UDim2.new(1, 0, 0, 3)
toastEdge.BackgroundColor3 = COLORS.gold
toastEdge.BorderSizePixel = 0
toastEdge.Parent = toast

local toastTitle = Instance.new("TextLabel")
toastTitle.Name = "Title"
toastTitle.BackgroundTransparency = 1
toastTitle.Position = UDim2.fromOffset(18, 12)
toastTitle.Size = UDim2.new(1, -36, 0, 25)
toastTitle.Font = Enum.Font.Antique
toastTitle.TextSize = 19
toastTitle.TextColor3 = COLORS.ivory
toastTitle.TextXAlignment = Enum.TextXAlignment.Center
toastTitle.Parent = toast

local toastText = Instance.new("TextLabel")
toastText.Name = "Text"
toastText.BackgroundTransparency = 1
toastText.Position = UDim2.fromOffset(18, 39)
toastText.Size = UDim2.new(1, -36, 0, 29)
toastText.Font = Enum.Font.GothamMedium
toastText.TextSize = 11
toastText.TextColor3 = COLORS.muted
toastText.TextWrapped = true
toastText.TextXAlignment = Enum.TextXAlignment.Center
toastText.Parent = toast

local toastSerial = 0
local latestProgress = nil
local maybeShowTutorialIntro = function() end

local function applyResponsiveLayout()
	local camera = Workspace.CurrentCamera
	if not camera then return end
	local viewport = camera.ViewportSize
	if viewport.X < 760 or viewport.Y < 500 then
		panel.Position = UDim2.new(1, -12, 0, 126)
		panel.Size = UDim2.fromOffset(278, 238)
		title.TextSize = 16
		objective.TextSize = 11
		instruction.TextSize = 9
		actionHint.TextSize = 8
		for index, campId in ipairs({ "Mossbound", "Riftfang", "Stonebark" }) do
			local row = campRows[campId].row
			row.Position = UDim2.fromOffset(16 + (index - 1) * 82, 195)
			row.Size = UDim2.fromOffset(78, 18)
			campRows[campId].label.TextSize = 7
		end
		toast.Size = UDim2.new(1, -28, 0, 76)
		toastTitle.TextSize = 16
		toastText.TextSize = 9
	else
		panel.Position = UDim2.new(1, -24, 0, 160)
		panel.Size = UDim2.fromOffset(320, 242)
		title.TextSize = 20
		objective.TextSize = 12
		instruction.TextSize = 10
		actionHint.TextSize = 9
		for index, campId in ipairs({ "Mossbound", "Riftfang", "Stonebark" }) do
			local row = campRows[campId].row
			row.Position = UDim2.fromOffset(16 + (index - 1) * 96, 195)
			row.Size = UDim2.fromOffset(92, 18)
			campRows[campId].label.TextSize = 8
		end
		toast.Size = UDim2.fromOffset(430, 82)
		toastTitle.TextSize = 19
		toastText.TextSize = 11
	end
end

local function setPortalState(unlocked)
	local world = Workspace:FindFirstChild("World1_FracturedGrove")
	local portal = world and world:FindFirstChild("World2Portal", true)
	local surface = portal and portal:FindFirstChild("PortalSurface")
	if not surface or not surface:IsA("BasePart") then return end

	local lockedColor = surface:GetAttribute("LockedColor") or Color3.fromRGB(45, 64, 59)
	local unlockedColor = surface:GetAttribute("UnlockedColor") or COLORS.jade
	surface.Color = unlocked and unlockedColor or lockedColor
	surface.Transparency = unlocked and 0.18 or 0.52

	local light = surface:FindFirstChild("PortalLight")
	if light and light:IsA("PointLight") then
		light.Color = unlocked and unlockedColor or lockedColor
		light.Brightness = unlocked and 2.4 or 0.65
		light.Range = unlocked and 24 or 14
	end

	local prompt = surface:FindFirstChild("PortalPrompt")
	if prompt and prompt:IsA("ProximityPrompt") then
		prompt.ObjectText = unlocked and "World 2 Threshold" or "Dormant World Gate"
	end

	local billboard = surface:FindFirstChild("PortalLabel")
	local subtitle = billboard and billboard:FindFirstChild("Subtitle")
	if subtitle and subtitle:IsA("TextLabel") then
		subtitle.Text = unlocked and "THE WAY IS OPEN" or "DEFEAT THE GROVE WARDEN"
		subtitle.TextColor3 = unlocked and COLORS.jade or COLORS.muted
	end

	local mist = surface:FindFirstChild("PortalMist")
	if not mist then
		mist = Instance.new("ParticleEmitter")
		mist.Name = "PortalMist"
		mist.Texture = "rbxasset://textures/particles/smoke_main.dds"
		mist.Color = ColorSequence.new(unlockedColor, COLORS.gold)
		mist.LightEmission = 0.45
		mist.Lifetime = NumberRange.new(0.8, 1.7)
		mist.Speed = NumberRange.new(0.4, 1.4)
		mist.SpreadAngle = Vector2.new(180, 180)
		mist.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(0.6, 1.2),
			NumberSequenceKeypoint.new(1, 0),
		})
		mist.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		})
		mist.Parent = surface
	end
	mist.Rate = unlocked and 20 or 2
end

local function setCampVisual(campId, cleared)
	local world = Workspace:FindFirstChild("World1_FracturedGrove")
	local camp = world and world:FindFirstChild(campId .. "Camp", true)
	if not camp then return end
	for _, descendant in ipairs(camp:GetDescendants()) do
		if descendant:IsA("BasePart") and string.find(descendant.Name, "RiftCrystal") then
			descendant.Transparency = cleared and 0.34 or 0.1
			if cleared then descendant.Color = COLORS.gold end
		end
	end
end

local function renderProgress(snapshot)
	if type(snapshot) ~= "table" then return end
	latestProgress = snapshot
	local tutorial = type(snapshot.tutorial) == "table" and snapshot.tutorial or nil
	objective.Text = snapshot.objective or "Break the three Worldling camps"
	if tutorial and tutorial.active then
		chapter.Text = "WORLD I  |  INITIATION"
		instruction.Text = tutorial.instruction or "Follow the marked objective."
		actionHint.Text = tutorial.action or "FOLLOW THE OBJECTIVE ARROW"
		actionBand.Visible = true
		progressLabel.Text = "LESSON  " .. tostring(tutorial.stage or 1) .. " / " .. tostring(tutorial.total or 10)
	else
		chapter.Text = "WORLD I"
		instruction.Text = "Hunt Worldlings for random items and permanent Luck."
		actionHint.Text = "EXPLORE  |  FIGHT  |  COLLECT  |  FORGE"
		actionBand.Visible = true
		progressLabel.Text = "CAMP SIGILS  " .. tostring(snapshot.clearedCount or 0) .. " / " .. tostring(snapshot.requiredCamps or 3)
	end

	for _, camp in ipairs(snapshot.camps or {}) do
		local row = campRows[camp.id]
		if row then
			row.sigil.BackgroundColor3 = camp.cleared and COLORS.jade or COLORS.muted
			row.label.TextColor3 = camp.cleared and COLORS.ivory or COLORS.muted
			setCampVisual(camp.id, camp.cleared)
		end
	end

	if tutorial and tutorial.active then
		bossStatus.Text = tutorial.title or "PATH OF INITIATION"
		bossStatus.TextColor3 = COLORS.gold
	elseif snapshot.bossDefeated then
		bossStatus.Text = "WARDEN DEFEATED  |  PORTAL OPEN"
		bossStatus.TextColor3 = COLORS.jade
	elseif snapshot.bossActive then
		bossStatus.Text = "WARDEN AWAKE"
		bossStatus.TextColor3 = COLORS.red
	elseif snapshot.bossUnlocked then
		bossStatus.Text = "WARDEN ALTAR READY"
		bossStatus.TextColor3 = COLORS.gold
	else
		bossStatus.Text = "WARDEN SEALED"
		bossStatus.TextColor3 = COLORS.red
	end
	setPortalState(snapshot.portalUnlocked == true)
	maybeShowTutorialIntro()
end

local function showToast(payload)
	toastSerial += 1
	local serial = toastSerial
	toastTitle.Text = payload.title or "THE GROVE STIRS"
	toastText.Text = payload.text or ""
	local accent = payload.kind == "Tutorial"
		and COLORS.jade
		or (payload.kind == "Milestone" and COLORS.gold or COLORS.bronze)
	toastStroke.Color = accent
	toastEdge.BackgroundColor3 = accent
	toast.Visible = true
	toast.Position = UDim2.new(0.5, 0, 0, -100)
	TweenService:Create(toast, TweenInfo.new(0.42, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0, 72),
	}):Play()

	task.delay(payload.kind == "Milestone" and 4.2 or 3.1, function()
		if toastSerial ~= serial then return end
		local tween = TweenService:Create(toast, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.new(0.5, 0, 0, -100),
		})
		tween:Play()
		tween.Completed:Wait()
		if toastSerial == serial then toast.Visible = false end
	end)
end

local tutorialIntroShown = false
maybeShowTutorialIntro = function()
	local tutorial = latestProgress and latestProgress.tutorial
	if tutorialIntroShown or not gui.Enabled or type(tutorial) ~= "table" or not tutorial.active then
		return
	end
	if type(tutorial.story) == "table" and #tutorial.story > 0 then
		tutorialIntroShown = true
		return
	end
	tutorialIntroShown = true
	showToast({
		kind = "Tutorial",
		title = "PATH OF INITIATION",
		text = "Follow the gold arrow to the World Chronicle. Move with WASD and hold E at the marked tablet.",
	})
end

local combatGui = playerGui:WaitForChild("CombatHudGui", 10)
local function syncEnabled()
	gui.Enabled = combatGui == nil or combatGui.Enabled
	maybeShowTutorialIntro()
end
if combatGui then
	combatGui:GetPropertyChangedSignal("Enabled"):Connect(syncEnabled)
end
syncEnabled()

ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Name == "ForgePrompt" then
		local tutorial = latestProgress and latestProgress.tutorial
		if tutorial and tutorial.active and tutorial.id == "chronicle" then
			return
		end
		local starterItemId = tutorial and tutorial.active
			and (tutorial.id == "forge" or tutorial.id == "temper_weapon" or tutorial.id == "equip_weapon")
			and "void_needle" or nil
		OpenInventory:Fire(starterItemId, starterItemId and "Weapon" or "All", "Forge")
	end
end)

WorldProgressUpdated.OnClientEvent:Connect(renderProgress)
WorldInteraction.OnClientEvent:Connect(function(payload)
	if type(payload) == "table" and payload.kind == "OpenShop" then
		OpenShop:Fire("WorldMerchantShop")
		return
	end
	if type(payload) == "table" and payload.kind == "Story" then
		return
	end
	if type(payload) == "table" and payload.kind == "TutorialCutscene" then
		return
	end
	showToast(payload)
end)

local camera = Workspace.CurrentCamera
if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsiveLayout)
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	applyResponsiveLayout()
end)

applyResponsiveLayout()
task.delay(0.6, function()
	WorldProgressUpdated:FireServer("Request")
end)
