-- Edits that connect BodySkin to the live scripts. Returns { script name -> list of {find, replace, other find, other replace} }. Every find must match exactly once
-- (checked before anything is written). Limbs may still change StageBodyClient: run test_patch.luau on the LIVE source first. Use pair 1-2; if its find is not in the source, pair 3-4.
return {
	StageBodyClient = {
		{ "local MuscleRig = require(Shared.MuscleRig)\n", "local MuscleRig = require(Shared.MuscleRig)\nlocal BodySkin = require(Shared.VFX.BodySkin) -- (vfx-lead) behind Config.Body.BodySkins\n" },
		{ "	local skinned = type(worn) == \"string\" and worn ~= \"\" and SKINS ~= nil and SKINS:FindFirstChild(worn) ~= nil\n",
		  "	local bodySkin = BodySkin.For(worn) -- (new skins: clean-layout meshes, clothes stay on)\n	local skinned = not bodySkin and type(worn) == \"string\" and worn ~= \"\" and SKINS ~= nil and SKINS:FindFirstChild(worn) ~= nil\n	st.covered, st.stageOf = {}, {}\n" },
		{ "		if bareSet and bareSet:FindFirstChild(name) then src = bareSet[name] end\n",
		  "		if bareSet and bareSet:FindFirstChild(name) then src = bareSet[name] end\n		local sized = src -- (a skin's stock shape keeps the size this stage gives the part)\n		st.covered[name], st.stageOf[name] = covered0 and true or false, tonumber(string.match(own.rig.Name, \"%d+\")) or 0\n		if bodySkin then src = BodySkin.Mesh(name, st.stageOf[name], st.covered[name]) or src end\n" },
		{ "			part.Size = src.Size * k * ", "			part.Size = sized.Size * k * " },
		{ "	if #need > 0 then pcall(", "	if bodySkin then for _, m in BodySkin.Meshes() do if not preloaded[m] then preloaded[m] = true table.insert(need, m) end end end\n	if #need > 0 then pcall(" ,
		  -- (scripts from 23 Dec on load meshes in stageMeshes instead: second find / replace, used when the first is not there)
		  "		if part and worn[part] ~= nil and (worn[part] == src or worn[part] == bare) and st.meshIdOf and (part :: MeshPart).MeshId == st.meshIdOf[part] then continue end\n", "		local shape = BodySkin.ShapeOf(character, name, tonumber(string.match(own.rig.Name, \"%d+\")) or 0)\n		if part and worn[part] ~= nil and (worn[part] == src or worn[part] == bare or worn[part] == shape) and st.meshIdOf and (part :: MeshPart).MeshId == st.meshIdOf[part] then continue end\n		if shape then table.insert(list, shape) end\n" },
		{ "or not (SKINS and SKINS:FindFirstChild(worn)) then worn = nil end", "or not ((SKINS and SKINS:FindFirstChild(worn)) or BodySkin.For(worn)) then worn = nil end" },
		{ "	local info = rigInfo(st.gs)\n	for _, name in ipairs(PARTS) do\n		local piece = st.character:FindFirstChild(name)\n",
		  "	local bodySkin = BodySkin.For(worn)\n	if bodySkin then\n		for _, name in ipairs(PARTS) do\n			local piece = st.character:FindFirstChild(name)\n			if piece and piece:IsA(\"BasePart\") and st.stageOf and st.stageOf[name] then BodySkin.Dress(bodySkin, piece, st.stageOf[name], st.covered[name]) end\n		end\n		st.tinted = nil\n		return\n	end\n	local info = rigInfo(st.gs)\n	for _, name in ipairs(PARTS) do\n		local piece = st.character:FindFirstChild(name)\n" },
	},
	AlterSkinClient = { -- (it re-adds the old skin to other players every 2 s)
		{ "local player = Players.LocalPlayer\n", "local player = Players.LocalPlayer\nlocal BodySkin = require(ReplicatedStorage.Shared:WaitForChild(\"VFX\"):WaitForChild(\"BodySkin\"))\n" },
		{ "	local alter = other:GetAttribute(\"Alter\")\n", "	local alter = other:GetAttribute(\"Alter\")\n	if BodySkin.For(alter) then return end -- (StageBodyClient dresses the whole body)\n" },
	},
}
