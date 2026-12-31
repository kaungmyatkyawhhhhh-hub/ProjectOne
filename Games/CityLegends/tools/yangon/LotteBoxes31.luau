--[[ LotteBoxes31 (Studio, Edit; 31 Dec 2026): takes the old street's driving boxes out of the Lotte forecourt, after road31j1 is in.
	B = loadstring(text)()   B.look() counts only   B.go()   B.undo()   B.done() before the save (the old boxes go for good)
	A box goes when its middle lies inside the old lane, its loop or the service lane, and it belongs to Yangon1to1.Roads.Collide* ]]
local B = {}
local SS = game:GetService("ServerStorage")
local KEEP = "LotteBoxes31Old"
-- x, z round the old streets east of Pyay Road's pavement and of the open mouth (east of x 28694 there)
local AREA = { { 28719, 21748 }, { 28760, 21748 }, { 28760, 21885 }, { 28850, 21895 }, { 28900, 21855 }, { 29030, 21815 }, { 29090, 21815 },
	{ 29125, 21860 }, { 29110, 21895 }, { 29000, 21935 }, { 29070, 21975 }, { 29065, 22015 }, { 29020, 22015 }, { 28830, 21950 }, { 28694, 21930 }, { 28694, 21888 } }

local function inside(x, z)
	local hit, j = false, #AREA
	for i = 1, #AREA do
		local a, b = AREA[i], AREA[j]
		if (a[2] > z) ~= (b[2] > z) and x < (b[1] - a[1]) * (z - a[2]) / (b[2] - a[2]) + a[1] then
			hit = not hit
		end
		j = i
	end
	return hit
end

local function boxes()
	local list, i = {}, 0
	for _, c in workspace.Yangon1to1.Roads:GetChildren() do
		if c.Name:match("^Collide") then
			for _, p in c:GetDescendants() do
				i += 1
				if i % 5000 == 0 then task.wait() end
				if p:IsA("BasePart") and p.Parent.Name ~= "CollideFix_Road29_road31j1" and inside(p.Position.X, p.Position.Z) then
					table.insert(list, p)
				end
			end
		end
	end
	return list
end

function B.look()
	return #boxes() .. " old boxes in the forecourt"
end

function B.go()
	if SS:FindFirstChild(KEEP) then return "already done" end
	local store = Instance.new("Folder")
	store.Name = KEEP
	local list = boxes()
	for _, p in list do
		local home = Instance.new("ObjectValue")
		home.Name, home.Value, home.Parent = "Home31", p.Parent, p
		p.Parent = store
	end
	store.Parent = SS
	return #list .. " boxes put away"
end

function B.undo()
	local store = SS:FindFirstChild(KEEP)
	if not store then return "nothing to put back" end
	local n = 0
	for _, p in store:GetChildren() do
		local home = p:FindFirstChild("Home31")
		if home and home.Value then
			p.Parent = home.Value
			home:Destroy()
			n += 1
		end
	end
	store:Destroy()
	return n .. " boxes back"
end

function B.done()
	local store = SS:FindFirstChild(KEEP)
	if store then store:Destroy() end
	return "old boxes gone"
end

return B
