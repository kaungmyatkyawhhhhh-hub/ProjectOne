-- LIFT FX v4 mesh swap (run in Edit after insert_asset 98001459720976 into ServerStorage as "LiftFXSets_v4_raw").
-- Flattens the glb's _Node models into one Folder of 30 MeshParts named <Set>_<Piece>, keeps the old v3 folder as a backup.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local raw = SS:FindFirstChild("LiftFXSets_v4_raw") or workspace:FindFirstChild("LiftFXSets_v4_raw")
assert(raw, "insert 98001459720976 as LiftFXSets_v4_raw first")
local new = Instance.new("Folder")
new.Name = "LiftFXSets"
local n = 0
for _, d in raw:GetDescendants() do
	if d:IsA("MeshPart") then
		local name = d.Name:gsub("_Node$", "")
		local m = d.Parent
		if not name:match("^%u%l+_%u%l+$") and m and m:IsA("Model") then
			name = m.Name:gsub("_Node$", "")
		end
		if name:match("^%u%l+_%u%l+$") and not new:FindFirstChild(name) then
			local p = d:Clone()
			for _, c in p:GetChildren() do c:Destroy() end
			p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = name, true, false, false, false, false
			p.Parent = new
			n += 1
		end
	end
end
assert(n == 30, "expected 30 pieces, got " .. n)
local ga = RS:WaitForChild("GymAssets")
local old = ga:FindFirstChild("LiftFXSets")
if old then
	local bk = SS:FindFirstChild("LiftFXSets_v3_Before7Dec")
	if bk then bk:Destroy() end
	old.Name = "LiftFXSets_v3_Before7Dec"
	old.Parent = SS
end
new.Parent = ga
raw:Destroy()
return "swapped v4: " .. n .. " pieces"
