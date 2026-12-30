-- bashay dawr script (Steal and Run Edition)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Camera = workspace.CurrentCamera

local localPlayer = Players.LocalPlayer

local state = {
	esp = false,
	names = false,
	aimbot = false,
	antiLag = false,
	runBoost = false,
}

-- Steal & Run Tuning
local aimSmoothness = 0.24
local maxAimDistance = 110
local fovRadius = 155
local teamCheck = true
local boostSpeed = 24
local antiLagApplied = false

-- Clean previous GUI
local playerGui = localPlayer:WaitForChild("PlayerGui")
if playerGui:FindFirstChild("BashayDawrStealRun") then
	playerGui.BashayDawrStealRun:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "BashayDawrStealRun"
gui.ResetOnSpawn = false
gui.Parent = playerGui

-- FOV Circle (for Aimbot)
local fovRing = Instance.new("Frame")
fovRing.Name = "AimFovRing"
fovRing.AnchorPoint = Vector2.new(0.5, 0.5)
fovRing.Position = UDim2.new(0.5, 0, 0.5, 0)
fovRing.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
fovRing.BackgroundTransparency = 1
fovRing.Visible = false
fovRing.Parent = gui

local ringCorner = Instance.new("UICorner", fovRing)
ringCorner.CornerRadius = UDim.new(1, 0)

local ringStroke = Instance.new("UIStroke", fovRing)
ringStroke.Thickness = 1.5
ringStroke.Transparency = 0.35
ringStroke.Color = Color3.fromRGB(90, 200, 255)

-- Mini Button
local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 136, 0, 34)
miniBtn.Position = UDim2.new(0, 12, 0.5, -17)
miniBtn.BackgroundColor3 = Color3.fromRGB(28, 128, 96)
miniBtn.Text = "bashay dawr"
miniBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
miniBtn.Font = Enum.Font.GothamBold
miniBtn.TextSize = 12
miniBtn.Active = true
miniBtn.Draggable = true
miniBtn.Visible = false
miniBtn.Parent = gui
Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(0, 8)

-- Main Window
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 240, 0, 286)
main.Position = UDim2.new(0.5, -120, 0.5, -143)
main.BackgroundColor3 = Color3.fromRGB(15, 18, 27)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local mainStroke = Instance.new("UIStroke", main)
mainStroke.Thickness = 2
mainStroke.Color = Color3.fromRGB(70, 155, 255)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = Color3.fromRGB(26, 31, 46)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -84, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "bashay dawr • S&R"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.new(0, 30, 0, 26)
hideBtn.Position = UDim2.new(1, -68, 0.5, -13)
hideBtn.BackgroundColor3 = Color3.fromRGB(62, 70, 94)
hideBtn.Text = "-"
hideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hideBtn.Font = Enum.Font.GothamBold
hideBtn.TextSize = 16
hideBtn.Parent = header
Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 26)
closeBtn.Position = UDim2.new(1, -34, 0.5, -13)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 48, 64)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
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
	btn.BackgroundColor3 = Color3.fromRGB(34, 39, 55)
	btn.Text = labelText .. ": OFF"
	btn.TextColor3 = Color3.fromRGB(235, 238, 248)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.Parent = list
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	btn.MouseButton1Click:Connect(function()
		state[key] = not state[key]
		if state[key] then
			btn.Text = labelText .. ": ON"
			btn.BackgroundColor3 = Color3.fromRGB(30, 138, 98)
		else
			btn.Text = labelText .. ": OFF"
			btn.BackgroundColor3 = Color3.fromRGB(34, 39, 55)
		end
		if onToggle then onToggle(state[key]) end
	end)
end

makeToggle("esp", "شوێنی نەفەر (ESP)")
makeToggle("names", "ناوی نەفەر (Name)")
makeToggle("aimbot", "ئەیمبۆتی شاز (Aimbot)", function(enabled)
	fovRing.Visible = enabled
end)
makeToggle("runBoost", "ڕاکردنی جێگیر (Run)")
makeToggle("antiLag", "لاگ کەمکردنەوە (FPS)")

hideBtn.MouseButton1Click:Connect(function()
	main.Visible = false
	miniBtn.Visible = true
end)

miniBtn.MouseButton1Click:Connect(function()
	main.Visible = true
	miniBtn.Visible = false
end)

closeBtn.MouseButton1Click:Connect(function()
	fovRing.Visible = false
	gui:Destroy()
end)

-- Visuals Storage
local visuals = {}

local function clearVisuals(plr)
	local data = visuals[plr]
	if data then
		if data.highlight then data.highlight:Destroy() end
		if data.billboard then data.billboard:Destroy() end
		visuals[plr] = nil
	end
end

local function isEnemy(plr)
	if not teamCheck then return true end
	if localPlayer.Team and plr.Team then
		return plr.Team ~= localPlayer.Team
	end
	return true
end

local function ensureVisuals(plr)
	if plr == localPlayer then return end
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local head = char and char:FindFirstChild("Head")
	if not char or not root then return end

	local data = visuals[plr] or {}
	local enemy = isEnemy(plr)

	if state.esp then
		if not data.highlight or data.highlight.Parent ~= char then
			if data.highlight then data.highlight:Destroy() end
			local hl = Instance.new("Highlight")
			hl.Name = "BashayESP"
			hl.FillTransparency = 0.62
			hl.OutlineTransparency = 0
			hl.Adornee = char
			hl.Parent = char
			data.highlight = hl
		end
		data.highlight.FillColor = enemy and Color3.fromRGB(255, 70, 80) or Color3.fromRGB(70, 180, 255)
		data.highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	elseif data.highlight then
		data.highlight:Destroy()
		data.highlight = nil
	end

	if state.names and head then
		if not data.billboard or data.billboard.Adornee ~= head then
			if data.billboard then data.billboard:Destroy() end
			local bb = Instance.new("BillboardGui")
			bb.Name = "BashayNameTag"
			bb.Size = UDim2.new(0, 150, 0, 34)
			bb.StudsOffset = Vector3.new(0, 2.6, 0)
			bb.AlwaysOnTop = true
			bb.Adornee = head
			bb.Parent = gui

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, 0, 1, 0)
			lbl.BackgroundTransparency = 1
			lbl.TextStrokeTransparency = 0.2
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 13
			lbl.Parent = bb

			data.billboard = bb
			data.label = lbl
		end

		local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		local distText = ""
		if myRoot then
			distText = string.format(" [%dm]", math.floor((root.Position - myRoot.Position).Magnitude))
		end
		if data.label then
			data.label.Text = plr.DisplayName .. distText
			data.label.TextColor3 = enemy and Color3.fromRGB(255, 210, 210) or Color3.fromRGB(185, 235, 255)
		end
	elseif data.billboard then
		data.billboard:Destroy()
		data.billboard = nil
		data.label = nil
	end

	visuals[plr] = data
end

Players.PlayerRemoving:Connect(clearVisuals)

-- Smart Aimbot (closest to screen center within FOV + distance)
local function getBestTarget()
	local char = localPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return nil end

	local screenCenter = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
	local bestPart = nil
	local bestScore = math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer and isEnemy(plr) and plr.Character then
			local targetRoot = plr.Character:FindFirstChild("HumanoidRootPart")
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local head = plr.Character:FindFirstChild("Head")

			if targetRoot and hum and hum.Health > 0 then
				local dist3D = (targetRoot.Position - root.Position).Magnitude
				if dist3D <= maxAimDistance then
					local part = head or targetRoot
					local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
					if onScreen and screenPos.Z > 0 then
						local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
						if dist2D <= fovRadius then
							local score = dist2D + (dist3D * 0.35)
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

-- Anti-Lag
local function applyAntiLag()
	if antiLagApplied then return end
	antiLagApplied = true

	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 1e9
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("PostEffect") then
				v.Enabled = false
			end
		end
	end)

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Material = Enum.Material.SmoothPlastic
			obj.Reflectance = 0
		elseif obj:IsA("Decal") or obj:IsA("Texture") then
			obj.Transparency = 1
		elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
			obj.Enabled = false
		end
	end
end

-- Main Loop
RunService.RenderStepped:Connect(function()
	if state.antiLag then
		applyAntiLag()
	end

	if state.runBoost then
		local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 and hum.WalkSpeed < boostSpeed then
			hum.WalkSpeed = boostSpeed
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer then
			ensureVisuals(plr)
		end
	end

	if state.aimbot then
		local target = getBestTarget()
		if target then
			local desired = CFrame.lookAt(Camera.CFrame.Position, target.Position)
			Camera.CFrame = Camera.CFrame:Lerp(desired, aimSmoothness)
		end
	end
end)
