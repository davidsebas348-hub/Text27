-- ==========================
-- MM2 AUTO SHOOT MURDERER
-- Compatible Delta / Mobile
-- Funciona aunque mueras
-- ==========================

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local autoShoot = false

-- ==========================
-- GUI
-- ==========================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false -- mantiene la GUI aunque mueras

local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0,220,0,80)
Frame.Position = UDim2.new(0.5,-110,0.15,0)
Frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
Frame.Active = true
Frame.Draggable = true

local Button = Instance.new("TextButton", Frame)
Button.Size = UDim2.new(1,-20,0,40)
Button.Position = UDim2.new(0,10,0,20)
Button.Text = "Auto Shoot OFF"
Button.BackgroundColor3 = Color3.fromRGB(60,60,60)
Button.TextColor3 = Color3.new(1,1,1)

-- ==========================
-- FUNCIONES
-- ==========================
local function getMurderer()
	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer
		and plr.Character
		and plr.Character:FindFirstChild("Knife") then
			return plr
		end
	end
	return nil
end

local function hasGun()
	return LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Gun")
end

local function shootAt(target)
	if not target.Character then return end
	local hrp = target.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	-- Apuntar cámara al murderer
	Camera.CFrame = CFrame.new(Camera.CFrame.Position, hrp.Position)

	-- Enviar clic virtual para disparar
	VirtualInputManager:SendMouseButtonEvent(0,0,0,true,game,0)
	task.wait(0.05)
	VirtualInputManager:SendMouseButtonEvent(0,0,0,false,game,0)
end

-- ==========================
-- BOTÓN
-- ==========================
Button.MouseButton1Click:Connect(function()
	autoShoot = not autoShoot
	Button.Text = autoShoot and "Auto Shoot ON" or "Auto Shoot OFF"
end)

-- ==========================
-- LOOP PRINCIPAL
-- ==========================
RunService.RenderStepped:Connect(function()
	if not autoShoot then return end
	if not hasGun() then return end

	local murderer = getMurderer()
	if murderer then
		shootAt(murderer)
	end
end)
