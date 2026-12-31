--[[ PlazaIsland31 (Studio, Edit; 31 Dec 2026), after road31j1 is in: the island at Myanmar Plaza is now part of the road drawing.
	I = loadstring(text)()   I.look() changes nothing   I.go()   I.undo()   I.done() before the save
	go(): the old lawn waits in ServerStorage, the two palms stand on the new island, the KeepOut mark for trees goes along with it. ]]
local I = {}
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local KEEP = "PlazaIsland31Old"
local SPOTS = { Vector2.new(34706, 27042), Vector2.new(34717, 27044) }   -- on the lawn, 2.5 studs or more from the kerb
local MIDDLE = Vector2.new(34709, 27045)

local function old() return workspace.Yangon1to1.Parks:FindFirstChild("MPJunctionIsland") end
local function mark() return RS.YgnKit.KeepOut:FindFirstChild("mp_island") end
local function plants(f)
	local t = {}
	for _, c in f:GetChildren() do
		if c:IsA("Model") and c.Name ~= "Lawn" then table.insert(t, c) end
	end
	return t
end

function I.look()
	local f, m = old(), mark()
	local s = f and (#plants(f) .. " plants, lawn " .. tostring(f:FindFirstChild("Lawn") ~= nil)) or "no old island"
	return s .. "; KeepOut " .. (m and m.ClassName or "none")
end

function I.go()
	local f = old()
	if not f then return "no old island" end
	if SS:FindFirstChild(KEEP) then return "already done" end
	local store = Instance.new("Folder")
	store.Name = KEEP
	local lawn = f:FindFirstChild("Lawn")
	if lawn then lawn.Parent = store end
	for i, p in plants(f) do
		local cf, at = p:GetPivot(), SPOTS[i]
		p:SetAttribute("Was31", cf)
		if at then
			p:PivotTo(CFrame.new(at.X, cf.Y, at.Y) * cf.Rotation)
		else
			p:SetAttribute("Store31", true)
			p.Parent = store
		end
	end
	local m = mark()
	if m and m:IsA("BasePart") then
		m:SetAttribute("Was31", m.CFrame)
		m.CFrame = CFrame.new(MIDDLE.X, m.Position.Y, MIDDLE.Y) * m.CFrame.Rotation
	end
	store.Parent = SS
	return "done; KeepOut " .. (m and (m:IsA("BasePart") and "moved" or "is a " .. m.ClassName .. ": move it by hand") or "none")
end

function I.undo()
	local store, f, m = SS:FindFirstChild(KEEP), old(), mark()
	if not store then return "nothing to undo" end
	for _, c in store:GetChildren() do c.Parent = f end
	store:Destroy()
	for _, p in plants(f) do
		local was = p:GetAttribute("Was31")
		if was then p:PivotTo(was) end
		p:SetAttribute("Was31", nil)
		p:SetAttribute("Store31", nil)
	end
	if m and m:GetAttribute("Was31") then
		m.CFrame = m:GetAttribute("Was31")
		m:SetAttribute("Was31", nil)
	end
	return "old island back"
end

function I.done()
	local store = SS:FindFirstChild(KEEP)
	if store then store:Destroy() end
	return "old lawn gone"
end

return I
