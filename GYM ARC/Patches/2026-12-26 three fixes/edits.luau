-- 26 Dec, the owner's bug reports: skins off (old Body Alters too), no skating indoors, NPCs inside each other, Physique picture, Bag pictures,
-- rank numbers, red outline. Run in Edit. Says what it would do; DRY = false writes.
local DRY = true
-- one step at a time: install, prove, save, then the next (1 menus: skins, Bag pictures, ranks | 2 skating | 3 Physique, own outline | 4 NPCs)
local STEP = 1
local SES = game:GetService("ScriptEditorService")
local RS, SPS, SSS = game.ReplicatedStorage, game.StarterPlayer.StarterPlayerScripts, game.ServerScriptService
local STEPS = {
	{ "InventoryClient", "Items", "PlayerData", "AdventService", "AltersPanel", "LiftRanks", "HomeClient", "GoalBoardsClient" },
	{ "Town" }, { "Dress", "StatsClient", "PlayerOutlineClient" }, { "NpcPath", "GymGoerService" },
}
assert(game.PlaceId == 80031260599632, "not GYM ARC")
local jobs = {
	------------------------------------------------------------------ 1. skins in Items > Bag
	{ SPS.InventoryClient, {
		{ "-- shop tiles / \"???\" / style swatches (Store, Aura Roll), alters (off since 14 Dec), skins (they don't draw on the Blocky +\n-- muscle-shell body), titles (removed 7 Dec), the AURAS try-on.",
		  "-- shop tiles / \"???\" / style swatches (Store, Aura Roll), alters (off since 14 Dec), titles (removed 7 Dec), the AURAS try-on.\n-- (26 Dec, owner: \"how do i take off this ugly skin\", \"i dont see gingerbread\") every skin you own is a card in ITEMS, the worn one first." },
		{ "local Limiteds = require(Config.Limiteds)\n", "local Limiteds = require(Config.Limiteds)\nlocal Alters = require(Config.Alters)\nlocal Advent = require(Config.Advent)\nlocal IconArt = require(Config.IconArt)\n" },
		{ "\t\t\t\ttip = { title = entry.name, lines = { \"Looks only\" } } }, \"Shirt\", color))\n\t\tend\n\tend\n\treturn list\n",
		  "\t\t\t\ttip = { title = entry.name, lines = { \"Looks only\" } } }, \"Shirt\", color))\n\t\tend\n\tend\n\tfor n, alter in ipairs(Alters.List) do\n\t\tif n ~= wornAlter and alter.textures and Alters.OwnsSkin(data, n) then table.insert(list, alterEntry(n, false)) end\n\tend\n\treturn list\n" },
		-- 7. the empty cards
		{ "-- old apparel has no picture of its own: the gear pictures for belts / wraps, a kit icon for the rest\nlocal APPAREL_ICON = { Shaker = \"cup-soda\", Headband = \"sparkles\", Deck = \"footprints\", Wheels = \"footprints\", Shirt = \"biceps-flexed\" }\n",
		  "-- old apparel has no picture of its own: the gear pictures for belts / wraps, for the rest the nearest one the menus have, in its own colour\n-- (26 Dec, owner: Coral Deck and Black Tank Top were empty cards)\nlocal APPAREL_ART = { Shaker = \"shaker\", Deck = \"skate\", Wheels = \"skate\" }\n" },
		{ "\telse\n\t\tentry.icon = APPAREL_ICON[style or \"\"] or \"sparkles\"\n\t\tentry.iconColor = color\n\tend\n",
		  "\telse\n\t\tentry.image = IconArt.Get(APPAREL_ART[style or \"\"] or \"gymbag\")\n\t\tentry.imageColor = color and color:Lerp(Color3.new(1, 1, 1), 0.45) or nil\n\tend\n" },
		-- 8. the bar says what the numbers say
		{ "\t\tlocal from = LiftRanks.Ranks[mine].total or 0\n\t\tnextText.Text", "\t\tnextText.Text" },
		{ "\t\tsetNext((total - from) / math.max((nextRank.total or 1) - from, 1), ", "\t\tsetNext(LiftRanks.Toward(total, mine), " },
		{ "\t\t\tlocal from = LiftRanks.Ranks[mine].total or 0\n\t\t\treturn commas(total) .. \" LB\", math.clamp((total - from) / math.max((up.total or 1) - from, 1), 0, 1), ",
		  "\t\t\treturn commas(total) .. \" LB\", LiftRanks.Toward(total, mine), " },
		{ "------------------------------------------------------------------------\n-- ITEMS\n------------------------------------------------------------------------\nlocal function itemsEntries(data)\n\tlocal list = {}\n",
		  [==[
------------------------------------------------------------------------
-- ITEMS
------------------------------------------------------------------------
-- a skin's card. Its picture is one the game already has: the Christmas shop's, else its emblem, else its icon
local function skinEntry(variant, worn: boolean)
	local shop = Advent.ShopById[variant.id]
	local emblem = Alters.VariantEmblem(variant)
	return { key = "skin:" .. variant.id, name = variant.name, image = shop and shop.image or emblem.image, icon = emblem.icon, equipped = worn, tape = "Wearing",
		tier = { color = RARITY[variant.rarity] or Loadline.PlateColor(3), word = variant.rarity },
		main = wearButton(worn, function() fire("EquipVariant", if worn then nil else variant.id) end),
		tip = { title = variant.name .. " skin · " .. variant.rarity, titleColor = RARITY[variant.rarity],
			lines = { if variant.bonus then variant.bonus .. " while you wear it" else "Looks only", "Take it off to see your own body." } } }
end
-- (a Body Alter's skin, the old kind that came with growing: still yours, worn and taken off like the others; at the end of the page)
local function alterEntry(n: number, worn: boolean)
	local alter = Alters.List[n]
	return { key = "alter:" .. alter.id, name = alter.name .. " skin", image = IconArt.Get("dumbbell_red"), equipped = worn, tape = "Wearing",
		tier = { color = Loadline.PlateColor(3), word = "Old skin" },
		main = wearButton(worn, function() fire("EquipAlter", if worn then 0 else n) end),
		tip = { title = alter.name .. " skin", lines = { "Looks only", "Take it off to see your own body." } } }
end
local function itemsEntries(data)
	local list = {}
	local wornSkin = Alters.WornVariant(data)
	local wornAlter = if wornSkin then 0 else tonumber(Alters.State(data).equipped) or 0
	if wornSkin then table.insert(list, skinEntry(wornSkin, true)) end
	if wornAlter > 0 and Alters.SkinName(wornAlter) then table.insert(list, alterEntry(wornAlter, true)) end
	for _, variant in ipairs(Alters.Variants) do
		if variant ~= wornSkin and variant.textures and Alters.OwnsVariant(data, variant.id) then table.insert(list, skinEntry(variant, false)) end
	end
]==] },
		{ "key == \"xmas\" or key == \"limiteds\"\n", "key == \"xmas\" or key == \"limiteds\" or key == \"alter\" or key == \"olympian\"\n" },
	} },
	{ RS.Shared.UI.IconMenus.Items, {
		{ "\t\tlocal props = { ImageTransparency = if entry.dim then 0.5 else 0 }\n", "\t\tlocal props = { ImageTransparency = if entry.dim then 0.5 else 0, ImageColor3 = entry.imageColor or Color3.new(1, 1, 1) }\n" },
		{ "\t\t\t\tM.Text(face, \"Lift \" .. now.sub .. \" total\", 17, 16, 218, 244, C.Coin)\n",
		  "\t\t\t\t-- (a rank you reached stays yours, also when the totals were raised later: never \"Lift 4,659\" under a rank you have)\n\t\t\t\tM.Text(face, if now.equipped then \"This is your rank\" elseif not now.dim then \"You have it\" else \"Lift \" .. now.sub .. \" total\", 17, 16, 218, 244, C.Coin)\n" },
		{ "\tlocal function list(): { any } return ctx.entries(ctx.tab()) end\n",
		  "\tlocal function list(): { any } return ctx.entries(ctx.tab()) end\n\tlocal function wearing(entry): boolean return entry.equipped == true and entry.tape == \"Wearing\" end -- (a skin: it covers all of you, so its card says it in a word)\n" },
		{ "\t\t\t\tpicture(face, entry, 30, 6, 104)\n",
		  "\t\t\t\tif wearing(entry) then\n\t\t\t\t\tpicture(face, entry, 38, 4, 88)\n\t\t\t\t\tM.Text(face, \"WEARING\", 17, 11, 94, 142, C.Coin)\n\t\t\t\telse picture(face, entry, 30, 6, 104) end\n" },
		{ "\t\t\telseif line ~= \"\" then M.Text(face, line, 17, 16, 218, 244, C.Coin) end\n",
		  "\t\t\telseif line ~= \"\" then M.Text(face, line, 17, 16, 218, 244, C.Coin) end\n\t\t\tif wearing(now) then M.Text(face, \"WEARING\", 20, 16, 214, 244, C.Coin) end\n" },
		{ "\t\t\t\t\tapi.click()\n\t\t\t\t\tmain.fn()\n", "\t\t\t\t\tapi.click()\n\t\t\t\t\tpicked[ctx.tab()] = now.key -- (the cards may change places: stay on this one)\n\t\t\t\t\tmain.fn()\n" },
	} },
	------------------------------------------------------------------ 2. no skating indoors
	{ RS.Shared.Config.Town, {
		{ "-- Is a position outdoors in the hub (not inside a building)?\n",
		  [==[
-- (26 Dec, owner: "also i can skate in gym") every building of today's map with a way in, by its outer walls. The old boxes (22 x 17 hall,
-- Members and VIP rooms, the alley west of the hall) are from before the big building of 15 Dec. A new building goes in here;
-- block "skate" of GymArcCheck measures the map and fails when one is missing or has moved.
Town.Indoors = {
	{ Name = "Gym", MinX = -162, MaxX = 152, MinZ = -127, MaxZ = 19 }, -- (the canopy in front of the door, z 20 to 26, is outside)
	{ Name = "PumpShop", MinX = -101, MaxX = -61.5, MinZ = 96, MaxZ = 142 },
	{ Name = "HallOfFame", MinX = -26, MaxX = 26, MinZ = 99, MaxZ = 143 }, -- (its steps are outside)
	{ Name = "Sauna", MinX = 143.5, MaxX = 155.5, MinZ = 221.5, MaxZ = 231.5 },
	{ Name = "ClothingStore", MinX = 71, MaxX = 93, MinZ = 54, MaxZ = 72 },
}

-- Is a position outdoors in the hub (not inside a building)?
]==] },
		{ "\t\tfor _, strip in ipairs(Town.SkateExtra) do\n\t\t\tif position.X >= strip.MinX and position.X <= strip.MaxX and position.Z >= strip.MinZ and position.Z <= strip.MaxZ then return true end\n\t\tend\n\t\treturn false\n",
		  "\t\treturn false\n" },
		{ "\tfor _, building in ipairs({ Town.ClothingStore, Town.Hall, Town.MembersGym, Town.VipGym }) do\n\t\tlocal half = building.Size / 2\n\t\tlocal d = position - building.Center\n\t\tif math.abs(d.X) <= half.X and math.abs(d.Z) <= half.Z then return false end\n\tend\n",
		  "\tfor _, b in ipairs(Town.Indoors) do\n\t\tif position.X >= b.MinX and position.X <= b.MaxX and position.Z >= b.MinZ and position.Z <= b.MaxZ then return false end\n\tend\n" },
	} },
	{ SSS.Server.PlayerData, {
		{ "-- product; already owned: nothing changes) and worn right away; EquipVariant wears an owned one (nil = the alter's own\n-- skin). The worn alter (equipped) stays as it is: the variant is only shown over it.\n",
		  "-- product; already owned: nothing changes) and worn right away; EquipVariant wears an owned one over the worn alter.\n-- (26 Dec, owner took Gingerbread off and stood there in gold: the old alter skin was still under it) nil = your NORMAL body, whatever\n-- was on. Nothing is lost: the skins stay owned, highest stays.\n" },
		{ "else alterWith(data, {}, { \"variant\" })\n\treplicate", "else alterWith(data, { equipped = 0 }, { \"variant\" })\n\treplicate" },
		{ "\t\tlocal equipped = if (tonumber(state.equipped) or 0) > 0 then state.equipped else alter -- (a reset save wore nothing: its top alter)\n",
		  "\t\tlocal equipped = tonumber(state.equipped) or 0 -- (26 Dec: who wears nothing keeps the normal body)\n" },
	} },
	{ SSS.Server.AdventService, {
		{ "then pcall(PlayerData.EquipVariant, player, item.id) end\n", "then AdventService.WearSkin(player, item.id) end\n" },
		{ "\t\tpcall(PlayerData.EquipVariant, player, on and id or nil)\n", "\t\tAdventService.WearSkin(player, on and id or nil)\n" },
		{ "-- WEAR / TAKE OFF (the Cane Shop and the inventory's GEAR tab): a seasonal wearable (Config/Seasonal) or a cane-shop skin\n",
		  "-- a skin on, or (nil) your normal body; the body and the gear are drawn again at once\nfunction AdventService.WearSkin(player: Player, id: string?)\n\tlocal ok, done = pcall(PlayerData.EquipVariant, player, id)\n\tif not (ok and done) then return end\n\tpcall(function() require(script.Parent.BodyService).Rebuild(player) end)\n\tpcall(function() require(script.Parent.CosmeticService).Rebuild(player) end)\nend\n-- WEAR / TAKE OFF (the Cane Shop and the inventory's GEAR tab): a seasonal wearable (Config/Seasonal) or a cane-shop skin\n" },
	} },
	{ RS.Shared.UI.AltersPanel, {
		{ "\t\t\tremotes.PlayerAction:FireServer(\"EquipVariant\", nil)\n", "\t\t\tremotes.PlayerAction:FireServer(\"EquipAlter\", n)\n" },
	} },
	------------------------------------------------------------------ 5. nobody stands in somebody else
	{ SSS.Server.NpcPath, {
		{ "-- true when another NPC (or its reservation) or a player is within SPOT_CLEAR of p\nfunction NpcPath.Taken(p: Vector3, me): boolean\n",
		  "-- true when another NPC (or its reservation) or a player is within SPOT_CLEAR (or `clear`) of p\nfunction NpcPath.Taken(p: Vector3, me, clear: number?): boolean\n\tlocal clear = clear or SPOT_CLEAR\n" },
		{ "if r and ((r.Position - p) * FLAT).Magnitude < SPOT_CLEAR and math.abs(r.Position.Y - p.Y) < 5 then return true end\n\t\t\tlocal h", "if r and ((r.Position - p) * FLAT).Magnitude < clear and math.abs(r.Position.Y - p.Y) < 5 then return true end\n\t\t\tlocal h" },
		{ "if h and ((h - p) * FLAT).Magnitude < SPOT_CLEAR ", "if h and ((h - p) * FLAT).Magnitude < clear " },
		{ "\t\tif r and ((r.Position - p) * FLAT).Magnitude < SPOT_CLEAR and math.abs(r.Position.Y - p.Y) < 5 then return true end\n\tend\n\treturn NpcPath.OnStairs(p)", "\t\tif r and ((r.Position - p) * FLAT).Magnitude < clear and math.abs(r.Position.Y - p.Y) < 5 then return true end\n\tend\n\treturn NpcPath.OnStairs(p)" },
		{ "local who = if isLast and dist < 3 then nil", "-- (26 Dec: after three new plans he stops giving way; the leg's time limit then ends the walk. Behind somebody who never moves he did it for ever)\n\t\t\tlocal who = if (isLast and dist < 3) or replans >= 3 then nil" },
		{ "local BLOCK_NPC = 4          -- studs in front that make him wait for another NPC\n", "local BLOCK_NPC = 5.5        -- studs in front that make him wait for another NPC (26 Dec: was 4, the big ones are 5 to 6 wide)\n" },
		{ "local SPOT_CLEAR = 3.5       -- studs: a spot with another NPC / player / reservation this close is taken\n", "local SPOT_CLEAR = 5.5       -- studs: a spot with another NPC / player / reservation this close is taken (26 Dec: was 3.5)\nlocal APART = 4.5            -- studs: two standing NPCs closer than this are in each other\n" },
		{ "\n-- the floor under p (nil = nothing there)\n",
		  [==[

-- (26 Dec, owner: "Ronnie Coldman" and ZAZZ stood inside each other) somebody else within APART of him -> a free place to step to, else nil.
-- Asked once a turn, so it also cures a walk that gave up halfway and a machine that puts him down on top of somebody
function NpcPath.Aside(npc): Vector3?
	local root = rootOf(npc)
	if not root or NpcPath.OnStairs(root.Position) then return nil end
	local near = nil
	for other in pairs(agents) do
		local r = other ~= npc and rootOf(other)
		local off = r and (root.Position - r.Position)
		-- (one who is only walking past doesn't count; one who is parked does: anchored, he keeps the speed of his last step)
		if off and (off * FLAT).Magnitude < APART and math.abs(off.Y) < 5 and (r.Anchored or (r.AssemblyLinearVelocity * FLAT).Magnitude < 1) then near = off * FLAT break end
	end
	if not near then return nil end
	local away = if near.Magnitude > 0.1 then near.Unit else Vector3.xAxis
	local list = { Workspace:FindFirstChild("NPCs") }
	for _, player in ipairs(Players:GetPlayers()) do if player.Character then table.insert(list, player.Character) end end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = list
	params.RespectCanCollide = true
	for _, reach in ipairs({ 7, 10, 14 }) do
		for _, turn in ipairs({ 0, 45, -45, 90, -90, 135, -135, 180 }) do
			local p = NpcPath.Floor(root.Position + CFrame.fromAxisAngle(Vector3.yAxis, math.rad(turn)) * away * reach, npc)
			-- (and nothing between him and it: Floor finds the ground behind a wall too)
			if p and math.abs(p.Y - root.Position.Y) < 1.5 and not NpcPath.Taken(p, npc) and not Workspace:Spherecast(root.Position, 1.5, p - root.Position, params) then return p end
		end
	end
	return nil
end

-- the floor under p (nil = nothing there)
]==] },
	} },
	{ SSS.Server.GymGoerService, {
		{ "if NpcPath.Taken(approach.Position, state.npc) then", "if NpcPath.Taken(approach.Position, state.npc, 3.5) then" },
		{ "\tlocal spot = list[rng:NextInteger(1, #list)]\n\tlocal offset = Vector3.new(rng:NextNumber(-1.5, 1.5), 0, rng:NextNumber(-1.5, 1.5))\n\tif not walkTo(state, spot.Position + offset) then return false end\n",
		  "\tlocal spot = list[rng:NextInteger(1, #list)]\n\tlocal offset = Vector3.new(rng:NextNumber(-1.5, 1.5), 0, rng:NextNumber(-1.5, 1.5))\n\tif NpcPath.Taken(spot.Position + offset, state.npc) then offset = Vector3.zero end -- (26 Dec: the place itself has to be free, not only the spot)\n\tif not walkTo(state, spot.Position + offset) then return false end\n" },
		{ "\tlocal a, b = spot + Vector3.new(-1.6, 0, 0), spot + Vector3.new(1.6, 0, 0)\n", "\tlocal a, b = spot + Vector3.new(-3, 0, 0), spot + Vector3.new(3, 0, 0) -- (26 Dec: was 1.6, their arms were in each other)\n" },
		{ "\tif not at then return false end\n\tif not walkTo(state, at) then return false end\n\tposeNow(state)\n", "\tif not at or NpcPath.Taken(at, state.npc) then return false end\n\tif not walkTo(state, at) then return false end\n\tposeNow(state)\n" },
		{ "\tif home and rng:NextNumber() < 1 / 3 then\n", "\tif home and rng:NextNumber() < 1 / 3 and not NpcPath.Taken(home, state.npc) then\n" },
		{ "\t\t-- nobody near (and not on a machine or held): parked until someone comes within ACTIVE_RANGE\n",
		  "\t\t-- (26 Dec) he stands in somebody: step aside first\n\t\tlocal aside = not state.machine and state.free ~= false and os.clock() >= math.max(state.busyUntil or 0, state.holdUntil or 0) and NpcPath.Aside(state.npc)\n\t\tif aside then\n\t\t\tstate.free = false\n\t\t\tpcall(walkTo, state, aside)\n\t\t\tstate.free = true\n\t\tend\n\t\t-- nobody near (and not on a machine or held): parked until someone comes within ACTIVE_RANGE\n" },
		{ "\tpcall(NpcPath.MarkEquipment) -- (17 Dec) machines are off-limits for NPC paths\n",
		  "\tfor _, npc in ipairs(npcs:GetChildren()) do -- (26 Dec: the ones who never walk, Coach Dex, MIKE, Ned, are in the way too)\n\t\tif npc:IsA(\"Model\") and npc:FindFirstChild(\"HumanoidRootPart\") then NpcPath.Register(npc) end\n\tend\n\tpcall(NpcPath.MarkEquipment) -- (17 Dec) machines are off-limits for NPC paths\n" },
	} },
	------------------------------------------------------------------ 6. Physique: you in the picture, not a dumbbell
	{ RS.Shared.UI.IconMenus.Dress, {
		{ "\tif item.Name == \"Body\" and item.Parent and item.Parent.Name == \"Muscles\" and item:FindFirstAncestor(\"MusclesScreen\") and not item:FindFirstChild(\"BigIcon\") then -- (Physique: the empty box over the %)\n\t\tNew(\"ImageLabel\", { Name = \"BigIcon\", BackgroundTransparency = 1, Image = IconArt.Get(\"barbell\") or \"\", ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromScale(0.07, 0.06), Size = UDim2.fromScale(0.52, 0.44), ZIndex = 5 }, item)\n\tend\n", "" },
	} },
	{ SPS.StatsClient, {
		{ "local showcase = nil\nlocal function startShowcase()\n", [==[
-- (26 Dec, owner: a dumbbell stood where your body belongs) your own body, lit, in the box over the %. Made when the window opens, gone when it
-- closes. A slow device gets your head picture (one image, no 3D)
local yourBody: GuiObject? = nil
local function hideYou()
	if yourBody then yourBody:Destroy() yourBody = nil end
end
local function showYou()
	hideYou()
	local character = player.Character
	local there = character ~= nil and character:FindFirstChild("Head") ~= nil
	figure.Visible = not there
	if not there then return end
	local place: any = { Name = "YourBody", BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -72, 1, -124), ZIndex = 5, Parent = bodyCard }
	if not require(Shared.LowEnd).IsLowEnd() then
		local view = New("ViewportFrame", place)
		yourBody = view
		local ok = pcall(require(Shared.UI.Glow).Avatar, view, character, 0.96)
		if ok and view:FindFirstChildOfClass("WorldModel") then return end
		hideYou()
	end
	place.Image = "rbxthumb://type=AvatarHeadShot&id=" .. math.max(player.UserId, 1) .. "&w=150&h=150"
	place.ScaleType = Enum.ScaleType.Fit
	yourBody = New("ImageLabel", place)
end

local showcase = nil
local function startShowcase()
]==] },
		{ "\tfigure.Visible = s.figure\n", "\tfigure.Visible = s.figure and yourBody == nil\n" },
		{ "\tif not modal.isOpen() then stopShowcase() end\n", "\tif not modal.isOpen() then stopShowcase() hideYou() elseif not glowBody and not yourBody then showYou() end -- (also when the window had to wait for the end of a lift)\n" },
	} },
	------------------------------------------------------------------ 8. ranks: the bar and the words say the same
	{ RS.Shared.Config.LiftRanks, { { "\nreturn LiftRanks", [==[

-- how far the next rank is, 0 to 1: your total out of its total, the same two numbers that stand beside the bar.
-- (26 Dec, owner: GOLIATH with 3,274 LB showed an empty bar) it was counted from your own rank's total, and a rank you keep can be above your total
function LiftRanks.Toward(total: number, index: number): number
	local up = LiftRanks.Ranks[index + 1]
	return if up then math.clamp(total / math.max(up.total or 1, 1), 0, 1) else 1
end

return LiftRanks]==] } } },
	{ SPS.HomeClient, {
		{ "\t\tlocal from = rank and rank.total or 0\n", "" },
		{ "\t\tsetNext(math.clamp((total - from) / math.max(1, nextRank.total - from), 0, 1))\n", "\t\tsetNext(math.clamp(total / math.max(1, nextRank.total), 0, 1))\n" },
	} },
	{ SPS.GoalBoardsClient, {
		{ "\t\tlocal t = math.clamp((total - now.total) / math.max(1, nextRank.total - now.total), 0, 1)\n", "\t\tlocal t = LiftRanks.Toward(total, index)\n" },
	} },
	------------------------------------------------------------------ 9. the red line round your own body
	{ SPS.PlayerOutlineClient, {
		{ "MuscleTiers.ColorOf(tier), if CALM and who == player then 0.8 else 0.15 end\n", "MuscleTiers.ColorOf(tier), if who == player then 0.8 else 0.15 end\n" },
		{ "local CALM = require(Shared.Config.GlowUI).On(\"Hud\") -- (23 Dec, 60 judges: \"the red outline round the player\": yours is softer in look E)\n", "" },
		{ "\th.DepthMode = if mine then Enum.HighlightDepthMode.AlwaysOnTop else Enum.HighlightDepthMode.Occluded\n", "\th.DepthMode = Enum.HighlightDepthMode.Occluded -- (26 Dec, owner: a hard red line over everything you wear: yours is faint now and never drawn through things)\n" },
		{ "\tlocal mine = who == player\n\tlocal h = ", "\tlocal h = " },
		{ "Yours is white and shows through machines (AlwaysOnTop);\n-- other players' only where they're visible (Occluded), each in a colour picked from their UserId.", "Yours is white;\n-- other players' in a colour picked from their UserId; all only where they're visible (Occluded)." },
	} },
}
local out, new = {}, {}
for _, job in ipairs(jobs) do
	if not table.find(STEPS[STEP], job[1].Name) then continue end
	local s, src = job[1], job[1].Source
	if SES:GetEditorSource(s) ~= src then error(s.Name .. ": open in the editor with other text") end
	for i, e in ipairs(job[2]) do
		local a, b = string.find(src, e[1], 1, true)
		assert(a, s.Name .. " edit " .. i .. ": text not found")
		assert(not string.find(src, e[1], b + 1, true), s.Name .. " edit " .. i .. ": found twice")
		src = string.sub(src, 1, a - 1) .. e[2] .. string.sub(src, b + 1)
	end
	local ok, err = loadstring(src, s.Name)
	assert(ok, s.Name .. " does not compile: " .. tostring(err))
	table.insert(out, string.format("%s: %d edits, %d -> %d lines, compiles", s.Name, #job[2], #string.split(s.Source, "\n"), #string.split(src, "\n")))
	table.insert(new, { s, src })
end
if not DRY then
	for _, n in ipairs(new) do
		SES:UpdateSourceAsync(n[1], function() return n[2] end)
		if n[1].Source ~= n[2] then n[1].Source = n[2] end
		table.insert(out, n[1].Name .. " written: " .. tostring(n[1].Source == n[2] and SES:GetEditorSource(n[1]) == n[2]))
	end
end
return table.concat(out, "\n")
