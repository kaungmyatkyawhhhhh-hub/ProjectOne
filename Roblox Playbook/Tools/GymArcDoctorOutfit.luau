--[[ GymArcDoctorOutfit (24 Dec, body-limbs): ReplicatedStorage.Tools.GymArcDoctorOutfit, an add-on of GymArcDoctorClient (group "outfit").
OUTFIT (owner, 24 Dec: "the outfit should be same throughout the game ... always have the dark grey sleeveless shirt and the new pants"):
every player body on this screen, at any stage. The expectation stands here on its own, not read from Shared.DarkOutfit, so a mistake in
that module cannot pass its own check.
  in clothes (no skin, or a skin whose picture is still loading): the game's tank is dark (not white); hips, legs and feet are dark, not skin
  colour, and carry our plain cover ("ShortsFlat").
  in a skin (it is on the chest): its picture is here (else the chest is bare: a skin turns the shirt off), and no plain cover on any leg part.
Not in the default list: with the switch (attribute DarkOutfit) off it must FAIL.
SKINLOAD: TryOn(out, "Alter_Ruby", 8) tries a skin on like the Shop does, on this screen only, and looks at the body in every frame. Take a
skin nobody wore yet in this Play: its picture must still have to load.
SPAWN: Spawn(out, 12), then respawn somebody within that time (server: player:LoadCharacter()). Every new player body on this screen, every
frame: when it can be seen, it has a shirt and pants on or is plain dark; it is hidden for 1.3 s at most; at the end it wears the outfit. ]]
local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")
local M = {}
local TANK = "17424992648"
local LEGS = { "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot" }
local function bright(c: Color3): number return math.max(c.R, c.G, c.B) end
local function near(a: Color3, b: Color3): boolean return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) < 0.12 end
local function onChest(c: Instance): Instance? -- the skin on the chest
	local torso = c:FindFirstChild("UpperTorso")
	for _, x in ipairs(torso and torso:GetChildren() or {}) do
		if x:IsA("SurfaceAppearance") and string.sub(x.Name, 1, 6) == "Alter_" then return x end
	end
	return nil
end
local function here(id: string): boolean return ContentProvider:GetAssetFetchStatus(id) == Enum.AssetFetchStatus.Success end
local function pictureHere(skin: Instance): boolean
	local ok, map = pcall(function() return (skin :: any).ColorMap end) -- (only a check from Studio may read it)
	local id = if ok and type(map) == "string" and map ~= "" then map else "rbxassetid://" .. string.split(tostring(skin:GetAttribute("Pictures") or ""), ",")[1]
	return here(id)
end
local function faults(c: Instance): ({ string }, Instance?)
	local bad, head, skin = {}, c:FindFirstChild("Head") :: any, onChest(c)
	local shirt = c:FindFirstChildOfClass("Shirt")
	if not shirt then table.insert(bad, "no Shirt") end
	if not c:FindFirstChildOfClass("Pants") then table.insert(bad, "no Pants") end
	if skin and not pictureHere(skin) then table.insert(bad, "BARE chest and back: " .. skin.Name .. " is on, its picture is not here") end
	local torso = c:FindFirstChild("UpperTorso") :: any
	if torso and torso.Transparency >= 1 or head and head.Transparency >= 1 then table.insert(bad, "the body is INVISIBLE") end
	for _, x in ipairs(torso and torso:GetChildren() or {}) do
		if x:IsA("SurfaceAppearance") and x ~= skin then table.insert(bad, "BARE chest and back: " .. x.Name .. " turns the shirt off") end
	end
	if shirt and not skin and not here(shirt.ShirtTemplate) then table.insert(bad, "the shirt's picture is not here") end
	if shirt and not skin and string.match(shirt.ShirtTemplate, "(%d+)%s*$") == TANK and bright(shirt.Color3) >= 0.6 then table.insert(bad, "the tank is white") end
	for _, name in ipairs(LEGS) do
		local p = c:FindFirstChild(name)
		if not (p and p:IsA("BasePart")) then table.insert(bad, "no " .. name) continue end
		local plain = p:FindFirstChild("ShortsFlat") ~= nil
		if skin then
			if plain then table.insert(bad, name .. " hides the skin under a plain cover") end
		else
			if bright(p.Color) > 0.3 or near(p.Color, head.Color) then table.insert(bad, name .. " is not dark cloth") end
			if not plain then table.insert(bad, name .. " has no plain cover") end
		end
	end
	return bad, skin
end

function M.Check(out)
	local any = false
	for _, player in ipairs(Players:GetPlayers()) do
		local c = player.Character
		if not (c and c:FindFirstChild("Head")) then continue end
		any = true
		local bad, skin = faults(c)
		local alter = player:GetAttribute("Alter")
		local waits = not skin and type(alter) == "string" and alter ~= ""
		out(if #bad == 0 then "PASS" else "FAIL", "OUTFIT", c:GetFullName(), (if skin then "in " .. skin.Name .. ": " elseif waits then "in clothes, " .. alter .. " is loading: " else "")
			.. (if #bad == 0 then "right clothes" else table.concat(bad, "; ")))
	end
	if not any then out("SKIP", "OUTFIT", "players", "no player body here yet") end
end

function M.TryOn(out, alter: string, seconds: number)
	local me = Players.LocalPlayer
	local before, t0 = me:GetAttribute("Alter"), os.clock()
	local frames, wrong, off, first, last, on, words = 0, 0, 0, nil, nil, nil, nil
	me:SetAttribute("Alter", alter)
	while os.clock() - t0 < seconds do
		task.wait()
		local c = me.Character
		if not (c and c:FindFirstChild("Head")) then continue end
		frames += 1
		local t = os.clock() - t0
		local bad, skin = faults(c)
		if skin and skin.Name == alter .. "_T" then on = on or t elseif on then off += 1 end
		if #bad > 0 then wrong += 1 first, last = first or t, t words = words or table.concat(bad, "; ") end
	end
	me:SetAttribute("Alter", before)
	out(if wrong == 0 and on and off == 0 then "PASS" else "FAIL", "SKINLOAD", alter, string.format("%d frames, skin on after %s%s, %s", frames, if on then string.format("%.2f s", on) else "never", if off > 0 then string.format(" but gone again in %d frames", off) else "",
		if wrong == 0 then "covered in every frame" else string.format("%d wrong frames from %.2f to %.2f s: %s", wrong, first, last, words)))
end
function M.Spawn(out, seconds: number)
	local seen, t0 = {}, os.clock() -- [character] = { t0, bare, unseen, first, last, words }
	local old = {}
	for _, player in ipairs(Players:GetPlayers()) do if player.Character then old[player.Character] = true end end
	while os.clock() - t0 < seconds do
		RunService.PreRender:Wait()
		local co = coroutine.running() task.defer(function() task.spawn(co) end) coroutine.yield() -- (last of all before the frame is drawn)
		for _, player in ipairs(Players:GetPlayers()) do
			local c = player.Character
			if not c or old[c] or not c.Parent then continue end
			local r = seen[c]
			if not r then r = { name = player.Name, t0 = os.clock(), bare = 0, unseen = 0, frames = 0 } seen[c] = r end
			local torso, head = c:FindFirstChild("UpperTorso") :: any, c:FindFirstChild("Head") :: any
			if not (torso and head) then continue end
			r.frames += 1
			local t = os.clock() - r.t0
			if torso.Transparency >= 1 then r.unseen += os.clock() - (r.at or os.clock()) r.at = os.clock() continue end
			r.at = os.clock()
			local shirt, pants = c:FindFirstChildOfClass("Shirt"), c:FindFirstChildOfClass("Pants")
			local why = if not shirt and bright(torso.Color) > 0.3 and not onChest(c) then "chest without a shirt" else nil
			local hips = c:FindFirstChild("LowerTorso") :: any
			if not why and not pants and hips and bright(hips.Color) > 0.3 and not onChest(c) then why = "hips without pants" end
			if why then r.bare += 1 r.first, r.last, r.why = r.first or t, t, r.why or why end
		end
	end
	local any = false
	for c, r in pairs(seen) do
		any = true
		local bad = if c.Parent then faults(c) else {}
		local ok = r.bare == 0 and r.unseen <= 1.3 and #bad == 0
		out(if ok then "PASS" else "FAIL", "SPAWN", r.name, string.format("%d frames, hidden %.2f s, ", r.frames, r.unseen) .. (if r.bare > 0 then string.format("%d BARE frames from %.2f to %.2f s: %s", r.bare, r.first, r.last, r.why) else "never bare")
			.. (if #bad > 0 then "; at the end: " .. table.concat(bad, "; ") else ", right clothes at the end"))
	end
	if not any then out("FAIL", "SPAWN", "players", "nobody spawned in this time") end
end
return M
