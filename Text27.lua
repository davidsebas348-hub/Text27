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
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local SHOOT_INTERVAL = 0.1
local MAX_DISTANCE = 1000

-- =========================
-- Función para verificar visibilidad
-- =========================
local function isVisible(origin, target)
	local direction = (target.Position - origin.Position).Unit * MAX_DISTANCE
	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = {LocalPlayer.Character}
	rayParams.FilterType = Enum.RaycastFilterType.Blacklist
	local result = Workspace:Raycast(origin.Position, direction, rayParams)
	return not result or result.Instance:IsDescendantOf(target.Parent)
end

-- =========================
-- Función de AutoShoot (una sola vez)
-- =========================
local function autoShootOnce()
	local character = LocalPlayer.Character
	if not character or not character:FindFirstChild("HumanoidRootPart") then return end
	local hrp = character.HumanoidRootPart
	local gun = character:FindFirstChild("Gun")
	
	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local targetHRP = plr.Character:FindFirstChild("HumanoidRootPart")
			local knife = plr.Character:FindFirstChild("Knife") 
				or (plr:FindFirstChild("Backpack") and plr.Backpack:FindFirstChild("Knife"))
			
			if knife and targetHRP and isVisible(hrp, targetHRP) then
				
				-- Equipar Gun si está en Backpack
				if not gun then
					local backpack = LocalPlayer:FindFirstChild("Backpack")
					if backpack then
						local toolGun = backpack:FindFirstChild("Gun")
						if toolGun then
							toolGun.Parent = character
							gun = toolGun
						end
					end
				end
				
				-- Disparar si ya tenemos Gun equipada
				if gun then
					local shootRemote = gun:FindFirstChild("Shoot")
					if shootRemote then
						local args = {
							CFrame.new(hrp.Position, targetHRP.Position),
							CFrame.new(targetHRP.Position)
						}
						shootRemote:FireServer(unpack(args))
					end
				end
			end
		end
	end
end

-- =========================
-- Crear GUI dragable estable
-- =========================
local function createButton()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "AutoShootGUI"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	local button = Instance.new("TextButton")
	button.Size = UDim2.new(0,150,0,50)
	button.Position = UDim2.new(0.5,-75,0.5,-25)
	button.Text = "Shoot Murderer"
	button.BackgroundColor3 = Color3.fromRGB(50,50,50)
	button.TextColor3 = Color3.fromRGB(255,255,255)
	button.Parent = screenGui

	-- =========================
	-- Dragable estable
	-- =========================
	local dragging = false
	local dragInput
	local dragStart
	local startPos

	local function update(input)
		if dragging and input then
			local delta = input.Position - dragStart
			button.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end

	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 
		or input.UserInputType == Enum.UserInputType.Touch then
			
			dragging = true
			dragInput = input
			dragStart = input.Position
			startPos = button.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					dragInput = nil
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

	RunService.RenderStepped:Connect(function()
		update(dragInput)
	end)

	-- =========================
	-- Disparar al hacer click
	-- =========================
	button.MouseButton1Click:Connect(function()
		autoShootOnce()
	end)
end

-- Crear botón
createButton()
