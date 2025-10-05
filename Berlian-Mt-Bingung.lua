repeat wait() until game:IsLoaded()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("KINGBERLIAN_GUI") then
	PlayerGui.KINGBERLIAN_GUI:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "KINGBERLIAN_GUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = PlayerGui

local frame = Instance.new("Frame", screenGui)
frame.Size = UDim2.new(0, 200, 0, 260)
frame.Position = UDim2.new(0.5, -100, 0, 30)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.BackgroundTransparency = 0.25
frame.Active = true
frame.Draggable = true
frame.BorderSizePixel = 0

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 25)
title.Text = "👑KING BERLIAN👑"
title.TextColor3 = Color3.fromRGB(0, 170, 255)
title.BackgroundTransparency = 1
title.Font = Enum.Font.SourceSansBold
title.TextScaled = true

local toggleBtn = Instance.new("TextButton", frame)
toggleBtn.Size = UDim2.new(1, 0, 0, 30)
toggleBtn.Position = UDim2.new(0, 0, 0, 25)
toggleBtn.Text = "Muncak: OFF ❌"
toggleBtn.TextColor3 = Color3.fromRGB(0, 170, 255)
toggleBtn.BackgroundTransparency = 1
toggleBtn.Font = Enum.Font.SourceSansBold
toggleBtn.TextScaled = true

local scrollFrame = Instance.new("ScrollingFrame", frame)
scrollFrame.Size = UDim2.new(1, -10, 1, -60)
scrollFrame.Position = UDim2.new(0, 5, 0, 60)
scrollFrame.BackgroundTransparency = 1
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 540)
scrollFrame.ScrollBarThickness = 5

local checkpoints = {
	Vector3.new(199, 9, 128),
	Vector3.new(228, 128, -212),
	Vector3.new(230, 145, -563),
	Vector3.new(339, 131, -988),
	Vector3.new(393, 118, -1415),
	Vector3.new(346, 189, -2695),
	Vector3.new(351, 242, -3066),
	Vector3.new(-3, 258, -3430),
	Vector3.new(54, 372, -3834),
	Vector3.new(-348, 504, -4968),
	Vector3.new(-839, 505, -4985),
	Vector3.new(-828, 567, -5726),
	Vector3.new(-831, 573, -6427),
	Vector3.new(-289, 654, -6804),
	Vector3.new(675, 736, -7249),
	Vector3.new(711, 774, -7437)
}

local basecamp = Vector3.new(165, 14, 823)
local delayTime = 3
local running = false

local function createBlueFlash(pos)
	local part = Instance.new("Part")
	part.Size = Vector3.new(4, 4, 4)
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 0.5
	part.CFrame = CFrame.new(pos)
	part.Color = Color3.fromRGB(0, 170, 255)
	part.Parent = workspace
	local particle = Instance.new("ParticleEmitter", part)
	particle.Texture = "rbxassetid://243660364"
	particle.Lifetime = NumberRange.new(0.3)
	particle.Speed = NumberRange.new(0)
	particle.Rate = 200
	particle.Size = NumberSequence.new(2.5)
	particle.Color = ColorSequence.new(Color3.fromRGB(0, 170, 255))
	game:GetService("Debris"):AddItem(part, 0.5)
end

local function teleportCharacter(character, pos)
	if character and character:FindFirstChild("HumanoidRootPart") then
		local hrp = character.HumanoidRootPart
		hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
		wait(0.05)
		hrp.CFrame = CFrame.new(pos)
		createBlueFlash(pos)
	end
end

local function getCarriedPlayers()
	local carried = {}
	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
			for _, weld in pairs(player.Character.HumanoidRootPart:GetChildren()) do
				if weld:IsA("Weld") or weld:IsA("Motor6D") then
					if weld.Part0 and weld.Part0:IsDescendantOf(LocalPlayer.Character) then
						table.insert(carried, player)
						break
					end
				end
			end
		end
	end
	return carried
end

local function teleportTo(pos)
	local character = LocalPlayer.Character
	if not character then return end
	teleportCharacter(character, pos)
	for _, carriedPlayer in pairs(getCarriedPlayers()) do
		if carriedPlayer.Character then
			teleportCharacter(carriedPlayer.Character, pos)
		end
	end
end

local function releaseCarriedPlayers()
	for _, player in pairs(getCarriedPlayers()) do
		for _, weld in pairs(player.Character.HumanoidRootPart:GetChildren()) do
			if weld:IsA("Weld") or weld:IsA("Motor6D") then
				weld:Destroy()
			end
		end
	end
end

local function waitForAlive()
	repeat wait() until LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character.Humanoid.Health > 0
end

local function respawnPlayer()
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
	if humanoid then humanoid.Health = 0 end
end

local function startTeleport()
	spawn(function()
		while running do
			waitForAlive()
			for i, pos in ipairs(checkpoints) do
				if not running then break end
				teleportTo(pos)
				wait(delayTime)
			end
			if running then
				releaseCarriedPlayers()
				respawnPlayer()
				wait(6)
			end
		end
	end)
end

toggleBtn.MouseButton1Click:Connect(function()
	running = not running
	if running then
		toggleBtn.Text = "Muncak: ON 🔥"
		startTeleport()
	else
		toggleBtn.Text = "Muncak: OFF ❌"
	end
end)

for i = 1, #checkpoints do
	local btn = Instance.new("TextButton", scrollFrame)
	btn.Size = UDim2.new(1, -10, 0, 25)
	btn.Position = UDim2.new(0, 5, 0, (i - 1) * 30)
	btn.Text = "CP : " .. i
	btn.TextColor3 = Color3.fromRGB(0, 170, 255)
	btn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	btn.Font = Enum.Font.SourceSansBold
	btn.TextScaled = true
	btn.MouseButton1Click:Connect(function()
		waitForAlive()
		teleportTo(checkpoints[i])
	end)
end

local baseBtn = Instance.new("TextButton", scrollFrame)
baseBtn.Size = UDim2.new(1, -10, 0, 25)
baseBtn.Position = UDim2.new(0, 5, 0, (#checkpoints) * 30 + 5)
baseBtn.Text = "🏕️ Basecamp"
baseBtn.TextColor3 = Color3.fromRGB(0, 255, 100)
baseBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
baseBtn.Font = Enum.Font.SourceSansBold
baseBtn.TextScaled = true
baseBtn.MouseButton1Click:Connect(function()
	waitForAlive()
	teleportTo(basecamp)
end)

LocalPlayer.CharacterAdded:Connect(function()
	wait(1)
	if running then startTeleport() end
end)
