-- THE VOID OPTIMIZACION
-- Performance + Locked Aim Assist
-- Client Side

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ================= GUI =================
local gui = Instance.new("ScreenGui")
gui.Name = "the void optimizacion"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0,360,0,180)
main.Position = UDim2.new(0.5,-180,0.5,-90)
main.BackgroundColor3 = Color3.fromRGB(255,255,255)
main.BorderSizePixel = 0
main.Parent = gui
main.ClipsDescendants = true -- 🔒 CLAVE PARA QUE NADA SOBRESALGA

Instance.new("UICorner", main).CornerRadius = UDim.new(0,12)

-- ================= TITLE =================
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,30)
title.BackgroundColor3 = Color3.fromRGB(0,0,0)
title.Text = "THE VOID OPTIMIZACION"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = main
title.Active = true

-- ================= DRAG =================
local dragging, dragStart, startPos

title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch 
	or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = main.Position
	end
end)

title.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch 
	or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.Touch 
	or input.UserInputType == Enum.UserInputType.MouseMovement) then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- ================= AIM FRAME =================
local aimFrame = Instance.new("Frame")
aimFrame.Size = UDim2.new(0.5,-5,1,-35)
aimFrame.Position = UDim2.new(0,5,0,35)
aimFrame.BackgroundColor3 = Color3.fromRGB(240,240,240)
aimFrame.Parent = main
Instance.new("UICorner", aimFrame)

local aimLabel = Instance.new("TextLabel")
aimLabel.Size = UDim2.new(1,0,0,30)
aimLabel.BackgroundTransparency = 1
aimLabel.Text = "AUTO AIM (LOCK)"
aimLabel.Font = Enum.Font.GothamBold
aimLabel.TextSize = 14
aimLabel.Parent = aimFrame

local aimButton = Instance.new("TextButton")
aimButton.Size = UDim2.new(0.8,0,0,35)
aimButton.Position = UDim2.new(0.1,0,0.5,-10)
aimButton.Text = "OFF"
aimButton.BackgroundColor3 = Color3.fromRGB(0,0,0)
aimButton.TextColor3 = Color3.fromRGB(255,255,255)
aimButton.Font = Enum.Font.GothamBold
aimButton.Parent = aimFrame
Instance.new("UICorner", aimButton)

-- ================= PERFORMANCE FRAME =================
local perfFrame = Instance.new("Frame")
perfFrame.Size = UDim2.new(0.5,-5,1,-35)
perfFrame.Position = UDim2.new(0.5,0,0,35)
perfFrame.BackgroundColor3 = Color3.fromRGB(240,240,240)
perfFrame.Parent = main
Instance.new("UICorner", perfFrame)

local perfLabel = Instance.new("TextLabel")
perfLabel.Size = UDim2.new(1,0,0,30)
perfLabel.BackgroundTransparency = 1
perfLabel.Text = "RENDIMIENTO EXTREMO"
perfLabel.Font = Enum.Font.GothamBold
perfLabel.TextSize = 13
perfLabel.Parent = perfFrame

local perfButton = Instance.new("TextButton")
perfButton.Size = UDim2.new(0.8,0,0,35)
perfButton.Position = UDim2.new(0.1,0,0.5,-10)
perfButton.Text = "OPTIMIZAR"
perfButton.BackgroundColor3 = Color3.fromRGB(0,0,0)
perfButton.TextColor3 = Color3.fromRGB(255,255,255)
perfButton.Font = Enum.Font.GothamBold
perfButton.TextSize = 12
perfButton.Parent = perfFrame
Instance.new("UICorner", perfButton)

-- ================= MINIMIZE (FIX REAL) =================
local minimized = false

local function setMinimized(state)
	minimized = state

	if minimized then
		main.Size = UDim2.new(0,360,0,30)
		aimFrame.Visible = false
		perfFrame.Visible = false
	else
		main.Size = UDim2.new(0,360,0,180)
		aimFrame.Visible = true
		perfFrame.Visible = true
	end
end

title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 
	or input.UserInputType == Enum.UserInputType.Touch then
		setMinimized(not minimized)
	end
end)

-- ================= PERFORMANCE FUNCTION =================
perfButton.MouseButton1Click:Connect(function()
	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.Brightness = 1
		Lighting.FogEnd = 9e9
		Lighting.ClockTime = 14

		for _,v in pairs(Lighting:GetChildren()) do
			if v:IsA("BloomEffect") or v:IsA("BlurEffect")
			or v:IsA("SunRaysEffect") or v:IsA("ColorCorrectionEffect")
			or v:IsA("DepthOfFieldEffect") then
				v:Destroy()
			end
		end

		for _,v in pairs(workspace:GetDescendants()) do
			if v:IsA("BasePart") then
				v.Material = Enum.Material.Plastic
				v.Reflectance = 0
				v.CastShadow = false
			elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
				v.Enabled = false
			elseif v:IsA("Decal") or v:IsA("Texture") then
				v:Destroy()
			end
		end

		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)
end)

-- ================= AIMBOT (LOCKED) =================
local aimOn = false
local lockedTarget = nil

local function getClosestEnemy()
	local closest, dist = nil, math.huge
	for _,plr in pairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character 
		and plr.Character:FindFirstChild("HumanoidRootPart") then
			local hrp = plr.Character.HumanoidRootPart
			local mag = (hrp.Position - camera.CFrame.Position).Magnitude
			if mag < dist then
				dist = mag
				closest = hrp
			end
		end
	end
	return closest
end

aimButton.MouseButton1Click:Connect(function()
	aimOn = not aimOn
	aimButton.Text = aimOn and "ON" or "OFF"
	lockedTarget = aimOn and getClosestEnemy() or nil
end)

RunService.RenderStepped:Connect(function()
	if aimOn and lockedTarget and lockedTarget.Parent then
		camera.CFrame = CFrame.new(camera.CFrame.Position, lockedTarget.Position)
	elseif aimOn then
		lockedTarget = getClosestEnemy()
	end
end)
