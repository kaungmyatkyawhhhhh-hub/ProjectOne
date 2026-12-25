-- { script path, { { old text (must be there exactly once), new text }, ... } }   base v4935 + bodies' edits of 26 Dec (they do not overlap; tested on both)
-- The idea: for the main code a new skin is "no old skin", so clothes, long pants and sizes stay as they are; the surface goes on last.
return {
	{ "StarterPlayer.StarterPlayerScripts.StageBodyClient", {
		{ "local SkinReady = require(Shared:WaitForChild(\"SkinReady\")) :: any", "local BodySkin = require(Shared:WaitForChild(\"VFX\"):WaitForChild(\"BodySkin\")) :: any -- (vfx-lead) rock, ice, stone on arms, hands and feet; clothes stay on\nlocal SkinReady = require(Shared:WaitForChild(\"SkinReady\")) :: any" },
		{ "	st.skin = SkinReady.Show((typeof(player) == \"Instance\" and player:GetAttribute(\"Alter\")) or character:GetAttribute(\"Alter\"), st.skin) -- (24 Dec)\n",
		  "	st.shows = SkinReady.Show((typeof(player) == \"Instance\" and player:GetAttribute(\"Alter\")) or character:GetAttribute(\"Alter\"), st.shows) -- (24 Dec)\n	st.bodySkin = BodySkin.For(st.shows)\n	st.skin = if st.bodySkin then nil else st.shows\n" },
		{ " .. tostring(st.skin) -- (skin on/off: template vs bare mesh)", " .. tostring(st.shows) .. (if st.bodySkin then \"|new\" else \"\") -- (skin on/off: template vs bare mesh)" },
		{ "		if bareSet and bareSet:FindFirstChild(name) then src = bareSet[name] end\n",
		  "		if bareSet and bareSet:FindFirstChild(name) then src = bareSet[name] end\n		local sized = src -- (a new skin's stock shape keeps the size this stage gives the part)\n		st.covered, st.stageOf = st.covered or {}, st.stageOf or {}\n		st.covered[name], st.stageOf[name] = covered0 and true or false, tonumber(string.match(own.rig.Name, \"%d+\")) or 0\n		if st.bodySkin then src = BodySkin.Mesh(name, st.stageOf[name], st.covered[name]) or src end\n" },
		{ "			part.Size = src.Size * k * ", "			part.Size = (sized or src).Size * k * " },
		{ "		if part and worn[part] ~= nil and (worn[part] == src or worn[part] == bare) and st.meshIdOf and (part :: MeshPart).MeshId == st.meshIdOf[part] then continue end\n",
		  "		local shape = if st.bodySkin then BodySkin.Mesh(name, tonumber(string.match(own.rig.Name, \"%d+\")) or 0, false) else nil\n		if part and worn[part] ~= nil and (worn[part] == src or worn[part] == bare or worn[part] == shape) and st.meshIdOf and (part :: MeshPart).MeshId == st.meshIdOf[part] then continue end\n		if shape then table.insert(list, shape) end\n" },
		{ "	shortsUp(character) -- (22 Dec) the new meshes' skin colour never shows on the hips / thighs, not even for one pass\n",
		  "	shortsUp(character) -- (22 Dec) the new meshes' skin colour never shows on the hips / thighs, not even for one pass\n	if st.bodySkin and st.stageOf then BodySkin.DressAll(st.bodySkin, character, PARTS, st.stageOf, st.covered) end\n" },
	} },
	{ "StarterPlayer.StarterPlayerScripts.AlterSkinClient", { -- (it puts the OLD skin on other players every 2 s: a new one counts as none here)
		{ "	local alter = other:GetAttribute(\"Alter\")\n", "	local alter = other:GetAttribute(\"Alter\")\n	if (require(ReplicatedStorage.Shared:WaitForChild(\"VFX\"):WaitForChild(\"BodySkin\")) :: any).For(alter) then alter = nil end -- (StageBodyClient dresses the whole body)\n" },
	} },
	{ "ReplicatedStorage.Shared.DarkOutfit", {
		{ "		if not (p and p:IsA(\"BasePart\")) then continue end\n		local colour =", "		if not (p and p:IsA(\"BasePart\")) or p:FindFirstChild(\"BodySkin\") then continue end -- (a skin's rock, ice or stone foot under the pants)\n		local colour =" },
	} },
	{ "ReplicatedStorage.Shared.SkinReady", {
		{ "local function skins(name: string): { Instance }\n", "local function skins(name: string): { Instance }\n	local new = (require(script.Parent:WaitForChild(\"VFX\"):WaitForChild(\"BodySkin\")) :: any).For(name)\n	if new then return new:GetChildren() end -- (arms, forearms, hands + feet: each with its own Pictures)\n" },
	} },
}
