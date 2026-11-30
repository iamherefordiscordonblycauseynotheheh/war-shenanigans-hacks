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
for _, n in ipairs({"TriggerDivider", "TriggerHeader", "Triggerbot", "Trigger Range"}) do
	local o = frame:FindFirstChild(n)
	if o then o:Destroy() end
end
if env.ClaudeTriggerConns then
	for _, c in ipairs(env.ClaudeTriggerConns) do pcall(function() c:Disconnect() end) end
end
if env.ClaudeTriggerRelease then pcall(env.ClaudeTriggerRelease) end
local conns = {}
env.ClaudeTriggerConns = conns

settings.Trigger = false
settings.TriggerRange = 400

frame.Size = UDim2.fromOffset(240, 638)

local divider = Instance.new("Frame")
divider.Name = "TriggerDivider"
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.fromOffset(12, 526)
divider.BackgroundColor3 = Color3.fromRGB(60, 60, 72)
divider.BorderSizePixel = 0
divider.Parent = frame

local header = Instance.new("TextLabel")
header.Name = "TriggerHeader"
header.Size = UDim2.new(1, -24, 0, 16)
header.Position = UDim2.fromOffset(12, 532)
header.BackgroundTransparency = 1
header.Text = "TRIGGERBOT"
header.Font = Enum.Font.GothamBold
header.TextSize = 12
header.TextColor3 = Color3.fromRGB(140, 140, 155)
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = frame

-- Switch
do
	local row = Instance.new("Frame")
	row.Name = "Triggerbot"
	row.Size = UDim2.new(1, -24, 0, 32)
	row.Position = UDim2.fromOffset(12, 552)
	row.BackgroundTransparency = 1
	row.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -60, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = "Auto Fire"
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
		settings.Trigger = on
	end)
end

-- Range slider
do
	local min, max = 20, 1500
	local row = Instance.new("Frame")
	row.Name = "Trigger Range"
	row.Size = UDim2.new(1, -24, 0, 38)
	row.Position = UDim2.fromOffset(12, 588)
	row.BackgroundTransparency = 1
	row.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.6, 0, 0, 16)
	label.BackgroundTransparency = 1
	label.Text = "Fire Range"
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
		valueLabel.Text = v .. " studs"
		settings.TriggerRange = v
	end
	setValue(settings.TriggerRange)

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

-- Auto fire logic
local pressed = false
local function release()
	if pressed then
		pressed = false
		pcall(mouse1release)
	end
end
env.ClaudeTriggerRelease = release
env.ClaudeTriggerState = function() return pressed end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function overMenu(m)
	if not (frame.Visible and gui.Parent) then return false end
	local p, s = frame.AbsolutePosition, frame.AbsoluteSize
	return m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y
end

local function onTarget()
	local cam = workspace.CurrentCamera
	local myChar = lp.Character
	local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
	if not cam or not myHum or myHum.Health <= 0 then return false end
	if UIS:GetFocusedTextBox() then return false end
	local m = UIS:GetMouseLocation()
	if overMenu(m) then return false end

	rayParams.FilterDescendantsInstances = {myChar}
	local ray = cam:ViewportPointToRay(m.X, m.Y)
	local hit = workspace:Raycast(ray.Origin, ray.Direction * settings.TriggerRange, rayParams)
	if not hit then return false end

	local model = hit.Instance:FindFirstAncestorOfClass("Model")
	if not model then return false end
	local plr = Players:GetPlayerFromCharacter(model)
	if not plr or plr == lp then return false end
	if plr.Team ~= settings.TargetTeam then return false end

	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	if hum.SeatPart then return false end -- target is in a vehicle: don't fire
	return true
end

table.insert(conns, RunService.Heartbeat:Connect(function()
	if not settings.Trigger then
		release()
		return
	end
	local ok, res = pcall(onTarget)
	if not ok then
		env.ClaudeMenuLastError = tostring(res)
		release()
		return
	end
	if res then
		if not pressed then
			pressed = true
			pcall(mouse1press)
		end
	else
		release()
	end
end))

gui.Destroying:Connect(function()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	release()
end)

return "auto fire section added"
