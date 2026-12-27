-- 27 Dec, four owner requests. Run in EDIT with MODE = "check" first (nothing is changed), then "install".
-- 1 "the trainers view from top look like he have no shirt there": the white tank's picture has no cloth on the shoulders and neckline, the
--   trunk under it was skin colour (trainers, Coach Dex, bosses, judges). Now the trunk is the cloth's own colour, as players have since v5127.
-- 2 "stop making trainers move when ur camera move": a resting trainer got a new spot each time the camera moved. Now he keeps his spot.
local MODE = "check"
local SES = game:GetService("ScriptEditorService")
local P = game.StarterPlayer.StarterPlayerScripts
local edits = {
	{ game.ReplicatedStorage.Shared.DarkOutfit, "\nreturn DarkOutfit\n", [[

-- (27 Dec, owner: "the trainers view from top look like he have no shirt there") client, for everyone who wears the game's tank without the long
-- pants (trainers, Coach Dex, bosses, judges): the trunk under it takes the cloth's colour, so its bare places are cloth and not skin.
-- .917 = how bright the tank's picture is (measured, see Trunk). Attribute TopOff = true on this module: as before.
function DarkOutfit.Tank(character: Instance)
	if DarkOutfit.Has(character) or script:GetAttribute("TopOff") then return end
	local trunk, tank = character:FindFirstChild("UpperTorso"), character:FindFirstChildOfClass("Shirt")
	if not (trunk and trunk:IsA("BasePart") and tank) or trunk:FindFirstChildOfClass("SurfaceAppearance") or DarkOutfit.Tinted[trunk] then return end
	if not string.find(tank.ShirtTemplate, "17424992648", 1, true) then return end
	local c = tank.Color3
	local cloth = Color3.new(c.R * 0.917, c.G * 0.917, c.B * 0.917)
	if trunk.Color ~= cloth then trunk.Color = cloth end
end

return DarkOutfit
]] },
	{ game.StarterPlayer.StarterPlayerScripts.StageBodyClient, "function NEW_SET.shade(character: Model)\n", "function NEW_SET.shade(character: Model)\n\tDarkOutfit.Tank(character) -- (27 Dec) cloth on the shoulders of everyone in the white tank\n" },
	{ game.StarterPlayer.StarterPlayerScripts.TrainerFollowClient, "\t\tif player == localPlayer then state.restSpot = offCameraLine(state, root, state.restSpot) end\n",
		"\t\t-- (27 Dec, owner: \"stop making trainers move when ur camera move\") he keeps this spot; the camera only counts once, when you stop (below)\n" },
	-- 3 "stop making the overhead tags and titles disappear": names, ranks and signs stay. They only hide in the main menu, in full-screen scenes and in
	--   an arm wrestling match. Far away they still end at 40 studs (players) and 25 (others): owner, 16 Dec, "only when close".
	{ P.NameplateClient, "\tentry.gui.Enabled = not (mine and (UIBus.MenuOpen or onMachine)) and not entry.covered and not entry.gui:GetAttribute(\"CloseHidden\")\n\t\tand not entry.gui:GetAttribute(\"OwnHidden\") and not (not mine and other:GetAttribute(\"OnMachine\") == true)\n",
		"\t-- (27 Dec, owner: \"stop making the overhead tags and titles disappear\") only the main menu and full-screen scenes (OwnTagClient) hide it now;\n\t-- before: also on a machine, near the camera, over a big board, over another tag\n\tentry.gui.Enabled = not (mine and UIBus.MenuOpen) and not entry.gui:GetAttribute(\"OwnHidden\")\n" },
	{ P.NameplateClient, "\t\twhile true do\n\t\t\ttask.wait(0.2)\n\t\t\tlocal camera = workspace.CurrentCamera\n\t\t\tif camera then\n\t\t\t\tlocal rects = {}\n",
		"\t\twhile script:GetAttribute(\"StepAside\") do -- (27 Dec: off, a plate no longer steps aside for a board)\n\t\t\ttask.wait(0.2)\n\t\t\tlocal camera = workspace.CurrentCamera\n\t\t\tif camera then\n\t\t\t\tlocal rects = {}\n" },
	{ P.NameplateClient, "\t\tMaxDistance = 40, LightInfluence = 0,", "\t\tMaxDistance = 40, DistanceLowerLimit = 12, LightInfluence = 0," },
	{ P.OverheadTitleClient, "tag.Enabled = not UIBus.MenuOpen and not onMachine end", "tag.Enabled = not UIBus.MenuOpen end -- (27 Dec: stays on a machine)" },
	{ P.OverheadTitleClient, "\twhile true do\n\t\ttask.wait(0.25)\n", "\twhile script:GetAttribute(\"CloseHide\") do -- (27 Dec, owner: tags never disappear; DistanceLowerLimit keeps a near one from filling the screen)\n\t\ttask.wait(0.25)\n" },
	{ game.ReplicatedStorage.Shared.UI.GlowWalk, "\t\thide(item.g, not free)\n",
		"\t\t-- (27 Dec, owner: \"stop making the overhead tags and titles disappear\") only speech bubbles and prompts step aside, never a name, rank or sign\n\t\thide(item.g, not free and (BUBBLES[item.g.Name] == true or string.find(item.g.Name, \"Prompt\") ~= nil))\n" },
	-- 4 "the player animations can be the players avatar animations, not custom made ones, only the interactions animations need to be custom made"
	{ P.HeadLookClient, "local Players = game:GetService(\"Players\")\n",
		"-- (27 Dec, owner: \"the player animations can be the players avatar animations , not custom made ones\") off: no head and waist turn over the\n-- avatar's own animations. Attribute On = true: as before.\nif script:GetAttribute(\"On\") ~= true then return end\nlocal Players = game:GetService(\"Players\")\n" },
	{ P.StageBodyClient, "\tlocal swings = NEW_SET.old:GetAttribute(\"StraightSwingOff\") ~= true\n",
		"\tlocal swings = NEW_SET.old:GetAttribute(\"StraightSwing\") == true -- (27 Dec, owner: players walk and run with their own avatar's animations: the elbows bend as those say)\n" },
}
-- OwnTagClient is replaced whole
local OWN = [==[
-- OwnTagClient: name tags on YOUR screen. (27 Dec, owner: "stop making the overhead tags and titles disappear") They hide only while a
-- full-screen scene or an arm wrestling match is up, and over a boss who is hidden on this screen. Before: also at the screen edge, with a
-- window open, when two tags touched (ServerStorage history: v5129).
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local SCENES = { "StoryScene", "GrowthTransform", "TrainerRoll" }
local HIDE = 0.01 -- (an NPC's tag hides by MaxDistance, its real reach waits in EdgeMax: other scripts own Enabled)
local function up(gui: Instance?, name: string): boolean
	local g = gui and gui:FindFirstChild(name)
	return g ~= nil and g:IsA("LayerCollector") and g.Enabled
end
local function step()
	local gui = player:FindFirstChild("PlayerGui")
	local scene = false
	for _, name in ipairs(SCENES) do if up(gui, name) then scene = true break end end
	local match = gui and gui:FindFirstChild("ArmWrestle")
	local root = match and match:FindFirstChild("Root")
	if up(gui, "ArmWrestle") and root and root:IsA("GuiObject") and root.Visible then scene = true end
	local head = player.Character and player.Character:FindFirstChild("Head")
	local plate = head and head:FindFirstChild("Nameplate")
	local flag = if scene then true else nil
	if plate and plate:GetAttribute("OwnHidden") ~= flag then plate:SetAttribute("OwnHidden", flag) end
	local npcs = workspace:FindFirstChild("NPCs")
	for _, model in ipairs(npcs and npcs:GetChildren() or {}) do
		local h = model:FindFirstChild("Head")
		local tag = h and h:FindFirstChild("NameTag")
		if not (tag and tag:IsA("BillboardGui")) then continue end
		local saved = tag:GetAttribute("EdgeMax")
		if scene or model:GetAttribute("HiddenHere") then
			if tag.MaxDistance > HIDE * 2 then
				tag:SetAttribute("EdgeMax", tag.MaxDistance)
				tag.MaxDistance = HIDE
			end
		elseif saved then
			tag:SetAttribute("EdgeMax", nil)
			if tag.MaxDistance <= HIDE * 2 then tag.MaxDistance = saved end
		end
	end
end
while true do
	task.wait(0.25)
	pcall(step)
end
]==]
local out = {}
for i, e in edits do
	local src = e[1].Source
	local a, b = string.find(src, e[2], 1, true)
	local twice = a and string.find(src, e[2], b + 1, true)
	assert(a and not twice, "edit " .. i .. (if a then ": found twice" else ": not found"))
	if MODE == "install" then
		SES:UpdateSourceAsync(e[1], function(s) local x, y = string.find(s, e[2], 1, true) return string.sub(s, 1, x - 1) .. e[3] .. string.sub(s, y + 1) end)
	end
	table.insert(out, i .. " ok " .. e[1].Name)
end
if MODE == "install" then SES:UpdateSourceAsync(P.OwnTagClient, function() return OWN end) end
return MODE .. ": " .. table.concat(out, ", ")
