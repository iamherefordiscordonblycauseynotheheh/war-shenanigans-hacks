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
for _, n in ipairs({"DodgeDivider", "DodgeHeader", "Auto Dodge", "Dodge Speed"}) do
	local o = frame:FindFirstChild(n)
	if o then o:Destroy() end
end
if env.ClaudeDodgeConns then
	for _, c in ipairs(env.ClaudeDodgeConns) do pcall(function() c:Disconnect() end) end
end
if env.ClaudeDodgeCleanup then pcall(env.ClaudeDodgeCleanup) end
pcall(function() RunService:UnbindFromRenderStep("ClaudeDodge") end)
local conns = {}
env.ClaudeDodgeConns = conns

settings.Dodge = false
settings.DodgeSpeed = 70
env.ClaudeDodgeCount = 0
env.ClaudeDodgeLog = "none yet"

frame.Size = UDim2.fromOffset(240, 862)

local divider = Instance.new("Frame")
divider.Name = "DodgeDivider"
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.fromOffset(12, 750)
divider.BackgroundColor3 = Color3.fromRGB(60, 60, 72)
divider.BorderSizePixel = 0
divider.Parent = frame

local header = Instance.new("TextLabel")
header.Name = "DodgeHeader"
header.Size = UDim2.new(1, -24, 0, 16)
header.Position = UDim2.fromOffset(12, 756)
header.BackgroundTransparency = 1
header.Text = "AUTO DODGE"
header.Font = Enum.Font.GothamBold
header.TextSize = 12
header.TextColor3 = Color3.fromRGB(140, 140, 155)
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = frame

-- Switch
do
	local row = Instance.new("Frame")
	row.Name = "Auto Dodge"
	row.Size = UDim2.new(1, -24, 0, 32)
	row.Position = UDim2.fromOffset(12, 776)
	row.BackgroundTransparency = 1
	row.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -60, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = "Auto Dodge"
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
		settings.Dodge = on
	end)
end

-- Dodge speed slider
do
	local min, max = 30, 120
	local row = Instance.new("Frame")
	row.Name = "Dodge Speed"
	row.Size = UDim2.new(1, -24, 0, 38)
	row.Position = UDim2.fromOffset(12, 812)
	row.BackgroundTransparency = 1
	row.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.6, 0, 0, 16)
	label.BackgroundTransparency = 1
	label.Text = "Dodge Speed"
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
		valueLabel.Text = v .. " speed"
		settings.DodgeSpeed = v
	end
	setValue(settings.DodgeSpeed)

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

-- ===== Dodge logic =====
local gp = RaycastParams.new()
gp.FilterType = Enum.RaycastFilterType.Exclude
local wallP = RaycastParams.new()
wallP.FilterType = Enum.RaycastFilterType.Exclude
wallP.RespectCanCollide = true

local function baseFilter()
	local list = {lp.Character}
	for _, n in ipairs({"BulletEffects", "ClientDebris"}) do
		local f = workspace:FindFirstChild(n)
		if f then table.insert(list, f) end
	end
	return list
end

-- height of solid ground below a point, or nil if there is none (air, water, a player)
local function groundAt(x, z, refY)
	local r = workspace:Raycast(Vector3.new(x, refY + 3, z), Vector3.new(0, -16, 0), gp)
	if not r then return nil end
	if r.Material == Enum.Material.Water then return nil end
	local m = r.Instance:FindFirstAncestorOfClass("Model")
	if m and m:FindFirstChildOfClass("Humanoid") then return nil end
	return r.Position.Y
end

-- t = flat unit vector of the threat (the way the shot travels, or away from a grenade)
local function chooseDodge(hrp, t, D, away)
	local filter = baseFilter()
	gp.FilterDescendantsInstances = filter
	wallP.FilterDescendantsInstances = filter
	local p0 = hrp.Position
	local g0 = groundAt(p0.X, p0.Z, p0.Y)
	if not g0 then return nil end
	local r = t:Cross(Vector3.yAxis)
	local cands
	if away then
		cands = {t, (t + r * 0.7).Unit, (t - r * 0.7).Unit, r, -r}
	else
		cands = {r, -r, (r + t * 0.6).Unit, (-r + t * 0.6).Unit}
	end
	local best, bestScore
	for _, dir in ipairs(cands) do
		local ok = not workspace:Raycast(p0, dir * (D + 1), wallP)
		if ok then
			for _, f in ipairs({0.34, 0.67, 1}) do
				local gy = groundAt(p0.X + dir.X * D * f, p0.Z + dir.Z * D * f, p0.Y)
				if not gy or math.abs(gy - g0) > 3.5 then ok = false break end
			end
		end
		if ok then
			local score = (away and dir:Dot(t) or math.abs(dir:Dot(r))) + math.random() * 0.05
			if not bestScore or score > bestScore then best, bestScore = dir, score end
		end
	end
	if not best then return nil end
	return best, p0 + best * D
end

local state = {active = false}
local cooldownUntil = 0

local function endDodge()
	if not state.active then return end
	state.active = false
	local hum = state.hum
	if state.wasBoost then
		settings.WalkSpeed = state.prevWS
	elseif hum and hum.Parent then
		hum.WalkSpeed = state.origWS
	end
	if hum and hum.Parent then pcall(function() hum:Move(Vector3.zero, false) end) end
end
env.ClaudeDodgeCleanup = endDodge

local function startDodge(hum, dir, target, reason)
	state.active = true
	state.t0 = os.clock()
	state.dir = dir
	state.target = target
	state.hum = hum
	state.wasBoost = settings.SpeedBoost and true or false
	state.prevWS = settings.WalkSpeed
	state.origWS = hum.WalkSpeed
	if state.wasBoost then settings.WalkSpeed = math.max(settings.WalkSpeed or 0, settings.DodgeSpeed) end
	cooldownUntil = os.clock() + 1.2
	env.ClaudeDodgeCount += 1
	env.ClaudeDodgeLog = reason .. " @ " .. string.format("%.1f", os.clock())
end

RunService:BindToRenderStep("ClaudeDodge", Enum.RenderPriority.Input.Value + 1, function()
	if not state.active then return end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = state.hum
	if not hrp or not hum or not hum.Parent or hum.Health <= 0 or hum.SeatPart or settings.Fly then
		endDodge()
		return
	end
	local flat = Vector3.new(state.target.X - hrp.Position.X, 0, state.target.Z - hrp.Position.Z)
	if os.clock() - state.t0 > 0.8 or flat.Magnitude < 1.5 then
		endDodge()
		return
	end
	if not state.wasBoost then hum.WalkSpeed = settings.DodgeSpeed end
	hum:Move(flat.Unit, false)
end)

local function readyChar(ignoreSwitch)
	if not ignoreSwitch and not settings.Dodge then return end
	if state.active or os.clock() < cooldownUntil or settings.Fly then return end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 or hum.SeatPart then return end
	return hrp, hum
end

-- enemy gunfire: ejected casings tell us who is shooting
local firing = {}
local be = workspace:FindFirstChild("BulletEffects")
if be then
	table.insert(conns, be.ChildAdded:Connect(function(p)
		if p.Name ~= "Casing" or not p:IsA("BasePart") then return end
		local pos = p.Position
		local best, bd
		for _, plr in ipairs(Players:GetPlayers()) do
			local head = plr.Character and plr.Character:FindFirstChild("Head")
			if head then
				local d = (head.Position - pos).Magnitude
				if d < 9 and (not bd or d < bd) then best, bd = plr, d end
			end
		end
		if best and best ~= lp and best.Team ~= lp.Team then
			firing[best] = os.clock()
		end
	end))
end

local aimParams = RaycastParams.new()
aimParams.FilterType = Enum.RaycastFilterType.Exclude
aimParams.RespectCanCollide = true

local handledGrenades = setmetatable({}, {__mode = "k"})
local grenadeTick = 0

table.insert(conns, RunService.Heartbeat:Connect(function()
	local hrp, hum = readyChar(false)
	if not hrp then return end
	local now = os.clock()

	-- 1) enemies firing in our direction
	for plr, t in pairs(firing) do
		if now - t > 0.35 or not plr.Parent then
			firing[plr] = nil
		else
			local char = plr.Character
			local head = char and char:FindFirstChild("Head")
			local eh = char and char:FindFirstChildOfClass("Humanoid")
			if head and eh and eh.Health > 0 and not eh.SeatPart then
				local toMe = Vector3.new(hrp.Position.X - head.Position.X, 0, hrp.Position.Z - head.Position.Z)
				local look = Vector3.new(head.CFrame.LookVector.X, 0, head.CFrame.LookVector.Z)
				local dist = toMe.Magnitude
				if dist > 3 and dist < 300 and look.Magnitude > 0.2 then
					look = look.Unit
					local along = toMe:Dot(look)
					if along > 0 and (toMe - look * along).Magnitude <= 6 then
						-- line of sight check
						local filter = baseFilter()
						table.insert(filter, char)
						aimParams.FilterDescendantsInstances = filter
						local blocked = workspace:Raycast(head.Position, hrp.Position - head.Position, aimParams)
						if not blocked then
							local dir, target = chooseDodge(hrp, toMe.Unit, 14, false)
							if dir then
								startDodge(hum, dir, target, "shot from " .. plr.Name)
								return
							end
						end
					end
				end
			end
		end
	end

	-- 2) enemy grenades close to us
	if now - grenadeTick > 0.1 then
		grenadeTick = now
		for _, m in ipairs(workspace:GetChildren()) do
			if m.Name == "ThrownGrenade" and not handledGrenades[m] then
				local pos = m:IsA("Model") and m:GetPivot().Position or (m:IsA("BasePart") and m.Position)
				if pos then
					local id = m:GetAttribute("ProgressionAttackerId")
					local thrower = type(id) == "number" and Players:GetPlayerByUserId(id) or nil
					local friendly = thrower and (thrower == lp or thrower.Team == lp.Team)
					local away = Vector3.new(hrp.Position.X - pos.X, 0, hrp.Position.Z - pos.Z)
					if not friendly and away.Magnitude < 30 then
						handledGrenades[m] = true
						local t = away.Magnitude > 0.1 and away.Unit or Vector3.new(1, 0, 0)
						local dir, target = chooseDodge(hrp, t, 32, true)
						if dir then
							startDodge(hum, dir, target, "grenade")
							return
						end
					end
				end
			end
		end
	end
end))

-- manual test hook: pretend a shot travels in direction `d`
env.ClaudeDodgeTest = function(d)
	local hrp, hum = readyChar(true)
	if not hrp then return "not ready" end
	local t = Vector3.new(d.X, 0, d.Z).Unit
	local dir, target = chooseDodge(hrp, t, 14, false)
	if not dir then return "no safe ground to dodge to" end
	startDodge(hum, dir, target, "test")
	return "dodging toward " .. tostring(target)
end

gui.Destroying:Connect(function()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	endDodge()
	pcall(function() RunService:UnbindFromRenderStep("ClaudeDodge") end)
end)

return "auto dodge section added"
