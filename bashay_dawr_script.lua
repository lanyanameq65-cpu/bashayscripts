-- bashay dawr script (Safe Lite + Auto Save + Rainbow Self Name + Dark Theme)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local Camera = workspace.CurrentCamera

local localPlayer = Players.LocalPlayer

local state = {
	esp = false,
	names = false,
	silentAim = false,
	antiLag = false,
	rainbowName = true,
}

-- Safe-ish Tuning
local maxAimDistance = 80
local fovRadius = 110
local antiLagApplied = false
local currentSilentTarget = nil
local saveFile = "bashay_dawr_safe_config.json"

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
				if state[k] ~= nil and typeof(v) == "boolean" then
					state[k] = v
				end
			end
		end
	end)
end

loadConfig()

-- Role Detection: "police", "thief", or "unknown"
local function getRole(plr)
	local team = plr.Team
	if team then
		local tName = string.lower(team.Name or "")
		if string.find(tName, "police") or string.find(tName, "cop") or string.find(tName, "guard") or string.find(tName, "swat") or string.find(tName, "law") then
			return "police"
		end
		if string.find(tName, "thief") or string.find(tName, "criminal") or string.find(tName, "rob") or string.find(tName, "bandit") or string.find(tName, "red") then
			return "thief"
		end

		local color = team.TeamColor and team.TeamColor.Color
		if color then
			if color.B > color.R + 0.25 then
				return "police"
			elseif color.R > color.B + 0.25 then
				return "thief"
			end
		end
	end

	local roleAttr = plr:GetAttribute("Role") or plr:GetAttribute("Team")
	if typeof(roleAttr) == "string" then
		local r = string.lower(roleAttr)
		if string.find(r, "police") or string.find(r, "cop") then return "police" end
		if string.find(r, "thief") or string.find(r, "crim") or string.find(r, "rob") then return "thief" end
	end

	return "unknown"
end

local function isTargetEnemy(plr)
	local myRole = getRole(localPlayer)
	local theirRole = getRole(plr)

	if myRole == "police" and theirRole == "thief" then return true end
	if myRole == "thief" and theirRole == "police" then return true end
	if myRole ~= "unknown" and theirRole ~= "unknown" then
		return myRole ~= theirRole
	end

	if localPlayer.Team and plr.Team then
		return plr.Team ~= localPlayer.Team
	end
	return true
end

-- Clean previous GUI
local playerGui = localPlayer:WaitForChild("PlayerGui")
if playerGui:FindFirstChild("BashayDawrStealRun") then
	playerGui.BashayDawrStealRun:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "BashayDawrStealRun"
gui.ResetOnSpawn = false
gui.Parent = playerGui

-- Subtle FOV Ring
local fovRing = Instance.new("Frame")
fovRing.Name = "SilentFovRing"
fovRing.AnchorPoint = Vector2.new(0.5, 0.5)
fovRing.Position = UDim2.new(0.5, 0, 0.5, 0)
fovRing.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
fovRing.BackgroundTransparency = 1
fovRing.Visible = state.silentAim
fovRing.Parent = gui

Instance.new("UICorner", fovRing).CornerRadius = UDim.new(1, 0)
local ringStroke = Instance.new("UIStroke", fovRing)
ringStroke.Thickness = 1.1
ringStroke.Transparency = 0.65
ringStroke.Color = Color3.fromRGB(160, 160, 175)

-- Mini Button
local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 136, 0, 34)
miniBtn.Position = UDim2.new(0, 12, 0.5, -17)
miniBtn.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
miniBtn.Text = "bashay dawr"
miniBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
miniBtn.Font = Enum.Font.GothamBold
miniBtn.TextSize = 12
miniBtn.Active = true
miniBtn.Draggable = true
miniBtn.Visible = false
miniBtn.Parent = gui
Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(0, 8)
local miniStroke = Instance.new("UIStroke", miniBtn)
miniStroke.Thickness = 1.5
miniStroke.Color = Color3.fromRGB(55, 55, 65)

-- Main Window (Dark / Black Theme)
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 240, 0, 286)
main.Position = UDim2.new(0.5, -120, 0.5, -143)
main.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local mainStroke = Instance.new("UIStroke", main)
mainStroke.Thickness = 2
mainStroke.Color = Color3.fromRGB(45, 45, 55)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -84, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "bashay dawr • Black"
title.TextColor3 = Color3.fromRGB(245, 245, 250)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.new(0, 30, 0, 26)
hideBtn.Position = UDim2.new(1, -68, 0.5, -13)
hideBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
hideBtn.Text = "-"
hideBtn.TextColor3 = Color3.fromRGB(230, 230, 235)
hideBtn.Font = Enum.Font.GothamBold
hideBtn.TextSize = 16
hideBtn.Parent = header
Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 26)
closeBtn.Position = UDim2.new(1, -34, 0.5, -13)
closeBtn.BackgroundColor3 = Color3.fromRGB(120, 20, 30)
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
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.Parent = list
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	local stroke = Instance.new("UIStroke", btn)
	stroke.Thickness = 1
	stroke.Color = Color3.fromRGB(38, 38, 46)

	local function refresh()
		if state[key] then
			btn.Text = labelText .. ": ON"
			btn.BackgroundColor3 = Color3.fromRGB(26, 28, 34)
			btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			stroke.Color = Color3.fromRGB(110, 110, 130)
		else
			btn.Text = labelText .. ": OFF"
			btn.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
			btn.TextColor3 = Color3.fromRGB(150, 150, 160)
			stroke.Color = Color3.fromRGB(34, 34, 40)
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

makeToggle("esp", "شوێنی نەفەر (ESP)")
makeToggle("names", "ناوی نەفەر (Name)")
makeToggle("rainbowName", "ناوی خۆم (Rainbow)")
makeToggle("silentAim", "سایلەنت ئەیم (Silent)", function(enabled)
	fovRing.Visible = enabled
	if not enabled then currentSilentTarget = nil end
end)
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
	currentSilentTarget = nil
	gui:Destroy()
end)

-- Self Rainbow Name Tag
local selfBillboard, selfLabel
local function ensureSelfRainbowTag()
	local char = localPlayer.Character
	local head = char and char:FindFirstChild("Head")
	if not state.rainbowName or not head then
		if selfBillboard then
			selfBillboard:Destroy()
			selfBillboard = nil
			selfLabel = nil
		end
		return
	end

	if not selfBillboard or selfBillboard.Adornee ~= head then
		if selfBillboard then selfBillboard:Destroy() end
		local bb = Instance.new("BillboardGui")
		bb.Name = "BashaySelfRainbow"
		bb.Size = UDim2.new(0, 170, 0, 34)
		bb.StudsOffset = Vector3.new(0, 2.8, 0)
		bb.AlwaysOnTop = true
		bb.Adornee = head
		bb.Parent = gui

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextStrokeTransparency = 0.15
		lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 14
		lbl.Text = localPlayer.DisplayName
		lbl.Parent = bb

		selfBillboard = bb
		selfLabel = lbl
	end

	if selfLabel then
		local hue = (os.clock() * 0.25) % 1
		selfLabel.TextColor3 = Color3.fromHSV(hue, 1, 1)
	end
end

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

local function getRoleColor(plr)
	local role = getRole(plr)
	if role == "thief" then
		return Color3.fromRGB(255, 55, 65), Color3.fromRGB(255, 195, 195), "دز"
	elseif role == "police" then
		return Color3.fromRGB(55, 145, 255), Color3.fromRGB(190, 225, 255), "پۆلیس"
	end

	if localPlayer.Team and plr.Team and plr.Team == localPlayer.Team then
		return Color3.fromRGB(55, 145, 255), Color3.fromRGB(190, 225, 255), "تیم"
	end
	return Color3.fromRGB(255, 55, 65), Color3.fromRGB(255, 195, 195), "نەفەر"
end

local function ensureVisuals(plr)
	if plr == localPlayer then return end
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local head = char and char:FindFirstChild("Head")
	if not char or not root then return end

	local data = visuals[plr] or {}
	local espColor, textColor, tag = getRoleColor(plr)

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
		data.highlight.FillColor = espColor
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
			bb.Size = UDim2.new(0, 165, 0, 36)
			bb.StudsOffset = Vector3.new(0, 2.7, 0)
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
			data.label.Text = string.format("[%s] %s%s", tag, plr.DisplayName, distText)
			data.label.TextColor3 = textColor
		end
	elseif data.billboard then
		data.billboard:Destroy()
		data.billboard = nil
		data.label = nil
	end

	visuals[plr] = data
end

Players.PlayerRemoving:Connect(clearVisuals)

local function getSilentTarget()
	local char = localPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return nil end

	local screenCenter = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
	local bestPart = nil
	local bestScore = math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer and isTargetEnemy(plr) and plr.Character then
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

pcall(function()
	if not hookmetamethod then return end
	local oldNamecall
	oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
		local method = getnamecallmethod()
		if state.silentAim and currentSilentTarget and self == workspace then
			if method == "Raycast" then
				local args = { ... }
				if typeof(args[1]) == "Vector3" then
					local origin = args[1]
					local dist = typeof(args[2]) == "Vector3" and args[2].Magnitude or 300
					args[2] = (currentSilentTarget.Position - origin).Unit * dist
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

RunService.RenderStepped:Connect(function()
	if state.antiLag then
		applyAntiLag()
	end

	ensureSelfRainbowTag()

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer then
			ensureVisuals(plr)
		end
	end

	if state.silentAim then
		currentSilentTarget = getSilentTarget()
	else
		currentSilentTarget = nil
	end
end)
