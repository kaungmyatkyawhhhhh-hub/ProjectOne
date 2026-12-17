-- body-ai-stages, 19 Dec (b), on top of v4406. SAVED in v4411 with the numbers below (tuned in Play). Run in Studio Edit. Patches StarterPlayerScripts.StageBodyClient.
-- Owner: chest training must show as clearly as arms / legs. The UpperTorso gets two own swells instead of the shared one:
--  * depth (pecs) follows the chest muscles' lead over the body (and the back's a little: a thick back)
--  * width follows the lats / side delts (V-taper) and the chest a little (pec width)
-- Only the UpperTorso: the LowerTorso (waist) keeps its small shared swell, so the waist stays tight, abs flat.
local sc = game.StarterPlayer.StarterPlayerScripts.StageBodyClient
local src = sc.Source
local function rep(old, new)
	local a, b = src:find(old, 1, true)
	assert(a, "anchor not found: " .. old:sub(1, 60))
	assert(not src:find(old, b + 1, true), "anchor not unique: " .. old:sub(1, 60))
	src = src:sub(1, a - 1) .. new .. src:sub(b + 1)
end

rep([[local function rawStage(player: Player, only: { string }?): number?]], [[-- (19 Dec b, owner: chest training must show like arms + legs) the UpperTorso's own two swells: depth = the chest's lead over
-- the body (pecs), width = the lats' + side delts' lead (V-taper) plus a little chest (pec width). The waist (LowerTorso) is not
-- in it: tight waist, flat abs, the width sits up in the chest / lats.
local function groupLead(looks, ids: { string }, bodyMean: number): number
	local sum, n, most = 0, 0, 0
	for _, id in ipairs(ids) do local v = looks[id] if v then v = math.clamp(v, 0, 1) sum += v n += 1 most = math.max(most, v) end end
	if n == 0 then return 0 end
	return math.max(0, (sum / n + most) / 2 - bodyMean)
end
local function torsoSwell(player: Player): (number, number)
	local looks = MuscleRig.Decode(player:GetAttribute("MuscleG"))
	local all, an = 0, 0
	for _, v in pairs(looks) do all += math.clamp(v, 0, 1) an += 1 end
	if an == 0 then return 0, 0 end
	local bodyMean = all / an
	local chest = groupLead(looks, { "UpperChest", "MidChest" }, bodyMean)
	local back = groupLead(looks, { "Lats", "Rhomboids", "Traps" }, bodyMean)
	local delts = groupLead(looks, { "SideDelts", "FrontDelts", "RearDelts" }, bodyMean)
	local depth = math.clamp(chest * 5 + back * 0.8, 0, 0.3)
	local width = math.clamp(back * 1.2 + delts * 1 + chest * 0.8, 0, 0.15) -- (big, not wide: capped)
	return width, depth
end

local function rawStage(player: Player, only: { string }?): number?]])

rep([[			table.insert(partKey, string.format("%.2f", st.psw[name]))]], [[			table.insert(partKey, string.format("%.2f", st.psw[name]))
			if name == "UpperTorso" then
				local w, d = torsoSwell(player)
				st.ptw = st.ptw or { w = w, d = d }
				if math.abs(w - st.ptw.w) >= 0.02 or math.abs(d - st.ptw.d) >= 0.02 then st.ptw = { w = w, d = d } end
				table.insert(partKey, string.format("%.2f/%.2f", st.ptw.w, st.ptw.d))
			end]])

rep([[			part.Size = src.Size * k * Vector3.new(1 + sw * (if isTorso then 0.6 else 1), 1, 1 + sw)]],
[[			local tw = if name == "UpperTorso" and st.ptw then st.ptw else nil
			part.Size = src.Size * k * (if tw then Vector3.new(1 + sw * 0.3 + tw.w, 1, 1 + sw * 0.5 + tw.d)
				else Vector3.new(1 + sw * (if isTorso then 0.6 else 1), 1, 1 + sw))]])

local f, err = loadstring(src)
assert(f, err)
sc.Source = src
return "patched, " .. #src:split("\n") .. " lines"
