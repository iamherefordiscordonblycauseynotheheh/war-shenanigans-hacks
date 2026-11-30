local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local rs = game:GetService("ReplicatedStorage")

local parent = (gethui and gethui()) or game:GetService("CoreGui")
local gui = parent:FindFirstChild("ClaudeMenu")
if not gui then return "menu is not open" end
local frame = gui:FindFirstChild("Main")
if not frame then return "menu frame missing" end

local env = (getgenv and getgenv()) or _G
local settings = env.ClaudeMenuSettings
if not settings then return "settings missing" end

-- undo and clean up a previous run of this section
if env.ClaudeVehicleRestore then pcall(env.ClaudeVehicleRestore) end
for _, n in ipairs({"VehicleDivider", "VehicleHeader", "Vehicle Boost", "Vehicle Speed"}) do
	local o = frame:FindFirstChild(n)
	if o then o:Destroy() end
end
if env.ClaudeVehicleConns then
	for _, c in ipairs(env.ClaudeVehicleConns) do pcall(function() c:Disconnect() end) end
end
local conns = {}
env.ClaudeVehicleConns = conns

-- collect the driving configs the game uses for every ground vehicle
local okc, cfg = pcall(function()
	return require(rs:WaitForChild("VehicleDrive"):WaitForChild("VehicleDriveConfig")).Prediction
end)
if not okc or type(cfg) ~= "table" or not cfg.Profiles then return "couldn't load the vehicle drive config" end

local drives, seen = {}, {}
for _, prof in pairs(cfg.Profiles) do
	local m = rs
	for _, part in ipairs(prof.Module) do m = m and m:FindFirstChild(part) end
	local ok, res = pcall(function() return m and m:IsA("ModuleScript") and require(m) end)
	local drive = ok and res and (prof.Sub and res[prof.Sub] or res)
	if type(drive) == "table" and type(drive.MaxSpeed) == "number" and not seen[drive] then
		seen[drive] = true
		table.insert(drives, {
			t = drive,
			MaxSpeed = drive.MaxSpeed,
			ReverseSpeed = drive.ReverseSpeed,
			Acceleration = drive.Acceleration,
		})
	end
end
if #drives == 0 then return "no vehicle drive configs found" end

local function apply(mult)
	for _, d in ipairs(drives) do
		d.t.MaxSpeed = d.MaxSpeed * mult
		if d.ReverseSpeed then d.t.ReverseSpeed = d.ReverseSpeed * mult end
		if d.Acceleration then d.t.Acceleration = d.Acceleration * mult end
	end
end
local function restore()
	for _, d in ipairs(drives) do
		d.t.MaxSpeed = d.MaxSpeed
		if d.ReverseSpeed then d.t.ReverseSpeed = d.ReverseSpeed end
		if d.Acceleration then d.t.Acceleration = d.Acceleration end
	end
end
env.ClaudeVehicleRestore = restore

settings.VehicleBoost = false
settings.VehicleMult = 1.5

-- keep the whole menu on screen
frame.Size = UDim2.fromOffset(240, 974)
do
	local vh = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y or 1080
	local y = math.clamp(frame.AbsolutePosition.Y, 10, math.max(10, vh - 974 - 10))
	frame.Position = UDim2.fromOffset(frame.AbsolutePosition.X, y)
end

local divider = Instance.new("Frame")
divider.Name = "VehicleDivider"
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.fromOffset(12, 862)
divider.BackgroundColor3 = Color3.fromRGB(60, 60, 72)
divider.BorderSizePixel = 0
divider.Parent = frame

local header = Instance.new("TextLabel")
header.Name = "VehicleHeader"
header.Size = UDim2.new(1, -24, 0, 16)
header.Position = UDim2.fromOffset(12, 868)
header.BackgroundTransparency = 1
header.Text = "VEHICLE SPEED"
header.Font = Enum.Font.GothamBold
header.TextSize = 12
header.TextColor3 = Color3.fromRGB(140, 140, 155)
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = frame

-- Switch
do
	local row = Instance.new("Frame")
	row.Name = "Vehicle Boost"
	row.Size = UDim2.new(1, -24, 0, 32)
	row.Position = UDim2.fromOffset(12, 888)
	row.BackgroundTransparency = 1
	row.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -60, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = "Vehicle Boost"
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 14
	label.TextColor3 = Color3.fromRGB(230, 230, 238)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local trackBtn = Instance.new("TextButton")
	trackBtn.Name = "Switch"
	trackBtn.Size = UDim2.fromOffset(46, 24)
	trackBtn.Position = UDim2.new(1, -46, 0.5, -12)
	trackBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
	trackBtn.Text = ""
	trackBtn.AutoButtonColor = false
	trackBtn.Parent = row
	Instance.new("UICorner", trackBtn).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(18, 18)
	knob.Position = UDim2.fromOffset(3, 3)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.Parent = trackBtn
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local on = false
	trackBtn.MouseButton1Click:Connect(function()
		on = not on
		local info = TweenInfo.new(0.15, Enum.EasingStyle.Quad)
		TweenService:Create(knob, info, {Position = on and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)}):Play()
		TweenService:Create(trackBtn, info, {BackgroundColor3 = on and Color3.fromRGB(70, 160, 90) or Color3.fromRGB(70, 70, 80)}):Play()
		settings.VehicleBoost = on
		if on then apply(settings.VehicleMult) else restore() end
	end)
end

-- Multiplier slider (percent of normal speed)
do
	local min, max = 100, 400
	local row = Instance.new("Frame")
	row.Name = "Vehicle Speed"
	row.Size = UDim2.new(1, -24, 0, 38)
	row.Position = UDim2.fromOffset(12, 924)
	row.BackgroundTransparency = 1
	row.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.6, 0, 0, 16)
	label.BackgroundTransparency = 1
	label.Text = "Speed Multiplier"
	label.Font = Enum.Font.Gotham
	label.TextSize = 13
	label.TextColor3 = Color3.fromRGB(190, 190, 200)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Size = UDim2.new(0.4, 0, 0, 16)
	valueLabel.Position = UDim2.new(0.6, 0, 0, 0)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Font = Enum.Font.GothamMedium
	valueLabel.TextSize = 13
	valueLabel.TextColor3 = Color3.fromRGB(235, 235, 240)
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right
	valueLabel.Parent = row

	local hit = Instance.new("TextButton")
	hit.Size = UDim2.new(1, 0, 0, 18)
	hit.Position = UDim2.fromOffset(0, 18)
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.Parent = row

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, 6)
	bar.Position = UDim2.new(0, 0, 0.5, -3)
	bar.BackgroundColor3 = Color3.fromRGB(60, 60, 72)
	bar.BorderSizePixel = 0
	bar.Parent = hit
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = Color3.fromRGB(90, 140, 230)
	fill.BorderSizePixel = 0
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.Parent = bar
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(14, 14)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.Parent = bar
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local function setValue(v)
		v = math.clamp(math.floor(v / 10 + 0.5) * 10, min, max)
		local a = (v - min) / (max - min)
		fill.Size = UDim2.new(a, 0, 1, 0)
		knob.Position = UDim2.new(a, 0, 0.5, 0)
		valueLabel.Text = v .. "%"
		settings.VehicleMult = v / 100
		if settings.VehicleBoost then apply(settings.VehicleMult) end
	end
	setValue(settings.VehicleMult * 100)

	local active = false
	local function fromInput(input)
		local a = math.clamp((input.Position.X - hit.AbsolutePosition.X) / hit.AbsoluteSize.X, 0, 1)
		setValue(min + a * (max - min))
	end
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			active = true
			fromInput(input)
		end
	end)
	table.insert(conns, UIS.InputChanged:Connect(function(input)
		if active and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			fromInput(input)
		end
	end))
	table.insert(conns, UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			active = false
		end
	end))
end

gui.Destroying:Connect(function()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	restore()
end)

return "vehicle speed section added, " .. #drives .. " drive configs found"
