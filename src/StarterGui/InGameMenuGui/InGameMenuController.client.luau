-- InGameMenuController
-- Opens a gameplay menu without changing Workspace.CurrentCamera.

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local gui = script.Parent
local root = gui:WaitForChild("Root")
local menuButton = root:WaitForChild("MenuButton")
local overlay = root:WaitForChild("Overlay")
local panel = overlay:WaitForChild("Panel")
local buttonList = panel:WaitForChild("ButtonList")
local contentPanel = overlay:WaitForChild("ContentPanel")
local contentHeader = contentPanel:WaitForChild("Header")
local contentBody = contentPanel:WaitForChild("Body")

local UI_TWEEN_INFO = TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local activeTweens = {}
local isOpen = false
local compactLayout = false
local OpenInventory = ReplicatedStorage:WaitForChild("ClientSignals"):WaitForChild("OpenInventory")

local INK = Color3.fromRGB(10, 12, 12)
local BONE = Color3.fromRGB(224, 211, 179)
local BRONZE = Color3.fromRGB(143, 105, 53)
local GOLD = Color3.fromRGB(205, 157, 75)
local CINNABAR = Color3.fromRGB(166, 49, 37)
local DEEP_RED = Color3.fromRGB(120, 31, 27)
local JADE = Color3.fromRGB(95, 146, 121)
local STONE = Color3.fromRGB(151, 143, 124)

local triggerSeal = menuButton:WaitForChild("Seal")
local triggerMark = triggerSeal:WaitForChild("Mark")
local triggerLabel = menuButton:WaitForChild("Label")
local triggerEtch = menuButton:WaitForChild("Etch")
local triggerStroke = menuButton:WaitForChild("HoverStroke")
local panelHeader = panel:WaitForChild("Header")
local panelSubHeader = panel:WaitForChild("SubHeader")
local panelDivider = panel:WaitForChild("Divider")
local panelSeal = panel:WaitForChild("SealMark")
local panelStroke = panel:WaitForChild("UIStroke")
local listLayout = buttonList:WaitForChild("UIListLayout")
local contentStroke = contentPanel:WaitForChild("UIStroke")
local contentDivider = contentPanel:WaitForChild("Divider")
local contentSeal = contentPanel:WaitForChild("SealMark")

local panelOpenPosition = panel.Position
local contentOpenPosition = contentPanel.Position
local panelEntranceOffset = UDim2.fromOffset(-28, 0)
local contentEntranceOffset = UDim2.fromOffset(28, 0)

local panelText = {
	Shop = "Relics, offerings, and fortune await at the altar.",
	Settings = "Tune the rites that shape sound, sight, and control.",
}

local contentTitles = {
	Shop = "FORGE ALTAR",
	Settings = "RITUAL SETTINGS",
}

local function cancelTween(instance)
	local tween = activeTweens[instance]
	if tween then
		tween:Cancel()
		activeTweens[instance] = nil
	end
end

local function tween(instance, goal)
	cancelTween(instance)
	local newTween = TweenService:Create(instance, UI_TWEEN_INFO, goal)
	activeTweens[instance] = newTween
	newTween:Play()
	newTween.Completed:Once(function()
		if activeTweens[instance] == newTween then
			activeTweens[instance] = nil
		end
	end)
end

local function setButtonHighlighted(button, highlighted)
	local stroke = button:FindFirstChild("HoverStroke")
	local accent = button:FindFirstChild("Accent")
	local nameLabel = button:FindFirstChild("NameLabel")
	local detailLabel = button:FindFirstChild("DetailLabel")
	local runeLabel = button:FindFirstChild("RuneLabel")
	local bottomEtch = button:FindFirstChild("BottomEtch")

	tween(button, {
		BackgroundTransparency = highlighted and 0.08 or 0.27,
		BackgroundColor3 = highlighted and Color3.fromRGB(31, 27, 21) or INK,
	})

	if stroke then
		tween(stroke, {
			Transparency = highlighted and 0.06 or 0.62,
			Thickness = highlighted and 2 or 1,
			Color = highlighted and GOLD or BRONZE,
		})
	end
	if accent then
		tween(accent, {
			Size = highlighted and UDim2.new(0, 8, 1, 0) or UDim2.new(0, 4, 1, 0),
			BackgroundTransparency = highlighted and 0 or 0.18,
			BackgroundColor3 = highlighted and CINNABAR or BRONZE,
		})
	end
	if nameLabel then
		tween(nameLabel, {
			TextColor3 = highlighted and Color3.fromRGB(238, 218, 170) or BONE,
		})
	end
	if detailLabel then
		tween(detailLabel, {
			TextColor3 = highlighted and JADE or STONE,
		})
	end
	if runeLabel then
		tween(runeLabel, {
			TextTransparency = highlighted and 0 or 0.28,
			TextColor3 = highlighted and GOLD or JADE,
		})
	end
	if bottomEtch then
		tween(bottomEtch, {
			BackgroundTransparency = highlighted and 0.34 or 0.78,
			BackgroundColor3 = highlighted and GOLD or BRONZE,
		})
	end
end

local function positionTrigger()
	triggerLabel.Text = isOpen and "CLOSE" or "MENU"

	if compactLayout and isOpen then
		menuButton.AnchorPoint = Vector2.new(1, 0)
		menuButton.Position = UDim2.new(1, -20, 0, 74)
		menuButton.Size = UDim2.fromOffset(96, 36)
		triggerSeal.Position = UDim2.fromOffset(4, 4)
		triggerSeal.Size = UDim2.fromOffset(28, 28)
		triggerMark.TextSize = 15
		triggerLabel.Position = UDim2.fromOffset(38, 0)
		triggerLabel.Size = UDim2.new(1, -43, 1, 0)
		triggerLabel.TextSize = 14
		triggerEtch.Position = UDim2.new(0, 38, 1, -4)
		triggerEtch.Size = UDim2.new(1, -44, 0, 1)
	elseif compactLayout then
		menuButton.AnchorPoint = Vector2.zero
		menuButton.Position = UDim2.fromOffset(16, 72)
		menuButton.Size = UDim2.fromOffset(104, 38)
		triggerSeal.Position = UDim2.fromOffset(4, 4)
		triggerSeal.Size = UDim2.fromOffset(30, 30)
		triggerMark.TextSize = 16
		triggerLabel.Position = UDim2.fromOffset(40, 0)
		triggerLabel.Size = UDim2.new(1, -46, 1, 0)
		triggerLabel.TextSize = 15
		triggerEtch.Position = UDim2.new(0, 40, 1, -4)
		triggerEtch.Size = UDim2.new(1, -47, 0, 1)
	else
		menuButton.AnchorPoint = Vector2.zero
		menuButton.Position = UDim2.fromOffset(22, 92)
		menuButton.Size = UDim2.fromOffset(112, 42)
		triggerSeal.Position = UDim2.fromOffset(5, 5)
		triggerSeal.Size = UDim2.fromOffset(32, 32)
		triggerMark.TextSize = 17
		triggerLabel.Position = UDim2.fromOffset(44, 0)
		triggerLabel.Size = UDim2.new(1, -50, 1, 0)
		triggerLabel.TextSize = 16
		triggerEtch.Position = UDim2.new(0, 44, 1, -5)
		triggerEtch.Size = UDim2.new(1, -52, 0, 1)
	end
end

local function layoutMenuButton(button, compact, height)
	button.Size = UDim2.new(1, 0, 0, height)

	local nameLabel = button:FindFirstChild("NameLabel")
	local detailLabel = button:FindFirstChild("DetailLabel")
	local runeLabel = button:FindFirstChild("RuneLabel")
	local bottomEtch = button:FindFirstChild("BottomEtch")

	if compact then
		if nameLabel then
			nameLabel.Position = UDim2.fromOffset(20, 2)
			nameLabel.Size = UDim2.new(1, -70, 0, 19)
			nameLabel.TextSize = 16
		end
		if detailLabel then
			detailLabel.Position = UDim2.fromOffset(20, 21)
			detailLabel.Size = UDim2.new(1, -70, 0, 13)
			detailLabel.TextSize = 9
		end
		if runeLabel then
			runeLabel.Position = UDim2.new(1, -8, 0, 0)
			runeLabel.Size = UDim2.fromOffset(30, height)
			runeLabel.TextSize = 10
		end
		if bottomEtch then
			bottomEtch.Position = UDim2.new(0, 20, 1, -1)
			bottomEtch.Size = UDim2.new(1, -40, 0, 1)
		end
	else
		if nameLabel then
			nameLabel.Position = UDim2.fromOffset(22, 5)
			nameLabel.Size = UDim2.new(1, -84, 0, 25)
			nameLabel.TextSize = 18
		end
		if detailLabel then
			detailLabel.Position = UDim2.fromOffset(22, 31)
			detailLabel.Size = UDim2.new(1, -84, 0, 16)
			detailLabel.TextSize = 11
		end
		if runeLabel then
			runeLabel.Position = UDim2.new(1, -10, 0, 0)
			runeLabel.Size = UDim2.fromOffset(38, height)
			runeLabel.TextSize = 13
		end
		if bottomEtch then
			bottomEtch.Position = UDim2.new(0, 22, 1, -2)
			bottomEtch.Size = UDim2.new(1, -44, 0, 1)
		end
	end
end

local function applyResponsiveLayout()
	local width = root.AbsoluteSize.X
	local height = root.AbsoluteSize.Y
	compactLayout = width < 760 or height < 520

	if compactLayout then
		local panelHeight = math.clamp(height - 68, 246, 286)
		local buttonHeight = panelHeight < 266 and 38 or 42
		panelOpenPosition = UDim2.fromScale(0.5, 0.6)
		contentOpenPosition = UDim2.fromScale(0.5, 0.6)
		panelEntranceOffset = UDim2.fromOffset(0, 22)
		contentEntranceOffset = UDim2.fromOffset(0, 18)

		panel.AnchorPoint = Vector2.new(0.5, 0.5)
		panel.Size = UDim2.new(0.9, 0, 0, panelHeight)
		panelHeader.Position = UDim2.fromOffset(18, 10)
		panelHeader.Size = UDim2.new(1, -76, 0, 31)
		panelHeader.TextSize = width < 520 and 20 or 24
		panelSubHeader.Position = UDim2.fromOffset(19, 40)
		panelSubHeader.Size = UDim2.new(1, -76, 0, 16)
		panelSubHeader.TextSize = width < 520 and 8 or 10
		panelDivider.Position = UDim2.fromOffset(18, 64)
		panelDivider.Size = UDim2.new(1, -36, 0, 2)
		panelSeal.Position = UDim2.new(1, -15, 0, 12)
		panelSeal.Size = UDim2.fromOffset(34, 34)
		panelSeal.Visible = false
		buttonList.Position = UDim2.fromOffset(18, 74)
		buttonList.Size = UDim2.new(1, -36, 0, panelHeight - 84)
		listLayout.Padding = UDim.new(0, 4)

		for _, child in ipairs(buttonList:GetChildren()) do
			if child:IsA("GuiButton") then
				layoutMenuButton(child, true, buttonHeight)
			end
		end

		local contentHeight = math.clamp(height - 72, 194, 236)
		contentPanel.AnchorPoint = Vector2.new(0.5, 0.5)
		contentPanel.Size = UDim2.new(0.9, 0, 0, contentHeight)
		contentHeader.Position = UDim2.fromOffset(20, 16)
		contentHeader.Size = UDim2.new(1, -76, 0, 38)
		contentHeader.TextSize = width < 520 and 21 or 25
		contentDivider.Position = UDim2.fromOffset(20, 63)
		contentDivider.Size = UDim2.new(1, -40, 0, 2)
		contentBody.Position = UDim2.fromOffset(20, 78)
		contentBody.Size = UDim2.new(1, -40, 1, -96)
		contentBody.TextSize = width < 520 and 13 or 15
		contentSeal.Position = UDim2.new(1, -16, 0, 16)
		contentSeal.Size = UDim2.fromOffset(34, 34)
		contentSeal.Visible = false
	else
		panelOpenPosition = UDim2.fromScale(0.055, 0.5)
		contentOpenPosition = UDim2.fromScale(0.94, 0.5)
		panelEntranceOffset = UDim2.fromOffset(-28, 0)
		contentEntranceOffset = UDim2.fromOffset(28, 0)

		panel.AnchorPoint = Vector2.new(0, 0.5)
		panel.Size = UDim2.fromOffset(380, 438)
		panelHeader.Position = UDim2.fromOffset(24, 20)
		panelHeader.Size = UDim2.new(1, -96, 0, 42)
		panelHeader.TextSize = 30
		panelSubHeader.Position = UDim2.fromOffset(25, 61)
		panelSubHeader.Size = UDim2.new(1, -96, 0, 22)
		panelSubHeader.TextSize = 12
		panelDivider.Position = UDim2.fromOffset(24, 101)
		panelDivider.Size = UDim2.new(1, -48, 0, 2)
		panelSeal.Position = UDim2.new(1, -22, 0, 22)
		panelSeal.Size = UDim2.fromOffset(42, 42)
		panelSeal.Visible = true
		buttonList.Position = UDim2.fromOffset(24, 122)
		buttonList.Size = UDim2.new(1, -48, 0, 284)
		listLayout.Padding = UDim.new(0, 8)

		for _, child in ipairs(buttonList:GetChildren()) do
			if child:IsA("GuiButton") then
				layoutMenuButton(child, false, 58)
			end
		end

		contentPanel.AnchorPoint = Vector2.new(1, 0.5)
		contentPanel.Size = UDim2.fromOffset(430, 330)
		contentHeader.Position = UDim2.fromOffset(26, 23)
		contentHeader.Size = UDim2.new(1, -100, 0, 46)
		contentHeader.TextSize = 28
		contentDivider.Position = UDim2.fromOffset(26, 79)
		contentDivider.Size = UDim2.new(1, -52, 0, 2)
		contentBody.Position = UDim2.fromOffset(26, 98)
		contentBody.Size = UDim2.new(1, -52, 1, -124)
		contentBody.TextSize = 17
		contentSeal.Position = UDim2.new(1, -22, 0, 22)
		contentSeal.Size = UDim2.fromOffset(38, 38)
		contentSeal.Visible = true
	end

	positionTrigger()
	panel.Position = isOpen and panelOpenPosition or panelOpenPosition + panelEntranceOffset
	if contentPanel.Visible then
		contentPanel.Position = contentOpenPosition
	end
end

root:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyResponsiveLayout)
task.defer(applyResponsiveLayout)

local function setMenuOpen(open)
	isOpen = open
	positionTrigger()

	if open then
		contentPanel.Visible = false
		overlay.Visible = true
		overlay.BackgroundTransparency = 1
		panel.Visible = true
		panel.Position = panelOpenPosition + panelEntranceOffset
		panel.BackgroundTransparency = 0.52
		panelStroke.Transparency = 1

		local textTargets = {}
		for _, descendant in ipairs(panel:GetDescendants()) do
			if descendant:IsA("TextLabel") then
				textTargets[descendant] = descendant.TextTransparency
				descendant.TextTransparency = 1
			end
		end

		tween(overlay, { BackgroundTransparency = 0.38 })
		tween(panel, {
			Position = panelOpenPosition,
			BackgroundTransparency = 0.08,
		})
		tween(panelStroke, { Transparency = 0.18 })

		for textObject, target in pairs(textTargets) do
			tween(textObject, { TextTransparency = target })
		end
	else
		tween(overlay, { BackgroundTransparency = 1 })
		tween(panel, {
			Position = panelOpenPosition + panelEntranceOffset,
			BackgroundTransparency = 0.52,
		})
		if contentPanel.Visible then
			tween(contentPanel, {
				Position = contentOpenPosition + contentEntranceOffset,
				BackgroundTransparency = 0.72,
			})
		end

		task.delay(0.46, function()
			if not isOpen then
				overlay.Visible = false
				contentPanel.Visible = false
				panel.Position = panelOpenPosition + panelEntranceOffset
			end
		end)
	end
end

local function openContent(name)
	if not isOpen then return end

	contentPanel.Visible = true
	contentHeader.Text = contentTitles[name] or string.upper(name)
	contentBody.Text = panelText[name] or "The way ahead has not yet revealed itself."
	contentPanel.Position = contentOpenPosition + contentEntranceOffset
	contentPanel.BackgroundTransparency = 0.68
	contentStroke.Transparency = 1
	contentHeader.TextTransparency = 1
	contentBody.TextTransparency = 1

	tween(contentPanel, {
		Position = contentOpenPosition,
		BackgroundTransparency = 0.1,
	})
	tween(contentStroke, { Transparency = 0.22 })
	tween(contentHeader, { TextTransparency = 0 })
	tween(contentBody, { TextTransparency = 0 })
end

local atmosphere = overlay:FindFirstChild("Atmosphere")
if atmosphere then
	local function driftBand(name, offset, duration)
		local band = atmosphere:FindFirstChild(name)
		if not band then return end
		local origin = band.Position
		task.spawn(function()
			while band.Parent do
				if overlay.Visible then
					local forward = TweenService:Create(
						band,
						TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{ Position = origin + offset }
					)
					forward:Play()
					forward.Completed:Wait()
					local backward = TweenService:Create(
						band,
						TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{ Position = origin }
					)
					backward:Play()
					backward.Completed:Wait()
				else
					task.wait(0.5)
				end
			end
		end)
	end

	driftBand("InkBand1", UDim2.fromOffset(16, -3), 12)
	driftBand("InkBand2", UDim2.fromOffset(-12, 4), 15)
	driftBand("InkBand3", UDim2.fromOffset(10, -4), 18)
end

menuButton.MouseEnter:Connect(function()
	tween(menuButton, {
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromRGB(28, 25, 20),
	})
	tween(triggerStroke, {
		Transparency = 0.04,
		Thickness = 2,
		Color = GOLD,
	})
	tween(triggerSeal, { BackgroundColor3 = CINNABAR })
	tween(triggerLabel, { TextColor3 = Color3.fromRGB(238, 218, 170) })
	tween(triggerEtch, { BackgroundTransparency = 0.2 })
end)

menuButton.MouseLeave:Connect(function()
	tween(menuButton, {
		BackgroundTransparency = 0.08,
		BackgroundColor3 = INK,
	})
	tween(triggerStroke, {
		Transparency = 0.28,
		Thickness = 1,
		Color = BRONZE,
	})
	tween(triggerSeal, { BackgroundColor3 = DEEP_RED })
	tween(triggerLabel, { TextColor3 = BONE })
	tween(triggerEtch, { BackgroundTransparency = 0.62 })
end)

menuButton.MouseButton1Click:Connect(function()
	setMenuOpen(not isOpen)
end)

for _, child in ipairs(buttonList:GetChildren()) do
	if child:IsA("GuiButton") then
		child.MouseEnter:Connect(function() setButtonHighlighted(child, true) end)
		child.MouseLeave:Connect(function() setButtonHighlighted(child, false) end)
	end
end

buttonList.ResumeButton.MouseButton1Click:Connect(function() setMenuOpen(false) end)
buttonList.ShopButton.MouseButton1Click:Connect(function() openContent("Shop") end)
buttonList.InventoryButton.MouseButton1Click:Connect(function()
	setMenuOpen(false)
	OpenInventory:Fire()
end)
buttonList.SettingsButton.MouseButton1Click:Connect(function() openContent("Settings") end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.M then
		setMenuOpen(not isOpen)
	elseif input.KeyCode == Enum.KeyCode.Escape and isOpen then
		setMenuOpen(false)
	end
end)
