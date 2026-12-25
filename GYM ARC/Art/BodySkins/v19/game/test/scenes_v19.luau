-- sizes 1 and up get hands and feet of their own here (the live set has them), so wearing a skin must swap them to stock, and taking it off must swap back
for _, g in RS.BodyStagesR15:GetChildren() do if g.Name ~= "GS0" then for _, d in g:GetDescendants() do
	if d:IsA("MeshPart") and (string.find(d.Name, "Hand", 1, true) or string.find(d.Name, "Foot", 1, true)) then d.MeshId = "rbxassetid://" .. (771000 + #d.Name + (if string.find(d.Name, "Left", 1, true) then 50 else 0)) end end end end
local stageNow = 1

code(src, "StageBodyClient", new("LocalScript", nil, "StageBodyClient"))()
RS.BodyStagesR15:SetAttribute("NewBodies", true) wait(4)
local LIMB = { "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm" } local ENDS = { "LeftHand", "RightHand", "LeftFoot", "RightFoot" }
local REST = { "UpperTorso", "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" }
local function sheetOf(p) for _, c in me.Character[p]:GetChildren() do if c:IsA("SurfaceAppearance") then return c.Name .. (if c.Name == "BodySkin" then ":" .. tostring(c:GetAttribute("Skin")) else ""), c end end return "none" end
local function count(p) local n = 0 for _, c in me.Character[p]:GetChildren() do if c:IsA("SurfaceAppearance") then n += 1 end end return n end
local function state(skinName) -- nil = right; else what is wrong
	for _, l in { LIMB, ENDS } do for _, p in l do
		local s = sheetOf(p)
		if skinName and s ~= "BodySkin:" .. skinName then return p .. " wears " .. s end
		if not skinName and string.find(s, "BodySkin", 1, true) then return p .. " still wears " .. s end
		if count(p) > 1 then return p .. " two surfaces" end
	end end
	for _, p in REST do if string.find(sheetOf(p), "BodySkin", 1, true) or string.find(sheetOf(p), "SkinStage", 1, true) then return p .. " wears " .. sheetOf(p) end end
	for _, p in ENDS do local m, stockId = W.key(me.Character[p].MeshId), W.key(RS.BodyStagesR15.GS0[p].MeshId)
		if skinName and m ~= stockId then return p .. " not the stock shape: " .. m end
		local set = RS:FindFirstChild("BodyStagesV19") or RS.BodyStagesR15 -- (bodies' new set, where it is in)
		local ownId = W.key(set["GS" .. stageNow][p].MeshId)
		if not skinName and m ~= ownId then return p .. " not its own shape: " .. m .. " instead of " .. ownId end end
	if not Outfit.Shown(me.Character) then return "the clothes are off" end
	return nil
end
local function sizes() local t = {} for _, p in PARTS do t[p] = me.Character[p].Size end return t end
local function sameSizes(a, b) for p, v in a do if (v - b[p]).Magnitude > 0.01 then return p .. " " .. tostring(v) .. " -> " .. tostring(b[p]) end end return nil end
-- steady: after it is right it stays right in every frame, and nothing is built again and again
local function steady(skinName, seconds) local made, bad, first = {}, 0, nil local t0 = now()
	local n = 0 while now() - t0 < seconds do wait() local w = state(skinName) if w then bad += 1 first = first or w end local _, c = sheetOf("LeftFoot") if c and not made[c] then made[c] = true n += 1 end end
	return bad == 0 and n <= 1, bad .. " wrong frames, " .. n .. " surfaces on the foot" .. (if first then " | " .. first else "") end
for _, stage in { 0, 1, 12, 25 } do
	wear(nil) stageNow = stage grow(stage) wait(8)
	local before = sizes()
	wear("Alter_Inferno") local t0 = now() local torn = nil
	while state("Alter_Inferno") and now() - t0 < 25 do wait() local h, a = sheetOf("LeftHand"), sheetOf("LeftUpperArm") if (string.find(h, "BodySkin", 1, true) == nil) ~= (string.find(a, "BodySkin", 1, true) == nil) then torn = h .. " / " .. a end end
	say(state("Alter_Inferno") == nil, "size " .. stage .. ": Inferno on", string.format("after %.1f s %s", now() - t0, state("Alter_Inferno") or ""))
	say(torn == nil, "size " .. stage .. ": all parts in the same frame", torn)
	local ok, text = steady("Alter_Inferno", 6) say(ok, "size " .. stage .. ": stays on", text)
	local d = sameSizes(before, sizes()) say(d == nil, "size " .. stage .. ": body keeps its size", d)
end
stageNow = 20 grow(20) wait(8) say(state("Alter_Inferno") == nil, "a growth spurt while worn", state("Alter_Inferno"))
wear("Alter_Frostbite") wait(8) say(state("Alter_Frostbite") == nil, "Inferno -> Frostbite", state("Alter_Frostbite"))
wear(nil) wait(8) say(state(nil) == nil, "taken off", state(nil))
wear("Alter_Ruby") wait(12) say(sheetOf("UpperTorso") ~= "none" and not Outfit.Shown(me.Character), "an old skin still works", sheetOf("UpperTorso"))
wear("Alter_Inferno") wait(12) say(state("Alter_Inferno") == nil, "Ruby -> Inferno: clothes back, new skin on", state("Alter_Inferno"))
wear("Alter_Ruby") wait(12) say(string.find(sheetOf("LeftHand"), "BodySkin", 1, true) == nil and not Outfit.Shown(me.Character), "Inferno -> Ruby", sheetOf("LeftHand"))
wear("Alter_Inferno") wait(10) kitSkins.Alter_Inferno:SetAttribute("On", false) wait(14)
say(string.find(sheetOf("LeftHand"), "BodySkin", 1, true) == nil and sheetOf("LeftHand") ~= "none", "switch off while worn: back to the old Inferno", sheetOf("LeftHand"))
kitSkins.Alter_Inferno:SetAttribute("On", true) wait(14) say(state("Alter_Inferno") == nil, "switch on again", state("Alter_Inferno"))
RS.BodyStagesR15:SetAttribute("NewBodies", nil) wait(14) say(string.find(sheetOf("LeftHand"), "BodySkin", 1, true) == nil and sheetOf("LeftHand") ~= "none", "old bodies: the old Inferno", sheetOf("LeftHand"))
RS.BodyStagesR15:SetAttribute("NewBodies", true) wait(14) say(state("Alter_Inferno") == nil, "new bodies again", state("Alter_Inferno"))
for i = 1, 5 do
	local c = body(nil, "me", { head = MY_HEAD, hair = HAIR }) me.Character:Destroy() c.Parent = W.Workspace me.Character = c server() wait(6)
	say(state("Alter_Inferno") == nil, "respawn " .. i, state("Alter_Inferno"))
end
for _, w in warns do print("warn: " .. w) end
say(#warns == 0, "no warnings")
print(if fails == 0 then "ALL PASS" else fails .. " FAILED") process.exit(if fails == 0 then 0 else 1)
