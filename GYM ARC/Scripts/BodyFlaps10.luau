-- GYM ARC round 10 (20 Dec): muscle bellies grow ON the stock Robloxian 2.0 body (Silver's Gym way).
-- Data: ReplicatedStorage.BodyFlaps10Data.<Part> (made by r10/pack10.py + lo/pack10.luau): welded vertices in
-- part-local studs at stock size: V (full belly), Is (just inside the stock part: hidden), Vs (soft belly shape),
-- stat index, spread (0 belly centre .. 1 edge), triangles. The mesh is built from scratch (EditableMesh), one per
-- part per character; normals are automatic. Vertex: a = g^(0.8 + 0.4 spread) (centre leads), detail sharpens with
-- smoothstep(g), P = Is + (lerp(Vs, V, sst(g)) - Is) * a. g = the part's stats blended by smoothed weights.
-- API: attach(char) -> handle; update(handle, stats) (stats[name] = 0..1); detach(handle)
local AS = game:GetService("AssetService")
local RS = game:GetService("ReplicatedStorage")
local M = {}
M.STATS = { "UpperChest", "MidChest", "FrontDelts", "SideDelts", "RearDelts", "Lats", "Traps", "Rhomboids", "LowerBack",
	"Biceps", "Triceps", "Forearms", "Quads", "Hamstrings", "Glutes", "Calves", "Abs", "Obliques" }
M.STOCK = { -- stock Robloxian 2.0 part sizes (BodyStagesR15.GS0)
	UpperTorso = Vector3.new(1.9407, 1.9501, 1.1151), LowerTorso = Vector3.new(1.6449, 0.5008, 1.0024),
	LeftUpperArm = Vector3.new(0.6648, 1.1353, 0.8144), RightUpperArm = Vector3.new(0.6648, 1.1353, 0.8144),
	LeftLowerArm = Vector3.new(0.8147, 0.9662, 0.8637), RightLowerArm = Vector3.new(0.8147, 0.9662, 0.8637),
	LeftUpperLeg = Vector3.new(0.6626, 1.4759, 0.8016), RightUpperLeg = Vector3.new(0.6626, 1.4759, 0.8016),
	LeftLowerLeg = Vector3.new(0.7055, 0.9856, 0.858), RightLowerLeg = Vector3.new(0.7055, 0.9856, 0.858),
}

local B64 = {}
do local a = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"; for i = 1, 64 do B64[string.byte(a, i)] = i - 1 end end
local function unb64(s: string): buffer
	local n = #s; local pad = (string.sub(s, -2) == "==" and 2) or (string.sub(s, -1) == "=" and 1) or 0
	local out = buffer.create(n // 4 * 3 - pad); local o = 0
	for i = 1, n, 4 do
		local a, b, c, d = string.byte(s, i, i + 3)
		local x = B64[a] * 262144 + B64[b] * 4096 + (B64[c] or 0) * 64 + (B64[d] or 0)
		buffer.writeu8(out, o, x // 65536); if o + 1 < buffer.len(out) then buffer.writeu8(out, o + 1, (x // 256) % 256) end
		if o + 2 < buffer.len(out) then buffer.writeu8(out, o + 2, x % 256) end
		o += 3
	end
	return out
end

local kinds = {}
local function prep(name: string)
	if kinds[name] then return kinds[name] end
	local mod = RS:WaitForChild("BodyFlaps10Data"):FindFirstChild(name)
	if not mod then return nil end
	local b = unb64(require(mod) :: any)
	local nv, nf, B = buffer.readu16(b, 0), buffer.readu16(b, 2), buffer.readf32(b, 4)
	local o = 8
	local function vecs()
		local t = table.create(nv)
		for i = 1, nv do
			t[i] = Vector3.new(buffer.readi16(b, o), buffer.readi16(b, o + 2), buffer.readi16(b, o + 4)) / 8000; o += 6
		end
		return t
	end
	local V, Is, Vs = vecs(), vecs(), vecs()
	local sidx, rr = table.create(nv), table.create(nv)
	for i = 1, nv do sidx[i] = buffer.readu8(b, o) + 1; o += 1 end
	for i = 1, nv do rr[i] = buffer.readu8(b, o) / 255; o += 1 end
	local tris = table.create(nf)
	local nbs = table.create(nv); for i = 1, nv do nbs[i] = {} end
	for f = 1, nf do
		local t = { buffer.readu16(b, o) + 1, buffer.readu16(b, o + 2) + 1, buffer.readu16(b, o + 4) + 1 }; o += 6
		tris[f] = t
		for i = 1, 3 do for j = 1, 3 do if i ~= j then nbs[t[i]][t[j]] = true end end end
	end
	local N = nil
	if buffer.len(b) >= o + nv * 3 then
		N = table.create(nv)
		for i = 1, nv do N[i] = Vector3.new(buffer.readi8(b, o), buffer.readi8(b, o + 1), buffer.readi8(b, o + 2)).Unit; o += 3 end
	end
	local FM = nil   -- per-face cloth id: 0 skin, 1 shirt, 2 pants (round 11c: cut exactly along the tank and shorts lines)
	if buffer.len(b) >= o + nf then FM = table.create(nf); for f = 1, nf do FM[f] = buffer.readu8(b, o); o += 1 end end
	local UV = nil   -- per-face classic-clothing template UVs (round 11d): the shells wear the player's real Shirt / Pants
	if buffer.len(b) >= o + nf * 12 then UV = table.create(nf * 3); for k = 1, nf * 3 do UV[k] = Vector2.new(buffer.readu16(b, o), buffer.readu16(b, o + 2)) / 65535; o += 4 end end
	local CA = nil   -- per-corner cloth coverage (0 skin .. 255 cloth): mesh textures ignore alpha, so skin comes from vertex colours
	if UV and buffer.len(b) >= o + nf * 3 then CA = table.create(nf * 3); for k = 1, nf * 3 do CA[k] = buffer.readu8(b, o); o += 1 end end
	local AO = nil   -- round 12: per-corner crease shade (255 = none) baked from the muscle-belly borders
	if CA and buffer.len(b) >= o + nf * 3 then AO = table.create(nf * 3); for k = 1, nf * 3 do AO[k] = buffer.readu8(b, o); o += 1 end end
	local nbr = table.create(nv); for u, s in nbs do local l = {}; for w in s do table.insert(l, w) end; nbr[u] = l end
	-- stat weights: smoothed indicator per stat present in this part (neighbouring bellies of different stats blend)
	local present, list, W = {}, {}, {}
	for _, s in sidx do present[s] = true end
	for s in present do
		table.insert(list, s)
		local f = table.create(nv, 0); for u, x in sidx do if x == s then f[u] = 1 end end
		for _ = 1, 12 do
			local g = table.create(nv, 0)
			for u = 1, nv do local nb = nbr[u]; local sm = 0; for _, w in nb do sm += f[w] end; g[u] = if #nb > 0 then .5 * f[u] + .5 * sm / #nb else f[u] end
			f = g
		end
		W[s] = f
	end
	local kd = { AO = AO, CA = CA, UV = UV, FM = FM, N = N, V = V, Is = Is, Vs = Vs, rr = rr, tris = tris, W = W, stats = list, B = B, nv = nv }
	kinds[name] = kd
	return kd
end

M.SHIRT = Color3.fromRGB(58, 62, 70); M.PANTS = Color3.fromRGB(28, 28, 32)
M.COMBO_IMG = "rbxassetid://119595150047840"; M.SHIRT_IMG = "rbxassetid://98501388877418"; M.PANTS_IMG = "rbxassetid://95174728458892"
M.SHIRT_TPL = "rbxassetid://17424992648"; M.PANTS_TPL = "rbxassetid://97403092995181"   -- players' default tank + shorts templates
function M.attach(char: Model)
	local h = { char = char, parts = {} }
	for name in M.STOCK do
		local part = char:FindFirstChild(name) :: BasePart?
		local kd = part and prep(name)
		if not (part and kd) then continue end
		local em = AS:CreateEditableMesh()
		if not em then continue end -- device editable-memory budget used up
		local vid = table.create(kd.nv)
		for u = 1, kd.nv do vid[u] = em:AddVertex(kd.Is[u]) end
		local fids = table.create(#kd.tris)
		for i, t in kd.tris do fids[i] = em:AddTriangle(vid[t[1]], vid[t[2]], vid[t[3]]) end
		-- fixed bounding box (two tiny triangles at +-B) so edits never re-centre or re-scale the MeshPart
		local B, e = kd.B, 0.002
		local c1 = { em:AddVertex(Vector3.new(B, B, B)), em:AddVertex(Vector3.new(B - e, B, B)), em:AddVertex(Vector3.new(B, B - e, B)) }
		local c2 = { em:AddVertex(Vector3.new(-B, -B, -B)), em:AddVertex(Vector3.new(-B, -B + e, -B)), em:AddVertex(Vector3.new(-B + e, -B, -B)) }
		em:AddTriangle(c1[1], c1[2], c1[3]); em:AddTriangle(c2[1], c2[2], c2[3])
		local mp = AS:CreateMeshPartAsync(Content.fromObject(em), { CollisionFidelity = Enum.CollisionFidelity.Box })
		mp.Name = "Flap_" .. name; mp.CanCollide = false; mp.CanQuery = false; mp.CanTouch = false; mp.Massless = true
		mp.Color = part.Color; mp.Material = part.Material
		mp.Size = Vector3.new(2 * B, 2 * B, 2 * B) * (part.Size / M.STOCK[name]); mp.CFrame = part.CFrame
		local w = Instance.new("WeldConstraint"); w.Part0 = part; w.Part1 = mp; w.Parent = mp
		local tpl = nil
		local paint = nil
		if kd.UV then
			local useShirt = name == "UpperTorso" or name:find("Arm") ~= nil
			tpl = if name == "LowerTorso" then M.COMBO_IMG elseif useShirt then M.SHIRT_IMG else M.PANTS_IMG   -- opaque copies of the default tank / shorts (see-through = white)
		end
		if tpl and tpl ~= "" then
			for i, fid in fids do
				local u = { em:AddUV(kd.UV[3 * i - 2]), em:AddUV(kd.UV[3 * i - 1]), em:AddUV(kd.UV[3 * i]) }
				em:SetFaceUVs(fid, u)
			end
			local lv = {}
			paint = function(gk: number)   -- round 12: creases fade in with growth (gk 0..1 in quarter steps)
				local c, ao = kd.CA or {}, kd.AO
				local function col(k: number)
					local q = math.round((c[k] or 0) / 255 * 16); local d = if ao then math.round((255 - ao[k]) / 255 * 8 * gk) else 0
					local key = q * 64 + d
					if not lv[key] then local base = part.Color:Lerp(Color3.new(1, 1, 1), q / 16); local f = 1 - d / 8 * M.CREASE
						lv[key] = em:AddColor(Color3.new(base.R * f, base.G * f, base.B * f), 1) end
					return lv[key]
				end
				for i, fid in fids do em:SetFaceColors(fid, { col(3 * i - 2), col(3 * i - 1), col(3 * i) }) end
			end
			paint(0)
			mp.TextureContent = Content.fromUri(tpl); mp.Color = Color3.new(1, 1, 1)
		elseif kd.FM then   -- cloth colours: skin = the base part's colour, shirt / pants from character attributes
			local cols = { [0] = part.Color, (char:GetAttribute("BodyShirtColor") :: Color3?) or M.SHIRT, (char:GetAttribute("BodyPantsColor") :: Color3?) or M.PANTS }
			local cid = {}; for k, c in cols do cid[k] = em:AddColor(c, 1) end
			for i, fid in fids do local c = cid[kd.FM[i]] or cid[0]; em:SetFaceColors(fid, { c, c, c }) end
			mp.Color = Color3.new(1, 1, 1)
		end
		mp.Parent = char
		h.parts[name] = { em = em, mp = mp, kd = kd, vid = vid, fids = fids, paint = paint, gk = 0 }
	end
	return h
end

local function sst(x: number) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end

function M.update(h, stats: { [string]: number })
	for _, p in h.parts do
		local kd, em, vid = p.kd, p.em, p.vid
		local gs, gmax = {}, 0
		for _, s in kd.stats do local v = math.clamp(stats[M.STATS[s]] or 0, 0, 1); gs[s] = v; gmax = math.max(gmax, v) end
		p.mp.Transparency = if gmax < 0.01 then 1 else 0
		if gmax < 0.01 then continue end
		local gk = math.round(gmax * 4) / 4
		if p.paint and gk ~= p.gk then p.gk = gk; p.paint(gk) end
		for u = 1, kd.nv do
			local g = 0; for s, wv in kd.W do g += gs[s] * wv[u] end
			g = math.clamp(g, 0, 1)
			local a = g ^ (0.8 + 0.4 * kd.rr[u])
			local v, vs, is = kd.V[u], kd.Vs[u], kd.Is[u]
			em:SetPosition(vid[u], is + (vs + (v - vs) * sst(g) - is) * a)
		end
		if kd.N and M.USE_NORMALS and gmax >= 0.6 and not p.normSet then   -- off: stored normals looked fuzzier in Play (19 Dec)
			p.normSet = true
			local nid = table.create(kd.nv)
			for u = 1, kd.nv do nid[u] = em:AddNormal(kd.N[u]) end
			for i, t in kd.tris do em:SetFaceNormals(p.fids[i], { nid[t[1]], nid[t[2]], nid[t[3]] }) end
		end
	end
	M.joints(h, stats)
end

-- round 11: at full growth the rig takes the sculpt skeleton. BOTH ends of every Motor6D come from the data
-- (stock studs, Part0 / Part1 space) because the Studio stock rig's joints differ from the layout the data was built on.
M.JOINTS = { Root = { c1 = Vector3.new(-0.0, -0.2786, -0.0018) }, Waist = { c0 = Vector3.new(-0.0004, 0.2476, 0.0593), c1 = Vector3.new(-0.0, -0.7554, 0.0097) }, Neck = { c0 = Vector3.new(0.0, 0.7694, 0.0097) }, RightShoulder = { c0 = Vector3.new(0.964, 0.6828, -0.0154), c1 = Vector3.new(-0.3192, 0.424, -0.0743) }, RightElbow = { c0 = Vector3.new(0.1953, -0.5768, 0.0145), c1 = Vector3.new(0.0607, 0.3629, -0.05) }, RightWrist = { c0 = Vector3.new(0.0373, -0.2809, -0.0405), c1 = Vector3.new(0.0148, 0.0993, -0.056) }, RightHip = { c0 = Vector3.new(0.5788, -0.4077, -0.0094), c1 = Vector3.new(0.0627, 0.4332, -0.0208) }, RightKnee = { c0 = Vector3.new(-0.0047, -0.3557, -0.0357), c1 = Vector3.new(0.0643, 0.3891, -0.0463) }, RightAnkle = { c0 = Vector3.new(0.0399, -0.5502, -0.0203), c1 = Vector3.new(0.0643, -0.0424, 0.0505) }, LeftShoulder = { c0 = Vector3.new(-0.965, 0.6809, -0.0127), c1 = Vector3.new(0.3192, 0.424, -0.0743) }, LeftElbow = { c0 = Vector3.new(-0.1958, -0.5749, 0.0123), c1 = Vector3.new(-0.0607, 0.3629, -0.05) }, LeftWrist = { c0 = Vector3.new(-0.0372, -0.2809, -0.0406), c1 = Vector3.new(-0.0148, 0.0993, -0.056) }, LeftHip = { c0 = Vector3.new(-0.5832, -0.4077, -0.0089), c1 = Vector3.new(-0.0627, 0.4332, -0.0208) }, LeftKnee = { c0 = Vector3.new(0.002, -0.3557, -0.0341), c1 = Vector3.new(-0.0643, 0.3891, -0.0463) }, LeftAnkle = { c0 = Vector3.new(-0.0401, -0.5502, -0.0202), c1 = Vector3.new(-0.0643, -0.0424, 0.0505) } }
function M.joints(h, stats)
	local char = h.char; local ut = char:FindFirstChild("UpperTorso")
	local sc = if ut then ut.Size.X / M.STOCK.UpperTorso.X else 1
	local function avg(list) local t = 0; for _, s in list do t += math.clamp(stats[s] or 0, 0, 1) end; return t / #list end
	local gA = avg({ "SideDelts", "FrontDelts", "RearDelts", "Biceps", "Triceps", "Forearms" })
	local gL = avg({ "Quads", "Glutes", "Hamstrings", "Calves" })
	local gT = avg({ "UpperChest", "MidChest", "Lats", "Traps", "Rhomboids", "LowerBack", "Abs", "Obliques" })
	for jn, d in M.JOINTS do
		local m = char:FindFirstChild(jn, true)
		if not (m and m:IsA("Motor6D")) then continue end
		local g = if jn:find("Shoulder") or jn:find("Elbow") or jn:find("Wrist") then gA elseif jn:find("Hip") or jn:find("Knee") or jn:find("Ankle") then gL else gT
		local o0, o1 = m:GetAttribute("C0o"), m:GetAttribute("C1o")
		if not o0 then o0 = m.C0; o1 = m.C1; m:SetAttribute("C0o", o0); m:SetAttribute("C1o", o1) end
		if d.c0 then m.C0 = CFrame.new(o0.Position:Lerp(d.c0 * sc, g)) * o0.Rotation end
		if d.c1 then m.C1 = CFrame.new(o1.Position:Lerp(d.c1 * sc, g)) * o1.Rotation end
	end
	-- round 13: stock feet shrink in length and width as the legs grow (reviewers: feet too big / boot-like)
	for _, fn in { "LeftFoot", "RightFoot" } do
		local f = char:FindFirstChild(fn)
		if f then
			local o = f:GetAttribute("SizeO"); if not o then o = f.Size; f:SetAttribute("SizeO", o) end
			local s = 1 - M.FOOT_SHRINK * gL
			f.Size = Vector3.new(o.X * s, o.Y, o.Z * s)
		end
	end
	for name, p in h.parts do
		local base = char:FindFirstChild(name)
		if base then
			local g = 0; for _, si in p.kd.stats do g = math.max(g, math.clamp(stats[M.STATS[si]] or 0, 0, 1)) end
			base.Transparency = if g >= M.HIDE_AT then 1 else 0
		end
	end
end

function M.detach(h)
	for _, p in h.parts do p.mp:Destroy(); p.em:Destroy() end
	h.parts = {}
end

M.CREASE = 0.25 -- round 13: darkest crease = 25% darker (0.55 read as dirt on the new sculpt)
M.HIDE_AT = 0.02 -- round 12: the shell starts just outside the stock part, so hide the stock part as soon as it grows
M.FOOT_SHRINK = 0.22 -- round 13: feet up to 22% shorter + narrower at full legs
return M
