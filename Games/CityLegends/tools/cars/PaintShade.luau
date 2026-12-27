--!native
--!optimize 2
--[[
	PaintShade (Studio, Edit; 27 Dec 2026, owner: "in real life lamborghinis its so glossy and the colourings ... ours looks
	fake"). Roblox lights a car panel by panel, so the folds, the gaps round the bonnet and the places under a lip stay as
	bright as the open bonnet: one flat colour. This works out how much open sky every corner of the paint sees and writes
	that shade into the mesh as corner colours. They tint the paint (CL_PaintGloss), whatever colour a player picks.
	Same triangles, no picture, no draw call; positions, UVs and normals are not touched.

	    local PS = loadstring(source)()
	    PS.start("lambrini_lp750@doors")  -> works in the background; PS.say() tells how far it is
	    PS.apply("lambrini_lp750@doors")  -> uploads the shaded meshes and puts them on the model
	    PS.back("lambrini_lp750@doors")   -> the old meshes again (their ids stay in attribute MeshPlain)
	Most cars exist twice in CarModels: whole, and "<id>@doors" with the doors apart (the one players drive). Do both.
	Model units are metres. The work happens outside the place: nothing goes to the shared edit server until apply.
]]

local AssetService = game:GetService("AssetService")

local PS = {}
PS.GROUP = 33151111
PS.RAYS = 20
PS.REACH = 0.32 -- metres: what is further away than this throws no shade
PS.LIFT = 0.004 -- a ray starts this far off the paint
PS.DARK = 0.30 -- the darkest a fold can get
PS.SLICE = 0.08 -- seconds of work between two breaths (Studio stays usable)
PS.GAMMA = 1.25 -- over 1 = only real folds get dark, open panels stay clean
PS.state = "nothing started"
PS.done = {} :: { [string]: any }

local function isPaint(n: string): boolean
	return n:sub(1, 10) == "Body_Paint" or n == "Body_A_CAR_PAINT" or n == "Body_MAIN_PAINT"
end

-- evenly spread directions over half a ball, more of them straight out (that is where the light comes from)
local function directions(n: number): { Vector3 }
	local out = {}
	local golden = math.pi * (3 - math.sqrt(5))
	for i = 1, n do
		local r = math.sqrt((i - 0.5) / n)
		local a = i * golden
		table.insert(out, Vector3.new(math.cos(a) * r, math.sin(a) * r, math.sqrt(1 - r * r)))
	end
	return out
end

local function load(d: MeshPart, base: CFrame): any
	local ok, em = pcall(function()
		return AssetService:CreateEditableMeshAsync(d.MeshContent)
	end)
	if not ok or not em then
		return nil
	end
	local ms = d.MeshSize
	local s = Vector3.new(d.Size.X / math.max(ms.X, 1e-9), d.Size.Y / math.max(ms.Y, 1e-9), d.Size.Z / math.max(ms.Z, 1e-9))
	local cf = base:ToObjectSpace(d.CFrame)
	local h = d.Size / 2
	local r = Vector3.new(
		math.abs(cf.RightVector.X) * h.X + math.abs(cf.UpVector.X) * h.Y + math.abs(cf.LookVector.X) * h.Z,
		math.abs(cf.RightVector.Y) * h.X + math.abs(cf.UpVector.Y) * h.Y + math.abs(cf.LookVector.Y) * h.Z,
		math.abs(cf.RightVector.Z) * h.X + math.abs(cf.UpVector.Z) * h.Y + math.abs(cf.LookVector.Z) * h.Z
	)
	return { d = d, em = em, s = s, cf = cf, lo = cf.Position - r, hi = cf.Position + r }
end

local function near(b: any, p: Vector3, k: number): boolean
	return p.X > b.lo.X - k and p.X < b.hi.X + k and p.Y > b.lo.Y - k and p.Y < b.hi.Y + k and p.Z > b.lo.Z - k and p.Z < b.hi.Z + k
end

function PS.start(id: string, opts: any?)
	local o = opts or {}
	local src = game.ReplicatedStorage.CarModels:FindFirstChild(id)
	if not src then
		PS.state = "no model " .. id
		return PS.state
	end
	PS.state = id .. ": loading"
	task.spawn(function()
		local ok, err = pcall(function()
			local model = src:Clone() -- (never put into the place)
			local base = if model:IsA("Model") then model:GetPivot() else CFrame.new()
			local paint, all = {}, {}
			-- all pieces at once: one after the other took a minute and a half (27 Dec)
			local left = 0
			for _, d in model:GetDescendants() do
				if d:IsA("MeshPart") and d.MeshId ~= "" and d.Transparency < 0.5 then
					if isPaint(d.Name) or (d.Name:sub(1, 5) == "Body_" and not d.Name:find("Shadow")) or d:FindFirstAncestor("Wheels") then
						left += 1
						task.spawn(function()
							local b = load(d, base)
							if b then
								table.insert(all, b)
								if isPaint(d.Name) then
									table.insert(paint, b)
								end
							end
							left -= 1
						end)
					end
				end
			end
			local since = os.clock()
			while left > 0 and os.clock() - since < 60 do
				task.wait()
			end
			if left > 0 then
				error(left .. " pieces did not load")
			end
			local dirs = directions(PS.RAYS)
			local report = { parts = {}, corners = 0, dark = 0 }
			local t0, spent = os.clock(), 0
			for pi, b in paint do
				local em = b.em
				local verts = em:GetVertices()
				local sum: { [number]: Vector3 } = {}
				for _, f in em:GetFaces() do
					local vs, ns = em:GetFaceVertices(f), em:GetFaceNormals(f)
					for k = 1, 3 do
						sum[vs[k]] = (sum[vs[k]] or Vector3.zero) + (em:GetNormal(ns[k]) or Vector3.zero)
					end
				end
				local colour: { [number]: number } = {}
				local slice = os.clock()
				for i, v in verts do
					local n0 = sum[v]
					local shade = 1
					if n0 and n0.Magnitude > 1e-6 then
						local n = b.cf:VectorToWorldSpace(n0 / b.s).Unit
						local p = b.cf * (em:GetPosition(v) * b.s) + n * PS.LIFT
						local hold = {}
						for _, x in all do
							if near(x, p, PS.REACH) then
								table.insert(hold, x)
							end
						end
						local t = if math.abs(n.Y) < 0.95 then n:Cross(Vector3.yAxis).Unit else n:Cross(Vector3.xAxis).Unit
						local u = n:Cross(t)
						local shut = 0
						for _, w in dirs do
							local dir = (t * w.X + u * w.Y + n * w.Z) * PS.REACH
							local closest = 1
							for _, x in hold do
								local from, along = x.cf:PointToObjectSpace(p) / x.s, x.cf:VectorToObjectSpace(dir) / x.s
								local face, hit = x.em:RaycastLocal(from, along)
								if face then
									closest = math.min(closest, (hit - from).Magnitude / along.Magnitude)
								end
							end
							shut += (1 - closest) -- (far away = hardly any shade)
						end
						local open = 1 - shut / #dirs
						shade = PS.DARK + (1 - PS.DARK) * math.clamp(open, 0, 1) ^ PS.GAMMA
					end
					report.corners += 1
					if shade < 0.75 then
						report.dark += 1
					end
					-- (a shade in a painted fold is a bit deeper in colour, not greyer: the paint shines on itself)
					colour[v] = em:AddColor(Color3.new(shade, shade * (0.94 + 0.06 * shade), shade * (0.88 + 0.12 * shade)), 1)
					if os.clock() - slice > PS.SLICE then
						PS.state = ("%s: paint %d of %d, corner %d of %d"):format(id, pi, #paint, i, #verts)
						task.wait()
						slice = os.clock()
					end
				end
				for k, f in em:GetFaces() do
					local vs = em:GetFaceVertices(f)
					em:SetFaceColors(f, { colour[vs[1]], colour[vs[2]], colour[vs[3]] })
					if os.clock() - slice > PS.SLICE then
						task.wait()
						slice = os.clock()
					end
				end
				table.insert(report.parts, ("%s %d corners"):format(b.d.Name, #verts))
			end
			for _, b in all do
				if not table.find(paint, b) then
					b.em:Destroy()
				end
			end
			spent = os.clock() - t0
			PS.done[id] = { paint = paint, report = report }
			PS.state = ("%s: READY in %.0f s, %d corners, %d in shade | %s"):format(id, spent, report.corners, report.dark, table.concat(report.parts, ", "))
		end)
		if not ok then
			PS.state = id .. ": ERROR " .. tostring(err)
		end
	end)
	return PS.state
end

function PS.say(): string
	return PS.state
end

-- uploads the shaded paint and puts it on the model
function PS.apply(id: string): string
	local got = PS.done[id]
	if not got then
		return "nothing ready for " .. id
	end
	local live = game.ReplicatedStorage.CarModels[id]
	local out = {}
	for _, b in got.paint do
		local target
		for _, d in live:GetDescendants() do
			if d:IsA("MeshPart") and d.Name == b.d.Name and d.MeshId == b.d.MeshId then
				target = d
				break
			end
		end
		if not target then
			table.insert(out, b.d.Name .. " NOT FOUND")
			continue
		end
		local res, newId
		for try = 1, 5 do -- (27 Dec: one upload of twelve failed for no reason)
			res, newId = AssetService:CreateAssetAsync(b.em, Enum.AssetType.Mesh, { Name = "PaintShade_" .. id .. "_" .. b.d.Name:sub(1, 24), Description = "Myanmar City", CreatorId = PS.GROUP, CreatorType = Enum.AssetCreatorType.Group })
			if res == Enum.CreateAssetResult.Success then
				break
			end
			task.wait(3 * try)
		end
		if res ~= Enum.CreateAssetResult.Success then
			table.insert(out, b.d.Name .. " " .. tostring(res))
			continue
		end
		local size, cf = target.Size, target.CFrame
		local fresh = AssetService:CreateMeshPartAsync(Content.fromAssetId(newId), { CollisionFidelity = target.CollisionFidelity, RenderFidelity = target.RenderFidelity })
		if target:GetAttribute("MeshPlain") == nil then
			target:SetAttribute("MeshPlain", target.MeshId)
		end
		target:ApplyMesh(fresh)
		target.Size, target.CFrame = size, cf
		table.insert(out, b.d.Name .. " " .. newId)
	end
	return table.concat(out, " | ")
end

-- several cars one after the other: PS.all({ "nisun_350z@doors", ... }) in the background; PS.log says how each one went
PS.log = {} :: { string }
function PS.all(ids: { string })
	task.spawn(function()
		for i, id in ids do
			PS.start(id)
			while not (PS.state:find(": READY", 1, true) or PS.state:find(": ERROR", 1, true) or PS.state:sub(1, 8) == "no model") do
				task.wait(0.5)
			end
			local got = PS.done[id]
			if got and #got.paint > 0 then
				local ok, said = pcall(PS.apply, id)
				table.insert(PS.log, ("%d/%d %s | %s"):format(i, #ids, PS.state:match("^(.-) |") or id, tostring(said)))
			else
				table.insert(PS.log, ("%d/%d NOT DONE %s"):format(i, #ids, PS.state))
			end
			PS.free(id)
			task.wait(0.5)
		end
		table.insert(PS.log, "ALL DONE")
	end)
end

function PS.free(id: string)
	for _, b in (PS.done[id] or { paint = {} }).paint do
		b.em:Destroy()
	end
	PS.done[id] = nil
end

function PS.back(id: string): string
	local n = 0
	for _, d in game.ReplicatedStorage.CarModels[id]:GetDescendants() do
		local old = d:GetAttribute("MeshPlain")
		if d:IsA("MeshPart") and type(old) == "string" then
			local size, cf = d.Size, d.CFrame
			d:ApplyMesh(AssetService:CreateMeshPartAsync(Content.fromUri(old), { CollisionFidelity = d.CollisionFidelity, RenderFidelity = d.RenderFidelity }))
			d.Size, d.CFrame = size, cf
			d:SetAttribute("MeshPlain", nil)
			n += 1
		end
	end
	return id .. ": " .. n .. " old meshes back"
end

return PS
