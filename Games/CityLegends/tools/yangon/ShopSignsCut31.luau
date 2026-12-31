-- ShopSignsCut31 (Edit, 31 Dec 2026): 14 sheets of baked shop signs without the 70 pieces that hung inside replaced lots
-- (tools/yangon/city/signs_in_lots.py). S.go(modelId), S.undo(); the old sheets wait in ServerStorage.ShopSigns31Old.
local S = {} -- model 126470406263006
local R = {
	ShopSigns_c13x14_2 = { 24199.63, 32.12, 26003.76, 1787.353, 12.968, 1715.994 },
	ShopSigns_c15x16_2 = { 27173.33, 64.89, 29269.0, 558.75, 12.103, 747.446 },
	ShopSigns_c15x18_1 = { 27762.78, 76.49, 33150.27, 1745.097, 36.823, 1729.595 },
	ShopSigns_c17x19_1 = { 31335.94, 69.61, 34721.756, 1739.703, 30.193, 1200.451 },
	ShopSigns_c20x11_2 = { 36757.46, 38.56, 19857.99, 1194.638, 15.193, 274.978 },
	ShopSigns_c21x16_2 = { 38044.23, 51.9184, 29570.53, 816.853, 24.241, 1755.227 },
	ShopSigns_c21x22_1 = { 38525.13, 43.56, 40374.1252, 1774.441, 18.708, 1609.992 },
	ShopSigns_c22x16_1 = { 40623.32, 44.53, 29694.93, 754.951, 12.413, 1367.754 },
	ShopSigns_c22x17_2 = { 40301.27, 43.14, 31573.69, 1757.156, 19.698, 1375.54 },
	ShopSigns_c22x18_1 = { 40396.81, 43.77, 33139.93, 1635.637, 26.188, 1768.137 },
	ShopSigns_c22x25_1 = { 40323.18, 38.2175, 45659.6, 1774.564, 21.493, 1708.578 },
	ShopSigns_c22x25_2 = { 40332.75, 36.4975, 45691.26, 1765.554, 18.853, 1787.88 },
	ShopSigns_c23x14_2 = { 42043.4, 37.95, 25936.29, 1610.763, 20.888, 1688.502 },
	ShopSigns_c26x14_1 = { 47373.3, 36.67, 25896.8, 1560.811, 14.211, 1567.799 },
}
local SS = game:GetService("ServerStorage")
function S.go(id: number): string
	local F = workspace.Yangon1to1.ShopSigns
	assert(not SS:FindFirstChild("ShopSigns31Old"), "already in")
	local m = game:GetService("InsertService"):LoadAsset(id)
	local old, n, off = Instance.new("Folder"), 0, 0
	old.Name = "ShopSigns31Old"
	old.Parent = SS
	for name, r in R do
		local a, b = F:FindFirstChild(name), m:FindFirstChild(name, true)
		assert(a and b, name)
		local new = a:Clone()
		new:ApplyMesh(b)
		new.Size, new.CFrame = Vector3.new(r[4], r[5], r[6]), a.CFrame.Rotation + Vector3.new(r[1], r[2], r[3])
		off = math.max(off, (b.MeshSize - new.Size).Magnitude)
		new.Parent, a.Parent = F, old
		n += 1
	end
	m:Destroy()
	return n .. " sheets, size off at most " .. off
end
function S.undo(): string
	local old = SS.ShopSigns31Old
	for _, a in old:GetChildren() do
		workspace.Yangon1to1.ShopSigns[a.Name]:Destroy()
		a.Parent = workspace.Yangon1to1.ShopSigns
	end
	old:Destroy()
	return "back"
end
return S
