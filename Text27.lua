-- =========================
-- CONFIGURACIÓN
-- =========================
getgenv().OnlyVisible = false -- true = solo visibles / false = atraviesa paredes
getgenv().GlowAnimation = true

-- =========================
-- TOGGLE SOLO BOTÓN
-- =========================
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("AutoShootGUI") then
	playerGui.AutoShootGUI:Destroy()
	print("Shoot Button: OFF")
	return
end

print("Shoot Button: ON")

-- =========================
-- SERVICIOS
-- =========================
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- =========================
-- VISIBILIDAD OPCIONAL
-- =========================
local function isVisible(origin, target)
	if not getgenv().OnlyVisible then
		return true
	end

	local direction = target.Position - origin.Position

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Blacklist

	-- ignorar TODOS los jugadores
	local ignoreList = {}
	for _, plr in pairs(Players:GetPlayers()) do
		if plr.Character then
			table.insert(ignoreList, plr.Character)
		end
	end

	rayParams.FilterDescendantsInstances = ignoreList

	local result = Workspace:Raycast(origin.Position, direction, rayParams)

	return not result
end

-- =========================
-- EQUIPAR GUN FORZADO
-- =========================
local function equipGun()
	local character = LocalPlayer.Character
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if not character or not backpack then return nil end

	-- desequipar tool actual
	for _, tool in pairs(character:GetChildren()) do
		if tool:IsA("Tool") then
			tool.Parent = backpack
		end
	end

	local gun = backpack:FindFirstChild("Gun") or character:FindFirstChild("Gun")

	if gun then
		gun.Parent = character
		task.wait(0.1)
	end

	return character:FindFirstChild("Gun")
end

-- =========================
-- GUARDAR GUN
-- =========================
local function unequipGun()
	local character = LocalPlayer.Character
	local backpack = LocalPlayer:FindFirstChild("Backpack")

	if character and backpack then
		local gun = character:FindFirstChild("Gun")
		if gun then
			gun.Parent = backpack
		end
	end
end

-- =========================
-- DISPARO
-- =========================
local function autoShootOnce()
	local character = LocalPlayer.Character
	if not character then return end

	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local targetFound = nil

	-- buscar primero target válido
	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local targetHRP = plr.Character:FindFirstChild("HumanoidRootPart")
			local knife = plr.Character:FindFirstChild("Knife")
				or (plr:FindFirstChild("Backpack") and plr.Backpack:FindFirstChild("Knife"))

			if knife and targetHRP and isVisible(hrp, targetHRP) then
				targetFound = targetHRP
				break
			end
		end
	end

	-- si no hay target, no equipa
	if not targetFound then
		return
	end

	local gun = equipGun()
	if not gun then return end

	local shootRemote = gun:FindFirstChild("Shoot")
	if shootRemote then
		shootRemote:FireServer(
			CFrame.new(hrp.Position, targetFound.Position),
			CFrame.new(targetFound.Position)
		)
	end

	task.wait(0.2)
	unequipGun()
end

-- =========================
-- GUI PRO
-- =========================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoShootGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local button = Instance.new("TextButton")
button.Size = UDim2.new(0,170,0,55)
button.Position = UDim2.new(0.5,-85,0.5,-27)
button.Text = "Shoot Murderer"
button.TextSize = 18
button.Font = Enum.Font.GothamBold
button.BackgroundColor3 = Color3.fromRGB(255,255,255)
button.BackgroundTransparency = 0.35
button.TextColor3 = Color3.fromRGB(0,0,0)
button.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0,12)
corner.Parent = button

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255,255,255)
stroke.Thickness = 1
stroke.Parent = button

-- brillo animado
if getgenv().GlowAnimation then
	task.spawn(function()
		while button.Parent do
			local tween1 = TweenService:Create(
				button,
				TweenInfo.new(0.8, Enum.EasingStyle.Sine),
				{BackgroundTransparency = 0.15}
			)

			local tween2 = TweenService:Create(
				button,
				TweenInfo.new(0.8, Enum.EasingStyle.Sine),
				{BackgroundTransparency = 0.35}
			)

			tween1:Play()
			tween1.Completed:Wait()

			tween2:Play()
			tween2.Completed:Wait()
		end
	end)
end

-- =========================
-- DRAG
-- =========================
-- =========================
-- DRAG ESTABLE (PC/MOBILE)
-- =========================
local UserInputService = game:GetService("UserInputService")

local dragging = false
local dragInput
local dragStart
local startPos

button.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		
		dragging = true
		dragStart = input.Position
		startPos = button.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

button.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement
	or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart

		button.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- =========================
-- CLICK
-- =========================
button.MouseButton1Click:Connect(function()
	autoShootOnce()
end)
