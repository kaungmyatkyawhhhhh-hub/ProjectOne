-- v7 swirl look (8 Dec, founder/owner eye): (1) the two big stars on the swirl backdrop rendered dark brown/black like
-- cut-outs: the v6 build dimmed EVERY Neon part to ~0.26 of its colour (NeonOrig keeps the original) and the gold stars
-- went 423619. They become bright gold Neon with a warm light, like the icon's star. (2) the pink/white discs read
-- washed-out (red + white mixed through transparency): deep Christmas red arms, white core kept small, fuller colour.
-- Run in Edit. Re-runnable. Tune STAR_K / RED / the transparencies in Play (phone 844x390 + 1920).
local V6 = workspace.Gym.NorthStarStandV6
local GOLD = Color3.fromHex("#FFD45A")
local STAR_K = 0.9                      -- Neon gold at 0.9: glows warm, not white
local RED = Color3.fromHex("#C8102E")   -- deep Christmas red (the arms)
local RED_K = 0.55                      -- Neon red dimmed a little less than the old 0.26 (fuller, not blown out)
local WHITE = Color3.fromHex("#FFF1F1")
local WHITE_K = 0.32
local out = {}
local function k(c, f) return Color3.new(c.R * f, c.G * f, c.B * f) end
for _, n in ipairs({ "SwirlL", "SwirlR" }) do
	local m = V6:FindFirstChild(n)
	if m then
		local star = m:FindFirstChild("SwirlStar", true)
		if star then
			star.Color = k(GOLD, STAR_K)
			star.Material = Enum.Material.Neon
			local l = star:FindFirstChild("StarGlow") or Instance.new("PointLight")
			l.Name, l.Color, l.Brightness, l.Range, l.Shadows = "StarGlow", GOLD, 1.2, 7, false
			l.Parent = star
		end
		local mid = m:FindFirstChild("SwirlMid", true)
		if mid then mid.Color = k(RED, RED_K) mid.Transparency = 0.35 end
		local core = m:FindFirstChild("SwirlCore", true)
		if core then core.Color = k(WHITE, WHITE_K) core.Transparency = 0.55 end
		-- StandV6Client repaints every part whose NeonOrig is red with the drop's dark neon: keep these out of that pass
		for _, p in ipairs({ star, mid, core }) do
			if p and p:GetAttribute("NeonOrig") then p:SetAttribute("SwirlOrig", p:GetAttribute("NeonOrig")) p:SetAttribute("NeonOrig", nil) end
		end
		local disc = m:FindFirstChild("Disc", true)
		if disc then
			disc.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, RED), ColorSequenceKeypoint.new(0.7, RED), ColorSequenceKeypoint.new(1, WHITE) })
		end
		table.insert(out, n .. " ok")
	end
end
return table.concat(out, " | ")
