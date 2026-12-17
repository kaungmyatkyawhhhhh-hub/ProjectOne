-- body-ai-stages, 19 Dec (c), on top of v4411. SAVED in v4416 as written. Run in Studio Edit. Patches StarterPlayerScripts.StageBodyClient.
-- Replan/owner: no odd bodies. After the per-part stages are picked:
--  * the torso pair always shares a mesh tier: the LowerTorso takes the UpperTorso's tier when that is higher (the tier pieces
--    are cut to meet each other: no tank flaring at the hem; the higher-tier waist mesh is the tighter one), and the UpperTorso
--    is held to at most one tier over the LowerTorso
--  * limbs: a part is at most ONE mesh tier above its neighbour (upper arm <-> forearm, thigh <-> shin)
-- Uneven training still shows through the per-part swell inside the tier.
local sc = game.StarterPlayer.StarterPlayerScripts.StageBodyClient
local src = sc.Source
local function rep(old, new)
	local a, b = src:find(old, 1, true)
	assert(a, "anchor not found: " .. old:sub(1, 60))
	assert(not src:find(old, b + 1, true), "anchor not unique: " .. old:sub(1, 60))
	src = src:sub(1, a - 1) .. new .. src:sub(b + 1)
end

rep([[	partKey = table.concat(partKey, ",")]], [[	-- (19 Dec c, owner: aesthetic bodies, never odd ones) neighbours at most one mesh tier apart; the torso pair shares a tier
	local function tierOf(g: number): number
		local k = 1
		for i = 1, #MESH_TIERS - 1 do if g >= MESH_TIERS[i] then k = i end end
		return k
	end
	local function capTo(name: string, nb: string)
		local g, n = partStages[name], partStages[nb]
		if not (g and n) then return end
		local kg, kn = tierOf(g), tierOf(n)
		if kg > kn + 1 then
			local top = MESH_TIERS[kn + 2] - 1 -- last stage of the tier one above the neighbour
			partStages[name] = top st.pgs[name] = top
		end
	end
	for _, side in ipairs({ "Left", "Right" }) do
		capTo(side .. "UpperArm", side .. "LowerArm") capTo(side .. "LowerArm", side .. "UpperArm")
		capTo(side .. "UpperLeg", side .. "LowerLeg") capTo(side .. "LowerLeg", side .. "UpperLeg")
	end
	capTo("UpperTorso", "LowerTorso")
	local up, low = partStages.UpperTorso, partStages.LowerTorso
	if up and low and tierOf(up) > tierOf(low) then
		local g = MESH_TIERS[tierOf(up)]
		if rigInfo(g) then partStages.LowerTorso = g st.pgs.LowerTorso = g end
	end
	for _, name in ipairs(PARTS) do if partStages[name] then table.insert(partKey, name .. "=" .. partStages[name]) end end
	partKey = table.concat(partKey, ",")]])

local f, err = loadstring(src)
assert(f, err)
sc.Source = src
return "patched, " .. #src:split("\n") .. " lines"
