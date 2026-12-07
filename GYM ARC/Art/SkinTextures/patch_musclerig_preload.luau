-- patch_musclerig_preload.luau (7 Dec 2026, skin-textures): run in EDIT. MuscleRig.setSkin keeps the skin a part wears
-- until the NEW skin's maps have loaded (ContentProvider:PreloadAsync on the config ids, max 8 s), so nobody sees the
-- plain smooth placeholder when a skin is equipped or the stage changes. The first skin on a fresh body goes on at once
-- (nothing to keep). Undo: the attribute-free original is in the vault (patch prints "already" if run twice).
local SES = game:GetService("ScriptEditorService")
local mod = game.ReplicatedStorage.Shared.MuscleRig
local src = SES:GetEditorSource(mod)
if string.find(src, "whenSkinReady", 1, true) then return "already patched" end

local HELPERS = [==[
-- (7 Dec 2026, skin-textures) a skin's maps load BEFORE it goes on: until then the part keeps the skin it wears. The
-- owner judged a Frost Titan frame whose maps hadn't loaded yet (a plain smooth body). Ids come from the configs (a
-- game script can't read a SurfaceAppearance's maps). Max 8 s, then it goes on anyway.
local ContentProvider = game:GetService("ContentProvider")
local skinReady, skinLoading = {}, {}
local function skinImages(index: number | string): { string }
	local list = {}
	local function add(set)
		if type(set) ~= "table" then return end
		for _, k in ipairs({ "color", "normal", "roughness", "metalness" }) do
			if type(set[k]) == "string" and set[k] ~= "" then table.insert(list, set[k]) end
		end
	end
	if type(index) == "number" then add(SkinStages.List[index]) return list end
	local torso = string.sub(index, -2) == "_T"
	local key = string.gsub(string.gsub(index, "_T$", ""), "^Alter_", "")
	local entry = Alters.ById[key] or (Alters.VariantById and Alters.VariantById[key])
	local tex = entry and entry.textures
	if tex then add(if torso and tex.torso then tex.torso else tex) end
	return list
end
local function whenSkinReady(index: number | string, fn: () -> ()): boolean -- true = ready now
	if skinReady[index] or not RunService:IsClient() then return true end
	local waiting = skinLoading[index]
	if waiting then table.insert(waiting, fn) return false end
	skinLoading[index] = { fn }
	task.spawn(function()
		local labels = {}
		for _, id in ipairs(skinImages(index)) do
			local label = Instance.new("ImageLabel"); label.Image = id; table.insert(labels, label)
		end
		local finished = false
		task.spawn(function() pcall(function() ContentProvider:PreloadAsync(labels) end) finished = true end)
		local t0 = os.clock()
		while not finished and os.clock() - t0 < 8 do task.wait(0.1) end
		skinReady[index] = true
		local list = skinLoading[index]; skinLoading[index] = nil
		for _, f in ipairs(list or {}) do task.spawn(f) end
	end)
	return false
end
]==]

local OLD = [==[	local template = stageTemplate(index)
	if not template then return end
	local sa = template:Clone()
	sa.Name = "SkinStage"]==]
local NEW = [==[	local template = stageTemplate(index)
	if not template then return end
	-- (7 Dec) keep the current skin until this one's maps are in (no smooth placeholder frame)
	if current and not whenSkinReady(index, function()
		if part.Parent and part:GetAttribute("WantSkin") == tostring(index) then setSkin(part, index, color) end
	end) then
		part:SetAttribute("WantSkin", tostring(index))
		return
	end
	if part:GetAttribute("WantSkin") ~= nil then part:SetAttribute("WantSkin", nil) end
	local sa = template:Clone()
	sa.Name = "SkinStage"]==]

local a = string.find(src, OLD, 1, true)
assert(a, "setSkin body not found")
assert(not string.find(src, OLD, a + 1, true), "setSkin body found twice")
src = string.sub(src, 1, a - 1) .. NEW .. string.sub(src, a + #OLD)
local anchor = "local function isTorsoPiece(part: BasePart): boolean"
local b = assert(string.find(src, anchor, 1, true), "anchor not found")
-- put the helpers before the comment block above isTorsoPiece (start of its "-- (6 Nov)" line)
local c = string.find(src, "-- (6 Nov) the torso / waist pieces", 1, true) or b
src = string.sub(src, 1, c - 1) .. HELPERS .. string.sub(src, c)
SES:UpdateSourceAsync(mod, function() return src end)
return "MuscleRig patched"
