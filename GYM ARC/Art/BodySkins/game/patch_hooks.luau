-- Edits that connect BodySkin to the live scripts. Returns { script name -> list of {find, replace} }. Every find must match exactly once
-- (checked before anything is written). Limbs may still change StageBodyClient: run test_patch.luau on the LIVE source first.
return {
	StageBodyClient = {
		{ "local MuscleRig = require(Shared.MuscleRig)\n", "local MuscleRig = require(Shared.MuscleRig)\nlocal BodySkin = require(Shared.VFX.BodySkin) -- (vfx-lead) behind Config.Body.BodySkins\n" },
		{ "	local skinned = type(worn) == \"string\" and worn ~= \"\" and SKINS ~= nil and SKINS:FindFirstChild(worn) ~= nil\n",
		  "	local bodySkin = BodySkin.For(worn) -- (new skins: clean-layout meshes, clothes stay on)\n	local skinned = not bodySkin and type(worn) == \"string\" and worn ~= \"\" and SKINS ~= nil and SKINS:FindFirstChild(worn) ~= nil\n	st.covered, st.stageOf = {}, {}\n" },
		{ "		if bareSet and bareSet:FindFirstChild(name) then src = bareSet[name] end\n",
		  "		if bareSet and bareSet:FindFirstChild(name) then src = bareSet[name] end\n		local sized = src -- (a skin's stock shape keeps the size this stage gives the part)\n		st.covered[name], st.stageOf[name] = covered0 and true or false, tonumber(string.match(own.rig.Name, \"%d+\")) or 0\n		if bodySkin then src = BodySkin.Mesh(name, st.stageOf[name], st.covered[name]) or src end\n" },
		{ "			part.Size = src.Size * k * Vector3.new(", "			part.Size = sized.Size * k * Vector3.new(" },
		{ "	local info = rigInfo(st.gs)\n	for _, name in ipairs(PARTS) do\n		local piece = st.character:FindFirstChild(name)\n",
		  "	local bodySkin = BodySkin.For(worn)\n	if bodySkin then\n		for _, name in ipairs(PARTS) do\n			local piece = st.character:FindFirstChild(name)\n			if piece and piece:IsA(\"BasePart\") and st.stageOf and st.stageOf[name] then BodySkin.Dress(bodySkin, piece, st.stageOf[name], st.covered[name]) end\n		end\n		st.tinted = nil\n		return\n	end\n	local info = rigInfo(st.gs)\n	for _, name in ipairs(PARTS) do\n		local piece = st.character:FindFirstChild(name)\n" },
	},
	AlterSkinClient = { -- (it re-adds the old skin to other players every 2 s)
		{ "local player = Players.LocalPlayer\n", "local player = Players.LocalPlayer\nlocal BodySkin = require(ReplicatedStorage.Shared:WaitForChild(\"VFX\"):WaitForChild(\"BodySkin\"))\n" },
		{ "	local alter = other:GetAttribute(\"Alter\")\n", "	local alter = other:GetAttribute(\"Alter\")\n	if BodySkin.For(alter) then return end -- (StageBodyClient dresses the whole body)\n" },
	},
}
