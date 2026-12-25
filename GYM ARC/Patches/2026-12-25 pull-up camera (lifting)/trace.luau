-- In Play, CLIENT, once, right after PLAY and before the growth. Read it with: return game.ReplicatedStorage.ZZ_Body.Value
-- Records only what can make Roblox's camera forget your own body. Changes nothing.
local p, cam = game.Players.LocalPlayer, workspace.CurrentCamera
local log = Instance.new("StringValue")
log.Name = "ZZ_Body"
log.Parent = game.ReplicatedStorage
local t0 = os.clock()
local function add(s) if #log.Value < 60000 then log.Value ..= string.format("%.1f %s\n", os.clock() - t0, s) end end
local function rootOf(s) return if s and s:IsA("Humanoid") then tostring(s.RootPart) else "-" end
add("start, subject " .. tostring(cam.CameraSubject) .. " root " .. rootOf(cam.CameraSubject))
p.CharacterAdded:Connect(function(c) add("ADDED " .. tostring(c) .. " current " .. tostring(c == p.Character)) end)
p.CharacterRemoving:Connect(function(c) add("REMOVING " .. tostring(c) .. " current " .. tostring(c == p.Character)) end)
cam:GetPropertyChangedSignal("CameraSubject"):Connect(function() add("SUBJECT " .. tostring(cam.CameraSubject) .. " root " .. rootOf(cam.CameraSubject)) end)
cam:GetPropertyChangedSignal("CameraType"):Connect(function() add("TYPE " .. cam.CameraType.Name) end)
local joined, near
game:GetService("RunService").Heartbeat:Connect(function()
	local c = p.Character
	local root, torso = c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChild("UpperTorso")
	if not (root and torso) then return end
	local j = torso:GetRootPart() == root:GetRootPart()
	if j ~= joined then joined = j add("chest joined to the root: " .. tostring(j)) end
	local n = p:GetAttribute("OnMachine") == true and (cam.CFrame.Position - cam.Focus.Position).Magnitude < 2
	if n ~= near then near = n add("camera inside on a machine: " .. tostring(n)) end
end)
return "recording"
