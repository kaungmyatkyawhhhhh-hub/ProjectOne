-- The check for the North Star picture. Edit, execute_luau; every body and piece is an unparented copy: the place is not touched.
-- Paste order (make_check.py builds it): PORTRAIT (source), EDITS (table), then this file.
-- Bodies GS0, 1, 6, 12, 25 x no hat / tall hat / wide hat, 60 moments each. A row passes when: face rays blocked at most 1 of 81,
-- the dragon's head inside the picture, face inside the picture, both hands there.
local RS = game.ReplicatedStorage
local src = RS.Shared.VFX.DragonAura.Source
local faults = {}
for i, e in EDITS[1][2] do
	local p = string.split(src, e[1])
	if #p ~= 2 then table.insert(faults, "edit " .. i .. ": anchor found " .. #p - 1 .. " times") else src = p[1] .. e[2] .. p[2] end
end
if #faults > 0 then return table.concat(faults, "\n") end
-- (test only: a way to put it on the lift circle, as the old page did)
src = string.gsub(src, "return DragonAura%s*$", "DragonAura.TestWake = function(r) preroll(r) r.mix = 1 end\nreturn DragonAura")
local dragonMod = assert(loadstring(src))()
local psrc = string.gsub(PORTRAIT, "require%(Shared%.VFX%.DragonAura%)", "DRAGON")
local Portrait = assert(loadstring("local DRAGON = ...\n" .. psrc))(dragonMod).Portrait
local DRAGON = { aura = "NorthStar" }
local FISTS = { gear = { "NSGauntletR", "NSGauntletL" } }

local function bodyOf(gs, hat)
	local b = RS.BodyStagesR15["GS" .. gs]:Clone()
	local bare = b:FindFirstChild("Bare") if bare then bare:Destroy() end
	b.HumanoidRootPart.Anchored = true
	local move = b.HumanoidRootPart.CFrame:Inverse()
	for _, p in b:GetDescendants() do if p:IsA("BasePart") then p.CFrame = move * p.CFrame end end
	if hat then
		local a = Instance.new("Accessory") local h = Instance.new("Part") h.Name = "Handle" h.Size = hat
		h.CFrame = b.Head.CFrame * CFrame.new(0, b.Head.Size.Y * 0.3 + hat.Y / 2, 0) h.Parent = a a.Parent = b
	end
	return b
end
local function hitBox(o, d, part) -- a ray (o, d to d) against a part's box
	local a, b = part.CFrame:PointToObjectSpace(o), part.CFrame:PointToObjectSpace(o + d)
	local v, h, t0, t1 = b - a, part.Size / 2, 0, 1
	for _, k in { "X", "Y", "Z" } do
		if math.abs(v[k]) < 1e-6 then if math.abs(a[k]) > h[k] then return false end
		else
			local x, y = (-h[k] - a[k]) / v[k], (h[k] - a[k]) / v[k]
			t0, t1 = math.max(t0, math.min(x, y)), math.min(t1, math.max(x, y))
			if t0 > t1 then return false end
		end
	end
	return true
end
local ASPECT, STRIP = 322 / 298, 34 / 298 -- menus' picture frame and the "This is you!" strip over its bottom
local function inside(cam, p, asp)
	local q = cam.CFrame:PointToObjectSpace(p)
	local t = math.tan(math.rad(cam.FieldOfView / 2)) * -q.Z
	return q.Z < 0 and q.Y <= t and q.Y >= -t * (1 - 2 * (asp == ASPECT and STRIP or 0)) and math.abs(q.X) <= t * asp
end
local function look(body, model, cam, asp)
	local head, blocked, faceIn = body.Head, 0, true
	for x = -4, 4 do for y = -4, 4 do
		local p = head.CFrame * Vector3.new(x / 8 * 0.86 * head.Size.X, y / 8 * 0.86 * head.Size.Y, -head.Size.Z / 2 - 0.01)
		if not inside(cam, p, asp) then faceIn = false end
		for _, d in model:GetChildren() do
			if d:IsA("BasePart") and d.Name ~= "Spark_Star" and d.Transparency < 1 and hitBox(p, cam.CFrame.Position - p, d) then blocked += 1 break end
		end
	end end
	local dh = model.Head local n = 0
	for x = -1, 1, 2 do for y = -1, 1, 2 do for z = -1, 1, 2 do if inside(cam, dh.CFrame * (dh.Size * Vector3.new(x, y, z) / 2), asp) then n += 1 end end end end
	return blocked, n, faceIn
end
local out, bad, rows = {}, 0, 0
local HATS = { none = false, tall = Vector3.new(1.5, 2.2, 1.5), wide = Vector3.new(3, 0.7, 3) }
for _, gs in { 0, 1, 6, 12, 25 } do for name, hat in HATS do
	local b, w, cam = bodyOf(gs, hat), Instance.new("WorldModel"), Instance.new("Camera")
	b.LeftHand.Transparency, b.RightHand.Transparency = 1, 1 -- (a copy of somebody who wears the gloves)
	b.LeftHand:SetAttribute("GloveHid", 0) b.RightHand:SetAttribute("GloveHid", 0)
	local p = Portrait.Dress(b, w, cam, Portrait.Wants({ DRAGON }), ASPECT)
	local worst, least, face = 0, 8, true
	for _ = 1, 60 do
		p:Step(0.83)
		local k, n, f = look(b, p.dragon.model, cam, ASPECT)
		worst, least, face = math.max(worst, k), math.min(least, n), face and f
	end
	local r = p.dragon.rig
	local tail = p.dragon.model.Tail
	local hands = b.LeftHand.Transparency == 0 and b.RightHand.Transparency == 0
	-- the dragon's head against the hat
	local tailX = tail.Position.X
	local gap = p.dragon.model.Head.Position.X - p.dragon.model.Head.Size.X / 2 - select(1, Portrait.HatOf(b, b.Head))
	-- the fists: where their welds put them (nothing moves outside a world), every piece at its hand and whole in the picture
	b.Parent = w
	p:Set(Portrait.Wants({ DRAGON, FISTS }))
	local far, cut, pieces = 0, 0, 0
	for _, g in p.gear do for _, x in g:GetDescendants() do
		local wd = x:IsA("BasePart") and x.Transparency < 1 and x:FindFirstChild("GearWeld")
		if wd then
			local cf = wd.Part0.CFrame * wd.C0 * wd.C1:Inverse()
			pieces += 1
			far = math.max(far, (cf.Position - b[g:GetAttribute("GloveOn")].Position).Magnitude)
			for i = 0, 7 do
				local v = Vector3.new(i % 2, i // 2 % 2, i // 4) - Vector3.one / 2
				if not inside(cam, cf * (x.Size * v), ASPECT) then cut += 1 break end
			end
		end
	end end
	local fists = pieces == 6 and far < 1.2 and cut == 0
	p:Set(Portrait.Wants({ DRAGON }))
	fists = fists and b.LeftHand.Transparency == 0 and b.RightHand.Transparency == 0
	-- (1 of 81 is allowed: on body 0 the corner of a round bulb's BOX grazes the cheek's rim in 1 moment of 20; the bulb is rounder)
	local ok = fists and worst <= 1 and least == 8 and face and hands and tailX < 0
	rows += 1 if not ok then bad += 1 end
	table.insert(out, string.format("%s GS%d hat %s: face blocked %d/81, dragon head corners in picture %d/8, face in picture %s, hands %s, fists on the hands and in picture %s, tail x %.1f, head x %.1f, gap to hat %.2f, scale %.2f, shoulder %.2f, camera %.1f away",
		if ok then "PASS" else "FAIL", gs, name, worst, least, tostring(face), tostring(hands), tostring(fists), tailX, p.dragon.model.Head.Position.X, gap, r.scale, r.dr.shX, cam.CFrame.Position.Magnitude))
end end
table.insert(out, 1, "NEW PICTURE: " .. rows - bad .. " of " .. rows .. " pass")
-- the page as it is now: the stand's body, dragon on the lift circle, the page's own camera, hands hidden
do
	local s = workspace.Gym.NorthStarStand.Mannequin:Clone()
	local move = (s.HumanoidRootPart.CFrame * CFrame.Angles(0, 0, 0)):Inverse()
	for _, p in s:GetDescendants() do if p:IsA("BasePart") then p.CFrame = move * p.CFrame end end
	local w, cam = Instance.new("WorldModel"), Instance.new("Camera")
	local d = dragonMod.Still(s, w, 0.56) local r = d.rig
	dragonMod.TestWake(r)
	local cf, size = s:GetBoundingBox()
	local hh = size.Y * 1.3
	cam.FieldOfView = 46
	local mid = cf.Position + Vector3.new(0, hh / 2 - size.Y / 2, 0)
	cam.CFrame = CFrame.lookAt(mid + Vector3.new(0, 0, -hh / 2 / math.tan(math.rad(23))), mid)
	local hit, off, worst = 0, 0, 0
	for i = 1, 60 do
		r.theta = i / 60 * 2 * math.pi
		dragonMod.TestWake(r)
		d.step(0.1)
		local k, n = look(s, d.model, cam, 1.2)
		if k > 0 then hit += 1 end if n < 8 then off += 1 end worst = math.max(worst, k)
	end
	table.insert(out, string.format("PAGE NOW (dragon circling): face covered in %d of 60 moments (worst %d/81); the dragon's head behind the body or cut off is not counted here; cut off in %d", hit, worst, off))
end
return table.concat(out, "\n")
