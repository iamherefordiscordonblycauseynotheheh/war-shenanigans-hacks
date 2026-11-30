local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Teams = game:GetService("Teams")
local lp = Players.LocalPlayer

local function getParent()
	if gethui then
		local ok, h = pcall(gethui)
		if ok and h then return h end
	end
	local ok, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok and cg then return cg end
	return lp:WaitForChild("PlayerGui")
end

local parent = getParent()
local old = parent:FindFirstChild("ClaudeMenu")
if old then old:Destroy() end
pcall(function() RunService:UnbindFromRenderStep("ClaudeAutoAim") end)
pcall(function() RunService:UnbindFromRenderStep("ClaudeESP") end)

local env = (getgenv and getgenv()) or _G
local settings = {
	AutoAim = false,
	RotationSpeed = 50,
	Accuracy = 100,
	ShowFOV = false,
	FOVSize = 150,
	TargetTeam = nil,
	ESPVehicles = false,
	ESPBlack = false,
	ESPGreen = false,
}
env.ClaudeMenuSettings = settings
env.ClaudeMenuLastError = nil

local gui = Instance.new("ScreenGui")
gui.Name = "ClaudeMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

local alive = true
local conns = {}
local function track(c) table.insert(conns, c) return c end
gui.Destroying:Connect(function()
	alive = false
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	pcall(function() RunService:UnbindFromRenderStep("ClaudeAutoAim") end)
	pcall(function() RunService:UnbindFromRenderStep("ClaudeESP") end)
end)

-- ESP layer (2D boxes, drawn behind the menu)
local espLayer = Instance.new("Frame")
espLayer.Name = "ESPLayer"
espLayer.Size = UDim2.fromScale(1, 1)
espLayer.BackgroundTransparency = 1
espLayer.BorderSizePixel = 0
espLayer.ZIndex = 0
espLayer.Parent = gui

-- FOV circle
local circle = Instance.new("Frame")
circle.Name = "FOVCircle"
circle.AnchorPoint = Vector2.new(0.5, 0.5)
circle.Position = UDim2.fromScale(0.5, 0.5)
circle.Size = UDim2.fromOffset(settings.FOVSize * 2, settings.FOVSize * 2)
circle.BackgroundTransparency = 1
circle.Visible = false
circle.ZIndex = 1
circle.Parent = gui
Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)
local cStroke = Instance.new("UIStroke", circle)
cStroke.Color = Color3.new(1, 1, 1)
cStroke.Thickness = 2

-- Main frame
local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(240, 406)
frame.Position = UDim2.new(0.5, -120, 0.5, -203)
frame.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
frame.BorderSizePixel = 0
frame.ZIndex = 10
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(70, 70, 85)
stroke.Thickness = 1

-- Title bar
local title = Instance.new("Frame")
title.Name = "TitleBar"
title.Size = UDim2.new(1, 0, 0, 34)
title.BackgroundColor3 = Color3.fromRGB(38, 38, 46)
title.BorderSizePixel = 0
title.Parent = frame
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 10)
local fix = Instance.new("Frame")
fix.Size = UDim2.new(1, 0, 0, 10)
fix.Position = UDim2.new(0, 0, 1, -10)
fix.BackgroundColor3 = title.BackgroundColor3
fix.BorderSizePixel = 0
fix.Parent = title

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -44, 1, 0)
titleLabel.Position = UDim2.fromOffset(12, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Menu  (RShift)"
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 15
titleLabel.TextColor3 = Color3.fromRGB(235, 235, 240)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = title

local close = Instance.new("TextButton")
close.Name = "Close"
close.Size = UDim2.fromOffset(26, 26)
close.Position = UDim2.new(1, -30, 0, 4)
close.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
close.Text = "X"
close.Font = Enum.Font.GothamBold
close.TextSize = 14
close.TextColor3 = Color3.new(1, 1, 1)
close.Parent = title
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
close.MouseButton1Click:Connect(function() gui:Destroy() end)

-- Team selector (click to cycle)
do
	local teams = Teams:GetTeams()
	local idx = 1
	for i, t in ipairs(teams) do
		if t ~= lp.Team then idx = i break end
	end
	settings.TargetTeam = teams[idx]

	local row = Instance.new("Frame")
	row.Name = "TargetTeam"
	row.Size = UDim2.new(1, -24, 0, 32)
	row.Position = UDim2.fromOffset(12, 44)
	row.BackgroundTransparency = 1
	row.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -120, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = "Target Team"
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 14
	label.TextColor3 = Color3.fromRGB(230, 230, 238)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(110, 26)
	btn.Position = UDim2.new(1, -110, 0.5, -13)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.AutoButtonColor = true
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	local bs = Instance.new("UIStroke", btn)
	bs.Color = Color3.fromRGB(90, 90, 105)

	local function refresh()
		local t = settings.TargetTeam
		if t then
			btn.Text = t.Name
			btn.BackgroundColor3 = t.TeamColor.Color
			btn.TextStrokeTransparency = 0.4
		else
			btn.Text = "No teams"
			btn.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
		end
	end
	refresh()

	btn.MouseButton1Click:Connect(function()
		local list = Teams:GetTeams()
		if #list == 0 then return end
		idx = (idx % #list) + 1
		settings.TargetTeam = list[idx]
		refresh()
	end)
end

-- Switch builder
local function makeSwitch(name, y, onChange)
	local row = Instance.new("Frame")
	row.Name = name
	row.Size = UDim2.new(1, -24, 0, 32)
	row.Position = UDim2.fromOffset(12, y)
	row.BackgroundTransparency = 1
	row.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -60, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = name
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
		onChange(on)
	end)
end

-- Slider builder
local activeSlider
local function makeSlider(name, y, min, max, default, suffix, onChange)
	local row = Instance.new("Frame")
	row.Name = name
	row.Size = UDim2.new(1, -24, 0, 38)
	row.Position = UDim2.fromOffset(12, y)
	row.BackgroundTransparency = 1
	row.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.65, 0, 0, 16)
	label.BackgroundTransparency = 1
	label.Text = name
	label.Font = Enum.Font.Gotham
	label.TextSize = 13
	label.TextColor3 = Color3.fromRGB(190, 190, 200)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Size = UDim2.new(0.35, 0, 0, 16)
	valueLabel.Position = UDim2.new(0.65, 0, 0, 0)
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
		valueLabel.Text = tostring(v) .. (suffix or "")
		onChange(v)
	end
	setValue(default)

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			activeSlider = {hit = hit, min = min, max = max, set = setValue}
			local a = math.clamp((input.Position.X - hit.AbsolutePosition.X) / hit.AbsoluteSize.X, 0, 1)
			setValue(min + a * (max - min))
		end
	end)
end

-- Layout
makeSwitch("Auto Aim", 80, function(on) settings.AutoAim = on end)
makeSlider("Rotation Speed", 116, 1, 100, settings.RotationSpeed, "", function(v) settings.RotationSpeed = v end)
makeSlider("Accuracy", 156, 1, 100, settings.Accuracy, "%", function(v) settings.Accuracy = v end)
makeSwitch("Show FOV Circle", 202, function(on)
	settings.ShowFOV = on
	circle.Visible = on
end)
makeSlider("FOV Size", 238, 20, 500, settings.FOVSize, " px", function(v)
	settings.FOVSize = v
	circle.Size = UDim2.fromOffset(v * 2, v * 2)
end)

-- ESP section header
local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.fromOffset(12, 282)
divider.BackgroundColor3 = Color3.fromRGB(60, 60, 72)
divider.BorderSizePixel = 0
divider.Parent = frame
local espHeader = Instance.new("TextLabel")
espHeader.Size = UDim2.new(1, -24, 0, 16)
espHeader.Position = UDim2.fromOffset(12, 288)
espHeader.BackgroundTransparency = 1
espHeader.Text = "ESP"
espHeader.Font = Enum.Font.GothamBold
espHeader.TextSize = 12
espHeader.TextColor3 = Color3.fromRGB(140, 140, 155)
espHeader.TextXAlignment = Enum.TextXAlignment.Left
espHeader.Parent = frame

makeSwitch("Vehicles", 308, function(on) settings.ESPVehicles = on end)
makeSwitch("BlackCorp Players", 340, function(on) settings.ESPBlack = on end)
makeSwitch("GreenCorp Players", 372, function(on) settings.ESPGreen = on end)

-- Window dragging
local dragging, dragStart, startPos
title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
	end
end)

track(UIS.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		if dragging then
			local d = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		elseif activeSlider then
			local s = activeSlider
			local a = math.clamp((input.Position.X - s.hit.AbsolutePosition.X) / s.hit.AbsoluteSize.X, 0, 1)
			s.set(s.min + a * (s.max - s.min))
		end
	end
end))

track(UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
		activeSlider = nil
	end
end))

track(UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		frame.Visible = not frame.Visible
	end
end))

-- Auto aim (targets torso)
local function aimPart(char)
	return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
end

local function getTarget(cam)
	local team = settings.TargetTeam
	if not team then return nil end
	local center = cam.ViewportSize / 2
	local mouse = UIS:GetMouseLocation()
	local best, bestDist
	for _, plr in ipairs(team:GetPlayers()) do
		if plr ~= lp then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local part = char and aimPart(char)
			if hum and part and hum.Health > 0 then
				local pos, onScreen = cam:WorldToViewportPoint(part.Position)
				if onScreen and pos.Z > 0 then
					local p2 = Vector2.new(pos.X, pos.Y)
					if (p2 - center).Magnitude <= settings.FOVSize then
						local d = (p2 - mouse).Magnitude
						if not bestDist or d < bestDist then
							best, bestDist = part, d
						end
					end
				end
			end
		end
	end
	return best
end

local noiseOffset, noiseTick = Vector3.zero, 0
RunService:BindToRenderStep("ClaudeAutoAim", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if not settings.AutoAim then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local part = getTarget(cam)
	if not part then return end

	local now = os.clock()
	if now - noiseTick > 0.25 then
		noiseTick = now
		local spread = (100 - settings.Accuracy) / 100 * 3
		noiseOffset = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2 * spread
	end

	local goal = CFrame.lookAt(cam.CFrame.Position, part.Position + noiseOffset)
	local speed = settings.RotationSpeed
	if speed >= 100 then
		cam.CFrame = goal
	else
		local alpha = 1 - math.exp(-(speed / 100 * 25) * dt)
		cam.CFrame = cam.CFrame:Lerp(goal, alpha)
	end
end)

-- ESP (2D boxes projected onto the screen)
local TEAM_COLORS = {
	GreenCorp = Color3.fromRGB(80, 220, 110),
	BlackCorp = Color3.fromRGB(235, 70, 70),
}
local NEUTRAL = Color3.fromRGB(240, 240, 240)
local entries = {}

local function removeEntry(inst)
	local e = entries[inst]
	if e then
		pcall(function() e.box:Destroy() end)
		entries[inst] = nil
	end
end

local function makeEntry(inst, kind, root, name)
	local box = Instance.new("Frame")
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.Visible = false
	box.Parent = espLayer
	local st = Instance.new("UIStroke")
	st.Thickness = 1.5
	st.Parent = box
	local lbl = Instance.new("TextLabel")
	lbl.AnchorPoint = Vector2.new(0.5, 1)
	lbl.Position = UDim2.new(0.5, 0, 0, -2)
	lbl.Size = UDim2.fromOffset(240, 16)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 13
	lbl.TextStrokeTransparency = 0.3
	lbl.Parent = box
	local e = {
		box = box, stroke = st, label = lbl, kind = kind, root = root, name = name,
		color = NEUTRAL, boundTick = os.clock() - math.random() * 2, textTick = 0,
	}
	entries[inst] = e
	return e
end

local function vehicleTeam(m)
	local f = m:GetAttribute("Faction") or m:GetAttribute("PaintedFaction") or m:GetAttribute("AAFaction")
	if f then return f end
	local base = m:GetAttribute("QuartermasterBase") or m:GetAttribute("HelicopterBase")
		or m:GetAttribute("JetBase") or m:GetAttribute("Base") or m:GetAttribute("DroneQuartermasterBase")
	if base == "Alpha" then return "BlackCorp" elseif base == "Beta" then return "GreenCorp" end
	local sp = m:GetAttribute("SpawnCFrame")
	if typeof(sp) == "CFrame" then return sp.X < 0 and "BlackCorp" or "GreenCorp" end
	return nil
end

local function rebuild()
	local seen = {}
	local boundBudget = 4 -- max bounding-box computations per pass (avoids lag spikes)

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= lp and plr.Team then
			local tn = plr.Team.Name
			local want = (tn == "BlackCorp" and settings.ESPBlack) or (tn == "GreenCorp" and settings.ESPGreen)
			local char = plr.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if want and hrp and hum and hum.Health > 0 then
				seen[char] = true
				local e = entries[char]
				if e and e.root ~= hrp then removeEntry(char) e = nil end
				if not e then e = makeEntry(char, "player", hrp, plr.DisplayName) end
				e.color = TEAM_COLORS[tn] or NEUTRAL
			end
		end
	end

	if settings.ESPVehicles then
		local now = os.clock()
		for _, m in ipairs(workspace:GetChildren()) do
			if m:IsA("Model") and m:GetAttribute("MaxHealth") and not m:FindFirstChildOfClass("Humanoid") then
				local prim = m.PrimaryPart
				if prim then
					seen[m] = true
					local e = entries[m]
					if e and e.root ~= prim then removeEntry(m) e = nil end
					if not e then e = makeEntry(m, "vehicle", prim, m.Name) end
					e.color = TEAM_COLORS[vehicleTeam(m)] or NEUTRAL
					e.model = m
					if boundBudget > 0 and (not e.bsize or now - e.boundTick > 2) then
						boundBudget -= 1
						e.boundTick = now
						local cf, size = m:GetBoundingBox()
						e.boffset = prim.CFrame:ToObjectSpace(cf)
						e.bsize = size
					end
				end
			end
		end
	end

	for inst in pairs(entries) do
		if not seen[inst] or not inst.Parent then
			removeEntry(inst)
		end
	end
end

task.spawn(function()
	while alive do
		local ok, err = pcall(rebuild)
		if not ok then env.ClaudeMenuLastError = tostring(err) end
		task.wait(0.25)
	end
end)

-- returns screen rect of a 3D box, or nil if any corner is behind the camera
local function projectBox(cam, cf, size)
	local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	for sx = -1, 1, 2 do
		for sy = -1, 1, 2 do
			for sz = -1, 1, 2 do
				local v = cam:WorldToViewportPoint(cf:PointToWorldSpace(Vector3.new(hx * sx, hy * sy, hz * sz)))
				if v.Z <= 0 then return nil end
				if v.X < minX then minX = v.X end
				if v.Y < minY then minY = v.Y end
				if v.X > maxX then maxX = v.X end
				if v.Y > maxY then maxY = v.Y end
			end
		end
	end
	return minX, minY, maxX, maxY
end

local function updateESP()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vs = cam.ViewportSize
	local camPos = cam.CFrame.Position
	local now = os.clock()
	for _, e in pairs(entries) do
		local root = e.root
		local minX, minY, maxX, maxY
		if root and root.Parent then
			if e.kind == "player" then
				local c = root.Position
				local top = cam:WorldToViewportPoint(c + Vector3.new(0, 2.75, 0))
				local bot = cam:WorldToViewportPoint(c - Vector3.new(0, 3, 0))
				if top.Z > 0 and bot.Z > 0 then
					local h = math.abs(bot.Y - top.Y)
					local w = h * 0.55
					minX, maxX = top.X - w / 2, top.X + w / 2
					minY, maxY = math.min(top.Y, bot.Y), math.max(top.Y, bot.Y)
				end
			elseif e.bsize then
				minX, minY, maxX, maxY = projectBox(cam, root.CFrame * e.boffset, e.bsize)
				if not minX then
					-- some corners are behind the camera (very close): small marker at the center instead
					local c = cam:WorldToViewportPoint(root.Position)
					if c.Z > 0 then
						minX, maxX, minY, maxY = c.X - 14, c.X + 14, c.Y - 14, c.Y + 14
					end
				end
			end
		end
		if minX and maxX > 0 and minX < vs.X and maxY > 0 and minY < vs.Y then
			e.box.Visible = true
			e.box.Position = UDim2.fromOffset(minX, minY)
			e.box.Size = UDim2.fromOffset(math.max(maxX - minX, 4), math.max(maxY - minY, 4))
			e.stroke.Color = e.color
			e.label.TextColor3 = e.color
			if now - e.textTick > 0.1 then
				e.textTick = now
				local text = e.name
				if e.kind == "vehicle" and e.model then
					local hp, mhp = e.model:GetAttribute("Health"), e.model:GetAttribute("MaxHealth")
					if hp and mhp then text = text .. "  " .. math.floor(hp) .. "/" .. math.floor(mhp) end
				end
				e.label.Text = text .. "  [" .. math.floor((camPos - root.Position).Magnitude) .. "]"
			end
		else
			e.box.Visible = false
		end
	end
end

-- runs after the camera and auto aim have moved the camera, so boxes never lag behind
RunService:BindToRenderStep("ClaudeESP", Enum.RenderPriority.Camera.Value + 2, function()
	local ok, err = pcall(updateESP)
	if not ok then env.ClaudeMenuLastError = tostring(err) end
end)

return "ok"
