-- BLR v4 — Тумблеры с биндами (нажал = включил/выключил)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local pg = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 10)
if not pg then return end

local CONFIG = {
	AimSmooth = 0.25, AimDist = 500, AimFOV = 90, AimPart = "Head",
	TrigPart = "Head", TrigFOV = 5,
}

-- ===== ГЛАВНЫЙ GUI =====
local sg = Instance.new("ScreenGui")
sg.Name = "BLRGui"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true; sg.DisplayOrder = 2147483647; sg.Parent = pg

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 360, 0, 440); main.Position = UDim2.new(0, 24, 0.5, -220)
main.BackgroundColor3 = Color3.fromRGB(16, 16, 20); main.BorderSizePixel = 0; main.Active = true; main.Draggable = true; main.Parent = sg
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local ms = Instance.new("UIStroke", main); ms.Color = Color3.fromRGB(60, 60, 75); ms.Transparency = 0.4

local titleBar = Instance.new("Frame", main)
titleBar.Size = UDim2.new(1, 0, 0, 44); titleBar.BackgroundTransparency = 1

local title = Instance.new("TextLabel", titleBar)
title.Size = UDim2.new(0, 150, 1, 0); title.Position = UDim2.new(0, 16, 0, 0)
title.BackgroundTransparency = 1; title.Text = "BLR"; title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold; title.TextSize = 16; title.TextXAlignment = Enum.TextXAlignment.Left

local tabBar = Instance.new("Frame", titleBar)
tabBar.Size = UDim2.new(0, 150, 0, 30); tabBar.Position = UDim2.new(1, -166, 0.5, -15)
tabBar.BackgroundColor3 = Color3.fromRGB(26, 26, 34); tabBar.BorderSizePixel = 0
Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 6)

local tabInd = Instance.new("Frame", tabBar)
tabInd.Size = UDim2.new(0.5, -4, 1, -4); tabInd.Position = UDim2.new(0, 2, 0, 2)
tabInd.BackgroundColor3 = Color3.fromRGB(40, 40, 55); tabInd.BorderSizePixel = 0
Instance.new("UICorner", tabInd).CornerRadius = UDim.new(0, 4)

local btnFight = Instance.new("TextButton", tabBar)
btnFight.Size = UDim2.new(0.5, 0, 1, 0); btnFight.BackgroundTransparency = 1; btnFight.Text = "Fight"
btnFight.TextColor3 = Color3.fromRGB(255, 255, 255); btnFight.Font = Enum.Font.GothamMedium; btnFight.TextSize = 13; btnFight.ZIndex = 2

local btnVis = Instance.new("TextButton", tabBar)
btnVis.Size = UDim2.new(0.5, 0, 1, 0); btnVis.Position = UDim2.new(0.5, 0, 0, 0); btnVis.BackgroundTransparency = 1; btnVis.Text = "Visuals"
btnVis.TextColor3 = Color3.fromRGB(120, 120, 140); btnVis.Font = Enum.Font.GothamMedium; btnVis.TextSize = 13; btnVis.ZIndex = 2

local contentArea = Instance.new("ScrollingFrame", main)
contentArea.Size = UDim2.new(1, -24, 1, -60); contentArea.Position = UDim2.new(0, 12, 0, 48)
contentArea.BackgroundTransparency = 1; contentArea.BorderSizePixel = 0; contentArea.ScrollBarThickness = 2
contentArea.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 100); contentArea.CanvasSize = UDim2.new(0, 0, 0, 0)

local uiList = Instance.new("UIListLayout", contentArea)
uiList.SortOrder = Enum.SortOrder.LayoutOrder; uiList.Padding = UDim.new(0, 8)
local uiPad = Instance.new("UIPadding", contentArea); uiPad.PaddingTop = UDim.new(0, 4)

-- ===== УМНЫЙ ТУМБЛЕР С БИНДОМ =====
local allToggles = {}

local function makeToggle(parent, label, bindKey, order, initial, callback)
	local row = Instance.new("Frame", parent)
	row.Size = UDim2.new(1, -4, 0, 48); row.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
	row.BackgroundTransparency = 0.2; row.BorderSizePixel = 0; row.LayoutOrder = order
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local lbl = Instance.new("TextLabel", row)
	lbl.Size = UDim2.new(1, -80, 0, 18); lbl.Position = UDim2.new(0, 12, 0, 6)
	lbl.BackgroundTransparency = 1; lbl.Text = label; lbl.TextColor3 = Color3.fromRGB(240, 240, 245)
	lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 13; lbl.TextXAlignment = Enum.TextXAlignment.Left

	if bindKey then
		local b = Instance.new("TextLabel", row)
		b.Size = UDim2.new(0, 60, 0, 14); b.Position = UDim2.new(0, 12, 0, 26)
		b.BackgroundTransparency = 1; b.Text = "["..bindKey.Name.."]"; b.TextColor3 = Color3.fromRGB(120, 120, 140)
		b.Font = Enum.Font.Gotham; b.TextSize = 11; b.TextXAlignment = Enum.TextXAlignment.Left
	end

	local tBg = Instance.new("Frame", row)
	tBg.Size = UDim2.new(0, 36, 0, 20); tBg.Position = UDim2.new(1, -48, 0.5, -10)
	tBg.BackgroundColor3 = Color3.fromRGB(50, 50, 65); tBg.BorderSizePixel = 0
	Instance.new("UICorner", tBg).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame", tBg)
	knob.Size = UDim2.new(0, 14, 0, 14); knob.Position = UDim2.new(0, 3, 0.5, -7)
	knob.BackgroundColor3 = Color3.fromRGB(200, 200, 210); knob.BorderSizePixel = 0
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local btn = Instance.new("TextButton", row)
	btn.Size = UDim2.new(1, 0, 1, 0); btn.BackgroundTransparency = 1; btn.Text = ""

	local isOn = initial or false
	local function updateVisual()
		TweenService:Create(tBg, TweenInfo.new(0.2), { BackgroundColor3 = isOn and Color3.fromRGB(220, 60, 60) or Color3.fromRGB(50, 50, 65) }):Play()
		TweenService:Create(knob, TweenInfo.new(0.2), { Position = isOn and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7) }):Play()
	end

	local function toggle()
		isOn = not isOn
		updateVisual()
		if callback then callback(isOn) end
	end

	btn.MouseButton1Click:Connect(toggle)

	if bindKey then
		table.insert(allToggles, { key = bindKey, fn = toggle })
	end
	updateVisual()
	return { toggle = toggle, get = function() return isOn end }
end

-- ===== ВКЛАДКИ =====
local pageFight = Instance.new("Frame", contentArea); pageFight.Size = UDim2.new(1, 0, 1, 0); pageFight.BackgroundTransparency = 1
local fightList = Instance.new("UIListLayout", pageFight); fightList.SortOrder = Enum.SortOrder.LayoutOrder; fightList.Padding = UDim.new(0, 8)

local pageVis = Instance.new("Frame", contentArea); pageVis.Size = UDim2.new(1, 0, 1, 0); pageVis.BackgroundTransparency = 1; pageVis.Visible = false
local visList = Instance.new("UIListLayout", pageVis); visList.SortOrder = Enum.SortOrder.LayoutOrder; visList.Padding = UDim.new(0, 8)

btnFight.MouseButton1Click:Connect(function()
	pageFight.Visible = true; pageVis.Visible = false
	btnFight.TextColor3 = Color3.fromRGB(255, 255, 255); btnVis.TextColor3 = Color3.fromRGB(120, 120, 140)
	TweenService:Create(tabInd, TweenInfo.new(0.15), { Position = UDim2.new(0, 2, 0, 2) }):Play()
end)
btnVis.MouseButton1Click:Connect(function()
	pageFight.Visible = false; pageVis.Visible = true
	btnFight.TextColor3 = Color3.fromRGB(120, 120, 140); btnVis.TextColor3 = Color3.fromRGB(255, 255, 255)
	TweenService:Create(tabInd, TweenInfo.new(0.15), { Position = UDim2.new(0.5, -2, 0, 2) }):Play()
end)

-- ===== НАПОЛНЕНИЕ FIGHT =====
makeToggle(pageFight, "Aimbot", Enum.KeyCode.E, 1, false, function(on) CONFIG.AimEnabled = on end)
makeToggle(pageFight, "Triggerbot", Enum.KeyCode.Q, 2, false, function(on) CONFIG.TrigEnabled = on end)

-- ===== НАПОЛНЕНИЕ VISUALS =====
local v = {}
makeToggle(pageVis, "Glass Arms", Enum.KeyCode.F, 1, false, function(on) v.Glass = on end)
makeToggle(pageVis, "Skybox", Enum.KeyCode.X, 2, false, function(on) v.Sky = on end)
makeToggle(pageVis, "Fullbright", Enum.KeyCode.C, 3, false, function(on) v.Bright = on end)
makeToggle(pageVis, "Player Glow", Enum.KeyCode.V, 4, false, function(on) v.Glow = on end)
makeToggle(pageVis, "Tracers", Enum.KeyCode.T, 5, false, function(on) v.Tracers = on end)
makeToggle(pageVis, "Ghosts", Enum.KeyCode.G, 6, false, function(on) v.Ghosts = on end)
makeToggle(pageVis, "Skeleton", Enum.KeyCode.H, 7, false, function(on) v.Skeleton = on end)
makeToggle(pageVis, "Name ESP", Enum.KeyCode.B, 8, false, function(on) v.NameESP = on end)
makeToggle(pageVis, "Head Dot", Enum.KeyCode.N, 9, false, function(on) v.Dot = on end)
makeToggle(pageVis, "Box ESP", Enum.KeyCode.M, 10, false, function(on) v.Box = on end)
makeToggle(pageVis, "FOV Circle", Enum.KeyCode.Z, 11, false, function(on) v.FOV = on end)

-- ===== ОБРАБОТКА КЛАВИАТУРЫ =====
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	for _, t in ipairs(allToggles) do
		if input.KeyCode == t.key then
			t.fn()
			break
		end
	end
end)

-- ===== ЛОГИКА =====
local ok, err = pcall(function()
	local function isAlive(c) return c and c:FindFirstChild("Humanoid") and c.Humanoid.Health > 0 end

	-- АИМБОТ
	RunService.RenderStepped:Connect(function()
		if not CONFIG.AimEnabled then return end
		local origin = camera.CFrame.Position; local look = camera.CFrame.LookVector
		local best, score = nil, math.huge
		for _, o in ipairs(Players:GetPlayers()) do
			if o ~= player and isAlive(o.Character) then
				local p = o.Character:FindFirstChild(CONFIG.AimPart) or o.Character:FindFirstChild("Head")
				if p then
					local vec = p.Position - origin; local d = vec.Magnitude
					local a = math.deg(math.acos(math.clamp(look:Dot(vec.Unit), -1, 1)))
					if d <= CONFIG.AimDist and a <= CONFIG.AimFOV and d < score then best, score = p, d end
				end
			end
		end
		if best then
			local cf = camera.CFrame
			camera.CFrame = cf:Lerp(CFrame.lookAt(cf.Position, best.Position), CONFIG.AimSmooth)
		end
	end)

	-- ТРИГГЕРБОТ
	RunService.RenderStepped:Connect(function()
		if not CONFIG.TrigEnabled then return end
		local origin = camera.CFrame.Position; local look = camera.CFrame.LookVector
		for _, o in ipairs(Players:GetPlayers()) do
			if o ~= player and isAlive(o.Character) then
				local p = o.Character:FindFirstChild(CONFIG.TrigPart) or o.Character:FindFirstChild("Head")
				if p then
					local vec = p.Position - origin
					local a = math.deg(math.acos(math.clamp(look:Dot(vec.Unit), -1, 1)))
					if a <= CONFIG.TrigFOV then
						pcall(function() game:GetService("VirtualUser"):ClickButton1(Vector2.new(0,0), camera.CFrame) end)
						break
					end
				end
			end
		end
	end)

	-- ESP
	local drawings = {}
	local function clearDrawings(char)
		if drawings[char] then
			for _, d in pairs(drawings[char]) do if d.Remove then d:Remove() end end
			drawings[char] = nil
		end
	end

	RunService.RenderStepped:Connect(function()
		for _, o in ipairs(Players:GetPlayers()) do
			if o ~= player and isAlive(o.Character) then
				local char = o.Character
				local head = char:FindFirstChild("Head")
				local hrp = char:FindFirstChild("HumanoidRootPart")
				
				if (not v.Box and not v.NameESP and not v.Dot and not v.Skeleton) and drawings[char] then
					clearDrawings(char)
				end

				if head and hrp then
					local headPos, onScreen = camera:WorldToViewportPoint(head.Position + Vector3.new(0,0.5,0))
					local rootPos = camera:WorldToViewportPoint(hrp.Position - Vector3.new(0,3,0))
					
					if onScreen then
						if not drawings[char] then drawings[char] = {} end
						
						if v.Box then
							if not drawings[char].Box then
								drawings[char].Box = Drawing.new("Square")
								drawings[char].Box.Thickness = 1; drawings[char].Box.Color = Color3.fromRGB(255,50,50); drawings[char].Box.Filled = false
							end
							local h = math.abs(headPos.Y - rootPos.Y); local w = h * 0.6
							drawings[char].Box.Size = Vector2.new(w, h)
							drawings[char].Box.Position = Vector2.new(headPos.X - w/2, headPos.Y)
							drawings[char].Box.Visible = true
						elseif drawings[char].Box then
							drawings[char].Box.Visible = false
						end

						if v.NameESP then
							if not drawings[char].Name then
								drawings[char].Name = Drawing.new("Text")
								drawings[char].Name.Size = 14; drawings[char].Name.Center = true; drawings[char].Name.Outline = true
								drawings[char].Name.Color = Color3.fromRGB(255,255,255); drawings[char].Name.Font = 2
							end
							drawings[char].Name.Text = o.Name
							drawings[char].Name.Position = Vector2.new(headPos.X, headPos.Y - 20)
							drawings[char].Name.Visible = true
						elseif drawings[char].Name then
							drawings[char].Name.Visible = false
						end

						if v.Dot then
							if not drawings[char].Dot then
								drawings[char].Dot = Drawing.new("Circle")
								drawings[char].Dot.Thickness = 2; drawings[char].Dot.Radius = 4; drawings[char].Dot.Filled = true
								drawings[char].Dot.Color = Color3.fromRGB(255,50,50)
							end
							drawings[char].Dot.Position = Vector2.new(headPos.X, headPos.Y)
							drawings[char].Dot.Visible = true
						elseif drawings[char].Dot then
							drawings[char].Dot.Visible = false
						end

						if v.Skeleton then
							if not drawings[char].Line then
								drawings[char].Line = Drawing.new("Line")
								drawings[char].Line.Thickness = 1; drawings[char].Line.Color = Color3.fromRGB(255,255,255)
							end
							drawings[char].Line.From = Vector2.new(headPos.X, headPos.Y)
							drawings[char].Line.To = Vector2.new(rootPos.X, rootPos.Y)
							drawings[char].Line.Visible = true
						elseif drawings[char].Line then
							drawings[char].Line.Visible = false
						end
					else
						clearDrawings(char)
					end
				end
			else
				clearDrawings(o.Character)
			end
		end
	end)

	-- СТЕКЛО-РУКИ
	local armNames = { "LeftHand","RightHand","LeftLowerArm","RightLowerArm","LeftUpperArm","RightUpperArm" }
	RunService.RenderStepped:Connect(function()
		if not v.Glass then return end
		local c = player.Character; if not c then return end
		for _, n in ipairs(armNames) do
			local p = c:FindFirstChild(n); if p and p:IsA("BasePart") then p.LocalTransparencyModifier = 0.7 end
		end
	end)

	-- GLOW
	RunService.RenderStepped:Connect(function()
		for _, o in ipairs(Players:GetPlayers()) do
			if o ~= player and isAlive(o.Character) then
				if v.Glow then
					if not o.Character:FindFirstChild("BLRGlow") then
						local h = Instance.new("Highlight", o.Character); h.Name = "BLRGlow"
						h.FillColor = Color3.fromRGB(255, 50, 50); h.FillTransparency = 0.5; h.OutlineColor = Color3.fromRGB(255,255,255)
					end
				else
					local h = o.Character:FindFirstChild("BLRGlow"); if h then h:Destroy() end
				end
			end
		end
	end)

	-- GHOSTS
	local ghosts = {}
	RunService.RenderStepped:Connect(function()
		for _, o in ipairs(Players:GetPlayers()) do
			if o ~= player and isAlive(o.Character) and o.Character:FindFirstChild("Head") then
				if v.Ghosts then
					if not ghosts[o] then
						local p = Instance.new("Part"); p.Size = Vector3.new(1, 2, 1); p.Transparency = 0.5
						p.Color = Color3.fromRGB(200, 220, 255); p.Material = Enum.Material.Neon
						p.CanCollide = false; p.Anchored = true; p.Parent = workspace
						ghosts[o] = p
					end
					ghosts[o].CFrame = CFrame.new(o.Character.Head.Position + Vector3.new(0, 3.5, 0)) * CFrame.Angles(0, tick() * 1.5, 0)
				elseif ghosts[o] then ghosts[o]:Destroy(); ghosts[o] = nil end
			elseif ghosts[o] then ghosts[o]:Destroy(); ghosts[o] = nil end
		end
	end)

	-- TRACERS
	local beams = {}
	RunService.RenderStepped:Connect(function()
		for _, o in ipairs(Players:GetPlayers()) do
			if o ~= player and isAlive(o.Character) and o.Character:FindFirstChild("Head") then
				if v.Tracers then
					if not beams[o] then
						local a = Instance.new("Attachment", camera)
						local b = Instance.new("Attachment", o.Character.Head)
						local bm = Instance.new("Beam", camera)
						bm.Attachment0 = a; bm.Attachment1 = b; bm.Width0 = 0.1; bm.Width1 = 0.1
						bm.Color = ColorSequence.new(Color3.fromRGB(255,50,50)); bm.FaceCamera = true
						beams[o] = {bm, a, b}
					end
				elseif beams[o] then
					for _, ob in ipairs(beams[o]) do ob:Destroy() end
					beams[o] = nil
				end
			elseif beams[o] then
				for _, ob in ipairs(beams[o]) do ob:Destroy() end
				beams[o] = nil
			end
		end
	end)

	-- FOV CIRCLE
	local fovCircle = Drawing.new("Circle")
	fovCircle.Thickness = 1; fovCircle.Radius = CONFIG.AimFOV; fovCircle.Filled = false
	fovCircle.Color = Color3.fromRGB(255, 255, 255); fovCircle.Visible = false
	RunService.RenderStepped:Connect(function()
		fovCircle.Visible = v.FOV
		if v.FOV then
			fovCircle.Position = camera.ViewportSize / 2
		end
	end)

	-- SKYBOX & FULLBRIGHT
	local origSky = Lighting:FindFirstChildOfClass("Sky")
	spawn(function()
		while task.wait(0.5) do
			if v.Sky and not Lighting:FindFirstChild("BLRSky") then
				local sky = Instance.new("Sky"); sky.Name = "BLRSky"
				sky.SkyboxBk = "rbxassetid://159454299"; sky.SkyboxDn = "rbxassetid://159454296"
				sky.SkyboxFt = "rbxassetid://159454293"; sky.SkyboxLf = "rbxassetid://159454286"
				sky.SkyboxRt = "rbxassetid://159454300"; sky.SkyboxUp = "rbxassetid://159454288"
				sky.Parent = Lighting
			elseif not v.Sky and Lighting:FindFirstChild("BLRSky") then
				Lighting.BLRSky:Destroy()
				if origSky then origSky.Parent = Lighting end
			end
		end
	end)

	local origAmb, origBright = Lighting.Ambient, Lighting.Brightness
	spawn(function()
		while task.wait(0.2) do
			if v.Bright then
				Lighting.Ambient = Color3.fromRGB(255,255,255); Lighting.Brightness = 2
			else
				Lighting.Ambient = origAmb; Lighting.Brightness = origBright
			end
		end
	end)
end)

if not ok then warn("[BLR] Ошибка: " .. tostring(err)) end
