-- bashay dawr script (Mobile Client Utility - Steal a Brainrot)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local ProximityPromptService = game:GetService("ProximityPromptService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local GuiService = game:GetService("GuiService")

local player = Players.LocalPlayer
local speedPresets = {18, 22, 26}
local speedIdx = 2
local currentSpeed = speedPresets[speedIdx]
local SAFE_JUMP = 68
local savedBaseCFrame = nil

if player:WaitForChild("PlayerGui"):FindFirstChild("BashayDawrScript") then
	player.PlayerGui.BashayDawrScript:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "BashayDawrScript"
gui.ResetOnSpawn = false
gui.Parent = player.PlayerGui

-- Direction arrow for nearest player
local arrow = Instance.new("TextLabel")
arrow.Size = UDim2.new(0, 120, 0, 26)
arrow.Position = UDim2.new(0.5, -60, 0.14, 0)
arrow.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
arrow.BackgroundTransparency = 0.25
arrow.Text = ""
arrow.TextColor3 = Color3.fromRGB(255, 95, 95)
arrow.Font = Enum.Font.GothamBlack
arrow.TextSize = 13
arrow.Visible = false
arrow.Parent = gui

local arrowCorner = Instance.new("UICorner")
arrowCorner.CornerRadius = UDim.new(0, 8)
arrowCorner.Parent = arrow

local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 130, 0, 34)
miniBtn.Position = UDim2.new(0, 12, 0.5, -17)
miniBtn.BackgroundColor3 = Color3.fromRGB(32, 135, 98)
miniBtn.Text = "bashay dawr script"
miniBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
miniBtn.Font = Enum.Font.GothamBlack
miniBtn.TextSize = 11
miniBtn.Active = true
miniBtn.Draggable = true
miniBtn.Parent = gui

local mCorner = Instance.new("UICorner")
mCorner.CornerRadius = UDim.new(0, 8)
mCorner.Parent = miniBtn

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 304, 0, 440)
main.Position = UDim2.new(0.5, -152, 0.5, -220)
main.BackgroundColor3 = Color3.fromRGB(15, 16, 23)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2
stroke.Color = Color3.fromRGB(90, 120, 255)
stroke.Parent = main

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 44)
header.BackgroundColor3 = Color3.fromRGB(34, 37, 56)
header.BorderSizePixel = 0
header.Parent = main

local hCorner = Instance.new("UICorner")
hCorner.CornerRadius = UDim.new(0, 14)
hCorner.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -86, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "bashay dawr script"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBlack
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.new(0, 32, 0, 28)
hideBtn.Position = UDim2.new(1, -76, 0.5, -14)
hideBtn.BackgroundColor3 = Color3.fromRGB(65, 70, 95)
hideBtn.Text = "-"
hideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hideBtn.Font = Enum.Font.GothamBold
hideBtn.TextSize = 15
hideBtn.Parent = header

local hideCorner = Instance.new("UICorner")
hideCorner.CornerRadius = UDim.new(0, 6)
hideCorner.Parent = hideBtn

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 32, 0, 28)
closeBtn.Position = UDim2.new(1, -40, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(175, 45, 60)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Parent = header

local cCorner = Instance.new("UICorner")
cCorner.CornerRadius = UDim.new(0, 6)
cCorner.Parent = closeBtn

hideBtn.MouseButton1Click:Connect(function() main.Visible = false end)
miniBtn.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

local statsLabel = Instance.new("TextLabel")
statsLabel.Size = UDim2.new(1, -20, 0, 44)
statsLabel.Position = UDim2.new(0, 10, 0, 50)
statsLabel.BackgroundColor3 = Color3.fromRGB(25, 28, 40)
statsLabel.Text = "Booting bashay dawr script..."
statsLabel.TextColor3 = Color3.fromRGB(180, 240, 200)
statsLabel.Font = Enum.Font.GothamMedium
statsLabel.TextSize = 11
statsLabel.TextWrapped = true
statsLabel.Parent = main

local sCorner = Instance.new("UICorner")
sCorner.CornerRadius = UDim.new(0, 8)
sCorner.Parent = statsLabel

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -16, 1, -106)
scroll.Position = UDim2.new(0, 8, 0, 100)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 4
scroll.CanvasSize = UDim2.new(0, 0, 0, 1460)
scroll.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Parent = scroll

local function makeToggle(text, callback)
	local state = false
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -8, 0, 38)
	btn.BackgroundColor3 = Color3.fromRGB(43, 47, 66)
	btn.Text = text .. ": OFF"
	btn.TextColor3 = Color3.fromRGB(240, 240, 248)
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 13
	btn.Parent = scroll

	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(0, 8)
	bc.Parent = btn

	btn.MouseButton1Click:Connect(function()
		state = not state
		btn.Text = text .. (state and ": ON" or ": OFF")
		btn.BackgroundColor3 = state and Color3.fromRGB(32, 135, 98) or Color3.fromRGB(43, 47, 66)
		callback(state)
	end)
	return btn
end

local function makeAction(text, color, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -8, 0, 38)
	btn.BackgroundColor3 = color or Color3.fromRGB(66, 56, 108)
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.Parent = scroll

	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(0, 8)
	bc.Parent = btn

	btn.MouseButton1Click:Connect(callback)
	return btn
end

-- 1. Speed & Presets
local speedOn = false
local speedBtn = makeToggle("Safe Speed (" .. currentSpeed .. ")", function(s) speedOn = s end)

makeAction("Cycle Speed (18 / 22 / 26)", Color3.fromRGB(50, 82, 126), function()
	speedIdx = (speedIdx % #speedPresets) + 1
	currentSpeed = speedPresets[speedIdx]
	speedBtn.Text = "Safe Speed (" .. currentSpeed .. ")" .. (speedOn and ": ON" or ": OFF")
	statsLabel.Text = "Speed set to " .. currentSpeed
end)

-- 2. Jump / Noclip / Fly
local jumpOn = false
makeToggle("Safe Jump (" .. SAFE_JUMP .. ")", function(s) jumpOn = s end)

local noclipOn = false
makeToggle("Noclip", function(s) noclipOn = s end)

local flyOn = false
local bodyVel, bodyGyro
local function setFly(enabled)
	flyOn = enabled
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if enabled and root and hum then
		hum.PlatformStand = true
		bodyVel = Instance.new("BodyVelocity")
		bodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		bodyVel.Velocity = Vector3.zero
		bodyVel.Parent = root

		bodyGyro = Instance.new("BodyGyro")
		bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
		bodyGyro.P = 2500
		bodyGyro.CFrame = root.CFrame
		bodyGyro.Parent = root
	else
		if bodyVel then bodyVel:Destroy() bodyVel = nil end
		if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
		if hum then hum.PlatformStand = false end
	end
end
makeToggle("Gentle Fly", setFly)

-- 3. ESP + Direction Radar
local espFolder = Instance.new("Folder")
espFolder.Name = "BashayESP"
espFolder.Parent = gui
local espOn = false
local nameEspOn = false
local radarOn = false

local function refreshESP()
	espFolder:ClearAllChildren()
	if not espOn and not nameEspOn then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			if espOn then
				local hl = Instance.new("Highlight")
				hl.FillColor = Color3.fromRGB(255, 70, 90)
				hl.OutlineColor = Color3.fromRGB(255, 255, 255)
				hl.FillTransparency = 0.55
				hl.Adornee = plr.Character
				hl.Parent = espFolder
			end
			if nameEspOn then
				local head = plr.Character:FindFirstChild("Head")
				if head then
					local bb = Instance.new("BillboardGui")
					bb.Size = UDim2.new(0, 140, 0, 32)
					bb.StudsOffset = Vector3.new(0, 2.5, 0)
					bb.AlwaysOnTop = true
					bb.Adornee = head
					bb.Parent = espFolder

					local lbl = Instance.new("TextLabel")
					lbl.Name = "Tag"
					lbl.Size = UDim2.new(1, 0, 1, 0)
					lbl.BackgroundTransparency = 1
					lbl.TextColor3 = Color3.fromRGB(255, 230, 120)
					lbl.TextStrokeTransparency = 0.2
					lbl.Font = Enum.Font.GothamBold
					lbl.TextSize = 11
					lbl.Text = plr.Name
					lbl.Parent = bb
				end
			end
		end
	end
end

makeToggle("Player Highlight ESP", function(s) espOn = s refreshESP() end)
makeToggle("Name + Distance ESP", function(s) nameEspOn = s refreshESP() end)
makeToggle("Nearest Radar Arrow", function(s) radarOn = s arrow.Visible = s end)

-- 4. Camera & Chaos
local camTrackOn = false
makeToggle("Cam Track Nearest", function(s) camTrackOn = s end)

local rainbowOn = false
makeToggle("Rainbow Neon Hub", function(s) rainbowOn = s end)

local spinOn = false
makeToggle("Chaos Spin (Client)", function(s) spinOn = s end)

local fovList = {70, 90, 110}
local fovIdx = 1
makeAction("Cycle Camera FOV (70/90/110)", Color3.fromRGB(50, 82, 126), function()
	fovIdx = (fovIdx % #fovList) + 1
	local cam = workspace.CurrentCamera
	if cam then cam.FieldOfView = fovList[fovIdx] end
end)

local oldBrightness, oldGlobalShadows = Lighting.Brightness, Lighting.GlobalShadows
makeToggle("FullBright", function(s)
	if s then
		Lighting.Brightness = 2
		Lighting.GlobalShadows = false
		Lighting.ClockTime = 14
	else
		Lighting.Brightness = oldBrightness
		Lighting.GlobalShadows = oldGlobalShadows
	end
end)

makeAction("FPS Boost (Low GFX)", nil, function()
	pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Material = Enum.Material.SmoothPlastic
			obj.Reflectance = 0
		elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
			obj.Enabled = false
		end
	end
	statsLabel.Text = "FPS Boost applied"
end)

-- 5. Modes & Utilities
makeAction("Preset: Stealth (Speed 18 + ESP)", Color3.fromRGB(40, 90, 110), function()
	speedIdx = 1
	currentSpeed = speedPresets[speedIdx]
	speedOn = true
	spinOn = false
	camTrackOn = false
	espOn = true
	refreshESP()
	speedBtn.Text = "Safe Speed (" .. currentSpeed .. "): ON"
	statsLabel.Text = "Stealth preset active"
end)

makeAction("Preset: Chaos (Neon + Radar + Spin)", Color3.fromRGB(125, 45, 130), function()
	rainbowOn = true
	radarOn = true
	arrow.Visible = true
	nameEspOn = true
	spinOn = true
	refreshESP()
	statsLabel.Text = "Chaos preset active"
end)

local fastPrompt = false
makeToggle("Fast Prompt", function(s) fastPrompt = s end)
ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
	if fastPrompt and typeof(fireproximityprompt) == "function" then
		pcall(fireproximityprompt, prompt)
	end
end)

local antiAfk = false
makeToggle("Anti-AFK", function(s) antiAfk = s end)
player.Idled:Connect(function()
	if antiAfk then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

makeAction("Save Base Spot", nil, function()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root then savedBaseCFrame = root.CFrame statsLabel.Text = "Base saved" end
end)

makeAction("TP Saved Base (Test)", nil, function()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root and savedBaseCFrame then root.CFrame = savedBaseCFrame + Vector3.new(0, 2, 0) end
end)

makeAction("Unstick Nudge", nil, function()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root then root.CFrame = root.CFrame + (root.CFrame.LookVector * -3) + Vector3.new(0, 2, 0) end
end)

makeAction("Panic Reset (Mods OFF)", Color3.fromRGB(150, 95, 35), function()
	speedOn = false
	jumpOn = false
	noclipOn = false
	spinOn = false
	camTrackOn = false
	radarOn = false
	arrow.Visible = false
	setFly(false)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = 16 hum.JumpPower = 50 end
	statsLabel.Text = "All mods reset"
end)

makeAction("Copy Server JobId", nil, function()
	if typeof(setclipboard) == "function" then
		pcall(setclipboard, tostring(game.JobId))
		statsLabel.Text = "JobId copied"
	else
		statsLabel.Text = "JobId: " .. tostring(game.JobId)
	end
end)

makeAction("Rejoin Server", nil, function()
	pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player) end)
end)

makeAction("Server Hop", nil, function()
	task.spawn(function()
		local ok, res = pcall(function()
			local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
			return HttpService:JSONDecode(game:HttpGet(url))
		end)
		if ok and res and res.data then
			for _, srv in ipairs(res.data) do
				if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
					pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, player) end)
					break
				end
			end
		end
	end)
end)

local auto
