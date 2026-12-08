-- (8 Dec, v2: owner "gauntlet is very bad" -> rebuilt to match the icon) the gauntlet. The Blender build (vault
-- Art/NorthStarGauntlets/v2/build_v2.py, imported with the 3D Importer) is ONE assembled frame in H units (H = the fist's
-- width = 1 stud in the file; no piece is rotated): template Y = along the arm (+Y toward the elbow), the fist from
-- y -0.50 (knuckle end) to +0.50 (wrist ring), the cuff (pieces NSG_Cuff*) from +0.50 (neck) to +1.27 (rim). NSG_Ref
-- marks the origin. Play test 8 Dec on a big muscled body (Bruno's look): the forearm is its own part and bends at the
-- wrist, its muscle mesh is ~2.7 studs wide and hangs down to the middle of the hand, so a cuff welded to the hand had
-- the muscle swinging through it and the fist's sides. Now:
--   * the FIST rides the hand and REPLACES it (owner 8 Dec: "makes my arm look so long"): width/depth k = max(FIST_K x
--     the hand you see, FIST_ARM x the forearm you see), centred under the forearm's muscle; its length = the hand's
--     length (LEN_K), knuckles TIP_LOW below the hand's bottom, so the arm is no longer than without it;
--   * the CUFF rides the forearm (Gear.Build welds the NSG_Cuff* pieces to def.arm), in its space: width
--     c = max(CUFF_ARM x the forearm you see, k), centred on the muscle, its neck DROP x k inside the fist's wrist ring
--     (measured through the wrist joint's REST offsets, so the fit is not redone as the idle animation bends the wrist).
--     The flare wraps the muscle; the top of a big forearm may bulge out above the rim (it goes INTO the cuff).
local FIST_K = 1.45   -- fist width / the visible hand's widest
local FIST_ARM = 0.82 -- fist width / the visible forearm's widest
local CUFF_ARM = 1.3  -- cuff scale / the visible forearm's widest (rim = 1.06 c, body = 0.93 c, band = 0.81 c, neck = 0.69 c:
                      -- the band must clear a rounded forearm muscle, 1.15 let the player's own forearm show through)
local DROP = 0.14     -- the cuff's neck this far down inside the fist's wrist ring (in L: no open ledge at the wrist)
-- (8 Dec, owner: "the gauntlet makes my arm look so long": the fist hung a hand's length BELOW the hand) the fist now
-- REPLACES the hand: its length L = the visible hand's length, centred on the hand, its knuckle end only TIP_LOW below
-- the hand's bottom. A big forearm makes it wider and deeper (k), never longer. The cuff overlaps UP the forearm.
local LEN_K = 1.0     -- fist length / the visible hand's length
local TIP_LOW = 0.02  -- studs the knuckle end may sit below the hand's bottom (hides the fingertips)
-- the forearm's place in the hand's space at REST (the wrist joint's own offsets, not the animated pose: the fit stays put
-- and is not redone every time the idle animation bends the wrist)
local function armInHand(body: BasePart, arm: BasePart): CFrame
	for _, j in ipairs(body:GetChildren()) do
		if j:IsA("Motor6D") and j.Part0 == arm and j.Part1 == body then return j.C1 * j.C0:Inverse() end
		if j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 and j.Attachment0.Parent == arm and j.Attachment1.Parent == body then
			return j.Attachment1.CFrame * j.Attachment0.CFrame:Inverse()
		end
	end
	return body.CFrame:ToObjectSpace(arm.CFrame)
end
-- the fist's real knuckle end in the template (the knuckles reach past -0.50), cached per template
local fistMinOf = {}
local function fistMin(template: Instance, refCF: CFrame): number
	if fistMinOf[template] then return fistMinOf[template] end
	local m = -0.5
	for _, p in ipairs(template:GetDescendants()) do
		if p:IsA("BasePart") and p.Name ~= "NSG_Ref" and string.sub(p.Name, 1, 8) ~= "NSG_Cuff" then
			local cf, s = refCF:ToObjectSpace(p.CFrame), p.Size / 2
			for _, sx in ipairs({ -1, 1 }) do for _, sy in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
				m = math.min(m, (cf * Vector3.new(s.X * sx, s.Y * sy, s.Z * sz)).Y)
			end end end
		end
	end
	fistMinOf[template] = m
	return m
end
local function fitGauntlet(model: Model, gear: Model, def, body: BasePart, template: Instance, main: BasePart)
	local lo, hi = boundsOf(model, body)
	local size, mid = hi - lo, (hi + lo) / 2
	local handW = math.max(size.X, size.Z, 0.3)
	local arm = model:FindFirstChild(def.arm or "")
	if not (arm and arm:IsA("BasePart")) then arm = body end
	local aLo, aHi, aSeen = boundsOf(model, arm)
	-- (a muscle mesh is rounded: its box's width; a plain forearm part is a box: its corners, the diagonal, else they poke
	-- through the round cuff: Play 8 Dec, a default avatar's black sleeve showed as a slit down the cuff's front)
	local aw, ad = aHi.X - aLo.X, aHi.Z - aLo.Z
	local armW = if aSeen then math.max(aw, ad) else math.sqrt(aw * aw + ad * ad)
	local amid = (aLo + aHi) / 2
	local k = math.max(FIST_K * handW, FIST_ARM * armW)
	local c = math.max(CUFF_ARM * armW, k)
	-- the forearm's lower end (its centre), in the hand's space
	local rest = armInHand(body, arm)
	local bot = rest * Vector3.new(amid.X, aLo.Y, amid.Z)
	local key = string.format("G8 %.2f %.2f %.2f %.2f %.2f %.2f %.2f", lo.Y, handW, armW, amid.X, amid.Z, bot.X, bot.Z)
	if gear:GetAttribute("FitKey") == key then return end
	gear:SetAttribute("FitKey", key)
	local ref = template:FindFirstChild("NSG_Ref", true)
	local refCF = if ref and ref:IsA("BasePart") then ref.CFrame else main.CFrame
	local fMin = fistMin(template, refCF)
	-- L scales the template so its whole fist (knuckles at fMin .. wrist ring at +0.50) is the hand's length
	local L = math.max(size.Y * LEN_K, 0.3) / (0.50 - fMin)
	local fistBot = lo.Y - TIP_LOW
	local fistY = fistBot - fMin * L
	local wristY = fistY + 0.50 * L
	local S = Vector3.new(k, L, k) -- the fist's scale: wide by k, long by L
	local fistO = CFrame.new(bot.X, fistY, bot.Z) -- (in the hand's space)
	local top = rest:PointToObjectSpace(Vector3.new(bot.X, wristY - DROP * L, bot.Z))
	local cuffO = CFrame.new(amid.X, top.Y - 0.50 * k, amid.Z) -- (in the forearm's space)
	local turn = TURN * (def.turn or CFrame.new())
	for _, part in ipairs(gear:GetChildren()) do
		local from = part:IsA("BasePart") and template:FindFirstChild(part:GetAttribute("From") or "", true)
		local weld = part:FindFirstChild("GearWeld")
		if not (from and weld and weld.Part0) then continue end
		local rel = refCF:ToObjectSpace(from.CFrame)
		if from.Name == "NSG_Ref" then
			part.Transparency = 1
			part.Size = Vector3.one * 0.05
			weld.C0 = fistO
		elseif string.sub(from.Name, 1, 8) == "NSG_Cuff" then
			local p = rel.Position
			local pos = Vector3.new(p.X * c, 0.50 * k + (p.Y - 0.50) * k, p.Z * c)
			if string.find(from.Name, "Gem") or string.find(from.Name, "Mount") then
				part.Size = from.Size * k
			else
				-- axis-aligned rings / lathes: width by c, length by k
				part.Size = Vector3.new(from.Size.X * c, from.Size.Y * k, from.Size.Z * c)
			end
			local inArm = cuffO * turn * CFrame.new(pos) * rel.Rotation
			-- (welded to the forearm by Build; a gauntlet built before that is still on the hand: the rest pose)
			weld.C0 = if weld.Part0 == arm then inArm else rest * inArm
		else
			-- (the star and ruby keep their shape)
			part.Size = if from.Name == "NSG_Star" or from.Name == "NSG_Ruby" then from.Size * math.min(k, L) else from.Size * S
			weld.C0 = fistO * turn * CFrame.new(rel.Position * S) * rel.Rotation
		end
	end
end
