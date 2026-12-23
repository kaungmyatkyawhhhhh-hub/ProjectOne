-- CLIENT, once per Play. _G.V(filter) = buttons you can tap; _G.S() = where am I; _G.At() = teleport to a KNOWN spot only.
local P = game.Players.LocalPlayer
local pg = P:WaitForChild("PlayerGui")
_G.Shown = function(o)
	if not o:IsA("GuiObject") then return false end
	local x = o
	while x and x ~= pg do
		if x:IsA("GuiObject") and not x.Visible then return false end
		if x:IsA("LayerCollector") and not x.Enabled then return false end
		x = x.Parent
	end
	return o.AbsoluteSize.X > 2
end
_G.V = function(f)
	local r = {}
	for _, o in ipairs(pg:GetDescendants()) do
		if o:IsA("GuiButton") and _G.Shown(o) and (not f or string.find(o:GetFullName(), f, 1, true)) then
			local c = o.AbsolutePosition + o.AbsoluteSize / 2
			r[#r + 1] = string.format("%s %d,%d", (string.gsub(o:GetFullName(), "^Players%.[^.]+%.PlayerGui%.", "")), c.X, c.Y)
		end
	end
	return table.concat(r, "\n")
end
_G.S = function()
	local c, h = workspace.CurrentCamera, P.Character and P.Character:FindFirstChild("HumanoidRootPart")
	return string.format("%s fov %.0f | window %s | machine %s | gate %s | at %s", c.CameraType.Name, c.FieldOfView,
		tostring(P:GetAttribute("WindowOpen")), tostring(P:GetAttribute("OnMachine")), tostring(P:GetAttribute("GateWhy")), tostring(h and h.Position))
end
-- stood on before, safe: squat 30,-5.5,-50 | deadlift -25,4,-49 | bench -68,4,-41 | incline -68,4,-20 | Sam -6.9,4,-100 | open -10,4,-24
_G.At = function(x, y, z, lx, lz)
	P.Character.HumanoidRootPart.CFrame = CFrame.lookAt(Vector3.new(x, y, z), Vector3.new(x + (lx or 0), y, z + (lz or -1)))
end
return _G.S() .. "\n" .. _G.V()
