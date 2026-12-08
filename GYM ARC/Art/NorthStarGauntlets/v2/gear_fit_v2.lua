-- (8 Dec, v2: owner "gauntlet is very bad" -> rebuilt to match the icon) the gauntlet. The Blender build (vault
-- Art/NorthStarGauntlets/v2/build_v2.py) is ONE assembled frame in H units (H = the fist's width = 1 stud in the file):
-- template Y = along the arm (+Y toward the elbow), the fist from y -0.50 (knuckle end) to +0.50 (wrist ring), the cuff
-- (pieces NSG_Cuff*) from +0.50 (neck) to +1.34 (rim). NSG_Ref marks the origin. Here:
--   * the fist is OVERSIZED like the icon: k = FIST_K x the hand you see (its widest across), and never smaller than
--     FIST_ARM x the forearm you see (big muscled arms get a big fist), its knuckle end just past the bottom of the hand;
--   * the cuff keeps the fist's length scale but its width is c = max(k, CUFF_ARM x the forearm's widest), so the neck
--     and the flared cone always clear the forearm (no muscle poking through the peppermint) and it sits on the wrist ring.
local FIST_K = 1.45   -- fist width / the visible hand's widest
local FIST_ARM = 0.78 -- fist width / the visible forearm's widest (muscled arms)
local CUFF_ARM = 0.95 -- cuff scale / the visible forearm's widest (neck = 0.69 c, rim = 1.03 c)
local TIP_OUT = 0.06  -- how far the fist's knuckle end reaches past the hand's bottom (in k)
local function fitGauntlet(model: Model, gear: Model, def, body: BasePart, template: Instance, main: BasePart)
	local lo, hi = boundsOf(model, body)
	local size, mid = hi - lo, (hi + lo) / 2
	local handW = math.max(size.X, size.Z, 0.3)
	local arm = model:FindFirstChild(def.arm or "")
	local armW = 0
	if arm and arm:IsA("BasePart") then
		local alo, ahi = boundsOf(model, arm)
		local as = ahi - alo
		armW = math.max(as.X, as.Z)
	end
	local key = string.format("G2 %.2f %.2f %.2f %.2f %.2f", mid.X, lo.Y, mid.Z, handW, armW)
	if gear:GetAttribute("FitKey") == key then return end
	gear:SetAttribute("FitKey", key)
	local k = math.max(FIST_K * handW, FIST_ARM * armW)
	local c = math.max(k, CUFF_ARM * armW)
	local ref = template:FindFirstChild("NSG_Ref", true)
	local refCF = if ref and ref:IsA("BasePart") then ref.CFrame else main.CFrame
	local turn = TURN * (def.turn or CFrame.new())
	local origin = CFrame.new(mid.X, lo.Y - TIP_OUT * k + 0.50 * k, mid.Z)
	for _, part in ipairs(gear:GetChildren()) do
		local from = part:IsA("BasePart") and template:FindFirstChild(part:GetAttribute("From") or "", true)
		local weld = part:FindFirstChild("GearWeld")
		if not (from and weld) then continue end
		local rel = refCF:ToObjectSpace(from.CFrame)
		if from.Name == "NSG_Ref" then
			part.Transparency = 1
			part.Size = Vector3.one * 0.05
			weld.C0 = origin
		elseif string.sub(from.Name, 1, 8) == "NSG_Cuff" then
			local p = rel.Position
			local pos = Vector3.new(p.X * c, 0.50 * k + (p.Y - 0.50) * k, p.Z * c)
			if string.find(from.Name, "Gem") or string.find(from.Name, "Mount") then
				part.Size = from.Size * k
			else
				-- axis-aligned rings / lathes: width by c, length by k (template Y = the part's Y: they are not rotated)
				part.Size = Vector3.new(from.Size.X * c, from.Size.Y * k, from.Size.Z * c)
			end
			weld.C0 = origin * turn * CFrame.new(pos) * rel.Rotation
		else
			part.Size = from.Size * k
			weld.C0 = origin * turn * CFrame.new(rel.Position * k) * rel.Rotation
		end
	end
end
