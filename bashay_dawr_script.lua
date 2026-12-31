-- bashay dawr script (Crash-Fix + Safe Lite + Auto Save + Rainbow Title Only)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local Camera = workspace.CurrentCamera

local localPlayer = Players.LocalPlayer

local fovPresets = { 75, 115, 160, 210 }

local state = {
	esp = false,
	names = false,
	silentAim = false,
	antiLag = false,
	fovRadius = 115,
}

local maxAimDistance = 250
local antiLagApplied = false
local currentSilentTarget = nil
local isShuttingDown = false
local saveFile = "bashay_dawr_safe_config.json"

local function clampFov(val)
	if typeof(val) ~= "number" then return 115 end
	return math.clamp(math.floor(val), 50, 260)
end

local function saveConfig()
	if not writefile then return end
	pcall(function()
		writefile(saveFile, HttpService:JSONEncode(state))
	end)
end

local function loadConfig()
	if not (isfile and readfile and isfile(saveFile)) then return end
	pcall(function()
		local decoded = HttpService:JSONDecode(readfile(saveFile))
		if typeof(decoded) == "table" then
			for k, v in pairs(decoded) do
				if k == "fovRadius" and typeof(v) == "number" then
					state.fovRadius = clampFov(v)
				elseif state[k] ~= nil and typeof(v) == "boolean" then
					state[k] = v
				end
			end
		end
	end)
end

loadConfig()
state.fovRadius = clampFov(state.fovRadius)

local function isTeammate(plr)
	if localPlayer.Team and plr.Team then
		return plr.Team == localPlayer.Team
	end
	return false
end

local playerGui = localPlayer:WaitForChild("PlayerGui")
if playerGui:FindFirstChild("BashayDawrStealRun") then
	playerGui.BashayDawrStealRun:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "BashayDawrStealRun"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local fovRing = Instance.new("Frame")
fovRing.Name = "SilentFovRing"
fovRing.AnchorPoint = Vector2.new(0.5, 0.5)
fovRing.Position = UDim2.new(0.5, 0, 0.5, 0)
fovRing.Size = UDim2.new(0, state.fovRadius * 2, 0, state.fovRadius * 2)
fovRing.BackgroundTransparency = 1
fovRing.Visible = state.silentAim
fovRing.Parent = gui

Instance.new("UICorner", fovRing).CornerRadius = UDim.new(1, 0)
local ringStroke = Instance.new("UIStroke", fovRing)
ringStroke.Thickness = 1.2
ringStroke.Transparency = 0.55
ringStroke.Color = Color3.fromRGB(38, 38, 44)

local function applyFovSize()
	state.fovRadius = clampFov(state.fovRadius)
	fovRing.Size = UDim2.new(0, state.fovRadius * 2, 0, state.fovRadius * 2)
end

local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 136, 0, 34)
miniBtn.Position = UDim2.new(0, 12, 0.5, -17)
miniBtn.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
miniBtn.Text = "bashay dawr"
miniBtn.TextColor3 = Color3.fromRGB(235, 235, 240)
miniBtn.Font = Enum.Font.GothamBold
miniBtn.TextSize = 12
miniBtn.Active = true
miniBtn.Draggable = true
miniBtn.Visible = false
miniBtn.Parent = gui
Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(0, 8)
local miniStroke = Instance.new("UIStroke", miniBtn)
miniStroke.Thickness = 1.4
miniStroke.Color = Color3.fromRGB(32, 32, 38)

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 240, 0, 290)
main.Position = UDim2.new(0.5, -120, 0.5, -145)
main.BackgroundColor3 = Color3.fromRGB(6, 6, 8)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local mainStroke = Instance.new("UIStroke", main)
mainStroke.Thickness = 1.6
mainStroke.Color = Color3.fromRGB(34, 34, 40)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -84, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "bashay dawr"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.new(0, 30, 0, 26)
hideBtn.Position = UDim2.new(1, -68, 0.5, -13)
hideBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
hideBtn.Text = "-"
hideBtn.TextColor3 = Color3.fromRGB(225, 225, 230)
hideBtn.Font = Enum.Font.GothamBold
hideBtn.TextSize = 16
hideBtn.Parent = header
Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 26)
closeBtn.Position = UDim2.new(1, -34, 0.5, -13)
closeBtn.BackgroundColor3 = Color3.fromRGB(26, 26, 30)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(225, 225, 230)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local list = Instance.new("Frame")
list.Size = UDim2.new(1, -20, 1, -56)
list.Position = UDim2.new(0, 10, 0, 50)
list.BackgroundTransparency = 1
list.Parent = main

local layout = Instance.new("UIListLayout", list)
layout.Padding = UDim.new(0, 7)

local function makeToggle(key, labelText, onToggle)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.Parent = list
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	local stroke = Instance.new("UIStroke", btn)
	stroke.Thickness = 1
	stroke.Color = Color3.fromRGB(32, 32, 38)

	local function refresh()
		if state[key] then
			btn.Text = labelText .. ": ON"
			btn.BackgroundColor3 = Color3.fromRGB(24, 24, 29)
			btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			stroke.Color = Color3.fromRGB(70, 70, 82)
		else
			btn.Text = labelText .. ": OFF"
			btn.BackgroundColor3 = Color3.fromRGB(11, 11, 14)
			btn.TextColor3 = Color3.fromRGB(145, 145, 155)
			stroke.Color = Color3.fromRGB(28, 28, 34)
		end
	end

	refresh()

	btn.MouseButton1Click:Connect(function()
		state[key] = not state[key]
		refresh()
		saveConfig()
		if onToggle then onToggle(state[key]) end
	end)
end

makeToggle("esp", "ESP")
makeToggle("names", "ناوی نەفەر + HP")
makeToggle("silentAim", "سایلەنت ئەیم (250m)", function(enabled)
	fovRing.Visible = enabled
	if not enabled then currentSilentTarget = nil end
end)
makeToggle("antiLag", "لاگ کەمکردنەوە (FPS)")

local fovBtn = Instance.new("TextButton")
fovBtn.Size = UDim2.new(1, 0, 0, 36)
fovBtn.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
fovBtn.TextColor3 = Color3.fromRGB(220, 220, 228)
fovBtn.Font = Enum.Font.GothamBold
fovBtn.TextSize = 12
fovBtn.Parent = list
Instance.new("UICorner", fovBtn).CornerRadius = UDim.new(0, 8)
local fovStroke = Instance.new("UIStroke", fovBtn)
fovStroke.Thickness = 1
fovStroke.Color = Color3.fromRGB(36, 36, 42)

local function refreshFovBtn()
	fovBtn.Text = string.format("قەبارەی FOV: %d", state.fovRadius)
end
refreshFovBtn()

fovBtn.MouseButton1Click:Connect(function()
	local nextIdx = 1
	for i, preset in ipairs(fovPresets) do
		if preset == state.fovRadius then
			nextIdx = (i % #fovPresets) + 1
			break
		end
	end
	state.fovRadius = fovPresets[nextIdx]
	applyFovSize()
	refreshFovBtn()
	saveConfig()
end)

hideBtn.MouseButton1Click:Connect(function()
	main.Visible = false
	miniBtn.Visible = true
end)

miniBtn.MouseButton1Click:Connect(function()
	main.Visible = true
	miniBtn.Visible = false
end)

local visuals = {}

local function clearVisuals(plr)
	local data = visuals[plr]
	if data then
		if data.highlight then pcall(function() data.highlight:Destroy() end) end
		if data.billboard then pcall(function() data.billboard:Destroy() end) end
		visuals[plr] = nil
	end
end

local function cleanupAllVisuals()
	for plr in pairs(visuals) do
		clearVisuals(plr)
	end
end

closeBtn.MouseButton1Click:Connect(function()
	isShuttingDown = true
	fovRing.Visible = false
	currentSilentTarget = nil
	cleanupAllVisuals()
	gui:Destroy()
end)

local function getTeamColor(plr)
	if isTeammate(plr) then
		return Color3.fromRGB(55, 145, 255), Color3.fromRGB(190, 225, 255)
	end
	return Color3.fromRGB(255, 55, 65), Color3.fromRGB(255, 195, 195)
end

local function getHpColor(hp, maxHp)
	local ratio = maxHp > 0 and math.clamp(hp / maxHp, 0, 1) or 0
	if ratio > 0.6 then return Color3.fromRGB(110, 255, 140) end
	if ratio > 0.3 then return Color3.fromRGB(255, 215, 90) end
	return Color3.fromRGB(255, 80, 90)
end

local function ensureVisuals(plr)
	if isShuttingDown or plr == localPlayer then return end
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local head = char and char:FindFirstChild("Head")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not root or not hum or hum.Health <= 0 then
		clearVisuals(plr)
		return
	end

	local data = visuals[plr]
	if not data then
		data = {}
		visuals[plr] = data
	end

	local espColor, textColor = getTeamColor(plr)

	if state.esp then
		if not data.highlight or not data.highlight.Parent then
			local hl = Instance.new("Highlight")
			hl.Name = "BashayESP"
			hl.FillTransparency = 0.65
			hl.OutlineTransparency = 0.1
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.Adornee = char
			hl.Parent = gui
			data.highlight = hl
		end
		data.highlight.Adornee = char
		data.highlight.FillColor = espColor
		data.highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
		data.highlight.Enabled = true
	elseif data.highlight then
		data.highlight.Enabled = false
	end

	if state.names and head then
		if not data.billboard or not data.billboard.Parent then
			local bb = Instance.new("BillboardGui")
			bb.Name = "BashayNameTag"
			bb.Size = UDim2.new(0, 190, 0, 42)
			bb.StudsOffset = Vector3.new(0, 2.8, 0)
			bb.AlwaysOnTop = true
			bb.MaxDistance = 260
			bb.Adornee = head
			bb.Parent = gui

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Size = UDim2.new(1, 0, 0.55, 0)
			nameLbl.BackgroundTransparency = 1
			nameLbl.TextStrokeTransparency = 0.25
			nameLbl.Font = Enum.Font.GothamBold
			nameLbl.TextSize = 13
			nameLbl.Parent = bb

			local hpLbl = Instance.new("TextLabel")
			hpLbl.Size = UDim2.new(1, 0, 0.45, 0)
			hpLbl.Position = UDim2.new(0, 0, 0.55, 0)
			hpLbl.BackgroundTransparency = 1
			hpLbl.TextStrokeTransparency = 0.3
			hpLbl.Font = Enum.Font.GothamBold
			hpLbl.TextSize = 11
			hpLbl.Parent = bb

			data.billboard = bb
			data.nameLabel = nameLbl
			data.hpLabel = hpLbl
		end

		data.billboard.Adornee = head
		data.billboard.Enabled = true

		local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		local distText = ""
		if myRoot then
			distText = string.format(" [%dm]", math.floor((root.Position - myRoot.Position).Magnitude))
		end

		if data.nameLabel then
			data.nameLabel.Text = plr.DisplayName .. distText
			data.nameLabel.TextColor3 = textColor
		end
		if data.hpLabel then
			local hp = math.max(0, math.floor(hum.Health))
			local maxHp = math.max(1, math.floor(hum.MaxHealth))
			data.hpLabel.Text = string.format("HP: %d/%d", hp, maxHp)
			data.hpLabel.TextColor3 = getHpColor(hp, maxHp)
		end
	elseif data.billboard then
		data.billboard.Enabled = false
	end
end

Players.PlayerRemoving:Connect(clearVisuals)
localPlayer.CharacterAdded:Connect(function()
	currentSilentTarget = nil
	cleanupAllVisuals()
end)

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local function isVisible(targetChar, targetPart)
	local cam = workspace.CurrentCamera
	if not cam then return false end
	local origin = cam.CFrame.Position
	local dir = targetPart.Position - origin

	local ignore = {}
	if localPlayer.Character then table.insert(ignore, localPlayer.Character) end
	table.insert(ignore, cam)
	rayParams.FilterDescendantsInstances = ignore

	local ok, result = pcall(function()
		return workspace:Raycast(origin, dir, rayParams)
	end)
	if not ok then return false end
	if not result then return true end
	return result.Instance and result.Instance:IsDescendantOf(targetChar)
end

local function getSilentTarget()
	local cam = workspace.CurrentCamera
	local char = localPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not cam or not root then return nil end

	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local bestPart = nil
	local bestScore = math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer and not isTeammate(plr) and plr.Character then
			local targetChar = plr.Character
			local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
			local hum = targetChar:FindFirstChildOfClass("Humanoid")
			local head = targetChar:FindFirstChild("Head")

			if targetRoot and hum and hum.Health > 0 then
				local dist3D = (targetRoot.Position - root.Position).Magnitude
				if dist3D <= maxAimDistance then
					local part = head or targetRoot
					local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
					if onScreen and screenPos.Z > 0 then
						local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
						if dist2D <= state.fovRadius and isVisible(targetChar, part) then
							local score = dist2D + (dist3D * 0.25)
							if score < bestScore then
								bestScore = score
								bestPart = part
							end
						end
					end
				end
			end
		end
	end

	return bestPart
end

-- Safe namecall hook (no isVisible inside hook)
local hooking = false
pcall(function()
	if not hookmetamethod then return end
	local oldNamecall
	oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
		if not hooking and not isShuttingDown and state.silentAim and currentSilentTarget and self == workspace then
			local method = getnamecallmethod()
			if method == "Raycast" then
				local args = { ... }
				if typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
					hooking = true
					local targetPos = currentSilentTarget.Position
					hooking = false
					local origin = args[1]
					local dist = args[2].Magnitude
					args[2] = (targetPos - origin).Unit * dist
					return oldNamecall(self, table.unpack(args))
				end
			end
		end
		return oldNamecall(self, ...)
	end)
end)

local function applyAntiLag()
	if antiLagApplied then return end
	antiLagApplied = true
	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 1e9
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("PostEffect") then v.Enabled = false end
		end
	end)
end

local lastVisualTick = 0
local lastAimTick = 0

RunService.RenderStepped:Connect(function()
	if isShuttingDown then return end

	local now = os.clock()
	title.TextColor3 = Color3.fromHSV((now * 0.22) % 1, 0.95, 1)

	if state.antiLag then
		applyAntiLag()
	end

	if now - lastVisualTick >= 0.12 then
		lastVisualTick = now
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= localPlayer then
				ensureVisuals(plr)
			end
		end
	end

	if state.silentAim then
		if now - lastAimTick >= 0.05 then
			lastAimTick = now
			currentSilentTarget = getSilentTarget()
		end
	else
		currentSilentTarget = nil
	end
end)
