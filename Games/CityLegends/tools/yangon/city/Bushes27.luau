--!nocheck
-- Bushes27.luau (Edit, 27 Dec): the blob bushes with big flat flowers by the Sedona and the Melia (models named BUSH) become
-- small trees of the street-tree kit (YgnKit.Templates: OKA_ot1v4 / v5 = the flowering ones) or, under 8 studs, the clipped shrub
-- of the median kit. Old ones: ServerStorage.OldBush27 (delete before publishing). MODE = "look" | "do" | "undo".
local MODE = ({ ... })[1] or "look"
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local L = workspace.Yangon1to1.Landmarks
local T = RS.YgnKit.Templates
local out = {}
if MODE == "undo" then
	local n = 0
	for _, m in workspace.Yangon1to1.Landmarks:GetDescendants() do
		if m.Name == "Bush27" then
			m.Parent = nil
			n += 1
		end
	end
	for _, r in SS.OldBush27:GetChildren() do
		r.Value.Parent = r:GetAttribute("Home") == "Sedona" and L.SedonaEntrance.Grounds or L.MeliaEntrance.Forecourt
	end
	return "taken out " .. n
end
local list = {}
for _, home in { L.SedonaEntrance.Grounds, L.MeliaEntrance.Forecourt } do
	for _, m in home:GetChildren() do
		if m.Name == "BUSH" then
			table.insert(list, { m, home })
		end
	end
end
for _, n in { "OKA_ot1v4", "OKA_ot1v5", "OKA_ot1v3" } do
	local t = T:FindFirstChild(n)
	table.insert(out, n .. " " .. (t and t.ClassName or "none") .. " " .. (t and (t:IsA("Model") and tostring(t:GetExtentsSize()) or "kids " .. #t:GetChildren()) or ""))
	if t and #out < 4 then
		for _, p in t:GetDescendants() do
			table.insert(out, "   " .. p.Name .. " " .. p.ClassName .. " " .. (p:IsA("BasePart") and tostring(p.Size) .. " off " .. tostring(p.Position) or ""))
		end
	end
end
table.insert(out, "bushes " .. #list)
if MODE == "look" then
	return table.concat(out, "\n")
end
local store = SS:FindFirstChild("OldBush27") or Instance.new("Folder")
store.Name, store.Parent = "OldBush27", SS
for i, e in list do
	local m, home = e[1], e[2]
	local size, mid = m:GetExtentsSize(), m:GetPivot().Position
	local box, bsize = m:GetBoundingBox()
	local foot = Vector3.new(box.Position.X, box.Position.Y - bsize.Y / 2, box.Position.Z)
	local new
	if size.Y > 8 then
		new = T[(i % 2 == 0) and "OKA_ot1v4" or "OKA_ot1v5"]:Clone()
	else
		new = RS.MedianKit.Shrub:Clone()
	end
	if not new:IsA("Model") then
		local w = Instance.new("Model")
		if new:IsA("BasePart") then
			new.Parent = w -- (its SurfaceAppearance stays inside it)
		else
			for _, c in new:GetChildren() do
				c.Parent = w
			end
		end
		new = w
	end
	local want = if size.Y > 8 then size.Y * 1.05 else size.Y
	new:ScaleTo(new:GetScale() * want / new:GetExtentsSize().Y)
	local nb, ns = new:GetBoundingBox()
	new:PivotTo(CFrame.new(foot - Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, i * 1.7, 0) * CFrame.new(Vector3.new(-nb.Position.X, -(nb.Position.Y - ns.Y / 2), -nb.Position.Z)) * new:GetPivot())
	new.Name = "Bush27"
	for _, p in new:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
		end
	end
	new.Parent = home
	local v = Instance.new("ObjectValue")
	v.Name, v.Value = "Bush" .. i, m
	v:SetAttribute("Home", if home == L.SedonaEntrance.Grounds then "Sedona" else "Melia")
	v.Parent = store
	m.Parent = v
	local a, b = new:GetBoundingBox()
	table.insert(out, i .. " foot " .. tostring(foot) .. " now " .. tostring(a.Position) .. " size " .. tostring(b))
end
return table.concat(out, "\n")
