local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local cam = Workspace.CurrentCamera
local okCam = pcall(function()
	return cam.CFrame
end)

if not okCam then
	print("Camera.CFrame is not readable in this Matcha build.")
	return
end

local currentYaw = nil
local lastAppliedYaw = nil
local smoothSpeed = 14 -- higher = snappier, lower = smoother

local function shortestAngleDiff(fromAngle, toAngle)
	local diff = (toAngle - fromAngle + math.pi) % (2 * math.pi) - math.pi
	return diff
end

RunService.Stepped:Connect(function(deltaTime)
	local player = Players.LocalPlayer
	local char = player and player.Character
	local root = char and char.PrimaryPart
	if not root or not cam then
		return
	end

	-- Only run during upward jump motion; skip descent so gravity is not slowed
	local vel = root.AssemblyLinearVelocity
	if vel.Y <= 2 then
		currentYaw = nil
		lastAppliedYaw = nil
		return
	end

	local look = cam.CFrame.LookVector
	local flatX, flatZ = look.X, look.Z
	if (flatX * flatX + flatZ * flatZ) < 0.0001 then
		return
	end

	local targetYaw = math.atan2(-flatX, -flatZ)
	if not currentYaw then
		currentYaw = targetYaw
	end

	local dt = math.min(deltaTime or (1 / 60), 0.05)
	local alpha = 1 - math.exp(-smoothSpeed * dt)
	currentYaw = currentYaw + shortestAngleDiff(currentYaw, targetYaw) * alpha

	if lastAppliedYaw and math.abs(shortestAngleDiff(lastAppliedYaw, currentYaw)) < 0.08 then
		return
	end

	lastAppliedYaw = currentYaw
	local pos = root.Position

	pcall(function()
		root.CFrame = CFrame.new(pos.X, pos.Y, pos.Z) * CFrame.fromOrientation(0, currentYaw, 0)
	end)
end)
