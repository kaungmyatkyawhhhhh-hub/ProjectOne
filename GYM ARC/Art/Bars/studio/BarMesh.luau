-- BarMesh (15 Dec 2026, owner: "our bar models are ugly ... redesign them ... and model them"): the modelled bars from
-- the vault's Art/Bars (Blender, build_bars.py), drawn by PlateClient in place of the old sleeve / collar / cap / clamp
-- cylinders and the plain shaft part.
-- Templates: ReplicatedStorage.GymAssets.BarMeshes.T1..T6 (T1 GYM BAR, T2 POWER, T3 BLACK IRON, T4 TITAN, T5 JUGGERNAUT,
-- T6 LEGEND). Each is a Model of MeshParts named by piece, pivot = the bar centre, one half + the full shaft. Attributes
-- (measured at import, Art/Bars/studio/import_templates.luau, distances along the half's own direction):
--   Out = +1 / -1 (which way the half points), CollarIn (collar's lifter face), SleeveX0 / SleeveX1 (sleeve ends), ClipX.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BarMesh = {}

local GROUP = {
	Collar = "inner", CollarInlay = "inner", Joint = "inner", JointBushing = "inner",
	Sleeve = "sleeve", SleeveInlay = "sleeve",
	EndCap = "outer", EndCapMark = "outer", EndCapInlay = "outer", EndCapRing = "outer", Bushing = "outer",
	Clip = "clip", ClipLever = "clip", ClipGrip = "clip",
	Shaft = "shaft", ShaftKnurl = "shaft", ShaftInlay = "shaft",
}
local FLIP = CFrame.Angles(0, math.pi, 0)

local cache = {} -- [tier] = { list = { { part, rel (canonical: the half points +X), group } }, m = measures }
local function pieces(t: number)
	if cache[t] ~= nil then return cache[t] end
	local folder = ReplicatedStorage:FindFirstChild("GymAssets")
	folder = folder and folder:FindFirstChild("BarMeshes")
	local model = folder and folder:FindFirstChild("T" .. t)
	if not model then return nil end
	local out = model:GetAttribute("Out") or 1
	local origin = model:GetPivot()
	local list = {}
	for _, p in ipairs(model:GetChildren()) do
		if p:IsA("MeshPart") and GROUP[p.Name] then
			local rel = origin:ToObjectSpace(p.CFrame)
			if out < 0 then rel = FLIP * rel end
			table.insert(list, { part = p, rel = rel, group = GROUP[p.Name] })
		end
	end
	local m = {
		collarIn = model:GetAttribute("CollarIn"), s0 = model:GetAttribute("SleeveX0"),
		s1 = model:GetAttribute("SleeveX1"), clip = model:GetAttribute("ClipX"),
	}
	if not (m.collarIn and m.s0 and m.s1 and m.clip) then return nil end
	cache[t] = { list = list, m = m }
	return cache[t]
end

function BarMesh.Ready(t: number): boolean
	local c = pieces(t)
	return c ~= nil and #c.list > 0
end

local function put(entry, cf: CFrame, sizeX: number?, folder: Instance, parts)
	local p = entry.part:Clone()
	if sizeX then p.Size = Vector3.new(sizeX, p.Size.Y, p.Size.Z) end
	p.CFrame = cf
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Massless = true, false, false, false, false, true
	p.Parent = folder
	table.insert(parts, p)
end

-- One side: collar + joint (lifter face at sleeveStart), the sleeve stretched to sleeveEnd, the end cap there, and the
-- lock-jaw collar centred at clampAt (nil = no plates = no collar). Distances from the bar centre along the bar.
function BarMesh.Side(t: number, rest: CFrame, side: number, sleeveStart: number, sleeveEnd: number, clampAt: number?, folder: Instance, parts)
	local c = pieces(t)
	if not c then return false end
	local m = c.m
	local frame = if side > 0 then rest else rest * FLIP
	local d = sleeveStart - m.collarIn
	local gs = m.s0 + d
	local k = math.max(0.2, (sleeveEnd - gs) / (m.s1 - m.s0))
	for _, e in ipairs(c.list) do
		local g, rel = e.group, e.rel
		if g == "inner" then
			put(e, frame * CFrame.new(d, 0, 0) * rel, nil, folder, parts)
		elseif g == "sleeve" then
			local x = gs + (rel.X - m.s0) * k
			put(e, frame * CFrame.new(x - rel.X, 0, 0) * rel, if e.part.Name == "Sleeve" then e.part.Size.X * k else nil, folder, parts)
		elseif g == "outer" then
			put(e, frame * CFrame.new(sleeveEnd - m.s1, 0, 0) * rel, nil, folder, parts)
		elseif g == "clip" and clampAt then
			put(e, frame * CFrame.new(clampAt - m.clip, 0, 0) * rel, nil, folder, parts)
		end
	end
	return true
end

-- The shaft (knurl bands, grip rings, centre knurl on the power tiers), stretched so it meets both collars.
function BarMesh.Shaft(t: number, rest: CFrame, sleeveStart: number, folder: Instance, parts)
	local c = pieces(t)
	if not c then return false end
	local k = sleeveStart / c.m.collarIn
	for _, e in ipairs(c.list) do
		if e.group == "shaft" then
			local rel = e.rel
			put(e, rest * CFrame.new(rel.X * (k - 1), 0, 0) * rel, e.part.Size.X * k, folder, parts)
		end
	end
	return true
end

return BarMesh
