local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local modules = ReplicatedStorage:WaitForChild("Modules")
local ItemDatabase = require(modules:WaitForChild("ItemDatabase"))
local ItemViewportRenderer = require(modules:WaitForChild("ItemViewportRenderer"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local InventoryUpdated = remotes:WaitForChild("InventoryUpdated")
local RequestInventory = remotes:WaitForChild("RequestInventory")
local OpenInventory = ReplicatedStorage:WaitForChild("ClientSignals"):WaitForChild("OpenInventory")

local gui = script.Parent
local root = gui:WaitForChild("Root")
local panel = root:WaitForChild("LoadoutPanel")
local header = panel:WaitForChild("HeaderLabel")
local headerRule = panel:WaitForChild("HeaderRule")
local weaponSlot = panel:WaitForChild("WeaponSlot")
local relicSlot = panel:WaitForChild("RelicSlot")

local COLORS = {
	bronze = Color3.fromRGB(156, 111, 50),
	gold = Color3.fromRGB(231, 194, 122),
	ivory = Color3.fromRGB(239, 226, 201),
	muted = Color3.fromRGB(151, 134, 107),
	ink = Color3.fromRGB(16, 15, 13),
	warmInk = Color3.fromRGB(42, 33, 24),
}

local RARITY_COLORS = {
	Common = Color3.fromRGB(193, 187, 175),
	Uncommon = Color3.fromRGB(104, 174, 127),
	Rare = Color3.fromRGB(91, 151, 202),
	Epic = Color3.fromRGB(157, 105, 182),
	Legendary = Color3.fromRGB(221, 164, 72),
	Mythic = Color3.fromRGB(202, 70, 58),
	Secret = Color3.fromRGB(69, 190, 162),
}

local latestSnapshot = nil
local renderedIds = {
	Weapon = nil,
	Relic = nil,
}

local function slotObjects(slot)
	return {
		viewport = slot:WaitForChild("Viewport"),
		emptyGlyph = slot:WaitForChild("EmptyGlyph"),
		caption = slot:WaitForChild("SlotCaption"),
		itemName = slot:WaitForChild("ItemName"),
		power = slot:WaitForChild("PowerLabel"),
		accent = slot:WaitForChild("Accent"),
		stroke = slot:WaitForChild("SlotStroke"),
	}
end

local weaponObjects = slotObjects(weaponSlot)
local relicObjects = slotObjects(relicSlot)

local function renderSlot(slotName, itemId, objects)
	local item = type(itemId) == "string" and itemId ~= "" and ItemDatabase.GetById(itemId) or nil
	local rarityColor = item and (RARITY_COLORS[item.rarity] or COLORS.gold) or COLORS.bronze

	objects.emptyGlyph.Visible = item == nil
	objects.itemName.Text = item and item.name or "None"
	objects.itemName.TextColor3 = item and COLORS.ivory or COLORS.muted
	objects.power.Text = item
		and ("+" .. tostring(item.damage or 0) .. " POWER  |  " .. string.upper(item.rarity))
		or "OPEN CACHE"
	objects.power.TextColor3 = item and rarityColor or COLORS.muted
	objects.accent.BackgroundColor3 = rarityColor
	objects.stroke.Color = rarityColor
	objects.stroke.Transparency = item and 0.34 or 0.68

	local newId = item and item.id or nil
	if renderedIds[slotName] ~= newId then
		renderedIds[slotName] = newId
		if newId then
			ItemViewportRenderer.Render(objects.viewport, newId, {
				fieldOfView = 28,
				padding = 1.2,
				rotationSpeed = 0.18,
				startAngle = slotName == "Relic" and 0.6 or -0.35,
			})
		else
			ItemViewportRenderer.Clear(objects.viewport)
		end
	end
end

local function render(snapshot)
	if type(snapshot) == "table" then
		latestSnapshot = snapshot
	end
	local equipped = latestSnapshot and latestSnapshot.equipped or {}
	renderSlot("Weapon", equipped.Weapon or player:GetAttribute("EquippedWeaponId"), weaponObjects)
	renderSlot("Relic", equipped.Relic or player:GetAttribute("EquippedRelicId"), relicObjects)
end

local function layoutSlot(slot, objects, compact)
	if compact then
		slot.Size = UDim2.new(1, 0, 0, 50)
		objects.viewport.Position = UDim2.fromOffset(5, 3)
		objects.viewport.Size = UDim2.fromOffset(44, 44)
		objects.emptyGlyph.Position = UDim2.fromOffset(5, 3)
		objects.emptyGlyph.Size = UDim2.fromOffset(44, 44)
		objects.emptyGlyph.TextSize = 20
		objects.caption.Position = UDim2.fromOffset(56, 4)
		objects.caption.Size = UDim2.new(1, -62, 0, 12)
		objects.caption.TextSize = 7
		objects.itemName.Position = UDim2.fromOffset(56, 15)
		objects.itemName.Size = UDim2.new(1, -62, 0, 20)
		objects.itemName.TextSize = 11
		objects.power.Position = UDim2.fromOffset(56, 35)
		objects.power.Size = UDim2.new(1, -62, 0, 11)
		objects.power.TextSize = 7
	else
		slot.Size = UDim2.new(1, 0, 0, 62)
		objects.viewport.Position = UDim2.fromOffset(6, 4)
		objects.viewport.Size = UDim2.fromOffset(54, 54)
		objects.emptyGlyph.Position = UDim2.fromOffset(6, 4)
		objects.emptyGlyph.Size = UDim2.fromOffset(54, 54)
		objects.emptyGlyph.TextSize = 24
		objects.caption.Position = UDim2.fromOffset(69, 5)
		objects.caption.Size = UDim2.new(1, -77, 0, 14)
		objects.caption.TextSize = 8
		objects.itemName.Position = UDim2.fromOffset(69, 18)
		objects.itemName.Size = UDim2.new(1, -77, 0, 24)
		objects.itemName.TextSize = 13
		objects.power.Position = UDim2.fromOffset(69, 42)
		objects.power.Size = UDim2.new(1, -77, 0, 14)
		objects.power.TextSize = 8
	end
end

local function applyResponsiveLayout()
	local compact = root.AbsoluteSize.X < 760 or root.AbsoluteSize.Y < 520
	if compact then
		panel.Position = UDim2.fromOffset(16, 198)
		panel.Size = UDim2.fromOffset(184, 126)
		header.Size = UDim2.new(1, -4, 0, 16)
		header.TextSize = 8
		headerRule.Position = UDim2.fromOffset(60, 8)
		headerRule.Size = UDim2.new(1, -60, 0, 1)
		weaponSlot.Position = UDim2.fromOffset(0, 18)
		relicSlot.Position = UDim2.fromOffset(0, 74)
	else
		panel.Position = UDim2.fromOffset(22, 244)
		panel.Size = UDim2.fromOffset(220, 154)
		header.Size = UDim2.new(1, -4, 0, 18)
		header.TextSize = 10
		headerRule.Position = UDim2.fromOffset(72, 9)
		headerRule.Size = UDim2.new(1, -72, 0, 1)
		weaponSlot.Position = UDim2.fromOffset(0, 22)
		relicSlot.Position = UDim2.fromOffset(0, 90)
	end
	layoutSlot(weaponSlot, weaponObjects, compact)
	layoutSlot(relicSlot, relicObjects, compact)
end

local function wireSlot(slot, slotName)
	slot.MouseButton1Click:Connect(function()
		local equipped = latestSnapshot and latestSnapshot.equipped or {}
		local attributeName = slotName == "Weapon" and "EquippedWeaponId" or "EquippedRelicId"
		local itemId = equipped[slotName] or player:GetAttribute(attributeName)
		OpenInventory:Fire(itemId, slotName)
	end)
	slot.MouseEnter:Connect(function()
		TweenService:Create(slot, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = COLORS.warmInk,
			BackgroundTransparency = 0,
		}):Play()
	end)
	slot.MouseLeave:Connect(function()
		TweenService:Create(slot, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = COLORS.ink,
			BackgroundTransparency = 0.08,
		}):Play()
	end)
end

wireSlot(weaponSlot, "Weapon")
wireSlot(relicSlot, "Relic")

InventoryUpdated.OnClientEvent:Connect(render)
player:GetAttributeChangedSignal("EquippedWeaponId"):Connect(function()
	render()
end)
player:GetAttributeChangedSignal("EquippedRelicId"):Connect(function()
	render()
end)
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyResponsiveLayout)

applyResponsiveLayout()
render()

task.defer(function()
	local ok, snapshot = pcall(function()
		return RequestInventory:InvokeServer()
	end)
	if ok and snapshot then
		render(snapshot)
	end
end)
