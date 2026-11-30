local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local lp = Players.LocalPlayer

local parent = (gethui and gethui()) or game:GetService("CoreGui")
local gui = parent:FindFirstChild("ClaudeMenu")
if not gui then return "menu is not open" end
local frame = gui:FindFirstChild("Main")
if not frame then return "menu frame missing" end

local env = (getgenv and getgenv()) or _G
local settings = env.ClaudeMenuSettings
if not settings then return "settings missing" end

-- clean up a previous run of this section
for _, n in ipairs({"FlyDivider", "FlyHeader", "Fly", "Fly Speed"}) do
	local o = frame:FindFirstChild(n)
	if o then o:Destroy() end
end
if env.ClaudeFlyConns then
	for _, c in ipairs(env.ClaudeFlyConns) do pcall(function() c:Disconnect() end) end
end
if env.ClaudeFlyCleanup then pcall(env.ClaudeFlyCleanup) end
local conns = {}
env.ClaudeFlyConns = conns

settings.Fly = false
settings.FlySpeed = 60

frame.Size = UDim2.fromOffset(240, 750)

local divider = Instance.new("Frame")
divider.Name = "FlyDivider"
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.fromOffset(12, 638)
divider.BackgroundColor3 = Color3.fromRGB(60, 60, 72)
divider.BorderSizePixel = 0
divider.Parent = frame

local header = Instance.new("TextLabel")
header.Name = "FlyHeader"
header.Size = UDim2.new(1, -24, 0, 16)
header.Position = UDim2.fromOffset(12, 644)
header.BackgroundTransparency = 1
header.Text = "FLY  (WASD, Space up, Ctrl down)"
header.Font = Enum.Font.GothamBold
header.TextSize = 12
header.TextColor3 = Color3.fromRGB(140, 140, 155)
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = frame

-- Switch
do
	local row = Instance.new("Frame")
	row.Name = "Fly"
	row.Size = UDim2.new(1, -24, 0, 32)
	row.Position = UDim2.fromOffset(12, 664)
	row.BackgroundTransparency = 1
	row.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -60, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = "Fly"
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 14
	label.TextColor3 = Color3.fromRGB(230, 230, 238)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local trackBtn = Instance.new("TextButton")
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
		settings.Fly = on
	end)
end

-- Speed slider
do
	local min, max = 10, 250
	local row = Instance.new("Frame")
	row.Name = "Fly Speed"
	row.Size = UDim2.new(1, -24, 0, 38)
	row.Position = UDim2.fromOffset(12, 700)
	row.BackgroundTransparency = 1
	row.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.6, 0, 0, 16)
	label.BackgroundTransparency = 1
	label.Text = "Fly Speed"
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
		v = math.clamp(math.floor(v + 0.5), min, max)
		local a = (v - min) / (max - min)
		fill.Size = UDim2.new(a, 0, 1, 0)
		knob.Position = UDim2.new(a, 0, 0.5, 0)
		valueLabel.Text = v .. " studs/s"
		settings.FlySpeed = v
	end
	setValue(settings.FlySpeed)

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

-- Fly logic
local bv, bg, flyingHum
local function cleanup()
	if bv then bv:Destroy() bv = nil end
	if bg then bg:Destroy() bg = nil end
	if flyingHum then
		pcall(function() flyingHum.PlatformStand = false end)
		flyingHum = nil
	end
end
env.ClaudeFlyCleanup = cleanup
env.ClaudeFlyState = function() return bv ~= nil end

local function down(k) return UIS:IsKeyDown(k) and 1 or 0 end

table.insert(conns, RunService.Heartbeat:Connect(function()
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local cam = workspace.CurrentCamera

	if not settings.Fly or not hrp or not hum or not cam or hum.Health <= 0 or hum.SeatPart then
		cleanup()
		return
	end

	if not bv or bv.Parent ~= hrp then
		cleanup()
		bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
		bv.Velocity = Vector3.zero
		bv.Parent = hrp
		bg = Instance.new("BodyGyro")
		bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
		bg.P = 9e4
		bg.D = 1e3
		bg.Parent = hrp
		flyingHum = hum
		hum.PlatformStand = true
	end

	local dir = Vector3.zero
	if not UIS:GetFocusedTextBox() then
		local cf = cam.CFrame
		dir = cf.LookVector * (down(Enum.KeyCode.W) - down(Enum.KeyCode.S))
			+ cf.RightVector * (down(Enum.KeyCode.D) - down(Enum.KeyCode.A))
			+ Vector3.yAxis * (math.max(down(Enum.KeyCode.Space), down(Enum.KeyCode.E)) - math.max(down(Enum.KeyCode.LeftControl), down(Enum.KeyCode.Q)))
	end
	bv.Velocity = dir.Magnitude > 0 and dir.Unit * settings.FlySpeed or Vector3.zero

	local look = cam.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude > 0.01 then
		bg.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat)
	end
end))

gui.Destroying:Connect(function()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	cleanup()
end)

return "fly section added"
