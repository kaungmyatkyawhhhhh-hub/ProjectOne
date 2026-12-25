-- In Play, CLIENT, 3 s after E on the pull-up bar. PASS = camera over 6 studs from its focus. Read only.
local p, c = game.Players.LocalPlayer, workspace.CurrentCamera
local ch = p.Character
local root, torso = ch.HumanoidRootPart, ch.UpperTorso
local from = c.Focus.Position
local far = (c.CFrame.Position - from).Magnitude
local at = torso.CFrame:PointToObjectSpace(from)
local h = torso.Size / 2
local top = p.PlayerGui.LiftSoul.Screen.TopNumber.Weight.Text
return string.format("%s camera %.1f | %s top number %s | focus inside the chest box: %s | chest %s collides %s, drawn %.2f | same assembly as the root: %s | Focus - root %s",
	if far > 6 then "PASS" else "FAIL", far, if top == "0" then "FAIL" else "PASS", top,
	tostring(math.abs(at.X) < h.X and math.abs(at.Y) < h.Y and math.abs(at.Z) < h.Z), tostring(torso.Size), tostring(torso.CanCollide),
	(1 - torso.Transparency) * (1 - torso.LocalTransparencyModifier), tostring(torso:GetRootPart() == root:GetRootPart()), tostring(from - root.Position))
