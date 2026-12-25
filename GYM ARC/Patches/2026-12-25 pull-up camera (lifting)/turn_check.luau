-- Play, CLIENT. Point the camera BEFORE getting on: set workspace.CurrentCamera.CFrame, press E, wait 1.5 s, run this. Read only.
-- Zoom out to the normal walking zoom first: a player zoomed in under 5.5 reads FAIL here.
local cam, bar = workspace.CurrentCamera, nil
local root = game.Players.LocalPlayer.Character.HumanoidRootPart.Position
for _, m in game:GetService("CollectionService"):GetTagged("Machine") do
	local b = m:FindFirstChild("Bar")
	if b and b:IsA("BasePart") and (b.Position - root).Magnitude < 5 then bar = b end
end
assert(bar, "no bar within 5 studs: are you on a pull-up bar?")
local zoom, p, h = (cam.CFrame.Position - cam.Focus.Position).Magnitude, bar.CFrame:PointToObjectSpace(cam.CFrame.Position), bar.Size / 2
local gap = Vector3.new(math.max(math.abs(p.X) - h.X, 0), math.max(math.abs(p.Y) - h.Y, 0), math.max(math.abs(p.Z) - h.Z, 0)).Magnitude
local long = math.max(bar.Size.X, bar.Size.Y, bar.Size.Z)
local axis = (if bar.Size.X == long then bar.CFrame.RightVector elseif bar.Size.Z == long then bar.CFrame.LookVector else bar.CFrame.UpVector) * Vector3.new(1, 0, 1)
local off = math.deg(math.acos(math.min(1, math.abs((cam.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit:Dot(axis.Unit)))))
return string.format("%s %s zoom %.1f | lens to bar %.1f | %.0f degrees off the bar", if zoom >= 5.5 and gap > 1 and off >= 24 then "PASS" else "FAIL", bar:GetFullName(), zoom, gap, off)
