--[[
	Wheel kit v3 on the car models (Studio, Edit; 27 Dec 2026). The rows are in tools/wheels/rims3.luau, the meshes come
	from wheel_library_v3.py (faces, barrel, tyres) and brakes3.py (discs, calipers, shield). RimSwap2 stays as it is.

	Put both files as ModuleScripts in ServerStorage (RimSwap3, Rims3), the loaded meshes in ServerStorage.WheelsV3Holding
	(any number of models inside), then per car:
		local SS = game.ServerStorage
		local R, T = require(SS.RimSwap3:Clone()), require(SS.Rims3:Clone())   -- (a clone: require keeps the old text)
		print(R.buildKit(T.IDS))                              -- once, and again after every new design
		print(R.apply("bnw_330i_g20", T.get("bnw_330i_g20"), T.IDS))
		print(R.check("bnw_330i_g20"))                        -- (own wheels: give the row too, check(id, row))
		R.undo("bnw_330i_g20")
	list(id) shows every piece in a car's wheels and what this tool takes it for (needed for the cars that keep their own).

	Every piece fills the same box, so all take one CFrame and Size. In the kit's meshes (Studio's importer turns them
	round) the outer face looks along -X, up is +Y, a caliper ending in A sits towards +Z, one ending in B towards -Z.
	The old pieces wait in ServerStorage.OldCarModels/<id>_wheels3 (also for the scissor-door twin <id>@doors), each in an
	ObjectValue that remembers its parent. A car that wears v2 gets its v2 wheels back by undo. Never run RimSwap2.undo or
	RimSwap2.apply on a car that wears v3: RimSwap3.undo first.
]]
local AssetService = game:GetService("AssetService")

local RimSwap3 = {}

local CORNERS = { "FL", "FR", "RL", "RR" }
local BACKUP, KIT = "_wheels3", "RimKit3"
local WHITE = Color3.new(1, 1, 1)
local DISC_BASE = 0.74 -- the disc's radius in the kit, as a share of the rim's (a row's discSize scales it)
local BARREL_IN = 0.868 -- the barrel's narrowest radius over the disc

---------------------------------------------------------------------- small helpers
local function rgb(t): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end

local function pic(IDS, name: string): string
	-- (front and rear share one picture: ao_X_faceD = ao_X_face)
	local v = IDS[name]
	if not v and string.sub(name, -1) == "D" then
		v = IDS[string.sub(name, 1, -2)]
	end
	assert(v, "no picture id for " .. name)
	return "rbxassetid://" .. tostring(v)
end

local function flatPic(IDS, v: number): string
	-- the nearest one-value picture (metalness, roughness)
	local best, bd = "v000", 2
	for _, k in { 0, 15, 25, 35, 45, 55, 70, 85, 100 } do
		local d = math.abs(k / 100 - v)
		if d < bd then
			best, bd = string.format("v%03d", k), d
		end
	end
	return pic(IDS, best)
end

local function dress(part: MeshPart, maps: { [string]: string }, color: Color3?): SurfaceAppearance
	for _, c in part:GetChildren() do
		if c:IsA("SurfaceAppearance") then
			c:Destroy()
		end
	end
	local s = Instance.new("SurfaceAppearance")
	for k, v in maps do
		local any = s :: any
		any[k] = v
	end
	s.Color = color or WHITE
	s.Parent = part
	return s
end

local function precise(p: BasePart): boolean
	return pcall(function()
		local m = p :: any
		m.RenderFidelity = Enum.RenderFidelity.Precise
		m.CollisionFidelity = Enum.CollisionFidelity.Box
	end)
end

-- half the length of a part's box along a world direction
local function reach(p: BasePart, dir: Vector3): number
	local cf, s = p.CFrame, p.Size
	return (math.abs(cf.XVector:Dot(dir)) * s.X + math.abs(cf.YVector:Dot(dir)) * s.Y + math.abs(cf.ZVector:Dot(dir)) * s.Z) / 2
end

local function dia(p: BasePart): number
	return math.max(p.Size.X, p.Size.Y, p.Size.Z)
end

local function short(name: string): string
	-- a corner piece's name without its corner
	return (string.gsub(name, "^[FR][LR]_", ""))
end

local function partsOf(inst: Instance): { BasePart }
	local out = {}
	if inst:IsA("BasePart") then
		table.insert(out, inst)
	end
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(out, d)
		end
	end
	return out
end

local function eachModel(id: string, fn: (Model, string) -> string?): string
	local out = {}
	for _, name in { id, id .. "@doors" } do
		local m = game.ReplicatedStorage.CarModels:FindFirstChild(name)
		if m then
			table.insert(out, fn(m :: Model, name) or "")
		end
	end
	assert(#out > 0, "no model " .. id)
	return table.concat(out, "\n")
end

---------------------------------------------------------------------- the kit
-- every mesh once in ServerStorage.RimKit3 with its role. src: another place to look in than WheelsV3Holding
function RimSwap3.buildKit(IDS, src: Instance?): string
	local from = src or game.ServerStorage:FindFirstChild("WheelsV3Holding")
	assert(from, "put the loaded models in ServerStorage.WheelsV3Holding")
	local kit = game.ServerStorage:FindFirstChild(KIT)
	if not kit then
		kit = Instance.new("Folder")
		kit.Name = KIT
		kit.Parent = game.ServerStorage
	end
	local n, odd, loose = 0, {}, 0
	for _, d in from:GetDescendants() do
		if not d:IsA("MeshPart") or string.sub(d.Name, 1, 3) ~= "R2_" then
			continue
		end
		local name = d.Name
		local design, piece = string.match(name, "^R2_(%w+)_(%a+)$")
		local role
		if name == "R2_Barrel3" then
			role = "Barrel"
		elseif string.match(name, "^R2_Tyre%d+$") then
			role = "Tyre"
		elseif string.match(name, "^R2_Disc3%u$") then
			role = "Disc"
		elseif string.match(name, "^R2_Cal%d[AB]$") then
			role = "Caliper"
		elseif design then
			role = if string.sub(piece, -1) == "D" then string.sub(piece, 1, -2) else piece
		end
		if not role then
			table.insert(odd, name .. " (what is it?)")
			continue
		end
		-- all rim pieces fill one box of 0.96 x 2 x 2, tyres 1 x 2 x 2: a mesh that doesn't would be stretched
		local want = if role == "Tyre" then 0.5 else 0.48
		if math.abs(d.Size.X / d.Size.Y - want) > 0.004 or math.abs(d.Size.Y / d.Size.Z - 1) > 0.004 then
			table.insert(odd, string.format("%s has box %.3f %.3f %.3f", name, d.Size.X, d.Size.Y, d.Size.Z))
		end
		local was = kit:FindFirstChild(name)
		if was then
			was:Destroy()
		end
		local p = d:Clone() :: MeshPart
		p:ClearAllChildren()
		p.Anchored = true
		p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
		p.Material = Enum.Material.SmoothPlastic
		p.Color = WHITE
		if not precise(p) then
			loose += 1
		end
		p:SetAttribute("WheelRole", role)
		if role == "Tyre" then
			p:SetAttribute("TyreK", tonumber(string.sub(name, 8)))
		elseif role == "Caliper" then
			p:SetAttribute("Hand", string.sub(name, -1))
		elseif design then
			p:SetAttribute("Design", design)
			p:SetAttribute("Deep", string.sub(piece, -1) == "D")
		end
		p.Parent = kit
		n += 1
	end
	return string.format("kit 3: %d meshes%s%s", n, if #odd > 0 then ", LOOK AT: " .. table.concat(odd, ", ") else "", if loose > 0 then ", " .. loose .. " without Precise / Box (run it from the command bar)" else "")
end

-- a mesh of kit 3, or for the pieces v2 has too (tyres 66 / 71 / 75, brakes until brakes3.glb is loaded) of kit 2
local function mesh(name: string): MeshPart?
	for _, k in { KIT, "RimKit2" } do
		local f = game.ServerStorage:FindFirstChild(k)
		local p = f and f:FindFirstChild(name)
		if p then
			return p :: MeshPart
		end
	end
	return nil
end

---------------------------------------------------------------------- measuring a car
type Corner = { group: Instance, tyre: BasePart, at: Vector3, D: number, W: number, out: Vector3, kit: boolean }

local function measure(model: Model)
	local wheels = model:FindFirstChild("Wheels", true) :: Instance
	assert(wheels, model.Name .. ": no Wheels")
	local q: { [string]: Corner } = {}
	for _, corner in CORNERS do
		local g = wheels:FindFirstChild(corner) :: Instance
		assert(g, model.Name .. ": no " .. corner)
		local best: BasePart? = nil
		for _, p in partsOf(g) do
			local role = p:GetAttribute("WheelRole")
			if role == "Tyre" then
				best = p
				break
			end
			if role ~= "Blur" and p.Transparency < 0.98 and not string.find(string.lower(p.Name), "static", 1, true) then
				if not best or dia(p) > dia(best) then
					best = p
				end
			end
		end
		assert(best, model.Name .. " " .. corner .. ": no wheel part")
		local t = best :: BasePart
		q[corner] = { group = g, tyre = t, at = t.Position, D = dia(t), W = 0, out = Vector3.xAxis, kit = t:GetAttribute("WheelRole") == "Tyre" }
	end
	local axle = (q.FL.at + q.FR.at) / 2 - (q.RL.at + q.RR.at) / 2
	local fwd = Vector3.new(axle.X, 0, axle.Z).Unit
	local right = fwd:Cross(Vector3.yAxis)
	local mid = (q.FL.at + q.FR.at + q.RL.at + q.RR.at) / 4
	local ground = math.huge
	for _, c in q do
		c.out = if (c.at - mid):Dot(right) > 0 then right else -right
		c.W = 2 * reach(c.tyre, right)
		ground = math.min(ground, c.at.Y - c.D / 2)
	end
	return { q = q, wheels = wheels, fwd = fwd, right = right, mid = mid, ground = ground, wb = axle.Magnitude }
end

-- pieces of the body that belong to a wheel: an old tyre ring reaches the ground, nothing else of a car does;
-- an old disc or caliper sits inside the wheel. sizes: the tyres' heights (default: the ones that are on)
local function leftovers(model: Model, m, sizes: { [string]: number }?): ({ BasePart }, { BasePart })
	local tyres, brakes = {}, {}
	for _, p in partsOf(model) do
		if p:IsDescendantOf(m.wheels) or p.Transparency >= 0.98 then
			continue
		end
		local half = reach(p, Vector3.yAxis)
		local low = p.Position.Y - half
		for corner, c in m.q do
			local D = sizes and sizes[corner] or c.D
			local rel = p.Position - c.at
			local along, side = math.abs(rel:Dot(m.fwd)), math.abs(rel:Dot(m.right))
			local covers = along < reach(p, m.fwd) + D * 0.25 and side < reach(p, m.right) + c.W
			if covers and low < c.at.Y - D * 0.47 then
				table.insert(tyres, p)
				break
			end
			if side < c.W * 0.6 and Vector2.new(along, rel.Y).Magnitude < D * 0.25 and half < D * 0.4 and reach(p, m.fwd) < D * 0.4 then
				table.insert(brakes, p)
				break
			end
		end
	end
	return tyres, brakes
end

---------------------------------------------------------------------- what a piece in a car's own wheel is
local ROLE_KIND = { Tyre = "Tyre", Disc = "Disc", Caliper = "Caliper", Shield = "Other" }

local function kindOf(p: BasePart, c: Corner, parts: { [string]: string }?): string
	local given = parts and (parts[short(p.Name)] or parts[p.Name])
	if given then
		return given
	end
	local role = p:GetAttribute("WheelRole")
	if role then
		return ROLE_KIND[role] or "Rim"
	end
	local n = string.lower(p.Name)
	local function has(...: string): boolean
		for _, w in { ... } do
			if string.find(n, w, 1, true) then
				return true
			end
		end
		return false
	end
	local rel = p.Position - c.at
	local off = (rel - c.out * rel:Dot(c.out)).Magnitude / c.D -- how far beside the axle its middle lies
	local size, thick = dia(p) / c.D, 2 * reach(p, c.out) / c.W
	if p == c.tyre or has("tyre", "tire", "rubber") then
		return "Tyre"
	elseif has("calip") then
		return "Caliper"
	elseif has("disc", "disk", "rotor") then
		return "Disc"
	elseif has("brake") then
		return if off > 0.06 or has("static") then "Caliper" else "Disc"
	elseif has("static") then
		return if off > 0.1 and size > 0.15 then "Caliper" else "Other"
	elseif off < 0.05 and size > 0.35 and size < 0.62 and thick < 0.2 then
		return "Disc"
	elseif off < 0.05 or has("rim", "wheel") then
		return "Rim"
	end
	return "Other"
end

function RimSwap3.list(id: string, cfg): string
	return eachModel(id, function(model, name)
		local m = measure(model)
		local out = { string.format("%s: wheelbase %.3f, ground %.3f", name, m.wb, m.ground) }
		for _, corner in CORNERS do
			local c = m.q[corner]
			table.insert(out, string.format("  %s tyre D %.3f W %.3f", corner, c.D, c.W))
			for _, p in partsOf(c.group) do
				local rel = p.Position - c.at
				table.insert(out, string.format("    %-7s %s  D %.0f%% W %.0f%% of the tyre, %.2f ahead, %.2f up%s", kindOf(p, c, cfg and cfg.parts), p.Name, dia(p) / c.D * 100, 200 * reach(p, c.out) / c.W, rel:Dot(m.fwd) / c.D, rel.Y / c.D, if p:FindFirstChildOfClass("SurfaceAppearance") then "" else ", no picture"))
			end
		end
		local tyres, brakes = leftovers(model, m)
		for _, p in tyres do
			table.insert(out, string.format("  outside Wheels, on the ground: %s  %.3f x %.3f x %.3f", p:GetFullName(), p.Size.X, p.Size.Y, p.Size.Z))
		end
		for _, p in brakes do
			table.insert(out, string.format("  outside Wheels, inside a wheel: %s  %.3f x %.3f x %.3f", p:GetFullName(), p.Size.X, p.Size.Y, p.Size.Z))
		end
		return table.concat(out, "\n")
	end)
end

---------------------------------------------------------------------- what goes on a corner (nothing is changed yet)
type Piece = { src: MeshPart, name: string, size: Vector3, maps: { [string]: string }?, tint: Color3?, color: Color3?, shift: number?, blur: boolean?, glow: string? }

-- the tyre whose opening is nearest to the wanted rim / tyre; a tie goes to the new ones (78 / 80 / 82)
local function tyreFor(want: number): (number, MeshPart)
	local best, bd, bp = 0, math.huge, nil
	for _, k in { 82, 80, 78, 75, 71, 66 } do
		local p = mesh("R2_Tyre" .. k)
		if p then
			local d = math.abs(k / 100 - want) - (if k >= 78 then 0.004 else 0)
			if d < bd then
				best, bd, bp = k, d, p
			end
		end
	end
	assert(bp, "the kit has no tyres")
	return best, bp :: MeshPart
end

local function need(name: string): MeshPart
	local p = mesh(name)
	assert(p, "the kit has no " .. name)
	return p :: MeshPart
end

local function tyrePiece(cfg, IDS, k: number, src: MeshPart, D: number, W: number): Piece
	local set = (if k >= 78 then "tyre3_" else "tyre_") .. cfg.tyre
	return { src = src, name = "_Tyre", size = Vector3.new(W, D, D), maps = { ColorMap = pic(IDS, set .. "_col"), NormalMap = pic(IDS, set .. "_nrm"), RoughnessMap = pic(IDS, set .. "_rgh"), MetalnessMap = pic(IDS, "v000") } }
end

-- disc, caliper, shield. hand: which of the two mirrored calipers
local function brakePieces(cfg, IDS, front: boolean, hand: string, rs: Vector3): { Piece }
	local i = if front then 1 else 2
	local share = math.min((cfg.discSize and cfg.discSize[i] or 0.7) / DISC_BASE, 1.08)
	local size = Vector3.new(rs.X, rs.Y * share, rs.Z * share)
	local shift = cfg.brakeIn and cfg.brakeIn[i] or 0 -- (share of the rim's width: deeper in, under a deep face)
	local out: { Piece } = {}
	local disc = mesh("R2_Disc3" .. string.upper(string.sub(cfg.disc, 1, 1)))
	if disc then
		table.insert(out, { src = disc, name = "_Disc", size = size, shift = shift, glow = pic(IDS, "disc3_glow"), maps = { ColorMap = pic(IDS, "disc3_col"), NormalMap = pic(IDS, "disc3_nrm"), RoughnessMap = pic(IDS, "disc3_rgh"), MetalnessMap = pic(IDS, "disc3_mtl") } })
	else
		local set = "disc_" .. (if cfg.disc == "plain" then "steel" else cfg.disc) .. "_"
		table.insert(out, { src = need("R2_Disc"), name = "_Disc", size = size, shift = shift, glow = pic(IDS, set .. "glow"), maps = { ColorMap = pic(IDS, set .. "col"), NormalMap = pic(IDS, set .. "nrm"), RoughnessMap = pic(IDS, set .. "rgh"), MetalnessMap = pic(IDS, set .. "mtl") } })
	end
	local tint = rgb(cfg.calRGB)
	local cal = mesh("R2_Cal" .. cfg.cal[i] .. hand)
	if cal then
		-- (the picture is clear where the paint is: the part's own Color is the caliper's colour, bolts and pads stay)
		table.insert(out, { src = cal, name = "_static_Caliper", size = size, shift = shift, color = tint, maps = { ColorMap = pic(IDS, "cal3_col"), NormalMap = pic(IDS, "nrm_flat"), RoughnessMap = pic(IDS, "cal3_rgh"), MetalnessMap = pic(IDS, "cal3_mtl") } })
	else
		table.insert(out, { src = need("R2_Caliper" .. hand), name = "_static_Caliper", size = size, shift = shift, tint = tint, maps = { ColorMap = pic(IDS, "ao_caliper" .. hand), NormalMap = pic(IDS, "nrm_flat"), RoughnessMap = flatPic(IDS, 0.3), MetalnessMap = flatPic(IDS, 0.1) } })
	end
	table.insert(out, { src = need("R2_Shield"), name = "_static_Shield", size = rs, shift = shift, color = Color3.fromRGB(18, 18, 20) })
	return out
end

local function wheelPieces(cfg, IDS, deep: boolean, rs: Vector3): { Piece }
	local d, name = cfg.look, cfg.design
	local suf = if deep then "D" else ""
	local pre = "R2_" .. name .. "_"
	local flat = pic(IDS, "nrm_flat")
	local machined = type(d.metal) == "string"
	local tint = if machined then WHITE else rgb(d.tint)
	local metal = if machined then pic(IDS, d.metal) else flatPic(IDS, d.metal)
	local face = { ColorMap = pic(IDS, "ao_" .. name .. "_face" .. suf), NormalMap = flat, MetalnessMap = metal, RoughnessMap = flatPic(IDS, d.rough) }
	-- a painted wheel's cap has its own colour (plain gloss); the same colour as the wheel = the same paint
	local cap, capTint = face, tint
	if not d.capInFace and d.cap then
		capTint = rgb(d.cap)
		if capTint ~= tint then
			cap = { ColorMap = face.ColorMap, NormalMap = flat, MetalnessMap = flatPic(IDS, 0.1), RoughnessMap = flatPic(IDS, 0.35) }
		end
	end
	return {
		{ src = need(pre .. "Face" .. suf), name = "_RimFace", size = rs, maps = face, tint = tint },
		{ src = need(pre .. "Cap" .. suf), name = "_RimCap", size = rs, maps = cap, tint = capTint },
		{ src = need(pre .. "Nuts" .. suf), name = "_RimNuts", size = rs, maps = { ColorMap = pic(IDS, "v100"), NormalMap = flat, MetalnessMap = flatPic(IDS, 0.9), RoughnessMap = flatPic(IDS, 0.3) }, tint = rgb(d.bolt) },
		{ src = need("R2_Barrel3"), name = "_RimBarrel", size = rs, maps = { ColorMap = pic(IDS, "ao_" .. name .. "_barrel" .. suf), NormalMap = flat, MetalnessMap = flatPic(IDS, 0.4), RoughnessMap = flatPic(IDS, 0.5) }, tint = rgb(d.barrel) },
		{ src = need(pre .. "Blur" .. suf), name = "_RimBlur", size = rs, blur = true, maps = { ColorMap = pic(IDS, "blur_" .. name .. suf), NormalMap = flat, MetalnessMap = flatPic(IDS, 0.4), RoughnessMap = flatPic(IDS, 0.45) }, tint = tint },
	}
end

local function put(piece: Piece, corner: string, group: Instance, at: CFrame): MeshPart
	local p = piece.src:Clone() :: MeshPart
	p.Name = corner .. piece.name
	p.Size = piece.size
	p.CFrame = at * CFrame.new((piece.shift or 0) * piece.size.X, 0, 0) -- (+X = towards the middle of the car)
	p.Anchored = true
	p:SetAttribute("RimV3", true)
	if piece.maps then
		local s = dress(p, piece.maps, piece.tint)
		if piece.blur then
			s.AlphaMode = Enum.AlphaMode.Transparency
			p.DoubleSided = true
			p.Transparency = 0.95 -- (seen by CarSkin; the game hides it until the wheel spins fast)
		elseif piece.glow then
			pcall(function()
				local any = s :: any
				any.EmissiveMaskContent = Content.fromUri(piece.glow :: string)
				any.EmissiveTint = Color3.fromRGB(255, 96, 24)
				any.EmissiveStrength = 0
			end)
		end
	else
		p:ClearAllChildren()
	end
	if piece.color then
		p.Color = piece.color
	end
	precise(p)
	p.Parent = group
	return p
end

---------------------------------------------------------------------- the old pieces
local function backupOf(name: string): Instance?
	local all = game.ServerStorage:FindFirstChild("OldCarModels")
	return all and all:FindFirstChild(name .. BACKUP)
end

local function store(back: Instance, what: Instance)
	local slot = Instance.new("ObjectValue")
	slot.Name = what.Name
	slot.Value = what.Parent
	what:SetAttribute("OldParent", (what.Parent :: Instance):GetFullName())
	what.Parent = slot
	slot.Parent = back
end

local function undoModel(model: Model, name: string): string?
	local back = backupOf(name)
	if not back then
		return nil
	end
	local wheels = model:FindFirstChild("Wheels", true) :: Instance
	for _, corner in CORNERS do
		local g = wheels:FindFirstChild(corner)
		if g and g:GetAttribute("RimV3") then
			g:Destroy() -- (a corner that was one part: its group was ours)
		elseif g then
			for _, d in g:GetChildren() do
				if d:GetAttribute("RimV3") then
					d:Destroy()
				end
			end
		end
	end
	local n = 0
	for _, slot in back:GetChildren() do
		assert(slot:IsA("ObjectValue") and slot.Value, name .. ": the old place of " .. slot.Name .. " is gone")
		for _, d in slot:GetChildren() do
			d.Parent = slot.Value
			d:SetAttribute("OldParent", nil)
			n += 1
		end
	end
	for _, key in { "WheelKit", "WheelKitV", "WheelDesign" } do
		model:SetAttribute(key, back:GetAttribute("Had" .. key))
	end
	back:Destroy()
	return string.format("%s: %d old pieces back", name, n)
end

function RimSwap3.undo(id: string): string
	return eachModel(id, function(model, name)
		return undoModel(model, name) or (name .. ": wears no v3")
	end)
end

---------------------------------------------------------------------- fitting
-- which mirrored caliper: "behind" or "ahead" of the axle
local function handFor(at: CFrame, fwd: Vector3, side: string): string
	local zAhead = at.ZVector:Dot(fwd) > 0
	return if zAhead == (side == "ahead") then "A" else "B"
end

local function sizeOf(m, corner: string, cfg): (number, number, string)
	local c, front = m.q[corner], string.sub(corner, 1, 1) == "F"
	local real = if front then cfg.realF else cfg.realR
	local mode = cfg.size or (if c.kit then "keep" else "real")
	if not real or mode == "keep" then
		return c.D, c.W, ""
	end
	local metre = m.wb / cfg.wb
	local rW, rD = real[1] * metre, real[2] * metre
	if mode == "exact" then -- (a Bugatti: the old tyre was a piece of the body, what is left in the corner is only the rim)
		return rD, rW, ""
	end
	-- the diameter the model's own axle and ground give (what its arch was made for), the real width scaled the same way
	local D = 2 * (c.at.Y - m.ground)
	return D, rW * math.clamp(D / rD, 0.8, 1.1), if math.abs(D / rD - 1) > 0.1 then string.format(" (the model's wheel is %.0f%% of real)", D / rD * 100) else ""
end

local function applyModel(model: Model, name: string, cfg, IDS): string
	undoModel(model, name) -- (so a second apply starts from the same car)
	local m = measure(model)
	local own = cfg.mode == "own"
	-- 1. everything is worked out, and every mesh and picture found, before anything changes
	local plan = {}
	for _, corner in CORNERS do
		local c = m.q[corner]
		local front = string.sub(corner, 1, 1) == "F"
		local i = if front then 1 else 2
		local D, W, note = c.D, c.W, ""
		if not own then
			D, W, note = sizeOf(m, corner, cfg)
		end
		-- the outer face stays where the model had it (flush with the body), a wider tyre grows inwards
		local at = CFrame.fromMatrix(c.at + c.out * ((c.W - W) / 2), -c.out, Vector3.yAxis)
		local want = cfg.ratio[i]
		local k, tyre = tyreFor(want)
		local job = { corner = corner, c = c, at = at, D = D, W = W, note = note, want = want, k = k / 100, pieces = {} :: { Piece }, grow = 1, now = 0 }
		local hand = handFor(at, m.fwd, if front then cfg.front or "behind" else cfg.rear or "ahead")
		if own then
			local rim, disc, cal = 0, false, false
			for _, p in partsOf(c.group) do
				local kind = kindOf(p, c, cfg.parts)
				if kind == "Rim" then
					rim = math.max(rim, dia(p))
				end
				disc = disc or kind == "Disc"
				cal = cal or kind == "Caliper"
			end
			assert(rim > 0, name .. " " .. corner .. ": which part is the rim? run list(id) and name it in the row's parts")
			job.now = rim / c.D
			if math.abs(job.now / want - 1) > 0.02 then
				-- the rim to the tyre's opening, and a tyre with that opening (the old one would gape or lie over it)
				job.grow = job.k / job.now
				table.insert(job.pieces, tyrePiece(cfg, IDS, k, tyre, D, W))
			else
				job.k = job.now
			end
			local rs = Vector3.new(W * 0.82, D * job.k, D * job.k)
			for _, piece in brakePieces(cfg, IDS, front, hand, rs) do
				-- keepBrakes: only what is missing (and no shield behind an own disc)
				if not cfg.keepBrakes or (piece.name == "_Disc" and not disc) or (piece.name == "_static_Caliper" and not cal) then
					table.insert(job.pieces, piece)
				end
			end
		else
			local rs = Vector3.new(W * 0.82, D * job.k, D * job.k)
			local deep = not front and (if cfg.deep ~= nil then cfg.deep else cfg.realR[1] > cfg.realF[1] * 1.05)
			table.insert(job.pieces, tyrePiece(cfg, IDS, k, tyre, D, W))
			for _, set in { wheelPieces(cfg, IDS, deep, rs), brakePieces(cfg, IDS, front, hand, rs) } do
				for _, piece in set do
					table.insert(job.pieces, piece)
				end
			end
		end
		table.insert(plan, job)
	end
	local gone: { BasePart }, heights = {}, {}
	for _, job in plan do
		heights[job.corner] = job.D
	end
	for _, h in cfg.hide or {} do
		if h == "auto" then
			local tyres = leftovers(model, m, heights)
			for _, p in tyres do
				table.insert(gone, p)
			end
		else
			for _, p in partsOf(model) do
				if p.Name == h and not p:IsDescendantOf(m.wheels) then
					table.insert(gone, p)
				end
			end
		end
	end
	-- 2. the old pieces go to the backup, the new ones come in
	local all = game.ServerStorage:FindFirstChild("OldCarModels")
	if not all then
		all = Instance.new("Folder")
		all.Name = "OldCarModels"
		all.Parent = game.ServerStorage
	end
	local back = Instance.new("Folder")
	back.Name = name .. BACKUP
	for _, key in { "WheelKit", "WheelKitV", "WheelDesign" } do
		back:SetAttribute("Had" .. key, model:GetAttribute(key))
	end
	back:SetAttribute("Sides", (cfg.front or "behind") .. " " .. (cfg.rear or "ahead"))
	back.Parent = all
	local log, hidden = {}, {}
	for _, p in gone do
		if p.Parent and not p:IsDescendantOf(back) then
			table.insert(hidden, p.Name)
			store(back, p)
		end
	end
	for _, job in plan do
		local corner, c, g = job.corner, job.c, job.c.group
		local copy = if own then g:Clone() else nil
		if g:IsA("BasePart") then
			local grp = Instance.new("Model")
			grp.Name = corner
			grp:SetAttribute("RimV3", true)
			grp.Parent = g.Parent
			store(back, g)
			g = grp
		else
			for _, d in g:GetChildren() do
				store(back, d)
			end
		end
		local keeps = {}
		if copy then
			-- its own wheel comes back as a copy: other colour, the right size, without what the kit replaces
			local replaced = {}
			for _, piece in job.pieces do
				replaced[if piece.name == "_Tyre" then "Tyre" elseif piece.name == "_Disc" then "Disc" elseif piece.name == "_static_Caliper" then "Caliper" else "-"] = true
			end
			local c2 = table.clone(c)
			for _, p in partsOf(copy) do
				if p.Size == c.tyre.Size and p.Position == c.tyre.Position and p.Name == c.tyre.Name then
					c2.tyre = p
				end
			end
			for _, p in partsOf(copy) do
				local kind = kindOf(p, c2, cfg.parts)
				if replaced[kind] then
					p:Destroy()
					continue
				end
				precise(p)
				if kind == "Rim" then
					if job.grow ~= 1 then
						local cf, f = p.CFrame, job.grow
						local function along(axis: Vector3): number
							return if math.abs(axis:Dot(c.out)) > 0.7 then 1 else f
						end
						local rel = p.Position - c.at
						local flat = rel - c.out * rel:Dot(c.out)
						p.Size = Vector3.new(p.Size.X * along(cf.XVector), p.Size.Y * along(cf.YVector), p.Size.Z * along(cf.ZVector))
						p.CFrame = cf + flat * (f - 1)
					end
					local paint = cfg.paint
					-- (without "only": the wheel's big pieces, so nuts and caps keep their own colour)
					local mine = paint and (if paint.only then table.find(paint.only, short(p.Name)) ~= nil else dia(p) > job.now * job.grow * c.D * 0.9)
					if mine then
						local s = p:FindFirstChildOfClass("SurfaceAppearance")
						if paint.how == "tint" and s then
							s.Color = rgb(paint.rgb) -- (times its own picture: it can only get darker)
						else
							local bumps = if s and s.NormalMap ~= "" then s.NormalMap else pic(IDS, "nrm_flat") -- (its own bumps stay)
							dress(p :: MeshPart, { ColorMap = pic(IDS, "v100"), NormalMap = bumps, MetalnessMap = flatPic(IDS, paint.metal), RoughnessMap = flatPic(IDS, paint.rough) }, rgb(paint.rgb))
						end
					end
				elseif kind == "Caliper" then
					-- (keepBrakes) on the wrong side of the axle: turned round the axle to the same height on the other side
					local rel = p.Position - c.at
					local x, y = rel:Dot(m.fwd), rel.Y
					local wantAhead = (if string.sub(corner, 1, 1) == "F" then cfg.front or "behind" else cfg.rear or "ahead") == "ahead"
					if math.abs(x) > c.D * 0.05 and (x > 0) ~= wantAhead then
						local turn = math.pi - 2 * math.atan2(y, x)
						-- a turn about the car's side axis that carries forward towards up
						local spin = CFrame.new(c.at) * CFrame.fromAxisAngle(m.fwd:Cross(Vector3.yAxis), turn) * CFrame.new(-c.at)
						p.CFrame = spin * p.CFrame
						table.insert(keeps, "caliper moved")
					end
					if cfg.calRGB then
						local s = p:FindFirstChildOfClass("SurfaceAppearance")
						if s and cfg.keepBrakes == "tint" then
							s.Color = rgb(cfg.calRGB)
						end
					end
				end
			end
			for _, d in if copy:IsA("BasePart") then { copy :: Instance } else copy:GetChildren() do
				d:SetAttribute("RimV3", true)
				d:SetAttribute("OldParent", nil)
				d.Parent = g
			end
		end
		for _, piece in job.pieces do
			put(piece, corner, g, job.at)
		end
		back:SetAttribute("Want" .. string.sub(corner, 1, 1), job.want)
		table.insert(log, string.format("%s D %.3f (was %.3f) W %.3f (was %.3f) rim / tyre %.3f (wanted %.3f)%s%s", corner, job.D, c.D, job.W, c.W, job.k, job.want, job.note, if #keeps > 0 then " " .. table.concat(keeps, ", ") else ""))
	end
	if not own then
		-- (2 = the game's sign for "each axle its own radius, stands on its own tyres": CarSkin and CarBuilder ask for it)
		model:SetAttribute("WheelKit", 2)
		model:SetAttribute("WheelDesign", cfg.design)
	end
	model:SetAttribute("WheelKitV", 3)
	return string.format("%s (%s%s)\n  %s", name, if own then "its own wheel" else cfg.design, if #hidden > 0 then ", hidden: " .. table.concat(hidden, ", ") else if cfg.hide then ", NOTHING FOUND TO HIDE" else "", table.concat(log, "\n  "))
end

function RimSwap3.apply(id: string, cfg, IDS): string
	assert(cfg, "no row for " .. id)
	assert(cfg.mode == "own" or cfg.look, id .. ": its design is not in the table yet")
	return eachModel(id, function(model, name)
		return applyModel(model, name, cfg, IDS)
	end)
end

---------------------------------------------------------------------- looking at the result
-- does a piece behind come through the face? rays from outside, along the axle, on the real meshes. still = the piece does
-- not turn with the wheel (caliper): then at every radius the deepest metal of all spokes counts, they all pass it
local poked: { [string]: string } = {}
local function pokes(face: MeshPart, behind: MeshPart, still: boolean): string
	local key = face.MeshId .. behind.MeshId .. string.format("%.3f %.3f %.3f", behind.Size.Y / face.Size.Y, behind.Size.X / face.Size.X, face.CFrame:ToObjectSpace(behind.CFrame).X / face.Size.X)
	if poked[key] then
		return poked[key]
	end
	local ok, res = pcall(function()
		local a = (AssetService :: any):CreateEditableMeshAsync(Content.fromUri(face.MeshId))
		local b = (AssetService :: any):CreateEditableMeshAsync(Content.fromUri(behind.MeshId))
		local sa, sb = a:GetSize(), b:GetSize()
		local ca, cb = a:GetCenter(), b:GetCenter()
		local ratio = Vector3.new(behind.Size.X / face.Size.X, behind.Size.Y / face.Size.Y, behind.Size.Z / face.Size.Z)
		local shift = face.CFrame:ToObjectSpace(behind.CFrame).X / face.Size.X
		-- how far in the first metal lies, as a share of the rim's width; nil = nothing there
		local function depth(em, size, centre, y: number, z: number): number?
			local from = centre + Vector3.new(-size.X * 0.6, size.Y / 2 * y, size.Z / 2 * z)
			for _, v in table.pack(em:RaycastLocal(from, Vector3.new(size.X * 1.2, 0, 0))) do
				if typeof(v) == "Vector3" then -- (the first one is the point, the second the place in the triangle)
					return (v.X - centre.X) / size.X
				end
			end
			return nil
		end
		local worst, n = 0, 0
		for r = 0.2, 0.95, 0.03 do
			local deepest: number?, nearest: number? = nil, nil
			for i = 0, 71 do
				local t = i / 72 * math.pi * 2
				local y, z = r * math.cos(t), r * math.sin(t)
				local f = depth(a, sa, ca, y, z)
				local q = depth(b, sb, cb, y / ratio.Y, z / ratio.Z)
				q = q and q * ratio.X + shift
				if still then
					deepest = if f then math.max(f, deepest or f) else deepest
					nearest = if q then math.min(q, nearest or q) else nearest
				elseif f and q and f - q > 0.004 then
					n += 1
					worst = math.max(worst, f - q)
				end
			end
			if deepest and nearest and deepest - nearest > 0.004 then
				n += 1
				worst = math.max(worst, deepest - nearest)
			end
		end
		a:Destroy()
		b:Destroy()
		return if n == 0 then "ok" else string.format("COMES THROUGH at %d of %d places, %.1f%% of the rim's width", n, if still then 26 else 1872, worst * 100)
	end)
	local out = if ok then res :: string else "not measured (" .. string.sub(tostring(res), 1, 60) .. ")"
	poked[key] = out
	return out
end

function RimSwap3.check(id: string, cfg): string
	return eachModel(id, function(model, name)
		local m = measure(model)
		local back = backupOf(name)
		local sides = string.split(back and back:GetAttribute("Sides") or "behind ahead", " ")
		local out, bad = {}, 0
		local function say(good: boolean, text: string)
			if not good then
				bad += 1
			end
			table.insert(out, (if good then "    ok   " else "    BAD  ") .. text)
		end
		local function through(what: string, face: MeshPart, p: MeshPart)
			local res = pokes(face, p, what == "caliper")
			if string.sub(res, 1, 3) == "not" then
				table.insert(out, "    ?    " .. what .. " behind the face: " .. res)
			else
				say(res == "ok", what .. " behind the face: " .. res)
			end
		end
		for _, corner in CORNERS do
			local c = m.q[corner]
			local front = string.sub(corner, 1, 1) == "F"
			table.insert(out, string.format("  %s  tyre %.3f x %.3f", corner, c.D, c.W))
			local rim: BasePart? = nil
			local face: MeshPart?, barrel: MeshPart?, disc: BasePart?, cal: BasePart? = nil, nil, nil, nil
			local bare, soft, seen = {}, {}, {}
			for _, p in partsOf(c.group) do
				local kind, role = kindOf(p, c, cfg and cfg.parts), p:GetAttribute("WheelRole")
				if kind == "Rim" and role ~= "Blur" and (not rim or dia(p) > dia(rim)) then
					rim = p
				end
				if role == "Face" then
					face = p :: MeshPart
				elseif role == "Barrel" then
					barrel = p :: MeshPart
				end
				if kind == "Disc" then
					disc = p
				elseif kind == "Caliper" then
					cal = p
				end
				if role and seen[role] then
					say(false, "two pieces are its " .. role .. ": " .. p.Name)
				end
				if role then
					seen[role] = true
				end
				local s = p:FindFirstChildOfClass("SurfaceAppearance")
				if role ~= "Shield" and (not s or (s.ColorMap == "" and not role)) and not (p:IsA("MeshPart") and p.TextureID ~= "") then
					table.insert(bare, p.Name)
				end
				if p:IsA("MeshPart") and p:GetAttribute("RimV3") and (p.RenderFidelity ~= Enum.RenderFidelity.Precise or p.CollisionFidelity ~= Enum.CollisionFidelity.Box) then
					table.insert(soft, p.Name)
				end
			end
			if rim then
				local want = back and back:GetAttribute("Want" .. string.sub(corner, 1, 1))
				local now = dia(rim) / c.D
				say(not want or math.abs(now / want - 1) <= 0.02, string.format("rim / tyre %.3f%s", now, if want then string.format(", wanted %.3f (%+.1f%%)", want, (now / want - 1) * 100) else ""))
				local rel = rim.Position - c.at
				local across = rel:Dot(c.out)
				local off = (rel - c.out * across).Magnitude
				say(off < c.D * 0.01 and math.abs(across) < c.W * 0.12, string.format("axle %.1f%% of the tyre off its middle, rim %.1f%% of its width %s", off / c.D * 100, math.abs(across) / c.W * 100, if across > 0 then "further out" else "further in"))
			else
				say(false, "no rim found")
			end
			say(math.abs(c.at.Y - c.D / 2 - m.ground) < c.D * 0.03, string.format("stands %.1f%% of its height over the lowest tyre", (c.at.Y - c.D / 2 - m.ground) / c.D * 100))
			if face and barrel then
				through("barrel", face, barrel)
				if disc and disc:IsA("MeshPart") then
					through("disc", face, disc)
				end
				if cal and cal:IsA("MeshPart") then
					through("caliper", face, cal)
				end
			end
			if cal then
				local hand = cal:GetAttribute("Hand")
				local ahead: number
				if cal:GetAttribute("WheelRole") == "Caliper" then
					-- (a kit caliper's box is the whole rim's: A sits at its +Z)
					if not hand then
						local a = mesh("R2_CaliperA")
						hand = if a and a.MeshId == (cal :: MeshPart).MeshId then "A" else "B"
					end
					ahead = cal.CFrame.ZVector:Dot(m.fwd) * (if hand == "A" then 1 else -1)
				else
					ahead = (cal.Position - c.at):Dot(m.fwd)
				end
				local is, want = if ahead > 0 then "ahead" else "behind", sides[if front then 1 else 2]
				say(is == want, string.format("caliper %s the axle%s", if ahead > 0 then "ahead of" else "behind", if is == want then "" else ", should be " .. want))
				if rim and cal:GetAttribute("Hand") then
					local r = 0.788 * cal.Size.Y / dia(rim)
					say(r < BARREL_IN, string.format("caliper reaches %.2f of the rim, the barrel starts at %.2f", r, BARREL_IN))
				end
			else
				say(false, "no caliper")
			end
			say(disc ~= nil, if disc then "disc " .. disc.Name else "no disc")
			if #bare > 0 then
				say(false, "without a picture: " .. table.concat(bare, ", "))
			end
			if #soft > 0 then
				say(false, "not Precise / Box: " .. table.concat(soft, ", "))
			end
		end
		local tyres, brakes = leftovers(model, m)
		for _, p in tyres do
			say(false, string.format("an old tyre is still in the body: %s %.3f x %.3f x %.3f (hide it: hide = { \"auto\" })", p.Name, p.Size.X, p.Size.Y, p.Size.Z))
		end
		for _, p in brakes do
			table.insert(out, string.format("    look a body piece inside a wheel (an old brake?): %s %.3f x %.3f x %.3f", p.Name, p.Size.X, p.Size.Y, p.Size.Z))
		end
		return string.format("%s: %s%s\n%s", name, if bad == 0 then "ALL OK" else bad .. " BAD", if model:GetAttribute("WheelKitV") == 3 then ", " .. tostring(model:GetAttribute("WheelDesign") or "its own wheel") else ", WEARS NO V3", table.concat(out, "\n"))
	end)
end

return RimSwap3
