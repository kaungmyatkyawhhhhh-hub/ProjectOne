--!nocheck
--[[ FlickerLift31 (Studio, Edit; 31 Dec 2026): parts faces that lie on each other inside a car. Nothing is cut and no part is added: single
	corners of a mesh move a few millimetres. Data: python build/swarm31/cabins/pack.py -> data/Lift*.luau (each returns a text).
	    FL = require(this)   FL.load(require(data1)) FL.load(require(data2)) ...
	    FL.check({ids})  counts only; then FL.say()     FL.run({ids})  uploads (group), puts on <id>@doors and <id>     FL.undo({ids})
	No list = every loaded car. LAST of all car tools: after CarFix, CutMoves, SeamsPlace, CabinPlace27. FL.undo BEFORE any of them runs or undoes.
	Old values: attributes MeshLift31 (old mesh), MineLift31, SizeLift31, CFLift31, PivotLift31; Lift31 on the model. ]]
local AS, Http = game:GetService("AssetService"), game:GetService("HttpService")
local FL = { GROUP = 33151111, CARS = {}, log = {}, failed = {}, left = 0 }
local LM = require(script.Parent.LiftMesh31)
local frameOf, points, cell, meant, shift = LM.frameOf, LM.points, LM.cell, LM.meant, LM.shift
local function note(s) table.insert(FL.log, s) end
local function fail(s) table.insert(FL.failed, s) end
local function models() return game.ReplicatedStorage:FindFirstChild("CarModels") or game.ServerStorage:FindFirstChild("CarModels", true) end
function FL.load(text) for id, c in Http:JSONDecode(text) do FL.CARS[id] = c end end

local function upload(em, name)
	local why
	for try = 1, 4 do
		local ok, res, id = pcall(function()
			return AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = name, Description = "car part", CreatorId = FL.GROUP, CreatorType = Enum.AssetCreatorType.Group })
		end)
		if ok and res == Enum.CreateAssetResult.Success then return id end
		why = tostring(res)
		task.wait(2 * try)
	end
	error("upload: " .. why)
end
local function loaded(content, p) return AS:CreateMeshPartAsync(content, { CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }) end
local function wear(p, part, size, cf)
	local tex = p.TextureID
	p:ApplyMesh(part)
	p.Size, p.CFrame, p.TextureID = size, cf, tex
end
local function put(p, part, mid, size)
	if p:GetAttribute("MeshLift31") then return end
	local piv = p:GetAttribute("MovePivot")
	p:SetAttribute("MeshLift31", p.MeshId)
	p:SetAttribute("SizeLift31", p.Size)
	p:SetAttribute("CFLift31", p.CFrame)
	if piv then
		p:SetAttribute("PivotLift31", piv)
		p:SetAttribute("MovePivot", (piv * p.Size - mid) / size) -- (the same hinge)
	end
	wear(p, part, size, p.CFrame * CFrame.new(mid))
	p:SetAttribute("MineLift31", p.MeshId)
end

local function car(id, only)
	local d = FL.CARS[id]
	local main, plain = models():FindFirstChild(id .. "@doors") or models():FindFirstChild(id), models():FindFirstChild(id)
	if not d or not main then return fail(id .. ": no data or no model") end
	if main:GetAttribute("Lift31") then return note(id .. ": is in already") end
	local f, n = frameOf(main, d.refs)
	if not f or n < math.max(2, #d.refs * 0.5) then return fail(string.format("%s: parts are not where the list has them (%d of %d)", id, n, #d.refs)) end
	local slips, all, asked, met = {}, {}, 0, {}
	for _, e in d.parts do -- one grid for each entry; a part can be meant by more than one
		local g = {}
		for _, t in points(e.w) do
			local c = cell(t.at)
			g[c] = g[c] or {}
			table.insert(g[c], t)
			asked += 1
		end
		local hit, slip = meant(main, e, f)
		for _, p in hit do
			slips[p], all[p] = slip, all[p] or {}
			for c, list in g do
				all[p][c] = all[p][c] or {}
				table.move(list, 1, #list, #all[p][c] + 1, all[p][c])
			end
		end
	end
	local jobs, before = {}, #FL.failed
	for p, g in all do
		local ok, em, mid, size, k = pcall(shift, p, f, g, met, slips[p])
		if not ok then fail(id .. " " .. p.Name .. ": " .. tostring(em)) continue end
		if k > 0 then
			local job = { p = p, mid = mid, size = size, was = p.MeshId }
			local good, why = only or pcall(function() job.part = loaded(Content.fromAssetId(upload(em, "CarLift_" .. id)), p) end)
			if good then table.insert(jobs, job) else fail(id .. " " .. p.Name .. ": " .. tostring(why)) end
		end
		em:Destroy()
	end
	local found = 0 for _ in met do found += 1 end
	note(string.format("%s: %d of %d corners found (%.0f%%), on %d meshes", id, found, asked, found / math.max(asked, 1) * 100, #jobs))
	if only then return end
	if #FL.failed > before then return fail(id .. ": left as it was, run it again") end
	if found < asked * (FL.LEAST or 0.85) then return fail(id .. ": too few corners found, left as it was") end
	for _, j in jobs do put(j.p, j.part, j.mid, j.size) end
	main:SetAttribute("Lift31", true)
	if plain and plain ~= main then -- the same meshes in the model without doors
		for _, p in plain:GetDescendants() do
			if not p:IsA("MeshPart") or p:GetAttribute("MeshLift31") then continue end
			for _, j in jobs do
				if p.MeshId == j.was and (p.Size - j.p:GetAttribute("SizeLift31")).Magnitude < 0.002 and p.Name == j.p.Name then put(p, j.part, j.mid, j.size) break end
			end
		end
		plain:SetAttribute("Lift31", true)
	end
end

local function undo(id)
	for _, name in { id .. "@doors", id } do
		local model = models():FindFirstChild(name)
		if not model then continue end
		local old, ok, why = {}, true, nil
		for _, p in model:GetDescendants() do
			if p:GetAttribute("MeshLift31") and p.MeshId == p:GetAttribute("MineLift31") then
				ok, why = pcall(function() old[p] = loaded(Content.fromUri(p:GetAttribute("MeshLift31")), p) end)
				if not ok then break end
			end
		end
		if not ok then fail(name .. ": an old mesh does not load, nothing changed: " .. tostring(why)) continue end
		local n = 0
		for p, part in old do
			wear(p, part, p:GetAttribute("SizeLift31"), p:GetAttribute("CFLift31"))
			if p:GetAttribute("PivotLift31") then p:SetAttribute("MovePivot", p:GetAttribute("PivotLift31")) end
			for _, a in { "MeshLift31", "MineLift31", "SizeLift31", "CFLift31", "PivotLift31" } do p:SetAttribute(a, nil) end
			n += 1
		end
		model:SetAttribute("Lift31", nil)
		note(name .. ": " .. n .. " meshes back")
	end
end

local function go(ids, one)
	if _G.CarFixBusy or _G.CutMovesBusy then warn("another car tool is busy") return false end
	if not ids then ids = {} for id in FL.CARS do table.insert(ids, id) end end
	FL.log, FL.failed, FL.left = {}, {}, #ids
	_G.CarFixBusy = if #ids > 0 then "FlickerLift31" else nil
	task.spawn(function()
		for _, id in ids do
			local ok, why = pcall(one, id)
			if not ok then fail(id .. ": " .. tostring(why)) end
			FL.left -= 1
		end
		_G.CarFixBusy = nil
	end)
	return true
end
function FL.check(ids) return go(ids, function(id) car(id, true) end) end
function FL.run(ids) return go(ids, function(id) car(id, false) end) end
function FL.undo(ids) return go(ids, undo) end
function FL.say()
	for _, l in FL.log do print("  " .. l) end
	for _, l in FL.failed do print("  ! " .. l) end
	return print("[Lift31] cars to go: " .. FL.left)
end
return FL
