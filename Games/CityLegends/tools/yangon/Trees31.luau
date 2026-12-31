--[[ Trees31 (31 Dec 2026, owner: "fix the trees"): rain trees and shade trees get crowns of round leaf clumps with sky between them
	(tools/trees/clump_render.py -> clump_atlas.py -> clump_tree.py). Flame trees, palms and the far layer stay (the far trees have the
	same trunk, limbs and crown outline). Studio Edit:
	  local M = loadstring(...)()   M.go()  every tree of the old three meshes: kit templates + trees that stand; M.go(true) = back
	  M.stage(at)  old and new next to each other in workspace._Row (test only) ]]
local M = {}
M.OLD = { model = 79265110321988, atlas = "rbxassetid://77387285317844" }
M.NEW = { model = 91489683436845, atlas = "rbxassetid://131985179606788" }
M.ROUGH = "rbxassetid://129339459957618"
M.NAMES = { "RainA", "RainB", "Shade" }
local function load(s)
	local a, t = game:GetService("InsertService"):LoadAsset(s.model), {}
	for _, n in M.NAMES do t[n] = a:FindFirstChild(n, true) end
	return t
end
-- q keeps its trunk foot, its turn and its scale; only the mesh, the box and the leaf picture change
local function put(q, a, b, atlas)
	local k = q.Size / a.Size
	local foot = q.CFrame * CFrame.new(-a.Position * k)
	local cf, fid = foot * CFrame.new(b.Position * k), q.RenderFidelity
	q:ApplyMesh(b)
	q.Size, q.CFrame, q.RenderFidelity = b.Size * k, cf, fid
	local sa = q:FindFirstChildWhichIsA("SurfaceAppearance")
	if sa then
		local n = Instance.new("SurfaceAppearance")
		n.ColorMap, n.RoughnessMap, n.AlphaMode, n.Color = atlas, M.ROUGH, Enum.AlphaMode.Transparency, sa.Color
		sa:Destroy()
		n.Parent = q
	end
	if q:GetAttribute("S") then
		local s = q:GetAttribute("S") / a.Size
		q:SetAttribute("S", b.Size * s)
		q:SetAttribute("C", b.Position * s)
	end
	return q
end
function M.go(back)
	local f, t = if back then M.NEW else M.OLD, if back then M.OLD else M.NEW
	local a, b, of, n = load(f), load(t), {}, {}
	for _, k in M.NAMES do of[a[k].MeshId] = k end
	local seen = 0
	for _, root in { game.ReplicatedStorage.YgnKit.Templates, workspace.Yangon1to1, game.ServerStorage } do
		for _, q in root:GetDescendants() do
			local k = q:IsA("MeshPart") and of[q.MeshId]
			if k then put(q, a[k], b[k], t.atlas) n[k] = (n[k] or 0) + 1 end
			seen += 1
			if seen % 3000 == 0 then task.wait() end
		end
	end
	local o = {}
	for k, c in n do table.insert(o, k .. " " .. c) end
	return "trees: " .. table.concat(o, ", ")
end
function M.stage(at)
	local r = Instance.new("Folder") r.Name = "_Row" r.Parent = workspace
	local a, b = load(M.OLD), load(M.NEW)
	for i, k in M.NAMES do
		for j, s in { a, b } do
			local q = s[k]:Clone()
			q.Anchored, q.CanCollide, q.Color, q.DoubleSided, q.Material = true, false, Color3.new(1, 1, 1), false, Enum.Material.Plastic
			q.RenderFidelity = Enum.RenderFidelity.Precise
			q.Size = s[k].Size * 2.7
			q.CFrame = at * CFrame.new((i - 1) * 58, 0, (j - 1) * 70) * CFrame.new(s[k].Position * 2.7)
			local sa = Instance.new("SurfaceAppearance")
			sa.ColorMap, sa.RoughnessMap, sa.AlphaMode = if j == 1 then M.OLD.atlas else M.NEW.atlas, M.ROUGH, Enum.AlphaMode.Transparency
			sa.Parent = q
			q.Parent = r
		end
	end
	return "staged"
end
return M
