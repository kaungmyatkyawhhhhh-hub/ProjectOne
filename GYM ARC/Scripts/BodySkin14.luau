-- GYM ARC round 14 (19 Dec, owner: "Build skinned mesh"): the grown body is ONE skinned EditableMesh on the R15 rig
-- instead of 10 part shells with overlap skirts. Data: ReplicatedStorage.BodySkinData.Body (r10/pack_skin.py).
-- Each vertex lives in its primary part's frame (stock studs), grows Is -> lerp(Vs, V) with its smoothed muscle stats
-- (same growth curve as BodyFlaps10), and is skinned to up to 2 part bones, so seams bend smoothly with no gaps.
-- Bones are Bone instances under the MeshPart (that is where Roblox looks for them); a RenderStepped hook copies each
-- body part's CFrame into its bone. Client only (EditableMesh). API: attach(char) -> h; update(h, stats); detach(h)
local AS = game:GetService("AssetService")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local M = {}
M.STATS = { "UpperChest", "MidChest", "FrontDelts", "SideDelts", "RearDelts", "Lats", "Traps", "Rhomboids", "LowerBack",
	"Biceps", "Triceps", "Forearms", "Quads", "Hamstrings", "Glutes", "Calves", "Abs", "Obliques" }
M.STOCK = {
	UpperTorso = Vector3.new(1.9407, 1.9501, 1.1151), LowerTorso = Vector3.new(1.6449, 0.5008, 1.0024),
	LeftUpperArm = Vector3.new(0.6648, 1.1353, 0.8144), RightUpperArm = Vector3.new(0.6648, 1.1353, 0.8144),
	LeftLowerArm = Vector3.new(0.8147, 0.9662, 0.8637), RightLowerArm = Vector3.new(0.8147, 0.9662, 0.8637),
	LeftUpperLeg = Vector3.new(0.6626, 1.4759, 0.8016), RightUpperLeg = Vector3.new(0.6626, 1.4759, 0.8016),
	LeftLowerLeg = Vector3.new(0.7055, 0.9856, 0.858), RightLowerLeg = Vector3.new(0.7055, 0.9856, 0.858),
}
M.TANK = Color3.fromRGB(232, 232, 228); M.SHORTS = Color3.fromRGB(30, 30, 34)
M.CREASE = 0.3; M.FOOT_SHRINK = 0.22; M.BB = 6
local B64 = {}
do local a = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"; for i = 1, 64 do B64[string.byte(a, i)] = i - 1 end end
local function unb64(s)
	local n = #s; local pad = (string.sub(s, -2) == "==" and 2) or (string.sub(s, -1) == "=" and 1) or 0
	local out = buffer.create(n // 4 * 3 - pad); local o = 0; local L = buffer.len(out)
	for i = 1, n, 4 do
		local a, b, c, d = string.byte(s, i, i + 3)
		local x = B64[a] * 262144 + B64[b] * 4096 + (B64[c] or 0) * 64 + (B64[d] or 0)
		buffer.writeu8(out, o, x // 65536); if o + 1 < L then buffer.writeu8(out, o + 1, (x // 256) % 256) end
		if o + 2 < L then buffer.writeu8(out, o + 2, x % 256) end
		o += 3
	end
	return out
end
local KD
local function load()
	if KD then return KD end
	local b = unb64(require(RS:WaitForChild("BodySkinData"):WaitForChild("Body")))
	local nv, nf, B, np = buffer.readu16(b, 0), buffer.readu16(b, 2), buffer.readf32(b, 4), buffer.readu8(b, 8)
	local o = 9
	local parts = {}
	for i = 1, np do local l = buffer.readu8(b, o); parts[i] = buffer.readstring(b, o + 1, l); o += 1 + l end
	local prim = table.create(nv); for i = 1, nv do prim[i] = buffer.readu8(b, o) + 1; o += 1 end
	local function vecs()
		local t = table.create(nv)
		for i = 1, nv do t[i] = Vector3.new(buffer.readi16(b, o), buffer.readi16(b, o + 2), buffer.readi16(b, o + 4)) / 8000; o += 6 end
		return t
	end
	local V, Is, Vs = vecs(), vecs(), vecs()
	local ba, bb, wa = table.create(nv), table.create(nv), table.create(nv)
	for i = 1, nv do ba[i] = buffer.readu8(b, o) + 1; o += 1 end
	for i = 1, nv do bb[i] = buffer.readu8(b, o) + 1; o += 1 end
	for i = 1, nv do wa[i] = buffer.readu8(b, o) / 255; o += 1 end
	local so, sw = table.create(nv * 3), table.create(nv * 3)
	for k = 1, nv * 3 do so[k] = buffer.readu8(b, o) + 1; o += 1 end
	for k = 1, nv * 3 do sw[k] = buffer.readu8(b, o) / 255; o += 1 end
	local rr = table.create(nv); for i = 1, nv do rr[i] = buffer.readu8(b, o) / 255; o += 1 end
	local tris = table.create(nf)
	for f = 1, nf do tris[f] = { buffer.readu16(b, o) + 1, buffer.readu16(b, o + 2) + 1, buffer.readu16(b, o + 4) + 1 }; o += 6 end
	local cloth = table.create(nf); for f = 1, nf do cloth[f] = buffer.readu8(b, o); o += 1 end
	local ao = table.create(nf * 3); for k = 1, nf * 3 do ao[k] = buffer.readu8(b, o); o += 1 end
	KD = { nv = nv, nf = nf, parts = parts, prim = prim, V = V, Is = Is, Vs = Vs, ba = ba, bb = bb, wa = wa, so = so, sw = sw,
		rr = rr, tris = tris, cloth = cloth, ao = ao }
	return KD
end
-- rest-pose CFrame of every body part relative to the HumanoidRootPart, from the joints (Motor6D or AnimationConstraint)
local function restFrames(char)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local link = {}
	for _, j in char:GetDescendants() do
		if j:IsA("Motor6D") and j.Part0 and j.Part1 then link[j.Part1] = { j.Part0, j.C0 * j.C1:Inverse() }
		elseif j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then
			local p0, p1 = j.Attachment0.Parent, j.Attachment1.Parent
			if p0:IsA("BasePart") and p1:IsA("BasePart") then link[p1] = { p0, j.Attachment0.CFrame * j.Attachment1.CFrame:Inverse() } end
		end
	end
	local memo = { [hrp] = CFrame.identity }
	local function rest(p, depth)
		if memo[p] then return memo[p] end
		local l = link[p]; if not l or depth > 20 then return p.CFrame:ToObjectSpace(hrp.CFrame):Inverse() end
		local cf = rest(l[1], depth + 1) * l[2]; memo[p] = cf; return cf
	end
	return function(p) return rest(p, 0) end
end
local function sst(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end
function M.attach(char)
	local kd = load()
	local hrp = char:WaitForChild("HumanoidRootPart")
	local em = AS:CreateEditableMesh()
	local bid, pp = {}, {}
	for i, name in kd.parts do
		bid[i] = em:AddBone({ Name = name, CFrame = CFrame.identity, Virtual = false })
		pp[i] = char:FindFirstChild(name)
	end
	local vid = table.create(kd.nv)
	for u = 1, kd.nv do
		local v = em:AddVertex(Vector3.zero); vid[u] = v
		local a, b, w = kd.ba[u], kd.bb[u], kd.wa[u]
		if w >= 0.995 or a == b then em:SetVertexBones(v, { bid[a] }); em:SetVertexBoneWeights(v, { 1 })
		else em:SetVertexBones(v, { bid[a], bid[b] }); em:SetVertexBoneWeights(v, { w, 1 - w }) end
	end
	local fids = table.create(kd.nf)
	for f, t in kd.tris do fids[f] = em:AddTriangle(vid[t[1]], vid[t[2]], vid[t[3]]) end
	-- two tiny far triangles fix the bounding box at +-BB so mesh space == MeshPart space (no re-centring)
	local BB, e = M.BB, 0.002
	for _, s in { 1, -1 } do
		local c = { em:AddVertex(Vector3.new(BB, BB, BB) * s), em:AddVertex(Vector3.new(BB - e, BB, BB) * s), em:AddVertex(Vector3.new(BB, BB - e, BB) * s) }
		for _, v in c do em:SetVertexBones(v, { bid[1] }); em:SetVertexBoneWeights(v, { 1 }) end
		em:AddTriangle(c[1], c[2], c[3])
	end
	local mp = AS:CreateMeshPartAsync(Content.fromObject(em), { CollisionFidelity = Enum.CollisionFidelity.Box })
	mp.Name = "BodySkin"; mp.CanCollide = false; mp.CanQuery = false; mp.CanTouch = false; mp.Massless = true
	mp.Material = Enum.Material.SmoothPlastic; mp.Color = Color3.new(1, 1, 1); mp.Size = Vector3.one * 2 * BB
	mp.CFrame = hrp.CFrame
	local w = Instance.new("WeldConstraint"); w.Part0 = hrp; w.Part1 = mp; w.Parent = mp
	local bones = {}
	for i, name in kd.parts do local bn = Instance.new("Bone"); bn.Name = name; bn.Parent = mp; bones[i] = bn end
	mp.Transparency = 1
	mp.Parent = char
	local h = { char = char, em = em, mp = mp, kd = kd, vid = vid, fids = fids, bid = bid, pp = pp, bones = bones, gk = -1, cols = {} }
	h.conn = (if RunService:IsServer() then RunService.Heartbeat else RunService.RenderStepped):Connect(function()
		local root = mp.CFrame
		for i, p in pp do if p then bones[i].CFrame = root:ToObjectSpace(p.CFrame) end end
	end)
	return h
end
local function paint(h, gk)
	local kd, em, cache = h.kd, h.em, h.cols
	local skin = (h.pp[table.find(kd.parts, "UpperTorso")] or h.char:FindFirstChild("Head")).Color
	local base = { [0] = skin, [1] = M.TANK, [2] = M.SHORTS }
	for f, fid in h.fids do
		local cl = kd.cloth[f]; local ids = table.create(3)
		for k = 1, 3 do
			local d = math.round((255 - kd.ao[3 * f - 3 + k]) / 255 * 8 * gk)
			local key = cl * 16 + d
			if not cache[key] then local c = base[cl]; local s = 1 - d / 8 * M.CREASE; cache[key] = em:AddColor(Color3.new(c.R * s, c.G * s, c.B * s), 1) end
			ids[k] = cache[key]
		end
		em:SetFaceColors(fid, ids)
	end
end
function M.update(h, stats)
	local kd, em, vid = h.kd, h.em, h.vid
	local gs, gmax = {}, 0
	for i, s in M.STATS do local v = math.clamp(stats[s] or 0, 0, 1); gs[i] = v; gmax = math.max(gmax, v) end
	M.joints(h, stats)
	local visible = gmax >= 0.01
	h.mp.Transparency = if visible then 0 else 1
	for _, p in h.pp do if p then p.Transparency = if visible then 1 else 0 end end
	if not visible then return end
	local gk = math.round(gmax * 4) / 4
	if gk ~= h.gk then h.gk = gk; paint(h, gk) end
	local rest = restFrames(h.char)
	local R, S = {}, {}
	for i, p in h.pp do
		if p then R[i] = rest(p); S[i] = p.Size / M.STOCK[kd.parts[i]]; em:SetBoneCFrame(h.bid[i], R[i]) end
	end
	for u = 1, kd.nv do
		local k = 3 * u - 3
		local w1, w2, w3 = kd.sw[k + 1], kd.sw[k + 2], kd.sw[k + 3]
		local g = (gs[kd.so[k + 1]] * w1 + gs[kd.so[k + 2]] * w2 + gs[kd.so[k + 3]] * w3) / math.max(w1 + w2 + w3, 1e-3)
		local a = g ^ (0.8 + 0.4 * kd.rr[u])
		local v, vs, is = kd.V[u], kd.Vs[u], kd.Is[u]
		local p = kd.prim[u]
		local L = is + (vs + (v - vs) * sst(g) - is) * a
		em:SetPosition(vid[u], if R[p] then R[p] * (L * S[p]) else L)
	end
end
-- full-growth skeleton (same data as BodyFlaps10 round 11-13); works on Motor6D and AnimationConstraint rigs
M.JOINTS = { Root = { c1 = Vector3.new(-0.0, -0.2786, -0.0018) }, Waist = { c0 = Vector3.new(-0.0004, 0.2476, 0.0593), c1 = Vector3.new(-0.0, -0.7554, 0.0097) }, Neck = { c0 = Vector3.new(0.0, 0.7694, 0.0097) }, RightShoulder = { c0 = Vector3.new(0.964, 0.6828, -0.0154), c1 = Vector3.new(-0.3192, 0.424, -0.0743) }, RightElbow = { c0 = Vector3.new(0.1953, -0.5768, 0.0145), c1 = Vector3.new(0.0607, 0.3629, -0.05) }, RightWrist = { c0 = Vector3.new(0.0373, -0.2809, -0.0405), c1 = Vector3.new(0.0148, 0.0993, -0.056) }, RightHip = { c0 = Vector3.new(0.5788, -0.4077, -0.0094), c1 = Vector3.new(0.0627, 0.4332, -0.0208) }, RightKnee = { c0 = Vector3.new(0.0575, -0.3557, -0.0357), c1 = Vector3.new(0.0643, 0.3891, -0.0463) }, RightAnkle = { c0 = Vector3.new(0.0399, -0.5502, -0.0203), c1 = Vector3.new(0.0643, -0.0424, 0.0505) }, LeftShoulder = { c0 = Vector3.new(-0.965, 0.6809, -0.0127), c1 = Vector3.new(0.3192, 0.424, -0.0743) }, LeftElbow = { c0 = Vector3.new(-0.1958, -0.5749, 0.0123), c1 = Vector3.new(-0.0607, 0.3629, -0.05) }, LeftWrist = { c0 = Vector3.new(-0.0372, -0.2809, -0.0406), c1 = Vector3.new(-0.0148, 0.0993, -0.056) }, LeftHip = { c0 = Vector3.new(-0.5832, -0.4077, -0.0089), c1 = Vector3.new(-0.0627, 0.4332, -0.0208) }, LeftKnee = { c0 = Vector3.new(-0.0604, -0.3557, -0.0341), c1 = Vector3.new(-0.0643, 0.3891, -0.0463) }, LeftAnkle = { c0 = Vector3.new(-0.0401, -0.5502, -0.0202), c1 = Vector3.new(-0.0643, -0.0424, 0.0505) } }
function M.joints(h, stats)
	local char = h.char; local ut = char:FindFirstChild("UpperTorso")
	local sc = if ut then ut.Size.X / M.STOCK.UpperTorso.X else 1
	local function avg(list) local t = 0; for _, s in list do t += math.clamp(stats[s] or 0, 0, 1) end; return t / #list end
	local gA = avg({ "SideDelts", "FrontDelts", "RearDelts", "Biceps", "Triceps", "Forearms" })
	local gL = avg({ "Quads", "Glutes", "Hamstrings", "Calves" })
	local gT = avg({ "UpperChest", "MidChest", "Lats", "Traps", "Rhomboids", "LowerBack", "Abs", "Obliques" })
	for jn, d in M.JOINTS do
		local m = char:FindFirstChild(jn, true)
		if not m then continue end
		local g = if jn:find("Shoulder") or jn:find("Elbow") or jn:find("Wrist") then gA elseif jn:find("Hip") or jn:find("Knee") or jn:find("Ankle") then gL else gT
		if m:IsA("Motor6D") then
			local o0, o1 = m:GetAttribute("C0o"), m:GetAttribute("C1o")
			if not o0 then o0 = m.C0; o1 = m.C1; m:SetAttribute("C0o", o0); m:SetAttribute("C1o", o1) end
			if d.c0 then m.C0 = CFrame.new(o0.Position:Lerp(d.c0 * sc, g)) * o0.Rotation end
			if d.c1 then m.C1 = CFrame.new(o1.Position:Lerp(d.c1 * sc, g)) * o1.Rotation end
		elseif m:IsA("AnimationConstraint") and m.Attachment0 and m.Attachment1 then
			for k, att in { m.Attachment0, m.Attachment1 } do
				local tgt = if k == 1 then d.c0 else d.c1
				if tgt then
					local o = att:GetAttribute("PosO"); if not o then o = att.Position; att:SetAttribute("PosO", o) end
					att.Position = o:Lerp(tgt * sc, g)
				end
			end
		end
	end
	for _, fn in { "LeftFoot", "RightFoot" } do
		local f = char:FindFirstChild(fn)
		if f then
			local o = f:GetAttribute("SizeO"); if not o then o = f.Size; f:SetAttribute("SizeO", o) end
			local s = 1 - M.FOOT_SHRINK * gL
			f.Size = Vector3.new(o.X * s, o.Y, o.Z * s)
		end
	end
end
function M.detach(h)
	if h.conn then h.conn:Disconnect() end
	h.mp:Destroy(); h.em:Destroy()
	for _, p in h.pp do if p then p.Transparency = 0 end end
end
return M
