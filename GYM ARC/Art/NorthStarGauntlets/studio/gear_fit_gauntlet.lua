-- (8 Dec) the gauntlet. The Blender build (vault Art/NorthStarGauntlets/build_gauntlets.py) is made round a 1x1x1 hand
-- cavity; here that cavity = the hand you see, at least a fist (as long as the hand is wide: a blocky R15 hand is a
-- 0.3-stud slab under the forearm, so the glove also covers the end of the forearm). Measured in the Blender file: the shell
-- is 1.16 x 1.08 x 1.16 of the cavity and its centre 0.04 below the cavity's; the wrist band's top is 0.535 above the
-- cavity centre; the cuff tube (NSG_Cuff) starts 0.52 of its length below its own centre. The cuff (pieces NSG_Cuff*) is
-- scaled round the wrist, never narrower than the forearm you see (big bodies), and sits on the wrist band.
local SHELL_K = Vector3.new(1.16, 1.08, 1.16)
local function fitGauntlet(model: Model, gear: Model, def, body: BasePart, template: Instance, main: BasePart)
	local lo, hi = boundsOf(model, body)
	local size, mid = hi - lo, (hi + lo) / 2
	local w, d = math.max(size.X, 0.4), math.max(size.Z, 0.4)
	local cav = Vector3.new(w * 1.04, math.max(size.Y, math.max(w, d) * 0.92), d * 1.04)
	local arm = model:FindFirstChild(def.arm or "")
	local armW = 0
	if arm and arm:IsA("BasePart") then
		local alo, ahi, aseen = boundsOf(model, arm)
		local as = ahi - alo
		armW = math.max(math.max(arm.Size.X, arm.Size.Z), if aseen then math.max(as.X, as.Z) * 0.62 else 0)
	end
	local key = string.format("G %.2f %.2f %.2f %.2f %.2f %.2f %.2f", mid.X, lo.Y, mid.Z, cav.X, cav.Y, cav.Z, armW)
	if gear:GetAttribute("FitKey") == key then return end
	gear:SetAttribute("FitKey", key)
	local turn = TURN * (def.turn or CFrame.new())
	local cavY = lo.Y + cav.Y / 2 -- (the fist's end at the bottom of the hand)
	local hs = cav * SHELL_K / main.Size
	local shellC = CFrame.new(mid.X, cavY - 0.04 * cav.Y, mid.Z)
	local cuff = template:FindFirstChild("NSG_Cuff", true)
	local cs, cuffC = Vector3.one, shellC
	if cuff and cuff:IsA("BasePart") then
		local D = math.max(cav.X * 1.07, armW * 1.15)
		local len = cav.Y * 0.72
		cs = Vector3.new(D / cuff.Size.X, len / cuff.Size.Y, D / cuff.Size.Z)
		cuffC = CFrame.new(mid.X, cavY + (0.535 - 0.04) * cav.Y + 0.52 * len, mid.Z)
	end
	local gem = math.min(cs.X, cs.Y, cs.Z)
	for _, part in ipairs(gear:GetChildren()) do
		local from = part:IsA("BasePart") and template:FindFirstChild(part:GetAttribute("From") or "", true)
		local weld = part:FindFirstChild("GearWeld")
		if not (from and weld) then continue end
		if cuff and string.sub(from.Name, 1, 8) == "NSG_Cuff" then
			local rel = cuff.CFrame:ToObjectSpace(from.CFrame)
			part.Size = if string.find(from.Name, "Gem") then from.Size * gem else from.Size * cs
			weld.C0 = cuffC * turn * CFrame.new(rel.Position * cs) * rel.Rotation
		else
			local rel = main.CFrame:ToObjectSpace(from.CFrame)
			part.Size = from.Size * hs
			weld.C0 = shellC * turn * CFrame.new(rel.Position * hs) * rel.Rotation
		end
	end
end


-- (8 Dec, play test fix, saved v3112) Gear.Kinds NSGauntletR / NSGauntletL also carry
--   turn = CFrame.Angles(0, math.pi, 0)
-- Without it the star + ruby faced the thigh and the palm faced out on both hands (the baked 180 turn in the
-- templates was one turn too many). Checked on 0.7 / 1.0 / 1.6 bodies + the real muscled player: star outward, thumb forward.
