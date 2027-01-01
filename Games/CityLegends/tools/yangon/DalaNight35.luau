--[[ DalaNight35 (Studio, Edit; 2 Jan 2027): the Dala bridge's night light like the owner's own photo from the driver's seat.
	Cables warm orange at the foot and dark after a third, every third cable dark, towers warm and fading upward, anchors and middle wall no longer glowing,
	small white lamps behind the kerb, amber reflectors. Shapes stay: only the cables and the upper towers are cut in pieces, so that the light can fade.
	Written by build/swarm35/dala_night/make_luau.py: change values there. Goes ON TOP of DalaNight31 (that one stays in).
	M = loadstring(this text)()
	M.look()	reads only: what would change
	M.go(ids, k)	ids = { model=, cable_c=, ... } or nil when IDS below is filled; k = strength of cables and towers, 1 if left out. May run again and again
	M.check()	reads only: is everything in and right
	M.undo()	everything as it was. Do this BEFORE DalaNight31 go / undo or DalaBridge29 run / undo
	M.done()	after the owner's yes, before the save: throws the stored old pieces away (then no undo) ]]
local M = {}
local IDS = { -- 0 = not uploaded yet
	model = 126305486509782, -- out/dala35.glb, as Model
	cable_c = 108359941939372, cable_n = 77112043960789, cable_r = 84052242022251, cable_m = 133917937220815, tower_m = 112219020451395, concrete_n = 111889118113583, concrete_r = 75001519463595, flood_c = 75515250931705, flood_m = 117939854957557, -- tex/<name with 35>.png, as Image
}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local rgb, Mat = Color3.fromRGB, Enum.Material
local STORE, FOLDER = "DalaNight35Old", "Night35"
local CONCRETE, CABLE, FLOOD, HALO = 124049804180652, 129888872721684, 77226542054854, "rbxassetid://83825952241880" -- already in the game
-- WorldFx shows 0.7 x Glow at night and 0 by day (attribute Glow, tag FacadeNight)
local ORANGE, WARM, GREY = rgb(255, 212, 168), rgb(255, 220, 202), rgb(246, 250, 232)
local FALL = 0.62 -- the tower's light per 54 studs of height; the same number is in tower35_m.png
-- what stays and only gets other numbers: name, Glow, tint, the surface's own colour (nil = as it is)
local SETS = {
	{ "^pylon_low$", 0.7, WARM }, { "^socket$", 0.06, rgb(250, 250, 225) },
	{ "^M_half$", 0, nil, rgb(205, 205, 202) }, { "^B_dala_med", 0, nil, rgb(205, 205, 202) }, { "^G_half$", 0.04 },
}
local OUT = { fan_main = true, fan_side = true, pylon_up = true, pylon_in = true, footlight = true, TopWindow = true }
-- name, triangles, size x 1000
local PIECES = [[
foot_main 1280 65540 94088 523592
rest_main 480 58177 176037 440202
foot_side 1280 65632 114792 429533
rest_side 480 56942 193224 349189
flood35 30 1500 2110 941
tower_0 56 84600 60000 19971
inner_0 8 64800 60000 17871
tower_1 28 58097 54000 17811
inner_1 4 39008 54000 15711
tower_2 64 31595 54000 15821
inner_2 8 13216 54000 13721
tower_3 28 27614 54000 14945
inner_3 4 9641 54000 12845
tower_4 80 26448 29978 14209
inner_4 4 8843 24900 12109
towerlamps 100 9900 111285 13080
reflect35 84 360 415 78140
]]
-- name:middle x 100, yaw pitch roll x 100000
local PLACES = [[
flood35:3142382 15085 4620631 289445 0 0;3110640 15085 4723388 -24714 0 0;3136914 15085 4619251 289445 0 0;3116109 15085 4724768 -24714 0 0;3142026 15129 4622042 289445 0 0;3110996 15129 4721978 -24714 0 0;3136558 15129 4620662 289445 0 0;3116465 15129 4723357 -24714 0 0;3140727 15282 4627190 289445 0 0;3112295 15282 4716829 -24714 0 0;3135259 15282 4625811 289445 0 0;3117764 15282 4718209 -24714 0 0;3140078 15352 4629765 289445 0 0;3112944 15352 4714255 -24714 0 0;3134609 15352 4628385 289445 0 0;3118413 15352 4715634 -24714 0 0;3138779 15480 4634913 289445 0 0;3114243 15480 4709106 -24714 0 0;3133310 15480 4633534 289445 0 0;3119712 15480 4710486 -24714 0 0;3138129 15538 4637488 289445 0 0;3114893 15538 4706532 -24714 0 0;3132661 15538 4636108 289445 0 0;3120362 15538 4707911 -24714 0 0;3136830 15642 4642636 289445 0 0;3116192 15642 4701383 -24714 0 0;3131362 15642 4641257 289445 0 0;3121661 15642 4702763 -24714 0 0;3136181 15688 4645211 289445 0 0;3116841 15688 4698809 -24714 0 0;3130712 15688 4643831 289445 0 0;3122310 15688 4700188 -24714 0 0;3134882 15767 4650359 289445 0 0;3118140 15767 4693660 -24714 0 0;3129413 15767 4648980 289445 0 0;3123609 15767 4695040 -24714 0 0;3134232 15800 4652934 289445 0 0;3118790 15800 4691086 -24714 0 0;3128764 15800 4651554 289445 0 0;3124259 15800 4692465 -24714 0 0;3132933 15855 4658082 289445 0 0;3120089 15855 4685937 -24714 0 0;3127465 15855 4656703 289445 0 0;3125558 15855 4687317 -24714 0 0;3132284 15876 4660657 289445 0 0;3120738 15876 4683363 -24714 0 0;3126815 15876 4659277 289445 0 0;3126207 15876 4684742 -24714 0 0;3130985 15906 4665805 289445 0 0;3122037 15906 4678214 -24714 0 0;3125516 15906 4664426 289445 0 0;3127506 15906 4679594 -24714 0 0;3130335 15915 4668380 289445 0 0;3122687 15915 4675640 -24714 0 0;3124867 15915 4667000 289445 0 0;3128156 15915 4677019 -24714 0 0;3143641 14917 4615643 -24714 0 0;3109382 14917 4728377 289445 0 0;3138172 14917 4614263 -24714 0 0;3114850 14917 4729756 289445 0 0;3144166 14842 4613563 -24714 0 0;3108857 14842 4730456 289445 0 0;3138697 14842 4612183 -24714 0 0;3114325 14842 4731836 289445 0 0;3145215 14685 4609403 -24714 0 0;3107807 14685 4734616 289445 0 0;3139746 14685 4608024 -24714 0 0;3113276 14685 4735996 289445 0 0;3145740 14603 4607323 -24714 0 0;3107283 14603 4736696 289445 0 0;3140271 14603 4605944 -24714 0 0;3112751 14603 4738076 289445 0 0;3146789 14430 4603164 -24714 0 0;3106233 14430 4740856 289445 0 0;3141321 14430 4601784 -24714 0 0;3111702 14430 4742235 289445 0 0;3147314 14339 4601084 -24714 0 0;3105708 14339 4742935 289445 0 0;3141845 14339 4599704 -24714 0 0;3111177 14339 4744315 289445 0 0;3147839 14246 4599004 -24714 0 0;3105184 14246 4745015 289445 0 0;3142370 14246 4597624 -24714 0 0;3110652 14246 4746395 289445 0 0;3148888 14052 4594844 -24714 0 0;3104134 14052 4749175 289445 0 0;3143420 14052 4593465 -24714 0 0;3109603 14052 4750555 289445 0 0;3149413 13951 4592765 -24714 0 0;3103609 13951 4751255 289445 0 0;3143944 13951 4591385 -24714 0 0;3109078 13951 4752634 289445 0 0;3150462 13740 4588605 -24714 0 0;3102560 13740 4755414 289445 0 0;3144994 13740 4587225 -24714 0 0;3108029 13740 4756794 289445 0 0;3150987 13631 4586525 -24714 0 0;3102035 13631 4757494 289445 0 0;3145519 13631 4585145 -24714 0 0;3107504 13631 4758874 289445 0 0;3151512 13519 4584445 -24714 0 0;3101510 13519 4759574 289445 0 0;3146043 13519 4583066 -24714 0 0;3106979 13519 4760954 289445 0 0;3152561 13287 4580286 -24714 0 0;3100461 13287 4763734 289445 0 0;3147093 13287 4578906 -24714 0 0;3105930 13287 4765113 289445 0 0;3153086 13168 4578206 -24714 0 0;3099936 13168 4765813 289445 0 0;3147617 13168 4576826 -24714 0 0;3105405 13168 4767193 289445 0 0
foot_main:3133549 20454 4644117 289445 0 0;3119474 20454 4699903 -24714 0 0
foot_side:3145642 19178 4596183 289445 0 0;3107380 19178 4747836 -24714 0 0
rest_main:3134627 28573 4639843 289445 0 0;3118395 28573 4704177 -24714 0 0
rest_side:3144582 27712 4600384 289445 0 0;3108441 27712 4743635 -24714 0 0
tower_0:3140162 17387 4617905 289445 0 0;3112861 17387 4726114 289445 0 0
inner_0:3140162 17387 4617905 289445 0 0;3112861 17387 4726114 289445 0 0
tower_1:3140162 23087 4617905 289445 0 0;3112861 23087 4726114 289445 0 0
inner_1:3140162 23087 4617905 289445 0 0;3112861 23087 4726114 289445 0 0
tower_2:3140162 28487 4617905 289445 0 0;3112861 28487 4726114 289445 0 0
inner_2:3140162 28487 4617905 289445 0 0;3112861 28487 4726114 289445 0 0
tower_3:3140162 33887 4617905 289445 0 0;3112861 33887 4726114 289445 0 0
inner_3:3140162 33887 4617905 289445 0 0;3112861 33887 4726114 289445 0 0
tower_4:3140162 38086 4617905 289445 0 0;3112861 38086 4726114 289445 0 0
inner_4:3140162 37832 4617905 289445 0 0;3112861 37832 4726114 289445 0 0
towerlamps:3140162 31482 4617905 289445 0 0;3112861 31482 4726114 289445 0 0
reflect35:3152928 13464 4578120 289445 5646 0;3150363 13436 4577472 289445 5646 0;3147797 13464 4576825 289445 5646 0;3150066 14086 4589464 289445 4970 0;3147501 14057 4588817 289445 4970 0;3144935 14086 4588169 289445 4970 0;3147204 14628 4600809 289445 4293 0;3144638 14600 4600161 289445 4293 0;3142073 14628 4599514 289445 4293 0;3144342 15091 4612153 289445 3616 0;3141776 15063 4611506 289445 3616 0;3139211 15091 4610858 289445 3616 0;3141480 15475 4623497 289445 2938 0;3138914 15446 4622850 289445 2938 0;3136348 15475 4622203 289445 2938 0;3138617 15779 4634842 289445 2260 0;3136052 15750 4634195 289445 2260 0;3133486 15779 4633547 289445 2260 0;3135755 16004 4646186 289445 1582 0;3133190 15975 4645539 289445 1582 0;3130624 16004 4644892 289445 1582 0;3132893 16149 4657531 289445 904 0;3130327 16121 4656884 289445 904 0;3127762 16149 4656236 289445 904 0;3130031 16215 4668875 289445 226 0;3127465 16187 4668228 289445 226 0;3124900 16215 4667581 289445 226 0;3127169 16202 4680220 289445 -452 0;3124603 16174 4679573 289445 -452 0;3122037 16202 4678925 289445 -452 0;3124306 16109 4691564 289445 -1130 0;3121741 16081 4690917 289445 -1130 0;3119175 16109 4690270 289445 -1130 0;3121444 15937 4702909 289445 -1808 0;3118879 15909 4702262 289445 -1808 0;3116313 15937 4701614 289445 -1808 0;3118582 15686 4714253 289445 -2486 0;3116016 15658 4713606 289445 -2486 0;3113451 15686 4712959 289445 -2486 0;3115720 15356 4725598 289445 -3164 0;3113154 15327 4724951 289445 -3164 0;3110589 15356 4724303 289445 -3164 0;3112858 14946 4736942 289445 -3842 0;3110292 14917 4736295 289445 -3842 0;3107726 14946 4735648 289445 -3842 0;3109995 14456 4748287 289445 -4519 0;3107430 14428 4747640 289445 -4519 0;3104864 14456 4746992 289445 -4519 0;3107133 13887 4759631 289445 -5195 0;3104568 13859 4758984 289445 -5195 0;3102002 13887 4758337 289445 -5195 0
]]
local function bridge() return workspace.Yangon1to1.Landmarks:FindFirstChild("DalaBridge29") end
local function skin(p) return p:FindFirstChildOfClass("SurfaceAppearance") end
local function nums(s) local t = {} for v in string.gmatch(s, "%-?%d+%.?%d*") do table.insert(t, tonumber(v)) end return t end
local function url(id) return Content.fromUri("rbxassetid://" .. id) end
local function setFor(name) for _, s in SETS do if string.match(name, s[1]) then return s end end return nil end
local function missing(I)
	local o = {}
	for k in IDS do if type(I[k]) ~= "number" or I[k] == 0 then table.insert(o, k) end end
	table.sort(o)
	return o
end
local function info()
	local t, n = {}, 0
	for name, tris, x, y, z in string.gmatch(PIECES, "([%w_]+) (%d+) (%d+) (%d+) (%d+)") do t[name] = { tris = tonumber(tris), size = Vector3.new(x / 1000, y / 1000, z / 1000) } n = n + 1 end
	return t, n
end
function M.look()
	local b = bridge()
	if not b then return "no DalaBridge29" end
	local go, set = {}, 0
	for _, p in b:GetDescendants() do
		if not p:IsA("BasePart") then continue end
		if OUT[p.Name] then go[p.Name] = (go[p.Name] or 0) + 1 end
		if setFor(p.Name) and skin(p) then set += 1 end
	end
	local t = {}
	for k, n in go do table.insert(t, k .. " " .. n) end
	table.sort(t)
	return "would go to the store (expected TopWindow 4, fan_main 2, fan_side 2, footlight 80, pylon_in 2, pylon_up 2): " .. table.concat(t, ", ") .. " | new numbers on " .. set .. " surfaces | ids missing: " .. table.concat(missing(IDS), " ") .. " | " .. M.check()
end
function M.check()
	local b = bridge()
	if not b then return "no DalaBridge29" end
	local f = b:FindFirstChild(FOLDER)
	local st = SS:FindFirstChild(STORE)
	if not f then return "Night35 is not in" .. (st and "; BUT the store is there: M.undo()" or "") .. "; Night31: " .. (b:FindFirstChild("Night31") and "in" or "not in") end
	local n, glow, halo, bad = 0, 0, 0, {}
	for _, p in f:GetDescendants() do
		if p:IsA("BasePart") then
			n += 1
			if p:GetAttribute("Glow") then
				glow += 1
				if not skin(p) or not p:HasTag("FacadeNight") then table.insert(bad, p.Name) end
			end
		elseif p:IsA("BillboardGui") then halo += 1 end
	end
	for _, p in b:GetDescendants() do if OUT[p.Name] then table.insert(bad, "old " .. p.Name) end end
	return string.format("Night35: %d parts (193), %d glowing surfaces (140), %d lamp sprites (112), wrong: %s, old pieces kept: %s", n, glow, halo, #bad == 0 and "none" or table.concat(bad, ", "):sub(1, 300), st and "yes" or "no")
end
local function surface(p, I, k)
	local a = Instance.new("SurfaceAppearance")
	local name = string.sub(p.Name, 5)
	local glow, tint, mask, col, nrm, rou
	local band = tonumber(string.match(name, "_(%d)$"))
	if string.match(name, "^foot") then glow, tint, mask, col, nrm, rou = 1.2 * k, ORANGE, I.cable_m, I.cable_c, I.cable_n, I.cable_r
	elseif string.match(name, "^rest") then glow, tint, mask, col = 0.015, GREY, FLOOD, CABLE
	elseif band then glow, tint, mask, col, nrm, rou = (string.match(name, "^inner") and 1.35 or 0.65) * FALL ^ band * k, WARM, I.tower_m, CONCRETE, I.concrete_n, I.concrete_r
	else glow, tint, mask, col = 12, rgb(255, 244, 232), I.flood_m, I.flood_c end
	a.ColorMapContent = url(col)
	a.AlphaMode = Enum.AlphaMode.Opaque -- Overlay lost these pictures: the bare part colour showed
	-- no bump and shine pictures here: with them the glow is not drawn (seen 2 Jan 2027)
	a.EmissiveMaskContent, a.EmissiveTint, a.EmissiveStrength = url(mask), tint, 0
	a.Parent = p
	p:SetAttribute("Glow", glow)
	CS:AddTag(p, "FacadeNight")
end
local function sprite(p)
	-- a point of light far off, the size DalaNight31 gave the old cable lamps
	local g, i = Instance.new("BillboardGui"), Instance.new("ImageLabel")
	g.Name, g.Size, g.LightInfluence, g.Brightness, g.MaxDistance, g.Enabled = "Foot35", UDim2.new(1.1, 4, 1.1, 4), 0, 1.6, 420, false
	i.BackgroundTransparency, i.Size, i.Image, i.ImageColor3, i.Parent = 1, UDim2.fromScale(1, 1), HALO, rgb(255, 244, 232), g
	g.Adornee, g.Parent = p, p
	CS:AddTag(g, "LampHalo")
end
-- (2 Jan 2027, beside the owner's photo) pale cables under white lamps burnt out to cream: each has a night colour that WorldFx
-- puts on after dark (attributes NightColor, DayColor); a warm light only at the foot, a dim brown tower. Runs after go()
local NIGHT = {
	{ "^d35_foot", { 0.38, 0.34, 0.28 }, 2.15, { 1, 0.68, 0.4 } }, { "^d35_rest", { 0.3, 0.29, 0.27 } }, { "^socket$", { 0.5, 0.46, 0.4 } },
	{ "^d35_tower_", { 0.6, 0.53, 0.45 }, 0.9, { 1, 0.7, 0.46 } }, { "^d35_inner_", { 0.6, 0.53, 0.45 }, 1, { 1, 0.7, 0.46 } },
	{ "^B_", { 0.72, 0.71, 0.68 } }, { "^kerb$", { 0.72, 0.71, 0.68 } }, { "^G_", { 0.72, 0.71, 0.68 } },
}
function M.night()
	local n = 0
	for _, p in bridge():GetDescendants() do
		local a = p:IsA("BasePart") and skin(p)
		for _, v in a and NIGHT or {} do
			if not string.match(p.Name, v[1]) then continue end
			n += 1
			p:SetAttribute("DayColor", p:GetAttribute("DayColor") or a.Color)
			p:SetAttribute("NightColor", Color3.new(unpack(v[2])))
			local band = tonumber(string.match(p.Name, "^d35_.+_(%d)$"))
			p:SetAttribute("Glow", v[3] and v[3] * (band and FALL ^ band or 1) or p:GetAttribute("Glow") or 0)
			if v[4] then a.EmissiveTint = Color3.new(unpack(v[4])) end
			CS:AddTag(p, "FacadeNight")
		end
	end
	return n .. " surfaces have a night colour"
end
function M.go(ids, k)
	k = k or 1
	local b = bridge()
	if not b then return "nothing changed: DalaBridge29 is not in" end
	if not b:FindFirstChild("Night31") then return "nothing changed: run DalaNight31 N.go() first" end
	local I = table.clone(IDS)
	for a, v in ids or {} do I[a] = v end
	local miss = missing(I)
	if #miss > 0 then return "nothing changed: ids missing: " .. table.concat(miss, " ") end
	-- 1. load and check everything before anything is touched
	local ok, pack = pcall(function() return IS:LoadAsset(I.model) end)
	if not ok then return "nothing changed: the model does not load: " .. tostring(pack) end
	local want, kinds = info()
	local have, n = {}, 0
	for _, p in pack:GetDescendants() do
		if p:IsA("MeshPart") then
			local name = string.match(p.Name, "^d35_(.+)$")
			local w = name and want[name]
			if w and (p.Size - w.size).Magnitude < 0.06 * math.max(1, w.size.Magnitude / 60) then have[name] = p
				n += 1
			end
		end
	end
	if n ~= kinds then
		pack:Destroy()
		return "nothing changed: only " .. n .. " of " .. kinds .. " meshes have the right name and size"
	end
	-- the upload turns a mesh half round, the file is stored turned back. rest_main has most corners near the tower, at +z
	local okT, lean = pcall(function()
		local em = game:GetService("AssetService"):CreateEditableMeshAsync(have.rest_main.MeshContent)
		local sum, c = 0, 0
		for _, v in em:GetVertices() do 
			sum += em:GetPosition(v).Z
			c += 1
		end
		em:Destroy()
		return sum / c
	end)
	if not okT then
		pack:Destroy()
		return "nothing changed: could not read which way the upload turned the meshes: " .. tostring(lean)
	end
	local flip = CFrame.Angles(0, lean > 0 and 0 or math.pi, 0)
	if b:FindFirstChild(FOLDER) or SS:FindFirstChild(STORE) then M.undo() end
	-- 2. old pieces into the store, new numbers on what stays
	local st = Instance.new("Folder")
	st.Name = STORE
	st.Parent = SS
	local gone, set = 0, 0
	for _, p in b:GetDescendants() do
		if not p:IsA("BasePart") then continue end
		if OUT[p.Name] then
			p:SetAttribute("Home35", p.Parent.Name)
			p.Parent = st
			gone += 1
			continue
		end
		local s, a = setFor(p.Name), skin(p)
		if s and a then
			p:SetAttribute("Glow35", p:GetAttribute("Glow") or -1)
			p:SetAttribute("Tint35", a.EmissiveTint)
			p:SetAttribute("Color35", a.Color)
			p:SetAttribute("Glow", s[2])
			if s[3] then a.EmissiveTint = s[3] end
			if s[4] then a.Color = s[4] end
			a.EmissiveStrength = 0
			set += 1
		end
	end
	-- 3. new pieces
	local f, far = Instance.new("Folder"), Instance.new("Model")
	f.Name, far.Name, far.ModelStreamingMode = FOLDER, "Far35", Enum.ModelStreamingMode.Persistent
	far.Parent = f
	local made, tris = 0, 0
	for name, list in string.gmatch(PLACES, "([%w_]+):([^\n]+)") do
		local base = have[name]:Clone()
		base:ClearAllChildren()
		local lamp = name == "towerlamps" or name == "reflect35"
		base.Name, base.Size, base.Anchored, base.TextureID = "d35_" .. name, want[name].size, true, ""
		base.CanCollide, base.CanTouch, base.CanQuery, base.CastShadow = false, false, false, string.match(name, "^tower_") ~= nil
		base.CollisionFidelity = Enum.CollisionFidelity.Box
		base.RenderFidelity = (name == "flood35" or name == "reflect35") and Enum.RenderFidelity.Automatic or Enum.RenderFidelity.Precise
		base.Color, base.Material = rgb(255, 255, 255), lamp and Mat.SmoothPlastic or Mat.Concrete
		if lamp then
			base.Color = name == "reflect35" and rgb(206, 150, 40) or rgb(206, 202, 192)
			base:SetAttribute("NightColor", name == "reflect35" and rgb(240, 186, 40) or rgb(214, 172, 138))
		end
		for s in string.gmatch(list, "[^;]+") do
			local v = nums(s)
			local p = base:Clone()
			p.CFrame = CFrame.new(v[1] / 100, v[2] / 100, v[3] / 100) * CFrame.fromEulerAnglesYXZ(v[5] / 1e5, v[4] / 1e5, v[6] / 1e5) * flip
			if not lamp then surface(p, I, k) end
			if name == "flood35" then sprite(p) end
			p.Parent = (name == "flood35" or name == "reflect35") and f or far
			if lamp then CS:AddTag(p, "LampGlow") end
			made += 1
			tris += want[name].tris
		end
		base:Destroy()
	end
	f.Parent = b
	pack:Destroy()
	-- 4. DalaNight31's light between the tower legs: as bright on the road, but warm, so the legs do not turn white
	for _, l in b.Night31:GetDescendants() do
		if l:IsA("PointLight") then
			l:SetAttribute("Color35", l.Color)
			l.Color = rgb(255, 222, 200)
		end
	end
	return string.format("OK %d old parts stored, %d surfaces with new numbers, %d new parts, %d triangles, strength %.2f. %s", gone, set, made, tris, k, M.check())
end
function M.undo()
	local b = bridge()
	if not b then return "no DalaBridge29" end
	local f = b:FindFirstChild(FOLDER)
	if f then f:Destroy() end
	local back, set = 0, 0
	for _, p in b:GetDescendants() do
		local was = p:GetAttribute("Glow35")
		local a = was and skin(p)
		if a then
			a.EmissiveTint, a.Color, a.EmissiveStrength = p:GetAttribute("Tint35"), p:GetAttribute("Color35"), 0
			p:SetAttribute("Glow", was >= 0 and was or nil)
			for _, n in { "Glow35", "Tint35", "Color35" } do p:SetAttribute(n, nil) end
			set += 1
		elseif p:IsA("PointLight") and p:GetAttribute("Color35") then
			p.Color = p:GetAttribute("Color35")
			p:SetAttribute("Color35", nil)
		end
	end
	local st = SS:FindFirstChild(STORE)
	for _, p in st and st:GetChildren() or {} do
		local home = b:FindFirstChild(p:GetAttribute("Home35") or "", true) or b
		p:SetAttribute("Home35", nil)
		p.Parent = home
		back += 1
	end
	if st then st:Destroy() end
	return string.format("%d old parts back, %d surfaces back", back, set)
end
function M.done()
	local st = SS:FindFirstChild(STORE)
	if not st then return "nothing stored" end
	local n = #st:GetChildren()
	st:Destroy()
	return n .. " old parts gone for good"
end
return M
