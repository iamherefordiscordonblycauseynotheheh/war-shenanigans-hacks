local parent = (gethui and gethui()) or game:GetService("CoreGui")
local gui = parent:FindFirstChild("ClaudeMenu")
if not gui then return "menu is not open" end
local frame = gui:FindFirstChild("Main")
if not frame then return "menu frame missing" end
local title = frame:FindFirstChild("TitleBar")
if not title then return "title bar missing" end

local PAGE_NAMES = {"PageCombat", "PageMovement", "PageMisc"}

-- tear down a previous run: put the rows back on the menu, then remove the old tab UI
for _, n in ipairs(PAGE_NAMES) do
	local pg = frame:FindFirstChild(n)
	if pg then
		for _, c in ipairs(pg:GetChildren()) do
			if c:IsA("GuiObject") and not c.Name:find("^TabExtra") then c.Parent = frame end
		end
		pg:Destroy()
	end
end
local oldBar = frame:FindFirstChild("ClaudeTabBar")
if oldBar then oldBar:Destroy() end
local oldBrand = title:FindFirstChild("BruhhubLabel")
if oldBrand then oldBrand:Destroy() end

-- give the ESP header/divider (created without names) proper names
for _, c in ipairs(frame:GetChildren()) do
	if c:IsA("TextLabel") and c.Text == "ESP" then c.Name = "ESPHeader" end
	if c:IsA("Frame") and c.Name == "Frame" and c.Size.Y.Offset == 1 then c.Name = "ESPDivider" end
end

-- collect every row currently sitting on the menu
local pool = {}
for _, c in ipairs(frame:GetChildren()) do
	if c:IsA("GuiObject") and c ~= title then pool[c.Name] = c end
end

-- first divider of a tab is not needed
for _, n in ipairs({"SpeedDivider", "ESPDivider"}) do
	if pool[n] then pool[n]:Destroy() pool[n] = nil end
end

local TABS = {
	{name = "Combat", page = "PageCombat", items = {
		{head = "AIM ASSIST"}, "TargetTeam", "Auto Aim", "Rotation Speed", "Accuracy", "Show FOV Circle", "FOV Size",
		"TriggerDivider", "TriggerHeader", "Triggerbot", "Trigger Range",
		"DodgeDivider", "DodgeHeader", "Auto Dodge", "Dodge Speed", "Dodge Sensitivity", "Dodge Distance",
	}},
	{name = "Movement", page = "PageMovement", items = {
		"SpeedHeader", "Speed Boost", "Walk Speed",
		"FlyDivider", "FlyHeader", "Fly", "Fly Speed",
		"VehicleDivider", "VehicleHeader", "Vehicle Boost", "Vehicle Speed",
	}},
	{name = "Misc", page = "PageMisc", items = {
		"ESPHeader", "Vehicles", "BlackCorp Players", "GreenCorp Players",
		{note = "Right Shift hides / shows the menu."},
	}},
}

local function makeLabel(page, text, y, kind)
	local l = Instance.new("TextLabel")
	l.Name = "TabExtra_" .. kind
	l.Size = UDim2.new(1, -24, 0, kind == "note" and 28 or 16)
	l.Position = UDim2.fromOffset(12, y)
	l.BackgroundTransparency = 1
	l.Text = text
	l.Font = kind == "note" and Enum.Font.Gotham or Enum.Font.GothamBold
	l.TextSize = 12
	l.TextColor3 = Color3.fromRGB(140, 140, 155)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Top
	l.TextWrapped = true
	l.Parent = page
	return l
end

local pages, ends = {}, {}
for ti, tab in ipairs(TABS) do
	local page = Instance.new("ScrollingFrame")
	page.Name = tab.page
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.Position = UDim2.fromOffset(0, 70)
	page.Size = UDim2.new(1, 0, 1, -76)
	page.ScrollBarThickness = 4
	page.ScrollBarImageColor3 = Color3.fromRGB(90, 90, 105)
	page.ScrollingDirection = Enum.ScrollingDirection.Y
	page.CanvasSize = UDim2.new()
	page.Visible = false
	page.Parent = frame

	local y = 10
	for i, item in ipairs(tab.items) do
		local obj, h
		local isDivider = type(item) == "string" and item:find("Divider") ~= nil
		if type(item) == "table" then
			if item.head then obj, h = makeLabel(page, item.head, y, "head"), 16
			elseif item.note then obj, h = makeLabel(page, item.note, y, "note"), 28 end
		elseif pool[item] then
			-- a divider only makes sense if the section after it exists
			if not isDivider or pool[tab.items[i + 1]] then
				obj, h = pool[item], pool[item].Size.Y.Offset
			end
		end
		if obj then
			if isDivider then y += 8 end
			obj.Position = UDim2.fromOffset(12, y)
			obj.Parent = page
			if type(item) == "string" then pool[item] = nil end
			y += h + (isDivider and 8 or 4)
		end
	end
	pages[ti], ends[ti] = page, y
end

-- anything unrecognised (from a future add-on) goes to the end of Misc so it is never lost
do
	local page, y = pages[3], ends[3]
	for _, c in ipairs(frame:GetChildren()) do
		if c:IsA("GuiObject") and c ~= title and c ~= frame:FindFirstChild("ClaudeTabBar") and not c.Name:find("^Page") then
			c.Position = UDim2.fromOffset(12, y)
			c.Parent = page
			y += c.Size.Y.Offset + 4
		end
	end
	ends[3] = y
end
for i, page in ipairs(pages) do
	page.CanvasSize = UDim2.fromOffset(0, ends[i] + 10)
end

-- tab bar
local bar = Instance.new("Frame")
bar.Name = "ClaudeTabBar"
bar.Size = UDim2.new(1, -24, 0, 28)
bar.Position = UDim2.fromOffset(12, 38)
bar.BackgroundTransparency = 1
bar.Parent = frame
local list = Instance.new("UIListLayout")
list.FillDirection = Enum.FillDirection.Horizontal
list.Padding = UDim.new(0, 4)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = bar

local buttons = {}
local function selectTab(i)
	for j, b in ipairs(buttons) do
		local on = j == i
		b.BackgroundColor3 = on and Color3.fromRGB(90, 140, 230) or Color3.fromRGB(44, 44, 54)
		b.TextColor3 = on and Color3.new(1, 1, 1) or Color3.fromRGB(170, 170, 182)
		pages[j].Visible = on
	end
	pages[i].CanvasPosition = Vector2.zero
end
for i, tab in ipairs(TABS) do
	local b = Instance.new("TextButton")
	b.Name = "Tab_" .. tab.name
	b.LayoutOrder = i
	b.Size = UDim2.new(1 / 3, -3, 1, 0)
	b.Text = tab.name
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.AutoButtonColor = false
	b.Parent = bar
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	b.MouseButton1Click:Connect(function() selectTab(i) end)
	buttons[i] = b
end
selectTab(1)

-- "Bruhhub" in the top right corner (left of the X)
local brand = Instance.new("TextLabel")
brand.Name = "BruhhubLabel"
brand.AnchorPoint = Vector2.new(1, 0.5)
brand.Position = UDim2.new(1, -40, 0.5, 0)
brand.Size = UDim2.fromOffset(84, 22)
brand.BackgroundTransparency = 1
brand.Text = "Bruhhub"
brand.Font = Enum.Font.GothamBlack
brand.TextSize = 16
brand.TextColor3 = Color3.fromRGB(120, 165, 255)
brand.TextXAlignment = Enum.TextXAlignment.Right
brand.Parent = title

-- fixed menu size (the pages scroll), kept on screen
frame.Size = UDim2.fromOffset(240, 528)
local vh = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y or 1080
local y0 = math.clamp(frame.AbsolutePosition.Y, 10, math.max(10, vh - 528 - 10))
frame.Position = UDim2.fromOffset(frame.AbsolutePosition.X, y0)

local summary = {}
for i, page in ipairs(pages) do
	local n = 0
	for _, c in ipairs(page:GetChildren()) do if c:IsA("GuiObject") then n += 1 end end
	table.insert(summary, TABS[i].name .. ": " .. n .. " items")
end
return summary
