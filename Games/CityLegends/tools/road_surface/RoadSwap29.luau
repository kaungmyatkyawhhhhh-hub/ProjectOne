--[[ RoadSwap29 (Studio, Edit; 29 Dec 2026): puts one batch of redrawn roads in, and takes it out again.
	S = loadstring(text of RoadSwap26.luau)()   (its S.place reads the piece names)
	X = loadstring(text of RoadSwap29.luau)()
	D = loadstring(text of build/roads29/upload/<batch>_data.luau)()   = { name =, pieces =, list = "cell kind" lines, road =, median = boxes }
	X.go(S, D, packs)   packs = the inserted models of <batch>_<n>.glb. The old pieces wait in ServerStorage["RoadSwap29Old_" .. name]
	X.boxes(D)          driving boxes: a ray first; something solid within 0.3 of the wanted top = nothing to do. A pavement box, or a
	                    road box with no side over 12, standing over the new road goes to the store. Else a new box in Roads["CollideFix_Road29_" .. name]
	X.undo(name)        this batch out, everything back as it was before it. Batches go out in the opposite order they came in
	X.done(name)        after the owner's yes and BEFORE saving: the old pieces go for good
	X.state()           which batches are in
	Every function gives back ONE text. ]]
local X = {}
local SS = game:GetService("ServerStorage")
local OLD, FIX = "RoadSwap29Old_", "CollideFix_Road29_"
local SMALL = 12                                                         -- an old road box this small may go when it stands over the new road
local COPY = { "Material", "MaterialVariant", "Color", "Transparency", "CastShadow", "Reflectance" }

local function roads() return workspace.Yangon1to1.Roads end
local function rest(i) if i % 200 == 0 then task.wait() end end

local function away(p, store)
	local home = Instance.new("ObjectValue")
	home.Name, home.Value, home.Parent = "Home29", p.Parent, p
	p.Parent = store
end

local function sheets(D, packs)
	local n = 0
	for _, h in packs do
		for _, m in h:GetDescendants() do
			if m:IsA("MeshPart") then n += 1 end
		end
	end
	return n
end

function X.go(S, D, packs)
	if SS:FindFirstChild(OLD .. D.name) then return D.name .. " is already in: X.undo or X.done first" end
	local n = sheets(D, packs)
	if n ~= D.pieces then return "the packs have " .. n .. " pieces, not " .. D.pieces .. ": nothing changed" end
	local want, had, like, any = {}, {}, {}, {}
	for c, k in D.list:gmatch("(%S+) (%u+)") do want["Cell_" .. c .. "RMesh" .. k] = true end
	for i, c in roads().Meshes:GetChildren() do
		for _, p in c:GetChildren() do
			had[p] = true
			if p:IsA("MeshPart") then
				like[c.Name .. p.Name] = like[c.Name .. p.Name] or p
				any[p.Name] = any[p.Name] or p
			end
		end
		rest(i)
	end
	local store = Instance.new("Folder")
	store.Name, store.Parent = OLD .. D.name, SS
	local o = {}
	for _, h in packs do table.insert(o, S.place(h)) end
	local new, out, i = 0, 0, 0
	for _, c in roads().Meshes:GetChildren() do
		for _, p in c:GetChildren() do
			i += 1
			rest(i)
			if had[p] then continue end
			p:SetAttribute("Road29", D.name)
			new += 1
			local q = like[c.Name .. p.Name] or any[p.Name]            -- today's colours, from the piece it stands in for
			for _, a in q and COPY or {} do (p :: any)[a] = (q :: any)[a] end
		end
	end
	for p in had do
		i += 1
		rest(i)
		if want[p.Parent.Name .. p.Name] then
			away(p, store)
			out += 1
		end
	end
	return D.name .. ": " .. new .. " new pieces in, " .. out .. " old out | " .. table.concat(o, " | ")
end

function X.boxes(D)
	local store = SS:FindFirstChild(OLD .. D.name)
	if not store then return "X.go first" end
	local f = roads():FindFirstChild(FIX .. D.name, true)
	if f then f:Destroy() end
	f = Instance.new("Folder")
	f.Name = FIX .. D.name
	local solid = {}
	for _, c in roads():GetChildren() do
		if c.Name:match("^Collide") then table.insert(solid, c) end
	end
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, solid
	local fine, out, little, odd, i = 0, 0, 0, {}, 0
	for _, t in { { "R", D.road }, { "P", D.median } } do              -- the road first: it takes old pavement boxes away
		local tag, list = t[1], t[2]
		for _, b in list do
			i += 1
			rest(i)
			local hit
			for _ = 1, 6 do
				hit = workspace:Raycast(Vector3.new(b[1], b[2] + 3, b[3]), Vector3.new(0, -9, 0), rp)
				local p = hit and hit.Instance
				local kind = p and p:GetAttribute("RoadBox")
				local small = kind == "R" and math.max(p.Size.X, p.Size.Y, p.Size.Z) <= SMALL
				if hit and tag == "R" and hit.Position.Y > b[2] + 0.3 and (kind == "P" or small) then
					away(p, store)
					out += 1
					if small then little += 1 end
				else
					break
				end
			end
			local d = hit and hit.Position.Y - b[2]
			if d and math.abs(d) <= 0.3 then
				fine += 1
			elseif d and d > 0.3 then
				table.insert(odd, string.format("(%.0f, %.0f) %s %.1f too high", b[1], b[3], hit.Instance:GetFullName(), d))
			else
				local up = Vector3.new(-b[6], 1, -b[7]).Unit
				local right = Vector3.new(1, b[6], 0).Unit
				local p = Instance.new("Part")
				p.Name, p.Anchored, p.CanTouch, p.CanQuery, p.CastShadow, p.Transparency = "RCol", true, false, true, false, 1
				p.Size = Vector3.new(b[4] + 0.2, 1, b[5] + 0.2)
				p.CFrame = CFrame.fromMatrix(Vector3.new(b[1], b[2] - 0.05, b[3]) - up * 0.5, right, up, right:Cross(up).Unit)
				p:SetAttribute("RoadBox", tag)
				p.Parent = f
			end
		end
	end
	local n = #f:GetChildren()
	f.Parent = roads():FindFirstChild("Collide") or roads()
	return n .. " boxes in, " .. fine .. " were fine, " .. out .. " old boxes out (" .. little .. " small road boxes, the rest pavement), look at " .. #odd .. ": " .. table.concat(odd, "; "):sub(1, 3000)
end

function X.undo(name)
	local store = SS:FindFirstChild(OLD .. name)
	if not store then return name .. " is not in (or X.done was called)" end
	for _, s in SS:GetChildren() do
		if s ~= store and s.Name:sub(1, #OLD) == OLD then
			for _, p in s:GetChildren() do
				if p:GetAttribute("Road29") == name then return "first X.undo(\"" .. s.Name:sub(#OLD + 1) .. "\"): it stands on top of " .. name end
			end
		end
	end
	local n, back = 0, 0
	for i, p in roads().Meshes:GetDescendants() do
		if p:GetAttribute("Road29") == name then
			p:Destroy()
			n += 1
		end
		rest(i)
	end
	local f = roads():FindFirstChild(FIX .. name, true)
	if f then f:Destroy() end
	for i, p in store:GetChildren() do
		local h = p:FindFirstChild("Home29")
		if h and h.Value then
			p.Parent = h.Value
			h:Destroy()
			back += 1
		end
		rest(i)
	end
	local left = #store:GetChildren()
	if left == 0 then store:Destroy() end
	return name .. ": " .. n .. " new out, " .. back .. " old back, " .. left .. " without a home (0 is right)"
end

function X.done(name)
	local store = SS:FindFirstChild(OLD .. name)
	if not store then return name .. " has nothing waiting" end
	for _, p in store:GetChildren() do                                -- else undoing the older batch would lay its old pieces under this one
		local under = p:GetAttribute("Road29")
		if under and SS:FindFirstChild(OLD .. under) then return "first X.done(\"" .. under .. "\"): " .. name .. " stands on top of it" end
	end
	local n = #store:GetChildren()
	store:Destroy()
	return name .. ": " .. n .. " old pieces gone"
end

function X.state()
	local o, now = {}, {}
	for _, p in roads().Meshes:GetDescendants() do
		local b = p:GetAttribute("Road29")
		if b then now[b] = (now[b] or 0) + 1 end
	end
	for b, n in now do table.insert(o, b .. ": " .. n .. " pieces in, undo " .. (SS:FindFirstChild(OLD .. b) and "possible" or "gone")) end
	return #o > 0 and table.concat(o, " | ") or "no batch in"
end
return X
