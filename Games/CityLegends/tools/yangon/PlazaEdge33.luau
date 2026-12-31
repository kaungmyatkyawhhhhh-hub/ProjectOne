--!nocheck
-- PlazaEdge33 (Edit, 1 Jan 2027): the Plaza's paving ends in 3-stud teeth along the pavement of Kabar Aye Pagoda Road, with
-- green and brown bits between (z 27644..27790). A granite edging covers that line. return { go, undo }
local M = {}
local X = { { 27644, 41.34 }, { 27654, 41.34 }, { 27664, 41.3 }, { 27674, 41.18 }, { 27684, 41.12 }, { 27694, 40.98 }, { 27704, 40.95 }, { 27714, 40.9 }, { 27724, 40.82 }, { 27734, 40.76 }, { 27744, 40.6 }, { 27754, 40.54 }, { 27764, 40.46 }, { 27774, 40.42 }, { 27790, 40.4 } }
local function line(z) return 34616.6 - (z - 27650) * 0.1165 end
local function home() return workspace.Yangon1to1.Landmarks.PlazaMelia31 end
function M.undo()
	local f = home():FindFirstChild("PlazaEdge33")
	if f then f:Destroy() end
end
function M.go()
	M.undo()
	local f = Instance.new("Folder")
	f.Name = "PlazaEdge33"
	for i = 2, #X do
		local a, b = Vector3.new(line(X[i - 1][1]), X[i - 1][2], X[i - 1][1]), Vector3.new(line(X[i][1]), X[i][2], X[i][1])
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = "Edging", true, false, false, false, false
		p.Material, p.MaterialVariant, p.Color = Enum.Material.Pavement, "NovoGranite", Color3.fromRGB(168, 164, 156)
		p.Size = Vector3.new(3.3, 1.4, (b - a).Magnitude + 0.02)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.new(0, -0.7, 0)
		p.Parent = f
	end
	f.Parent = home()
	return #f:GetChildren()
end
return M
