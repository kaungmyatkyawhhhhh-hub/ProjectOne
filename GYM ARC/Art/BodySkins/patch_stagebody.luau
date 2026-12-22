-- run in EDIT on my turn. GlowSkin module must be in ReplicatedStorage.Shared.VFX first. Every find must match exactly once.
-- UNDO = the *_before.luau files next to this one (written to the vault before running).
local SES = game:GetService("ScriptEditorService")
local SP, C = game.StarterPlayer.StarterPlayerScripts, game.ReplicatedStorage.Shared.Config
local function edit(s, pairs_)
	local src = s.Source
	for _, p in ipairs(pairs_) do
		local a, b = string.find(src, p[1], 1, true)
		assert(a, s.Name .. " not found: " .. p[1]:sub(1, 60))
		assert(not string.find(src, p[1], b + 1, true), s.Name .. " not unique: " .. p[1]:sub(1, 60))
		src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
	end
	return function() SES:UpdateSourceAsync(s, function() return src end) end
end
local run = {
	edit(C.Body, { { "Body.StageRigs = true", "Body.StageRigs = true\nBody.GlowSkins = false -- (23 Dec, vfx-lead) true = Inferno / Frostbite / Black Marble as glowing materials (Shared.VFX.GlowSkin), clothes stay on" } }),
	edit(SP.StageBodyClient, {
		{ "local MuscleRig = require(Shared.MuscleRig)\n", "local MuscleRig = require(Shared.MuscleRig)\nlocal GlowSkin = require(Shared.VFX.GlowSkin) -- (23 Dec, vfx-lead) behind Config.Body.GlowSkins\n" },
		{ "	local wasWorn = st.skinKey\n	st.skinKey = worn\n", "	local wasWorn = st.skinKey\n	st.skinKey = worn\n	local glow = GlowSkin.For(worn)\n	if glow then GlowSkin.Dress(st.character, glow) st.tinted = nil return end\n	GlowSkin.Undress(st.character) -- (does nothing on a body that never wore one)\n" },
		{ "		local alter = (owner and owner:GetAttribute(\"Alter\")) or character:GetAttribute(\"Alter\")\n", "		local alter = (owner and owner:GetAttribute(\"Alter\")) or character:GetAttribute(\"Alter\")\n		if GlowSkin.For(alter) then alter = nil end -- (a glow skin keeps the shorts)\n" },
	}),
	edit(SP.AlterSkinClient, {
		{ "local player = Players.LocalPlayer\n", "local player = Players.LocalPlayer\nlocal GlowSkin = require(ReplicatedStorage.Shared:WaitForChild(\"VFX\"):WaitForChild(\"GlowSkin\")) -- (23 Dec, vfx-lead)\n" },
		{ "	local alter = other:GetAttribute(\"Alter\")\n", "	local alter = other:GetAttribute(\"Alter\")\n	if GlowSkin.For(alter) then return end -- (StageBodyClient dresses the whole body)\n" },
	}),
}
for _, go in ipairs(run) do go() end -- (only after every edit matched)
return "patched"
