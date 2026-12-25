-- StageBodyClient (14 Dec, body-r15-hookup): every PLAYER's body is the Blender growth-stage rig
-- (ReplicatedStorage.BodyStagesR15.GS0-GS25, built by ServerStorage.ClaudeTools.BodyR15Builder; vault GYM ARC/Art/BodyMid/sdf).
--  * stage: the mean of the player's drawn look (MuscleG, capped at 1: 0.10 fresh .. 1.0 at Alter 25) mapped onto GS0..GS25;
--    a stage only changes once the look is clearly past the boundary (no flicker)
--  * scale: the rig is scaled so its neck sits at the character's own neck height (the game's height stays the truth: Growth
--    Spurts, alters); the character's Motor6Ds get the rig's joints (scaled) on this client, so every stage piece welded at
--    identity sits exactly where the rig has it, animations play as before, and the player's own head rides on the rig's neck
--  * the plain body parts (Robloxian 2.0, server) are hidden on this client; physics, sizes and everything other scripts read
--    stay the server's. If the server rebuilds the joints (a spurt, a rescale) they are taken again as the new originals.
--  * off with Config.Body.StageRigs = false (MuscleClient then draws the old muscles on players again)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Body = require(Shared.Config.Body)
if Body.StageRigs ~= true or Body.StageOverlay ~= true then return end
local MuscleRig = require(Shared.MuscleRig)
local DarkOutfit = require(Shared:WaitForChild("DarkOutfit")) :: any -- (24 Dec) dark tank + long black pants for every player
local SkinReady = require(Shared:WaitForChild("SkinReady")) :: any -- (24 Dec) a skin goes on when its picture is here, the clothes stay on until then
local stagesFolder = ReplicatedStorage:WaitForChild("BodyStagesR15", 30)
if not stagesFolder then
	warn("[StageBody] ReplicatedStorage.BodyStagesR15 is missing: players show the plain body")
	return
end
-- (26 Dec, body-limbs; owner, 25 Dec: "Looks right" to all 25, "Yes, upload them") THE NEW BODIES: ReplicatedStorage.BodyStagesV19.
-- One switch, also in a running game: attribute NewBodies = true on BodyStagesR15; taken off = the old bodies again.
-- What is different there: every stage has its own shape (attribute EveryStage), so nothing swells between stages; hips and shirt always wear the
-- trunk's stage; hands go with the forearm, shoes with the shin; the hand is turned a little; an arm of one stage hangs on the trunk of another
-- by both their widths (attributes Side, Inner; vault: BodyAI, mixfit.py).
local NEW_SET = { old = stagesFolder, name = "BodyStagesV19", arm = 5, leg = 6 } -- arm, leg = forearm and upper arm (shin and thigh) at most this many stages apart
function NEW_SET.pick(): Instance
	local new = NEW_SET.old:GetAttribute("NewBodies") == true and ReplicatedStorage:WaitForChild(NEW_SET.name, 10)
	if new then new:WaitForChild("GS25", 10) end
	new = NEW_SET.old:GetAttribute("NewBodies") == true and ReplicatedStorage:FindFirstChild(NEW_SET.name) -- (as it is now: the switch or the folder may have changed while it waited)
	NEW_SET.on = new and new:FindFirstChild("GS25") ~= nil
	return if NEW_SET.on then new else NEW_SET.old
end
stagesFolder = NEW_SET.pick()

-- (14 Dec round 3, owner: "we dont want custom hands, feet" + "grow smoothly") the stage pieces replace the BODY parts only:
-- Roblox's own Blocky head, hands and feet stay (they ride on the stage's neck / wrist / ankle points)
local PARTS = { "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
	"LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg",
	-- (16 Dec, body-ai-stages) the AI bodies bring their own matching hands + feet (the stock ones are flat 1x0.3x1 slabs)
	"LeftHand", "RightHand", "LeftFoot", "RightFoot" }
local STOCK_TIP = {} -- (16 Dec) was the stock hands/feet: { LeftWrist, RightWrist, LeftAnkle, RightAnkle }
local CONTACT_CAMERA = 0 -- (17 Dec, owner: "when npcs / players exercise, the body parts wobble around so much"): the contact
-- solver re-sized every body part near a bar / bench / dumbbell each frame (rays vs the props' boxes), so limbs grew and shrank
-- through every rep. Off: parts keep their stage size and move rigidly with the animation (was 60)
local contactParts
local function skinSA(p: Instance): SurfaceAppearance?
	for _, c in ipairs(p:GetChildren()) do
		if c:IsA("SurfaceAppearance") and c.Name ~= "Cloth" then return c end
	end
	return nil
end
local JOINTS = { -- Motor6D name -> its Part1 (R15 keeps each motor in its Part1)
	Root = "LowerTorso", Waist = "UpperTorso", Neck = "Head", LeftShoulder = "LeftUpperArm", RightShoulder = "RightUpperArm",
	LeftElbow = "LeftLowerArm", RightElbow = "RightLowerArm", LeftWrist = "LeftHand", RightWrist = "RightHand",
	LeftHip = "LeftUpperLeg", RightHip = "RightUpperLeg", LeftKnee = "LeftLowerLeg", RightKnee = "RightLowerLeg",
	LeftAnkle = "LeftFoot", RightAnkle = "RightFoot" }
local MAX_STAGE = 25
local LOOK_FROM, LOOK_TO = 0.10, 1.0 -- Muscles.LookCurve: a fresh body .. GS25
local LOOK_CURVE = require(game:GetService("ReplicatedStorage").Shared.Config.Muscles).LookCurve
local SWITCH = 0.6                    -- stage hysteresis (in stages)
local CHECK_EVERY = 0.5

-- (14 Dec v2, owner: "fix the missing training glow and gym fits")
--  * CLOTHES: the stage meshes only carry briefs, so the outfit is a thin fabric layer (the stage piece's own mesh, a hair
--    bigger, flat colour, no texture) welded over the piece: the TOP (a gym fit's colour, else the game's tank top colour)
--    on the UpperTorso, plus the upper arms for tees / pump covers (stringers and tank tops leave the arms bare); the gym
--    SHORTS colour on the LowerTorso and both thighs. Rebuilt when the fit / top / shorts change or the stage changes.
--  * TRAINING: your own body keeps PumpGlow (it now finds these pieces: the fit layer, else the stage piece); everyone
--    else's stage body gets MuscleRig's warm training tint on the pieces of the trained muscles, and a brighter pulse on
--    every rep (MuscleRig.OnFlash). Colour writes only while a tint shows, at most 30 a second, in coarse steps.
local Cosmetics = require(Shared.Config.Cosmetics)
local RunService = game:GetService("RunService")
local FIT_PAD = 0.07         -- studs added to each axis of a piece for its fabric layer
local SLEEVES = { "LeftUpperArm", "RightUpperArm" }
local SHORTS_PARTS = { "LowerTorso", "LeftUpperLeg", "RightUpperLeg" }
-- (16 Dec, body-ai-stages) shorts sit a little further out than the top: the tank's hem (UpperTorso reaches past the waist)
-- poked white spots through the shorts on the big bodies
local SHORTS_PAD = 0.24 -- (16 Dec v3) 0.12 left skin + tank hem poking through on big stages
local function padOf(name: string): number return if table.find(SHORTS_PARTS, name) then SHORTS_PAD else FIT_PAD end
local FIT_BY_SHIRT = {}
for _, item in ipairs(Cosmetics.Items) do
	if item.slot == "Fit" and type(item.shirt) == "string" and item.shirt ~= "" then FIT_BY_SHIRT[item.shirt] = item end
end
local TRAIN = Color3.fromRGB(255, 150, 60)
local TRAIN_BRIGHT = Color3.fromRGB(255, 222, 150)
local TRAIN_MAIN, TRAIN_HELPER = 0.55, 0.30
local PULSE_UP, PULSE_DOWN, PULSE, BIG_PULSE = 0.05, 0.15, 0.6, 1
local FADE_IN, FADE_OUT = 0.25, 0.4
local TINT_STEP = 0.03
local PARTS_OF = {
	UpperChest = { "UpperTorso" }, MidChest = { "UpperTorso" }, Abs = { "UpperTorso", "LowerTorso" }, Obliques = { "UpperTorso", "LowerTorso" },
	Traps = { "UpperTorso" }, Rhomboids = { "UpperTorso" }, Lats = { "UpperTorso" }, LowerBack = { "LowerTorso" },
	FrontDelts = SLEEVES, SideDelts = SLEEVES, RearDelts = SLEEVES, Biceps = SLEEVES, Triceps = SLEEVES,
	Forearms = { "LeftLowerArm", "RightLowerArm" },
	Quads = { "LeftUpperLeg", "RightUpperLeg" }, Hamstrings = { "LeftUpperLeg", "RightUpperLeg" }, Glutes = { "LeftUpperLeg", "RightUpperLeg" },
	Calves = { "LeftLowerLeg", "RightLowerLeg" },
}

-- what the player wears: { top = Color3, sleeves = bool, shorts = Color3? }, and a key that changes when it does
local function outfitOf(player: Player, character: Model)
	if typeof(player) == "table" and (player :: any).npc then -- (16 Dec: a real Player has no .npc member: indexing it threw every frame, so skin tint never ran)
		-- (14 Dec v4) NPCs / trainers: their clothes are the colours on their plain Blocky parts (TrainerService paintOutfit,
		-- NpcService's shirt / pants colours); a part not in skin colour gets a fabric layer of its colour
		local head = character:FindFirstChild("Head")
		local skin = head and head:IsA("BasePart") and head.Color or Color3.new(1, 1, 1)
		local layers, keys = {}, {}
		for _, name in ipairs(PARTS) do
			local part = character:FindFirstChild(name)
			if part and part:IsA("BasePart") then
				local c = part.Color
				if math.abs(c.R - skin.R) + math.abs(c.G - skin.G) + math.abs(c.B - skin.B) > 0.06 then layers[name] = c; table.insert(keys, name .. c:ToHex()) end
			end
		end
		-- (16 Dec, body-ai-stages) an NPC whose top is a Shirt (Coach Dex: Top = "TankRed") showed bare-chested: its Top
		-- attribute gives the top layer when the torso is not painted
		local topC = Body.TopColor(player:GetAttribute("Top"))
		if typeof(topC) == "Color3" and not layers.UpperTorso then layers.UpperTorso = topC; table.insert(keys, "top" .. topC:ToHex()) end
		return { layers = layers }, "npc|" .. table.concat(keys, ",")
	end
	local fit = nil
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Shirt") and not Body.IsSafeClothing(child) and FIT_BY_SHIRT[child.ShirtTemplate] then
			fit = FIT_BY_SHIRT[child.ShirtTemplate]
			break
		end
	end
	local top = if fit then fit.color else (Body.TopColor(player:GetAttribute("Top")) or Body.TopColor(Body.PlayerTop))
	local sleeves = fit ~= nil and not string.find(fit.id, "^Stringer")
	local shorts = Body.ShortsColor(player:GetAttribute("Shorts"))
	local key = string.format("%s|%s|%s|%s", fit and fit.id or "-", typeof(top) == "Color3" and top:ToHex() or "-",
		tostring(sleeves), typeof(shorts) == "Color3" and shorts:ToHex() or "-")
	return { top = if typeof(top) == "Color3" then top else nil, sleeves = sleeves, shorts = if typeof(shorts) == "Color3" then shorts else nil }, key
end

local function layer(folder: Instance, piece: BasePart, partName: string, color: Color3, clothSA: SurfaceAppearance?)
	local cloth = piece:Clone()
	for _, child in ipairs(cloth:GetChildren()) do child:Destroy() end
	cloth.Name = "Fit" .. partName
	cloth.Size = piece.Size + Vector3.one * padOf(partName)
	cloth.Color = color
	cloth.Material = Enum.Material.SmoothPlastic -- (16 Dec: Fabric's knit grain on a muscle mesh read as a sweater / muscle suit)
	-- (round 3) the fabric keeps the stage's muscle relief (normal map only, tinted): a compression top / shorts that
	-- hug the body, not a flat shell
	if clothSA then
		local sa = clothSA:Clone()
		sa.Color = color
		sa.Parent = cloth
		cloth.Material = Enum.Material.SmoothPlastic
	end
	cloth.CFrame = piece.CFrame
	cloth:SetAttribute("BaseColor", color)
	local weld = Instance.new("Weld")
	weld.Part0 = piece
	weld.Part1 = cloth
	weld.Parent = cloth
	cloth.Parent = folder
end

local rigInfo -- (defined below)
-- SKINS (owner, 14 Dec: alters are gone, it's SKINS only): a worn skin ("Alter" attribute = "Alter_<id>", the skin's
-- SurfaceAppearance in ReplicatedStorage.SkinStages; the torso pieces use its "_T" set) replaces the stage pieces' own
-- maps; no skin = the stage rig's own SurfaceAppearance back. (The skin's maps carry its own normal map, so the stage's
-- baked muscle normals don't show under a skin.)
local SKINS = game:GetService("ReplicatedStorage"):FindFirstChild("SkinStages")
local TORSO = { UpperTorso = true, LowerTorso = true }
local function skinUp(player: Player, st)
	if not st.character or not st.gs or not st.meshOf then return end
	SKINS = SKINS or game:GetService("ReplicatedStorage"):FindFirstChild("SkinStages")
	local worn = st.skin -- (24 Dec) from update: nil while its picture is loading
	if worn == st.skinKey then return end
	local wasWorn = st.skinKey
	st.skinKey = worn
	-- (16 Dec, classic clothes) no skin: buildPieces already gave each uncovered part its own stage's normal map (an SA on a
	-- covered part would hide its Shirt / Pants); only taking a skin OFF needs the parts rebuilt
	if not worn then
		if type(wasWorn) == "string" then st.meshOf = {} end
		return
	end
	local info = rigInfo(st.gs)
	for _, name in ipairs(PARTS) do
		local piece = st.character:FindFirstChild(name)
		if not (piece and piece:IsA("BasePart")) then continue end
		local template
		if worn then
			template = (TORSO[name] and SKINS:FindFirstChild(worn .. "_T")) or SKINS:FindFirstChild(worn)
		else
			local src = st.meshOf[piece] or (info and info.rig and info.rig:FindFirstChild(name)) -- (its own per-muscle stage)
			template = src and skinSA(src)
		end
		if template then
			for _, old in ipairs(piece:GetChildren()) do if old:IsA("SurfaceAppearance") then old:Destroy() end end
			local sa = template:Clone()
			-- (round 3) the stage colour maps are neutral grey (shading only): tinted to the player's own skin (the stock head's
			-- colour), so the body always matches the head and hands
			if not worn and sa:GetAttribute("SkinTint") then
				local head = st.character and st.character:FindFirstChild("Head")
				if head and head:IsA("BasePart") then
					local c = head.Color -- (the maps' skin sits at 0.93 grey: lift the tint by that much)
					sa.Color = Color3.new(math.min(1, c.R / 0.93), math.min(1, c.G / 0.93), math.min(1, c.B / 0.93))
				end
			end
			sa:SetAttribute("BaseColor", sa.Color)
			sa.Parent = piece
		end
	end
	st.character:SetAttribute("SkinDrawn", true) -- (24 Dec, this client only) from now on the clothes are covered
	st.tinted = nil
end

-- (16 Dec, classic clothes) NPCs / trainers: their outfit colours were painted on their plain parts (no longer drawn as
-- fabric layers); on this client they wear a classic set instead (Config.Body.NpcClothes by name; else the default tee +
-- shorts) and their body parts take the head's skin colour
-- (19 Dec, owner: "while im loading, the npcs are naked") the NPC's classic set is put on BEFORE its muscle body is built,
-- and no body is built (skin parts, stage meshes) until its Shirt / Pants textures are loaded on this client: meanwhile it
-- keeps the server's painted outfit. Preloaded once per template; a failed fetch still counts (never stuck plain).
local clothReady: { [string]: any } = {}
local function npcSet(character: Model)
	local sets = Body.NpcClothes or {}
	local h = 0
	for i = 1, #character.Name do h = (h * 31 + string.byte(character.Name, i)) % 997 end
	return sets[(h % math.max(#sets, 1)) + 1] or { shirt = Body.SafeClothes.Shirt, pants = Body.SafeClothes.Pants }
end
local function npcClothes(character: Model)
	local set = npcSet(character)
	if not character:FindFirstChildOfClass("Shirt") then local x = Instance.new("Shirt") x.ShirtTemplate = set.shirt x.Parent = character end
	if not character:FindFirstChildOfClass("Pants") then local x = Instance.new("Pants") x.PantsTemplate = set.pants x.Parent = character end
end
local function clothesReady(character: Model): boolean
	local ready = true
	for _, c in ipairs(character:GetChildren()) do
		local tpl = if c:IsA("Shirt") then c.ShirtTemplate elseif c:IsA("Pants") then c.PantsTemplate else nil
		local fetch = if tpl and tpl ~= "" then game:GetService("ContentProvider"):GetAssetFetchStatus(tpl) else nil
		local busy = fetch == Enum.AssetFetchStatus.Loading or fetch == Enum.AssetFetchStatus.None
		if tpl and tpl ~= "" and (clothReady[tpl] ~= true or busy) then
			ready = false
			if clothReady[tpl] == nil then
				clothReady[tpl] = "loading"
				local item = c
				task.spawn(function()
					pcall(function() game:GetService("ContentProvider"):PreloadAsync({ item }) end)
					clothReady[tpl] = true
				end)
			end
		end
	end
	return ready
end
-- a body whose clothes are not loaded yet is not drawn at all (the stock body under an unloaded Shirt is bare skin; Coach Dex
-- has no Shirt on the server): every part + decal hidden (Transparency, this client) until its clothes are in, then put back
local veiled = setmetatable({}, { __mode = "k" }) -- [character] = { [instance] = transparency }
local function hideUntilDressed(character: Model)
	if veiled[character] then return end
	local saved = {}
	for _, d in ipairs(character:GetDescendants()) do
		if (d:IsA("BasePart") and d.Name ~= "HumanoidRootPart") or d:IsA("Decal") then
			local item: any = d
			saved[d] = item.Transparency
			item.Transparency = 1
		end
	end
	veiled[character] = saved
	-- never stuck hidden: shown again as soon as the clothes are in (or after 15 s whatever happens)
	task.spawn(function()
		local t0 = os.clock()
		while veiled[character] and os.clock() - t0 < 15 do
			task.wait(0.25)
			if clothesReady(character) then break end
		end
		local back = veiled[character]
		if back then
			veiled[character] = nil
			for d, t in pairs(back) do
				local item: any = d
				if item.Parent then item.Transparency = t end
			end
		end
	end)
end
local function showDressed(character: Model)
	local saved = veiled[character]
	if not saved then return end
	veiled[character] = nil
	for d, t in pairs(saved) do
		local item: any = d
		if item.Parent then item.Transparency = t end
	end
end
-- at once, before the build loop reaches them (one body per frame): veil every NPC whose clothes are still loading
-- (StreamingEnabled: NPCs also arrive later, so every arrival is checked the moment it streams in, not only at start)
local function veilIfBare(m: Instance, isNpc: boolean)
	if not m:IsA("Model") or not m:FindFirstChildOfClass("Humanoid") then return end
	if isNpc then npcClothes(m) end
	if not clothesReady(m) then hideUntilDressed(m) end
end
task.defer(function()
	for _, folderName in ipairs({ "NPCs", "LocalTrainers", "HallStatues" }) do
		local folder = workspace:WaitForChild(folderName, 10)
		if folder then
			folder.ChildAdded:Connect(function(m) task.defer(veilIfBare, m, true) end)
			for _, m in ipairs(folder:GetChildren()) do veilIfBare(m, true) end
		end
	end
end)
do -- (24 Dec) players: not seen until they wear the game's clothes (Shared.DressedFirst); from the start, not after the folders above
	local DressedFirst = require(Shared:WaitForChild("DressedFirst")) :: any
	local function first(c: Model) if not DressedFirst.Watch(c) then task.defer(veilIfBare, c, false) end end
	local function watchPlayer(p: Player)
		p.CharacterAdded:Connect(first)
		if p.Character then first(p.Character) end
	end
	Players.PlayerAdded:Connect(watchPlayer)
	for _, p in ipairs(Players:GetPlayers()) do watchPlayer(p) end
end
-- the default sets start downloading at once (NPCs' safe set, the players' default tank + shorts)
task.spawn(function()
	local list = {}
	for _, pair in ipairs({ { "Shirt", Body.SafeClothes.Shirt }, { "Pants", Body.SafeClothes.Pants },
		{ "Shirt", "rbxassetid://17424992678" }, { "Pants", "rbxassetid://91812183024408" } }) do
		local x = Instance.new(pair[1]) :: any
		if pair[1] == "Shirt" then x.ShirtTemplate = pair[2] else x.PantsTemplate = pair[2] end
		table.insert(list, x)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
	for _, x in ipairs(list) do clothReady[if x:IsA("Shirt") then x.ShirtTemplate else x.PantsTemplate] = true end
end)

-- (22 Dec, body-limbs) bare legs: a trainer got his muscle body + skin colour first and his shorts colour up to half a second (busy
-- game: seconds) later, from a loop. The shorts now go on in the SAME step as the body; the loop below only keeps them on.
local SHORTS_BLACK = Color3.fromRGB(46, 46, 52) -- (22 Dec, owner: "Fix hands + shorts") charcoal: near-black (17, 17, 19) hid every thigh muscle
local function shortsUp(character: Model)
	local safe = Body.SafeClothes
	local wantId = safe and Body.TemplateId(safe.Pants) or ""
	local pants = character.Parent and character:FindFirstChildOfClass("Pants")
	if pants and DarkOutfit.Legs(character) then return end -- (24 Dec) long pants: the whole leg is cloth, done there
	-- (20 Dec) the thighs too: the shorts template's black block only reaches the top band of the R15 thigh UVs, the
	-- rest is see-through, so a skin-coloured thigh read as skin under a black band (stock Robloxian 2.0: black to the knee)
	if pants and Body.TemplateId(pants.PantsTemplate) == wantId then
		-- (NPCs: their outfit is read from part colours, so only the LowerTorso there, as before)
		local list = { "LowerTorso", "LeftUpperLeg", "RightUpperLeg" } -- (round 5: round 3 kept after blind A/B) was round 4: -- (round 4) thighs keep skin: the stage thigh UVs draw the shorts band down to a hem above the knee
		for _, n in ipairs(list) do
			local p = character:FindFirstChild(n)
			if p and p:IsA("BasePart") and p.Color ~= SHORTS_BLACK then p.Color = SHORTS_BLACK end
		end
		-- (20 Dec) the classic Pants project onto the big stage LowerTorso by position, not by its UVs: the hip tops
		-- that stick out past the thighs drew the torso colour (skin lumps over the shorts). A map-less SurfaceAppearance
		-- turns classic clothing off on the LT, so it shows its own shorts-black colour (buildPieces keeps "ShortsFlat")
		local alter = if character:GetAttribute("SkinDrawn") then "drawn" else nil -- (24 Dec) not while its picture is loading
		-- (22 Dec) the thighs too: the black Pants texture times the crease shading was flat black
		for _, n in ipairs(list) do
			local lt = character:FindFirstChild(n)
			if lt and lt:IsA("MeshPart") and not lt:FindFirstChild("ShortsFlat") and not (type(alter) == "string" and alter ~= "") then
				local other = lt:FindFirstChildOfClass("SurfaceAppearance")
				if other then other:Destroy() end
				local sa = Instance.new("SurfaceAppearance")
				sa.Name = "ShortsFlat"
				sa.Parent = lt
			end
		end
		-- (round 4) shorts hem above the knee: the stage thighs' UVs put the shorts above the hem line at v < .41 and the
		-- knee below it; a SurfaceAppearance (Body.ShortsHem, Overlay alpha) draws black there and lets the skin colour show
		-- below (classic Pants composite read grey on the stage thighs). Not on Alter skins.
		local hem = nil -- (round 5) hem overlay off: round 3 meshes keep painted black thighs. was: game:GetService("ReplicatedStorage").Shared.Config.Body:FindFirstChild("ShortsHem")
		if hem and not (type(alter) == "string" and alter ~= "") then
			for _, n in ipairs({ "LeftUpperLeg", "RightUpperLeg" }) do
				local p = character:FindFirstChild(n)
				if p and p:IsA("MeshPart") and not p:FindFirstChild("ShortsHem") then
					local other = p:FindFirstChildOfClass("SurfaceAppearance")
					if other then other:Destroy() end
					hem:Clone().Parent = p
				end
			end
		end
	else
		for _, n in ipairs({ "LowerTorso", "LeftUpperLeg", "RightUpperLeg" }) do
			local lt = character:FindFirstChild(n)
			local sa = lt and lt:FindFirstChild("ShortsFlat")
			if sa then sa:Destroy() end
		end
		for _, n in ipairs({ "LeftUpperLeg", "RightUpperLeg" }) do
			local p = character:FindFirstChild(n)
			local h = p and p:FindFirstChild("ShortsHem")
			if h then h:Destroy() end
		end
	end
end

local function dressNpc(player, character: Model, st)
	if not (typeof(player) == "table" and (player :: any).npc) or st.npcDressed == character then return end
	st.npcDressed = character
	local head = character:FindFirstChild("Head")
	local skin = head and head:IsA("BasePart") and head.Color
	if skin then for _, name in ipairs(PARTS) do local p = character:FindFirstChild(name) if p and p:IsA("BasePart") and not p:GetAttribute("Dyed") then p.Color = skin end end end
	npcClothes(character)
	shortsUp(character) -- (never one frame of bare legs)
	-- (17 Dec, play test: NPCs showed bare torsos) the pieces were built before these clothes existed, so their stage normal
	-- maps (an SA turns the clothes off) stayed on covered parts: rebuild the pieces with the clothes known
	st.meshOf = {}
end

local function dressUp(player: Player, character: Model, st)
	local folder = st.folder
	if not folder then return end
	local outfit, key = outfitOf(player, character)
	if key == st.dressKey then return end
	st.dressKey = key
	for _, child in ipairs(folder:GetChildren()) do
		if child.Name:sub(1, 3) == "Fit" then child:Destroy() end
	end
	local function put(partName: string, color: Color3?)
		local piece = folder:FindFirstChild("Stage" .. partName)
		if color and piece and piece:IsA("BasePart") and not folder:FindFirstChild("Fit" .. partName) then layer(folder, piece, partName, color, st.cloth and st.cloth[partName]) end
	end
	if outfit.layers then
		for name, color in pairs(outfit.layers) do put(name, color) end
		return
	end
	put("UpperTorso", outfit.top)
	if outfit.sleeves then for _, name in ipairs(SLEEVES) do put(name, outfit.top) end end
	for _, name in ipairs(SHORTS_PARTS) do put(name, outfit.shorts) end
end

-- the rig's joints per stage: { rig, motors = { [name] = { c0 = Vector3, c1 = Vector3 } }, rootY, neckY } (rig ground = y 0)
local rigCache = {}
function NEW_SET.again() -- (each body changes on its next round: the set's name is in its partKey)
	stagesFolder = NEW_SET.pick()
	table.clear(rigCache)
end
NEW_SET.old:GetAttributeChangedSignal("NewBodies"):Connect(NEW_SET.again)
function NEW_SET.came(child) if child.Name == NEW_SET.name then child:WaitForChild("GS25", 120) NEW_SET.again() end end -- (it came later than the wait)
ReplicatedStorage.ChildAdded:Connect(NEW_SET.came)
if not NEW_SET.on and ReplicatedStorage:FindFirstChild(NEW_SET.name) then task.spawn(NEW_SET.came, ReplicatedStorage[NEW_SET.name]) end
function rigInfo(gs: number)
	local cached = rigCache[gs]
	if cached ~= nil then return cached or nil end
	local rig = stagesFolder:FindFirstChild("GS" .. gs)
	local hrp = rig and rig:FindFirstChild("HumanoidRootPart")
	local torso = rig and rig:FindFirstChild("UpperTorso")
	if not (hrp and torso) then rigCache[gs] = false return nil end
	local info = { rig = rig, motors = {}, rootY = hrp.Position.Y }
	for name, p1 in pairs(JOINTS) do
		local part = rig:FindFirstChild(p1)
		local motor = part and part:FindFirstChild(name)
		if not (motor and motor:IsA("Motor6D")) then rigCache[gs] = false return nil end
		info.motors[name] = { c0 = motor.C0.Position, c1 = motor.C1.Position, turn = if NEW_SET.on then motor.C0.Rotation else CFrame.identity }
	end
	info.side, info.inner = rig:GetAttribute("Side"), rig:GetAttribute("Inner")
	info.kneeY = (rig.LeftLowerLeg.CFrame * CFrame.new(info.motors.LeftKnee.c1)).Position.Y
	info.neckY = (torso.CFrame * CFrame.new(info.motors.Neck.c0)).Position.Y
	-- ankle point to sole of the stage's own foot (the stock foot replaces it: the body is lifted by the difference)
	local foot = rig:FindFirstChild("LeftFoot")
	info.footDrop = info.motors.LeftAnkle.c1.Y + (if foot and foot:IsA("BasePart") then foot.Size.Y / 2 else 0)
	-- (20 Dec) the grown rigs' soles sit 0.2-0.3 above the rig ground (GS0: 0): the drawn body floated that much x s
	local sole = math.huge
	for _, n in ipairs({ "LeftFoot", "RightFoot" }) do
		local f = rig:FindFirstChild(n)
		if f and f:IsA("BasePart") then sole = math.min(sole, f.Position.Y - f.Size.Y / 2) end
	end
	info.soleY = if sole < math.huge then sole else 0
	rigCache[gs] = info
	return info
end

-- (16 Dec, owner: "remember, people can train muscles unbalancedly") every stage piece follows ITS OWN muscles: a body with big
-- arms and small legs wears the arm pieces of a bigger stage. The joints (the skeleton) stay the whole body's stage.
local PART_MUSCLES = {
	UpperTorso = { "UpperChest", "MidChest", "FrontDelts", "SideDelts", "RearDelts", "Lats", "Traps", "Rhomboids", "Abs", "Obliques" },
	LowerTorso = { "Glutes", "LowerBack", "Abs", "Obliques" },
	UpperArm = { "Biceps", "Triceps", "FrontDelts", "SideDelts" }, LowerArm = { "Forearms" }, Hand = { "Forearms" },
	UpperLeg = { "Quads", "Hamstrings", "Glutes" }, LowerLeg = { "Calves" }, Foot = { "Calves" },
}
local function musclesOf(partName: string) return PART_MUSCLES[partName] or PART_MUSCLES[(partName:gsub("^Left", ""):gsub("^Right", ""))] end

-- (19 Dec, owner: "even when i train chest so much, my chest havent grow") the stage meshes only change at GS 6/9/13/17/20/24
-- (every stage between uses the same mesh): inside a mesh tier a part SWELLS (width + depth) with how far its own muscles lead
-- the whole body, plus a little with the body's way to the next tier. Max +30%.
local MESH_TIERS = { 0, 6, 9, 13, 17, 20, 24, 26 }
local function swellOf(player: Player, only: { string }, r: number): number
	local looks = MuscleRig.Decode(player:GetAttribute("MuscleG"))
	local sum, n, most, all, an = 0, 0, 0, 0, 0
	for _, v in pairs(looks) do all += math.clamp(v, 0, 1) an += 1 end
	for _, id in ipairs(only) do local v = looks[id] if v then v = math.clamp(v, 0, 1) sum += v n += 1 most = math.max(most, v) end end
	if n == 0 or an == 0 then return 0 end
	local mean = sum / n
	local lead = math.max(0, mean + (most - mean) * 0.5 - all / an)
	local lo, hi = 0, 6
	for i = 1, #MESH_TIERS - 1 do if r >= MESH_TIERS[i] then lo, hi = MESH_TIERS[i], MESH_TIERS[i + 1] end end
	local frac = math.clamp((r - lo) / (hi - lo), 0, 1)
	return math.clamp(lead * 2.5 + frac * 0.06, 0, 0.3)
end

-- (19 Dec b, owner: chest training must show like arms + legs) the UpperTorso's own two swells: depth = the chest's lead over
-- the body (pecs), width = the lats' + side delts' lead (V-taper) plus a little chest (pec width). The waist (LowerTorso) is not
-- in it: tight waist, flat abs, the width sits up in the chest / lats.
local function groupLead(looks, ids: { string }, bodyMean: number): number
	local sum, n, most = 0, 0, 0
	for _, id in ipairs(ids) do local v = looks[id] if v then v = math.clamp(v, 0, 1) sum += v n += 1 most = math.max(most, v) end end
	if n == 0 then return 0 end
	return math.max(0, (sum / n + most) / 2 - bodyMean)
end
local function torsoSwell(player: Player): (number, number)
	local looks = MuscleRig.Decode(player:GetAttribute("MuscleG"))
	local all, an = 0, 0
	for _, v in pairs(looks) do all += math.clamp(v, 0, 1) an += 1 end
	if an == 0 then return 0, 0 end
	local bodyMean = all / an
	local chest = groupLead(looks, { "UpperChest", "MidChest" }, bodyMean)
	local back = groupLead(looks, { "Lats", "Rhomboids", "Traps" }, bodyMean)
	local delts = groupLead(looks, { "SideDelts", "FrontDelts", "RearDelts" }, bodyMean)
	local depth = math.clamp(chest * 5 + back * 0.8, 0, 0.3)
	local width = math.clamp(back * 1.2 + delts * 1 + chest * 0.8, 0, 0.15) -- (big, not wide: capped)
	return width, depth
end

local function rawStage(player: Player, only: { string }?): number?
	local looks = MuscleRig.Decode(player:GetAttribute("MuscleG"))
	local sum, n, most = 0, 0, 0
	if only then for _, id in ipairs(only) do local v = looks[id] if v then v = math.clamp(v, 0, 1) sum += v n += 1 most = math.max(most, v) end end
	else for _, v in pairs(looks) do sum += math.clamp(v, 0, 1) n += 1 end end
	if n == 0 then return nil end
	-- (14 Dec replan: body stage = Growth Spurt) the look is read back through Muscles.LookCurve (x = Growth Spurt 0-25),
	-- so a full GS12 look shows body 12, and the stage creeps up with the look inside a spurt
	-- (19 Dec, owner: "even when i train chest so much, my chest havent grow") a part's stage leans to its most trained
	-- muscle: mean + half the gap to the max (the torso averages 10 muscles, chest is 2 of them: chest alone never showed)
	local mean = sum / n
	local look = math.clamp(if only then mean + (most - mean) * 0.5 else mean, LOOK_FROM, LOOK_TO)
	local pts = LOOK_CURVE
	for i = 2, #pts do
		local a, b = pts[i - 1], pts[i]
		if look <= b[2] then return math.clamp(a[1] + (b[1] - a[1]) * (look - a[2]) / math.max(b[2] - a[2], 1e-6), 0, MAX_STAGE) end
	end
	return MAX_STAGE
end

-- (14 Dec fix) Roblox's avatar joint upgrade: characters' joints are AnimationConstraints (the joint = its two
-- RigAttachments' CFrames), not Motor6Ds (C0 / C1). Both are read and written the same way below.
local function isJoint(j: Instance?): boolean
	if not j then return false end
	if j:IsA("Motor6D") then return true end
	return j:IsA("AnimationConstraint") and (j :: any).Attachment0 ~= nil and (j :: any).Attachment1 ~= nil
end
local function getJ(j: any): (CFrame, CFrame)
	if j:IsA("Motor6D") then return j.C0, j.C1 end
	return j.Attachment0.CFrame, j.Attachment1.CFrame
end
local function setJ(j: any, c0: CFrame, c1: CFrame)
	if j:IsA("Motor6D") then j.C0, j.C1 = c0, c1 return end
	if j.Attachment0.CFrame ~= c0 then j.Attachment0.CFrame = c0 end
	if j.Attachment1.CFrame ~= c1 then j.Attachment1.CFrame = c1 end
end
-- (14 Dec v4) the new joints store attachment CFrames at lower precision: a value we wrote reads back a hair different, and
-- the exact compare took our own stage joints for "the server rebuilt them" every tick (the skeleton crept). Near = same.
-- root to tips: each joint after its parent part's joint (the anchored-body placement walks this order)
local CHAIN = { "Root", "Waist", "Neck", "LeftShoulder", "LeftElbow", "LeftWrist", "RightShoulder", "RightElbow", "RightWrist",
	"LeftHip", "LeftKnee", "LeftAnkle", "RightHip", "RightKnee", "RightAnkle" }
local function near(a: CFrame, b: CFrame): boolean
	return (a.Position - b.Position).Magnitude < 1e-3 and a.Rotation:FuzzyEq(b.Rotation, 1e-3)
end
local function motorsOf(character: Model)
	local list = {}
	for name, p1 in pairs(JOINTS) do
		local part = character:FindFirstChild(p1)
		local motor = part and part:FindFirstChild(name)
		if not isJoint(motor) then return nil end
		list[name] = motor
	end
	return list
end

-- [character] = { gs, s, hip, folder, orig = { [name] = { c0, c1 } }, written = { [name] = { c0, c1 } }, hidden = { [part] = transparency } }
local states = setmetatable({}, { __mode = "k" })

local PROXIMAL = {} -- [partName] = motor name whose Part1 it is
for motorName, p1 in pairs(JOINTS) do PROXIMAL[p1] = motorName end
local PART0 = { -- motor name -> its Part0
	Root = "HumanoidRootPart", Waist = "LowerTorso", Neck = "UpperTorso", LeftShoulder = "UpperTorso", RightShoulder = "UpperTorso",
	LeftElbow = "LeftUpperArm", RightElbow = "RightUpperArm", LeftWrist = "LeftLowerArm", RightWrist = "RightLowerArm",
	LeftHip = "LowerTorso", RightHip = "LowerTorso", LeftKnee = "LeftUpperLeg", RightKnee = "RightUpperLeg",
	LeftAnkle = "LeftLowerLeg", RightAnkle = "RightLowerLeg" }

-- (16 Dec, owner: "make the character wear classic shirt and classic pants") the stage mesh goes ON the character's own body
-- parts (MeshPart:ApplyMesh, this client only) instead of separate pieces over hidden parts: Roblox draws classic Shirt / Pants
-- only on real body parts, so the player's own clothes (or the game's default tee + shorts) now show on the muscle body.
-- Each part sits at st.off[name] from its skeleton place (per-muscle stages) plus st.extra[name] (contact squash): the
-- joints carry that offset (c0 / c1 minus the part's offset), so animations still turn the parts about the skeleton joints.
local function offsetsOf(info, s: number, partStages)
	local offs, owns = {}, {}
	for _, name in ipairs(PARTS) do
		local own = partStages and partStages[name] and rigInfo(partStages[name]) or info
		local k = s * info.neckY / own.neckY
		local pm = PROXIMAL[name]
		offs[name] = if own ~= info and pm and info.motors[pm] and own.motors[pm] then info.motors[pm].c1 * s - own.motors[pm].c1 * k else Vector3.zero
		if own ~= info then owns[name] = { info = own, k = k } end
	end
	return offs, owns
end

-- (22 Dec) stage 0 is the exact stock body again: a grown arm on the still-stock torso floated off the shoulder (Doctor ARMGAP),
-- so it sits this much further in (rig studs). Stock arm on stock torso: untouched.
local STOCK_TUCK = 0.18
local function writeJoints(st)
	local info, s, motors, o = st.info, st.s, st.motors, st.orig
	if not (info and s and motors and o and st.off) then return end
	local function off(name: string): Vector3 return (st.off[name] or Vector3.zero) + (st.extra and st.extra[name] or Vector3.zero) end
	for name, motor in pairs(motors) do
		if not motor.Parent then continue end
		local r = info.motors[name]
		local p0, p1 = PART0[name], JOINTS[name]
		local c0, c1
		if name == "Root" then
			c0, c1 = CFrame.new(0, st.groundY + s * info.rootY + st.lift, 0), CFrame.new(r.c1 * s - off(p1))
		elseif name == "Neck" then
			-- (19 Dec, owner: "their head is in their body") an upper torso drawn from its own stage carries the neck at
			-- that stage's point too (as the wrists): else a bigger traps/chest stage swallows the head
			local ow = st.own and st.own[p0]
			local oj = ow and ow.info.motors[name]
			local c0v = if oj then oj.c0 * ow.k - (st.extra and st.extra[p0] or Vector3.zero) else r.c0 * s - off(p0)
			c0, c1 = CFrame.new(c0v), o.Neck.c1 -- (the player's own head keeps its own neck point)
		else
			-- (18 Dec, owner: a trainer's hand floated off his arm) a part drawn from its own stage (per-muscle growth) carries
			-- the next joint at ITS stage's point (the wrist at the end of that stage's forearm), not the body stage's
			local ow = st.own and st.own[p0]
			local oj = ow and ow.info.motors[name]
			local c0v = if oj then oj.c0 * ow.k - (st.extra and st.extra[p0] or Vector3.zero) else r.c0 * s - off(p0)
			if name == "LeftShoulder" or name == "RightShoulder" then
				local oa = st.own and st.own[p1]
				local trunk, arm = ow and ow.info or info, oa and oa.info or info
				if trunk.side and arm.inner then -- (the new bodies)
					if trunk ~= arm then
						local kt, ka = ow and ow.k or s, oa and oa.k or s
						local st_, sa, inn = trunk.side * kt, arm.side * ka, arm.inner * ka
						local x = math.abs(arm.motors[name].c0.X) * ka + st_ + (inn - sa) * st_ / sa - inn
						c0v = Vector3.new(math.sign(c0v.X) * x, c0v.Y, c0v.Z)
					end
				elseif trunk.rig.Name == "GS0" and arm.rig.Name ~= "GS0" then
					c0v -= Vector3.new(math.sign(c0v.X) * STOCK_TUCK * s, 0, 0)
				end
			end
			c0, c1 = CFrame.new(c0v) * (oj or r).turn, CFrame.new(r.c1 * s - off(p1))
		end
		setJ(motor, c0, c1)
		local r0, r1 = getJ(motor)
		st.written[name] = { c0 = r0, c1 = r1 }
	end
end

-- (16 Dec) a SurfaceAppearance on a body part turns its classic clothing off (Roblox): the stage's normal map goes only on
-- parts no Shirt / Pants covers (a Shirt: torso + arms; Pants: lower torso + legs)
local SHIRT_PARTS = { UpperTorso = true, LowerTorso = true, LeftUpperArm = true, RightUpperArm = true, LeftLowerArm = true, RightLowerArm = true, LeftHand = true, RightHand = true }
local PANTS_PARTS = { LowerTorso = true, LeftUpperLeg = true, RightUpperLeg = true, LeftLowerLeg = true, RightLowerLeg = true, LeftFoot = true, RightFoot = true }
local ContentProvider = game:GetService("ContentProvider")
-- (22 Dec, round 48: FREEZE FIX) applying a mesh this client does not hold in memory blocks the whole game ~0.33 s (seen: 5.6 s for
-- one part). The old list marked a mesh "loaded" when its download STARTED, so the next body on that stage applied it cold, part
-- after part. A loaded mesh nobody wears also goes cold again within seconds in a busy game (GetAssetFetchStatus still says
-- Success). So: load right before use, then finish that body at once (wakeUp); a load counts for FRESH seconds only.
local FRESH = 2
-- (23 Dec) when its meshes finished loading is kept per body: st.ready[stage part], see load
local wakeUp: (any, Model) -> ()
local function stageMeshes(st, character: Model, info, partStages, up: number) -- the stage parts this body needs and does not wear yet
	local list = {}
	for _, name in ipairs(PARTS) do
		local own = info
		if partStages and partStages[name] then own = rigInfo(math.min(partStages[name] + up, MAX_STAGE)) or info end
		local part, worn = character:FindFirstChild(name), st.meshOf or {}
		local src = own.rig:FindFirstChild(name)
		local bare = own.rig:FindFirstChild("Bare") and own.rig.Bare:FindFirstChild(name)
		if part and worn[part] ~= nil and (worn[part] == src or worn[part] == bare) and st.meshIdOf and (part :: MeshPart).MeshId == st.meshIdOf[part] then continue end
		if src and src:IsA("MeshPart") then table.insert(list, src) end
		if bare and bare:IsA("MeshPart") then table.insert(list, bare) end
	end
	return list
end
-- (23 Dec, vanished body) a download that never answers no longer holds a body up for good: after LOAD_LIMIT the old body simply
-- stays and we look again; the request itself runs on. A "Failure" is not believed (it can stay for the whole visit after the file
-- has arrived): ApplyMesh is the judge. If it errors, that one part keeps its old mesh and size, next try after LOAD_RETRY.
-- Downloaded is not enough: a body put on meshes no character has worn yet and was gone for half a second (every growth spurt). So the
-- new ones first stand under the floor as a character (Shared.BodyMeshKeeper); the old body stays on until then.
local Keeper: any = nil -- (the loop near the end of this script fetches it)
local LOAD_LIMIT, LOAD_RETRY, ASK_AGAIN = 12, 20, 60
local asked = {} -- [stage part] = when its download was asked for (nil = no request running)
local function meshNumber(id: any): string return string.match(tostring(id), "(%d%d%d%d+)%D*$") or tostring(id) end
local function fetch(list): boolean -- true = every mesh got its answer
	local ask, byNumber, t0, running = {}, {}, os.clock(), false
	for _, src in ipairs(list) do
		if t0 - (asked[src] or -math.huge) > ASK_AGAIN then
			local n = meshNumber(src.MeshId) -- (a stage part and its Bare twin share one mesh: both are answered at once)
			byNumber[n] = byNumber[n] or {}
			table.insert(byNumber[n], src)
			table.insert(ask, src)
		end
	end
	if #ask > 0 then
		for _, src in ipairs(ask) do asked[src] = t0 end
		running = true
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync(ask, function(id)
					for _, src in ipairs(byNumber[meshNumber(id)] or {}) do asked[src] = nil end
				end)
			end)
			for _, src in ipairs(ask) do if asked[src] == t0 then asked[src] = nil end end
			running = false
		end)
	end
	for _, src in ipairs(list) do
		while asked[src] do
			if os.clock() - t0 > LOAD_LIMIT then return false end
			task.wait()
		end
	end
	local t1 = os.clock()
	while running and os.clock() - t1 < 1 do task.wait() end -- (the muscle pictures: a moment more, so they don't pop in later)
	return true
end
-- a gap in this body could be seen: yours; anybody else's when it is drawn and close, three of them at a time
local warming = 0
local function seesGap(character: Model): boolean
	if character == Players.LocalPlayer.Character then return true end
	local torso = character:FindFirstChild("UpperTorso") :: BasePart?
	return torso ~= nil and warming < 3 and torso.LocalTransparencyModifier < 1
		and (torso.Position - workspace.CurrentCamera.CFrame.Position).Magnitude < 60
end
local function dressed(character: Model, st): boolean -- every piece still shows the mesh we put on (not a new character, not one the server just reset)
	for _, name in ipairs(PARTS) do
		local part = character:FindFirstChild(name)
		if part and not (st.meshIdOf and (part :: MeshPart).MeshId == st.meshIdOf[part]) then return false end
	end
	return true
end
local function load(st, list, warmFor: Model?): boolean -- true = these meshes can go on this body now; warmFor = it keeps its old ones on until these are ready
	local t0 = os.clock()
	if not fetch(list) then return false end
	if Keeper and warmFor and seesGap(warmFor) then
		st.waits = (st.waits or 0) + 1
		warming += 1
		local ok, err = pcall(Keeper.WarmUp, list, if warmFor == Players.LocalPlayer.Character then warmFor else nil, function() return not dressed(warmFor, st) end)
		warming -= 1
		if not ok then warn("[StageBody] warm up: " .. tostring(err)) end
	end
	if os.clock() - t0 > 1 and not fetch(list) then return false end -- (a file goes cold within seconds, and a cold one freezes the game: once more, quick)
	st.ready = st.ready or {}
	for _, src in ipairs(list) do st.ready[src] = os.clock() end
	return true
end
local function fresh(st, list): boolean
	for _, src in ipairs(list) do if os.clock() - (st.ready and st.ready[src] or -math.huge) > FRESH then return false end end
	return true
end
-- (26 Dec, new bodies) a limb the clothes leave bare (Body.BareParts: the tank's arms, the shorts' shins and feet) is drawn without the clothing
-- picture by a map-less SurfaceAppearance, as "ShortsFlat" on the thighs (the old shapes had a skin map there). Roblox paints ALL clothes of a body
-- on one shared picture, the arms' pieces beside the trunk's, and the new shapes read a hair past their own piece: a ragged skin-coloured line down
-- the shirt, black dashes on the arm, half a trouser leg on the trainers. So the arms' unused piece also gets the tank's own shade (ArmShade).
NEW_SET.limbs = { LeftUpperArm = true, RightUpperArm = true, LeftLowerArm = true, RightLowerArm = true, LeftHand = true, RightHand = true,
	LeftLowerLeg = false, RightLowerLeg = false, LeftFoot = false, RightFoot = false } -- true = arm
function NEW_SET.plain(part): SurfaceAppearance
	local sa = Instance.new("SurfaceAppearance")
	sa.Name = "PlainSkin"
	sa.Destroying:Connect(function() task.defer(function() -- (whoever takes it off, a skin or a statue's stone: the arm never shows the shade itself)
		if part:GetAttribute("ArmShade") and not part:FindFirstChild("PlainSkin") then part:SetAttribute("ArmShade", nil) part.TextureID = "" end
	end) end)
	return sa
end
function NEW_SET.shade(character: Model)
	local shirt = character:FindFirstChildOfClass("Shirt")
	local bare = shirt and Body.BareParts and Body.BareParts[Body.TemplateId(shirt.ShirtTemplate)]
	local shade = if not (bare and bare.LeftUpperArm) then "" elseif shirt.Color3.R < 0.7 then "rbxasset://textures/ui/AvatarExperience/AvatarExperienceSkyboxDarkTheme.png" else "rbxasset://textures/ui/InGameMenu/WhiteSquare.png"
	for name, arm in pairs(NEW_SET.limbs) do
		local part: any = arm and character:FindFirstChild(name)
		if part and part:FindFirstChild("PlainSkin") and part.TextureID ~= shade then part:SetAttribute("ArmShade", if shade ~= "" then true else nil) part.TextureID = shade end
	end
end
-- (three gym members, and people of the closed worlds) classic clothes with sleeves and trousers: our new limbs don't follow the picture's pieces
-- (skin bands round the jeans, holes in the sleeves). Those limbs wear one whole colour of the same clothes; trunk and shoes keep the picture.
-- By template: a colour = cloth, false = bare skin.
NEW_SET.cloth = {
	["382537700"] = { UpperArm = Color3.fromRGB(0, 196, 162), LowerArm = false, Hand = false }, -- Kira's top
	["382538058"] = { UpperArm = Color3.fromRGB(24, 74, 36), LowerArm = false, Hand = false }, -- the green number 8 shirt (Marcus, Ned)
	["382538502"] = { LowerTorso = Color3.fromRGB(38, 38, 40), UpperLeg = Color3.fromRGB(38, 38, 40), LowerLeg = Color3.fromRGB(38, 38, 40) }, -- black jeans
	["4637601291"] = { LowerTorso = Color3.fromRGB(42, 46, 66), UpperLeg = Color3.fromRGB(42, 46, 66), LowerLeg = Color3.fromRGB(42, 46, 66) }, -- blue jeans
}
function NEW_SET.dye(name: string, shirt, pants): any
	local limb = string.gsub(string.gsub(name, "Left", ""), "Right", "")
	for _, id in { shirt and Body.TemplateId(shirt.ShirtTemplate) or "", pants and Body.TemplateId(pants.PantsTemplate) or "" } do
		local c = NEW_SET.cloth[id]
		if c and c[limb] ~= nil then return c[limb] end
	end
	return nil
end
local function buildPieces(character: Model, st, info, s: number, partStages)
	st.base = {}
	st.fit, st.extra = nil, nil
	st.meshOf = st.meshOf or {}
	local shirt, pants = character:FindFirstChildOfClass("Shirt"), character:FindFirstChildOfClass("Pants")
	local skinned = st.skin ~= nil
	if not skinned and character:GetAttribute("SkinDrawn") then character:SetAttribute("SkinDrawn", nil) end -- (24 Dec) the skin comes off: its clothes go on in this step
	local long = pants ~= nil and DarkOutfit.Shown(character) -- (24 Dec) long pants cover the shins and feet too
	-- (24 Dec) skinned: see above, from st.skin
	-- (its meshes are loaded: update() loads them right before it comes here)
	if not character.Parent then return end
	shortsUp(character) -- shorts colour before the first new mesh shows
	for _, name in ipairs(PARTS) do
		-- (16 Dec, per-muscle) the part's own stage, sized to this body's height
		local own = st.own and st.own[name] and st.own[name].info or info -- (one set per body, also when the switch flips halfway)
		local k = s * info.neckY / own.neckY
		local src = own.rig:FindFirstChild(name)
		-- (17 Dec, owner: "they dont match at all, even the definition"): a part no clothing covers wears the Blender
		-- lineup's own mesh + 1024 normal atlas (rig.Bare). The classic-template version (clothes need its UVs) only gets
		-- ~220 px for the whole torso front: its normals smeared the muscles. Skins are painted for the template: keep it.
		local function bareIn0(item, prop)
			local id = typeof(item) == "Instance" and Body.TemplateId(item[prop]) or ""
			local bare = Body.BareParts and Body.BareParts[id]
			return bare and bare[name]
		end
		local covered0 = (long and PANTS_PARTS[name]) or (shirt and SHIRT_PARTS[name] and not bareIn0(shirt, "ShirtTemplate")) or (pants and PANTS_PARTS[name] and not bareIn0(pants, "PantsTemplate"))
		local bareSet = not covered0 and not skinned and own.rig:FindFirstChild("Bare")
		if bareSet and bareSet:FindFirstChild(name) then src = bareSet[name] end
		local part = character:FindFirstChild(name)
		if src and src:IsA("MeshPart") and part and part:IsA("MeshPart") then
			st.waitTill, st.kept = st.waitTill or {}, st.kept or {}
			local keep = (st.waitTill[part] or 0) > os.clock()
			if not keep and (st.meshOf[part] ~= src or not st.meshIdOf or part.MeshId ~= st.meshIdOf[part]) then
				-- (22 Dec, round 48: INVISIBLE CHEST) once in a while a stage mesh on a part with the avatar's clothing cage drew
				-- nothing for the whole session (stage 21 torso, every body that wore it). Players' layered clothes are stripped
				-- (BodyService), so the cage has no job: take it off before the mesh goes on (removing it later does not help).
				local cage = part:FindFirstChildOfClass("WrapTarget")
				if cage and not character:FindFirstChildWhichIsA("WrapLayer", true) then cage:Destroy() end
				local t0 = os.clock()
				local ok, err = pcall(function() part:ApplyMesh(src) end)
				if not ok then warn("[StageBody] ApplyMesh " .. name .. ": " .. tostring(err)) end
				-- (22 Dec, body-limbs) a failed swap was marked done, so that part kept the plain stock mesh for good: try it again next pass
				if not ok then
					st.ready[src] = nil
					st.waitTill[part] = os.clock() + LOAD_RETRY
					st.retry = true
					keep = true
				end
				st.meshOf[part] = if ok then src else nil
				st.meshIdOf = st.meshIdOf or {}
				st.meshIdOf[part] = part.MeshId -- (what the part reads back after ApplyMesh: the server's own mesh differs)
				if os.clock() - t0 > 0.008 then task.wait() end -- (loaded meshes swap in the same frame: no half-grown body)
			end
			if keep then
				local old = st.kept[part]
				if old and old.id == part.MeshId then part.Size = old.size end
				st.base[name] = part.Size
				continue
			end
			local function bareIn(item, prop)
				local id = typeof(item) == "Instance" and Body.TemplateId(item[prop]) or ""
				local bare = Body.BareParts and Body.BareParts[id]
				return bare and bare[name]
			end
			local covered = (long and PANTS_PARTS[name]) or (shirt and SHIRT_PARTS[name] and not bareIn(shirt, "ShirtTemplate")) or (pants and PANTS_PARTS[name] and not bareIn(pants, "PantsTemplate"))
			local has = part:FindFirstChildOfClass("SurfaceAppearance")
			local dye = if NEW_SET.on and not skinned then NEW_SET.dye(name, shirt, pants) else nil
			if dye or part:GetAttribute("Dyed") then -- (off again: the skin's colour)
				local face = character:FindFirstChild("Head")
				part.Color = dye or (if face and face:IsA("BasePart") then face.Color else part.Color)
				part:SetAttribute("Dyed", if dye then true else nil)
			end
			if dye ~= nil then
				if has and has.Name ~= "PlainSkin" then has:Destroy() end
				if not part:FindFirstChild("PlainSkin") then NEW_SET.plain(part).Parent = part end
			elseif covered then
				if has and has.Name ~= "ShortsFlat" and has.Name ~= "ShortsHem" then has:Destroy() end
			elseif NEW_SET.on and not skinned and NEW_SET.limbs[name] ~= nil and not skinSA(src) then
				if has and has.Name ~= "PlainSkin" then has:Destroy() end
				if not part:FindFirstChild("PlainSkin") then NEW_SET.plain(part).Parent = part end
			elseif not has or has:GetAttribute("From") ~= src:GetFullName() then
				if has then has:Destroy() end
				local sa = skinSA(src)
				if sa then sa = sa:Clone() sa:SetAttribute("From", src:GetFullName()) sa.Parent = part end
			end
			local sw = (st.psw and st.psw[name]) or 0
			-- (19 Dec swell) torso pieces grow mostly in depth (pecs, back), limbs in width + depth; never in length (joints)
			local isTorso = name == "UpperTorso" or name == "LowerTorso"
			local tw = if name == "UpperTorso" and st.ptw then st.ptw else nil
			part.Size = src.Size * k * (if tw then Vector3.new(1 + sw * 0.3 + tw.w, 1, 1 + sw * 0.5 + tw.d)
				else Vector3.new(1 + sw * (if isTorso then 0.6 else 1), 1, 1 + sw))
			-- (17 Dec, owner: "why his muscles glossy, its suppose to have rough texture") parts under clothes have no
			-- SurfaceAppearance (it would hide the clothes): a matte MaterialVariant (MaterialService.GA_SkinMatte) instead
			part.Material = Enum.Material.SmoothPlastic
			part.MaterialVariant = "GA_SkinMatte"
			part:SetAttribute("StageBody", true) -- (17 Dec wobble fix) MachineClient's rep pump leaves stage parts alone
			part:SetAttribute("NewBody", if NEW_SET.on and own.rig.Name ~= "GS0" then true else nil) -- (Shared/Gear: worn gear fits the new shapes; GS0 is the stock body)
			local shoulder = src:GetAttribute("ShoulderSize") -- (new bodies: where a bar lies, MachineClient bars.shoulder)
			if shoulder or part:GetAttribute("ShoulderSize") then part:SetAttribute("ShoulderSize", if shoulder then shoulder * k else nil) end
			if part.Transparency == 1 and st.hidden[part] then part.Transparency = st.hidden[part] end -- (old builds hid the plain parts)
			st.base[name] = part.Size
			st.kept[part] = { id = part.MeshId, size = part.Size }
		end
	end
	NEW_SET.shade(character)
	local head = character:FindFirstChild("Head")
	if head and head:IsA("BasePart") then head.Material = Enum.Material.SmoothPlastic head.MaterialVariant = "GA_SkinMatte" end
	st.skinKey = false -- (new meshes: skin / tint them again; false ~= nil so skinUp runs with no skin worn too)
	st.tinted = nil
end

-- (16 Dec) has the server put its own meshes back (a respawn part, ApplyDescription after a spurt)?
local function meshesLost(character: Model, st): boolean
	if not st.meshOf then return true end
	for _, name in ipairs(PARTS) do
		local part = character:FindFirstChild(name)
		if part and st.waitTill and (st.waitTill[part] or 0) > os.clock() then continue end -- (it failed a moment ago: later)
		local src = part and st.meshOf[part]
		if not src or not st.meshIdOf or (part :: MeshPart).MeshId ~= st.meshIdOf[part] then return true end
	end
	return false
end

local function hidePlain(character: Model, st)
	for _, name in ipairs(PARTS) do
		local part = character:FindFirstChild(name)
		if part and part:IsA("BasePart") and part.Transparency ~= 1 then
			st.hidden[part] = part.Transparency
			part.Transparency = 1
		end
	end
end

local function update(player: Player)
	local character = player.Character
	if not character or not character.Parent or not (character:GetAttribute("BodyVersion") or character:GetAttribute("BlockyBody") or character:GetAttribute("MuscleG")) then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or humanoid.RigType ~= Enum.HumanoidRigType.R15 or not (root and root:IsA("BasePart")) then return end
	local motors = motorsOf(character)
	if not motors then return end
	local raw = rawStage(player)
	if not raw then return end
	if typeof(player) == "table" and (player :: any).npc then npcClothes(character) end
	if not states[character] then
		if not clothesReady(character) then
			-- (24 Dec) players: DressedFirst alone hides them; both at once kept a body invisible for good
			if typeof(player) ~= "Instance" or Shared.DressedFirst:GetAttribute("Off") then hideUntilDressed(character) end
			return
		end
		showDressed(character)
	end
	local st = states[character]
	if not st then
		st = { written = {}, hidden = {}, orig = {} }
		states[character] = st
	end
	-- (round 48) a new height from the server resets every part to the thin stock size: at each spurt the body SHRANK for up to
	-- 1.6 s (torso 3.57 -> 2.30) until the loop came round. Now the body is dressed again in the same frame.
	if not st.scaleWatch and typeof(player) == "Instance" then
		local hs = humanoid:FindFirstChild("BodyHeightScale")
		if hs and hs:IsA("NumberValue") then st.scaleWatch = hs.Changed:Connect(function() task.defer(wakeUp, player, character) end) end
	end
	local gs = st.gs
	if gs == nil or math.abs(raw - gs) >= SWITCH then gs = math.clamp(math.floor(raw + 0.5), 0, MAX_STAGE) end
	local info = rigInfo(gs)
	if not info then return end
	-- joints the server set (first time, or rebuilt since we wrote them) are the originals
	local again = false
	for name, motor in pairs(motors) do
		local w = st.written[name]
		local c0, c1 = getJ(motor)
		if not w or not near(c0, w.c0) or not near(c1, w.c1) then
			st.orig[name] = { c0 = c0, c1 = c1 }
			again = true
		end
	end
	local o = st.orig
	local groundY = -(humanoid.HipHeight + root.Size.Y / 2)
	local neck = o.Root.c0.Position.Y - o.Root.c1.Position.Y + o.Waist.c0.Position.Y - o.Waist.c1.Position.Y + o.Neck.c0.Position.Y
	-- (20 Dec, owner: "he look like a short legged guy") the drawn body's height comes from the stock Robloxian 2.0 (GS0 rig neck)
	-- x the server's BodyHeightScale (heights rule 5'0" stock -> 6'6"), not from the player's own avatar package (a shorter
	-- package drew a grown body shorter than the stock avatar: neck 3.81 vs 4.26 at spurt 3)
	do
		local hsv = humanoid:FindFirstChild("BodyHeightScale")
		local ref = rigInfo(0)
		if hsv and hsv:IsA("NumberValue") and ref then neck = groundY + ref.neckY * hsv.Value end
	end
	-- (16 Dec, owner: "make these body shorter") a stage rig may carry BodyScale < 1: the body is drawn that much shorter under
	-- the same head (feet stay on the ground, the head rides down on the rig's neck). Set on BodyStagesR15 GS0-8 (stages 0.2 / 0.4).
	local bodyScale = info.rig:GetAttribute("BodyScale") or 1
	local s = math.clamp((neck - groundY) / (info.neckY - (info.soleY or 0)) * bodyScale, 0.3, 3) -- (20 Dec) neck above the stage's own sole
	-- (16 Dec) own character: the camera zoom (HeightCameraClient reads StageBodyScale) and its aim follow the drawn body
	if character == Players.LocalPlayer.Character then
		if Players.LocalPlayer:GetAttribute("StageBodyScale") ~= bodyScale then Players.LocalPlayer:SetAttribute("StageBodyScale", bodyScale) end
		-- (23 Dec) + the lift view's shift toward the head (Shared.LiftView), else this loop takes it away twice a second
		local aim = Vector3.new(0, (bodyScale - 1) * (neck - groundY), 0) + (humanoid:GetAttribute("LiftViewShift") or Vector3.zero)
		if (humanoid.CameraOffset - aim).Magnitude > 0.01 then humanoid.CameraOffset = aim end
	end
	-- (round 3) stock feet: lift / drop the body so the stock sole (not the stage's foot) stands on the ground
	local stockFoot = character:FindFirstChild("LeftFoot")
	local stockDrop = o.LeftAnkle.c1.Position.Y + (if stockFoot and stockFoot:IsA("BasePart") then stockFoot.Size.Y / 2 else 0)
	-- (16 Dec) the stage's own feet are drawn now (ApplyMesh): the rig's ground is the ground, no lift (it floated the body 0.8)
	local lift = -s * (info.soleY or 0) -- (20 Dec) stand the stage's own soles on the ground
	local _ = stockDrop
	if st.pgsOf ~= stagesFolder then st.pgsOf, st.pgs = stagesFolder, {} end -- (the other set: its stages are picked afresh, else a part kept the stage 1 the new set gave it)
	local partStages, partKey = {}, {}
	for _, name in ipairs(PARTS) do
		local only = musclesOf(name)
		local r = only and rawStage(player, only)
		if r then
			local was = st.pgs[name]
			local g = if was == nil or math.abs(r - was) >= SWITCH then math.clamp(math.floor(r + 0.5), 0, MAX_STAGE) else was
			if not rigInfo(g) then g = gs end
			st.pgs[name] = g; partStages[name] = g; table.insert(partKey, g)
			st.psw = st.psw or {}
			local sw = if NEW_SET.on then 0 else swellOf(player, only, r)
			if st.set ~= stagesFolder then st.set, st.psw, st.ptw = stagesFolder, {}, nil end -- (the other set: the swelling starts afresh, both ways)
			if st.psw[name] == nil or math.abs(sw - st.psw[name]) >= 0.02 then st.psw[name] = sw end
			table.insert(partKey, string.format("%.2f", st.psw[name]))
			if name == "UpperTorso" then
				local w, d = torsoSwell(player)
				if NEW_SET.on then w, d = 0, 0 end
				st.ptw = st.ptw or { w = w, d = d }
				if math.abs(w - st.ptw.w) >= 0.02 or math.abs(d - st.ptw.d) >= 0.02 then st.ptw = { w = w, d = d } end
				table.insert(partKey, string.format("%.2f/%.2f", st.ptw.w, st.ptw.d))
			end
		end
	end
	if NEW_SET.on then
		partStages.LowerTorso = partStages.UpperTorso or partStages.LowerTorso
		for _, side in ipairs({ "Left", "Right" }) do
			for most, two in pairs({ [NEW_SET.arm] = { side .. "UpperArm", side .. "LowerArm", side .. "Hand" }, [NEW_SET.leg] = { side .. "UpperLeg", side .. "LowerLeg", side .. "Foot" } }) do
				local a, b = partStages[two[1]], partStages[two[2]]
				if a and b then partStages[two[1]], partStages[two[2]] = math.min(a, b + most), math.min(b, a + most) end
				partStages[two[3]] = partStages[two[2]]
			end
		end
		-- (25 Dec, seen in Play) the stock body is cut at other places than the new ones: hips of stage 1 on stock thighs stood out like a box after a new
		-- player's first reps. So a body is stock all over or nowhere.
		local grown = false
		for _, g in pairs(partStages) do grown = grown or g > 0 end
		if grown then for name, g in pairs(partStages) do partStages[name] = math.max(g, 1) end end
		for name, g in pairs(partStages) do st.pgs[name] = g end
		-- thighs and shins of other stages are a little longer or shorter: the soles stay on the ground
		local thigh, shin = rigInfo(partStages.LeftUpperLeg or gs) or info, rigInfo(partStages.LeftLowerLeg or gs) or info
		lift += s * info.neckY * ((thigh.rootY - thigh.kneeY) / thigh.neckY + shin.kneeY / shin.neckY) - s * info.rootY
		table.insert(partKey, stagesFolder.Name)
	end
	-- (19 Dec c, owner: aesthetic bodies, never odd ones) neighbours at most one mesh tier apart; the torso pair shares a tier
	local function tierOf(g: number): number
		local k = 1
		for i = 1, #MESH_TIERS - 1 do if g >= MESH_TIERS[i] then k = i end end
		return k
	end
	local function capTo(name: string, nb: string)
		local g, n = partStages[name], partStages[nb]
		if not (g and n) or NEW_SET.on then return end
		local kg, kn = tierOf(g), tierOf(n)
		if kg > kn + 1 then
			local top = MESH_TIERS[kn + 2] - 1 -- last stage of the tier one above the neighbour
			partStages[name] = top st.pgs[name] = top
		end
	end
	for _, side in ipairs({ "Left", "Right" }) do
		capTo(side .. "UpperArm", side .. "LowerArm") capTo(side .. "LowerArm", side .. "UpperArm")
		capTo(side .. "UpperLeg", side .. "LowerLeg") capTo(side .. "LowerLeg", side .. "UpperLeg")
	end
	capTo("UpperTorso", "LowerTorso")
	local up, low = partStages.UpperTorso, partStages.LowerTorso
	if up and low and tierOf(up) > tierOf(low) then
		local g = MESH_TIERS[tierOf(up)]
		if rigInfo(g) then partStages.LowerTorso = g st.pgs.LowerTorso = g end
	elseif up and low and tierOf(low) > tierOf(up) then
		-- (19 Dec d, owner: a tight waist, never a blocky middle) the waist is never on a higher tier than the upper torso
		local g = MESH_TIERS[tierOf(up) + 1] - 1
		if rigInfo(g) then partStages.LowerTorso = g st.pgs.LowerTorso = g end
	end
	for _, name in ipairs(PARTS) do if partStages[name] then table.insert(partKey, name .. "=" .. partStages[name]) end end
	partKey = table.concat(partKey, ",")
	local moved = gs ~= st.gs or not st.s or math.abs(s - st.s) > 0.005 or partKey ~= st.partKey
	-- (17 Dec) clothes put on / changed after the pieces were built (server dressing, NPC outfits): rebuild, so covered parts
	-- lose their stage SA (it hides a Shirt / Pants) and bare ones get it
	local sh, pa = character:FindFirstChildOfClass("Shirt"), character:FindFirstChildOfClass("Pants")
	st.skin = SkinReady.Show((typeof(player) == "Instance" and player:GetAttribute("Alter")) or character:GetAttribute("Alter"), st.skin) -- (24 Dec)
	local clothKey = (sh and sh.ShirtTemplate or "") .. "|" .. (pa and pa.PantsTemplate or "") .. (if DarkOutfit.Has(character) and not st.skin then "long|" else "|") .. tostring(st.skin) -- (skin on/off: template vs bare mesh)
	if clothKey ~= st.clothKey then st.clothKey = clothKey st.meshOf = {} end
	local lost = meshesLost(character, st)
	if again or moved or lost then -- (round 48) keep the old body until the new one is loaded
		local list = stageMeshes(st, character, info, partStages, 0)
		if not fresh(st, list) then
			if not st.loading or os.clock() - st.loading > 30 then
				st.loading = os.clock()
				local hold = moved or st.retry -- (retry: a mesh that failed comes now, new for this body like any other)
				st.retry = nil
				task.spawn(function()
					-- (at once: a body with nothing of ours to keep on, after joining, a respawn or a reset by the server; other clothes on the same meshes)
					-- (steps that come faster than the waits: after two waits in a row the newest look goes on at once)
					local ran = pcall(load, st, list, if hold and (st.waits or 0) < 2 and dressed(character, st) then character else nil)
					st.loading = nil
					task.wait() -- (everything there already = no frame has passed, this body is still marked busy and wakeUp would do nothing)
					if ran then wakeUp(player, character) end -- (also after a give-up: look again now, not after a round of all bodies)
				end)
			end
			if st.base and again then -- (the server just rescaled this body: keep the look it had, at the new hip height)
				for name, size in pairs(st.base) do
					local part = character:FindFirstChild(name)
					if part and part:IsA("BasePart") and part.Size ~= size then part.Size = size end
				end
				st.groundY = groundY
				writeJoints(st)
			end
			return
		end
	end
	if again or moved or lost or humanoid.HipHeight ~= st.hip then
		st.info, st.s, st.motors, st.groundY, st.lift = info, s, motors, groundY, lift
		st.off, st.own = offsetsOf(info, s, partStages)
		if moved or lost or again then buildPieces(character, st, info, s, partStages) end
		writeJoints(st)
		st.hip = humanoid.HipHeight
	end
	if root.Anchored and (character:FindFirstChild("LowerTorso") :: BasePart).Anchored then
		for _, name in ipairs(CHAIN) do
			local motor = motors[name]
			local p0, p1 = motor.Parent and (if motor:IsA("Motor6D") then motor.Part0 else motor.Attachment0.Parent), motor.Parent
			local c0, c1 = getJ(motor)
			if p0 and p1 and p1:IsA("BasePart") and p0:IsA("BasePart") then
				local want = p0.CFrame * c0 * c1:Inverse()
				if not near(p1.CFrame, want) then p1.CFrame = want end
			end
		end
	end
	st.gs, st.s, st.partKey = gs, s, partKey
	st.waits = 0
	local stagesKey = stagesFolder.Name .. gs .. (string.match(partKey, "%a+=.*$") or "")
	if player == Players.LocalPlayer and st.nextFor ~= stagesKey then -- your next spurt is downloaded ahead (so loading it later is quick)
		st.nextFor = stagesKey
		local list = stageMeshes(st, character, rigInfo(math.min(gs + 1, MAX_STAGE)) or info, partStages, 1)
		task.delay(3, function()
			for _ = 1, 10 do
				if st.nextFor ~= stagesKey or not character.Parent then return end
				if fetch(list) then
					if st.nextFor == stagesKey then st.nextUp = list end
					return
				end
				task.wait(LOAD_RETRY)
			end
		end)
	end
	st.character = character
	local head = character:FindFirstChild("Head")
	local skinKey = head and head:IsA("BasePart") and head.Color:ToHex() or "-"
	if skinKey ~= st.skinColour then st.skinColour = skinKey st.skinKey = false end -- (re-tint when the skin colour changes)
	local camera = workspace.CurrentCamera
	st.contact = if camera and (camera.CFrame.Position - root.Position).Magnitude < CONTACT_CAMERA then contactParts(character, root) else nil
	st.player = player
	dressNpc(player, character, st)
	skinUp(player, st)
	shortsUp(character) -- (22 Dec) the new meshes' skin colour never shows on the hips / thighs, not even for one pass
	NEW_SET.shade(character) -- (the shirt's tint can change on its own)
end

-- TRAINING tint + rep pulse on other players' stage bodies (yours: PumpGlow)
local me = Players.LocalPlayer
local pulses = setmetatable({}, { __mode = "k" }) -- [character] = { start, big }
MuscleRig.OnFlash(function(model, big)
	if states[model] then pulses[model] = { start = os.clock(), big = big == true } end
end)
local function paint(st, partName: string, color: Color3?, k: number)
	local part = st.character and st.character:FindFirstChild(partName)
	if part and part:IsA("BasePart") then
		st.baseColor = st.baseColor or {}
		local long = st.character:GetAttribute("LongPantsDrawn") -- (24 Dec) the pants went on or off during a training tint: forget the legs' old colours
		if long ~= st.longPants then st.longPants = long for n in pairs(PANTS_PARTS) do st.baseColor[n] = nil end end
		DarkOutfit.Tinted[part] = if k > 0 then true else nil
		local base = st.baseColor[partName]
		if not base then base = part.Color st.baseColor[partName] = base end -- (26 Dec) k == 0 puts the old colour back (it took the last tint for it)
		part.Color = if color and k > 0 then base:Lerp(color, k) else base
		if k == 0 then st.baseColor[partName] = nil end
		return
	end
	local folder = st.folder
	if not folder then return end
	local cloth = folder:FindFirstChild("Fit" .. partName)
	if cloth and cloth:IsA("BasePart") then
		local base = cloth:GetAttribute("BaseColor")
		if typeof(base) == "Color3" then
			local c = if color then base:Lerp(color, k) else base
			cloth.Color = c
			local csa = cloth:FindFirstChildOfClass("SurfaceAppearance")
			if csa then pcall(function() csa.Color = c end) end
		end
		return
	end
	local piece = folder:FindFirstChild("Stage" .. partName)
	local sa = piece and skinSA(piece)
	if sa then
		local base = sa:GetAttribute("BaseColor")
		if typeof(base) ~= "Color3" then base = Color3.new(1, 1, 1) end
		pcall(function() sa.Color = if color then base:Lerp(color, k) else base end)
	end
end
local last = 0
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	if now - last < 1 / 30 then return end
	local dt = now - last
	last = now
	for character, st in pairs(states) do
		if not character.Parent or not st.base or st.player == me then continue end
		local weights = MuscleRig.TrainingOf(character)
		st.amount = if weights then math.min(1, (st.amount or 0) + dt / FADE_IN) else math.max(0, (st.amount or 0) - dt / FADE_OUT)
		if weights then st.weights = weights end
		local pulse = pulses[character]
		local p = 0
		if pulse then
			local t = now - pulse.start
			if t < PULSE_UP then p = t / PULSE_UP elseif t < PULSE_UP + PULSE_DOWN then p = 1 - (t - PULSE_UP) / PULSE_DOWN else pulses[character] = nil end
			p *= if pulse.big then BIG_PULSE else PULSE
		end
		if st.amount <= 0 and p <= 0 then
			if st.tinted then
				for partName in pairs(st.tinted) do paint(st, partName, nil, 0) end
				st.tinted = nil
			end
			continue
		end
		-- each part's strength: its strongest trained muscle (main / helper)
		local strength = {}
		local top = 0
		for _, w in pairs(st.weights or {}) do top = math.max(top, w) end
		for id, w in pairs(st.weights or {}) do
			local k = if w >= top then TRAIN_MAIN else TRAIN_HELPER
			for _, partName in ipairs(PARTS_OF[id] or {}) do strength[partName] = math.max(strength[partName] or 0, k) end
		end
		st.tinted = st.tinted or {}
		for partName in pairs(st.tinted) do if not strength[partName] then strength[partName] = 0 end end
		local color = TRAIN:Lerp(TRAIN_BRIGHT, p)
		for partName, k in pairs(strength) do
			local value = math.floor(math.clamp(k * st.amount * (1 + p), 0, 1) / TINT_STEP + 0.5) * TINT_STEP
			if st.tinted[partName] ~= value then
				st.tinted[partName] = value
				paint(st, partName, color, value)
			end
		end
	end
end)

-- (14 Dec v4) Studio only: "[StageFit]" lines, how far your own stage pieces sit from where the stage joints put them
-- (0 = perfect; joints the game overwrote, or pieces left behind, show as big numbers)
if RunService:IsStudio() then
	task.spawn(function()
		while true do
			task.wait(5)
			local character = Players.LocalPlayer.Character
			local st = character and states[character]
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if st and st.folder and root then
				local worst, worstName = 0, "-"
				local placed = { HumanoidRootPart = root.CFrame }
				for _, name in ipairs(CHAIN) do
					local p1 = character:FindFirstChild(JOINTS[name])
					local motor = p1 and p1:FindFirstChild(name)
					if motor and isJoint(motor) then
						local p0 = if motor:IsA("Motor6D") then motor.Part0 else (motor :: any).Attachment0.Parent
						local c0, c1 = getJ(motor)
						local base = p0 and placed[p0.Name]
						if base then
							-- rest pose: the joint's own animation turn is not counted, only where the joint point sits
							placed[p1.Name] = base * c0 * c1:Inverse()
							local piece = st.folder:FindFirstChild("Stage" .. p1.Name)
							if piece and name ~= "Root" then
								local jointWant = (base * c0).Position
								local jointHave = (p1.CFrame * c1).Position
								local d = (jointWant - jointHave).Magnitude
								if d > worst then worst, worstName = d, name end
							end
						end
					end
				end
				print(string.format("[StageFit] stage %s scale %.2f: worst joint gap %.3f studs at %s; plain hidden %s; pieces %d",
					tostring(st.gs), st.s or 0, worst, worstName, tostring((character:FindFirstChild("UpperTorso") :: BasePart).Transparency == 1), #st.folder:GetChildren()))
			end
		end
	end)
end
-- (14 Dec round 3) NO CLIPPING on the smooth body. While a body is at a machine (and near the camera), each frame every stage
-- piece looks out along its own side / front / back axes (the upper torso also up, for a squat bar on the traps) for the
-- machine's parts and held props (bar, dumbbells), and that side of the piece shrinks to stay just clear of them. It never
-- goes below the plain Blocky part (the lift pose itself is the floor). Lying on a bench flattens the back, not the chest.
local CONTACT_NEAR, CONTACT_GAP = 7, 0.05
local machineModels, machinesAt = {}, -100
local function refreshMachines()
	machineModels = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("Folder") and d.Name == "Machines" then
			for _, m in ipairs(d:GetChildren()) do
				if m:IsA("Model") then table.insert(machineModels, m) end
			end
		end
	end
	machinesAt = os.clock()
end
function contactParts(character: Model, root: BasePart)
	if os.clock() - machinesAt > 15 then refreshMachines() end
	local list = nil
	for _, m in ipairs(machineModels) do
		if m.Parent and (m:GetPivot().Position - root.Position).Magnitude < CONTACT_NEAR then
			list = list or {}
			for _, d in ipairs(m:GetDescendants()) do
				-- skip hollow meshes whose box holds the lifter (a rack frame's box wraps the body: its box is not its shape)
				if d:IsA("BasePart") and d.Transparency < 0.95 and d.Size.Magnitude < 40 then
					local l = d.CFrame:PointToObjectSpace(root.Position)
					local h = d.Size / 2
					if not (math.abs(l.X) < h.X and math.abs(l.Y) < h.Y and math.abs(l.Z) < h.Z) then table.insert(list, d) end
				end
			end
		end
	end
	if not list then return nil end
	for _, d in ipairs(character:GetDescendants()) do -- held props (bar, dumbbells); not the body, its pieces or accessories
		if d:IsA("BasePart") and d.Parent ~= character and d.Transparency < 0.95 and not d:FindFirstAncestorOfClass("Accessory")
			and not d:FindFirstAncestor("StageBody") and not (d.Parent and d.Parent:IsA("BasePart") and d.Parent.Parent == character) then
			table.insert(list, d)
		end
	end
	return list
end
local function rayBox(o: Vector3, dir: Vector3, box: BasePart, maxT: number, grow: number): number
	local cf, half = box.CFrame, box.Size / 2 + Vector3.one * grow
	local lo, ld = cf:PointToObjectSpace(o), cf:VectorToObjectSpace(dir)
	-- a ray starting inside the box says nothing about which side is clear (it would crush both sides): ignore it
	if math.abs(lo.X) < half.X and math.abs(lo.Y) < half.Y and math.abs(lo.Z) < half.Z then return math.huge end
	local tmin, tmax = 0, maxT
	for _, ax in ipairs({ "X", "Y", "Z" }) do
		local oo, dd, h = (lo :: any)[ax], (ld :: any)[ax], (half :: any)[ax]
		if math.abs(dd) < 1e-6 then
			if oo < -h or oo > h then return math.huge end
		else
			local t1, t2 = (-h - oo) / dd, (h - oo) / dd
			if t1 > t2 then t1, t2 = t2, t1 end
			tmin, tmax = math.max(tmin, t1), math.min(tmax, t2)
			if tmin > tmax then return math.huge end
		end
	end
	return tmin
end
local AX = { X = Vector3.xAxis, Y = Vector3.yAxis, Z = Vector3.zAxis }
local OTHER = { X = { "Y", "Z" }, Y = { "X", "Z" }, Z = { "X", "Y" } }
local OFFS = { { 0, 0 }, { 0.3, 0 }, { -0.3, 0 }, { 0, 0.3 }, { 0, -0.3 } }
local function fitPiece(st, name: string, size: Vector3, offset: Vector3)
	local piece = st.character and st.character:FindFirstChild(name)
	if not (piece and piece:IsA("BasePart")) then return end
	local cur = st.fit and st.fit[name]
	if cur and (cur.size - size).Magnitude < 0.01 and (cur.offset - offset).Magnitude < 0.01 then return end
	st.fit = st.fit or {}
	st.fit[name] = { size = size, offset = offset }
	piece.Size = size
	st.extra = st.extra or {}
	st.extra[name] = offset
	st.jointsDirty = true
end
local function squash(character: Model, st)
	st.moved = st.moved or {}
	st.lastAt = st.lastAt or {}
	for _, q in ipairs(st.contact) do
		local was = st.lastAt[q]
		st.moved[q] = if was then math.min((q.Position - was).Magnitude, 0.4) else 0
		st.lastAt[q] = q.Position
	end
	for _, name in ipairs(PARTS) do
		local part = character:FindFirstChild(name)
		local base = st.base and st.base[name]
		if not (part and part:IsA("BasePart") and base) then continue end
		local cf = part.CFrame
		local reach = base.Magnitude / 2 + 0.5
		local near = {}
		for _, q in ipairs(st.contact) do
			if (q.Position - cf.Position).Magnitude < reach + q.Size.Magnitude / 2 then table.insert(near, q) end
		end
		local lo, hi = -base / 2, base / 2
		if #near > 0 then
			-- floor: 60% of the plain Blocky part (the lift pose puts the bar on the plain chest; the smooth body may give a
			-- little more so the bar never shows inside it)
			local floor = part.Size * 0.3
			local axes = if name == "UpperTorso" or string.find(name, "LowerArm") then { "X", "Y", "Z" } else { "X", "Z" }
			local loT, hiT = { X = lo.X, Y = lo.Y, Z = lo.Z }, { X = hi.X, Y = hi.Y, Z = hi.Z }
			for _, ax in ipairs(axes) do
				local o1, o2 = OTHER[ax][1], OTHER[ax][2]
				for _, dir in ipairs({ 1, -1 }) do
					local d = cf:VectorToWorldSpace(AX[ax] * dir)
					local limit = (base :: any)[ax] / 2
					for _, off in ipairs(OFFS) do
						local o = cf * (AX[o1] * (off[1] * (base :: any)[o1]) + AX[o2] * (off[2] * (base :: any)[o2]))
						for _, q in ipairs(near) do
							local t = rayBox(o, d, q, limit + CONTACT_GAP, st.moved[q] or 0)
							if t - CONTACT_GAP < limit then limit = t - CONTACT_GAP end
						end
					end
					limit = math.max(limit, (floor :: any)[ax])
					if dir == 1 then hiT[ax] = limit else loT[ax] = -limit end
				end
			end
			lo, hi = Vector3.new(loT.X, loT.Y, loT.Z), Vector3.new(hiT.X, hiT.Y, hiT.Z)
		end
		fitPiece(st, name, hi - lo, (hi + lo) / 2)
	end
end
RunService.RenderStepped:Connect(function()
	for character, st in pairs(states) do
		if not character.Parent or not st.base then continue end
		if st.contact then
			squash(character, st)
		elseif st.fit then
			for name, base in pairs(st.base or {}) do fitPiece(st, name, base, Vector3.zero) end
			st.fit = nil
		end
		if st.jointsDirty then st.jointsDirty = nil writeJoints(st) end
	end
end)
-- (26 Dec, body-limbs) ARMS REST AT TEN DEGREES. The new forearms were made for an elbow bent exactly 10 degrees forward: there both halves
-- meet point for point at all 25 sizes. Standing bends it 12 to 23 degrees, and then the joint opens and the lower half catches the
-- light differently: a line across the biceps. So a small bend of a hanging arm becomes the ten degrees; a real bend, a raised arm
-- and arms whose hands a machine or the arm wrestling is placing are left alone. Off: attribute StraightArmsOff on BodyStagesR15.
-- (26 Dec) BIG ARMS SWING STRAIGHT. Walking and running bend the elbow 20 to 104 degrees, and the forearm's cut end then
-- stands out behind the arm on every step. So while a body moves big arms swing from the shoulder with the elbow at its ten degrees: not at all at
-- size 2, wholly from size 5 on. The treadmill's run (MachineClient writes after us) asks Body.SwingElbow. Off by itself: attribute StraightSwingOff.
local REST = { reach = 70, sides = { Left = "LeftLowerArm", Right = "RightLowerArm" } }
REST.pose = CFrame.new(0, -0.0306, -0.0079) * CFrame.Angles(math.rad(10), 0, 0) -- (the little shift undoes the joint's own, made for the deep bend)
function REST.fade(angle: number, all: number, none: number): number return 1 - math.clamp((math.deg(angle) - all) / (none - all), 0, 1) end
function REST.big(st, side: string): number return math.clamp(((st.pgs and st.pgs[REST.sides[side]] or 0) - 2) / 3, 0, 1) end
function Body.SwingElbow(character, side: string, pose: CFrame): CFrame
	local st, part = states[character], character:FindFirstChild(REST.sides[side])
	if not (st and part and part:GetAttribute("NewBody") and NEW_SET.on) or NEW_SET.old:GetAttribute("StraightArmsOff") or NEW_SET.old:GetAttribute("StraightSwingOff") then return pose end
	return pose:Lerp(REST.pose, REST.big(st, side))
end
function REST.arm(character, st, rest, side: string, on: boolean, dt: number)
	local arm = rest[side]
	if not arm or arm.joint.Parent ~= arm.part or arm.part.Parent ~= character or arm.hang.Parent ~= arm.upper or arm.upper.Parent ~= character then
		local part, upper = character:FindFirstChild(REST.sides[side]), character:FindFirstChild(side .. "UpperArm")
		local joint, hang = part and part:FindFirstChild(side .. "Elbow"), upper and upper:FindFirstChild(side .. "Shoulder")
		if not joint or not isJoint(joint) or not hang or not isJoint(hang) then rest[side] = nil return end
		arm = { part = part, joint = joint, upper = upper, hang = hang }
		rest[side] = arm
	end
	local now = arm.joint.Transform
	local from = if arm.now and now == arm.now then arm.from else now -- (nobody wrote since: it rests already)
	local k, before = 0, arm.k
	arm.k = nil
	if on and (st.pgs and st.pgs[REST.sides[side]] or 0) ~= 0 and arm.part:GetAttribute("NewBody") then
		local _, bend = from:ToAxisAngle()
		local tilt = math.acos(math.clamp(arm.hang.Transform.UpVector.Y, -1, 1))
		k = REST.fade(bend, 25, 40) * REST.fade(tilt, 45, 60)
		local posed = Body.Posed[arm.joint] -- (an emote, the ball, a drink: whoever runs last, that arm is theirs while the body runs)
		if rest.swing > 0 and not (posed and os.clock() - posed < 0.1) and not (side == "Right" and character:FindFirstChildOfClass("Tool")) then -- (a held drink keeps its arm)
			k = math.max(k, rest.swing * REST.big(st, side) * REST.fade(tilt, 75, 90)) -- (a run swings the arm up to 72 degrees)
		end
		if k ~= k then k = 0 end -- (a shoulder that was no number for a moment)
		if before then k = math.clamp(k, before - dt / 0.15, before + dt / 0.06) end -- (never from one frame to the next)
		arm.k = k
		k *= rest.w
	end
	if k > 0 then
		arm.joint.Transform = from:Lerp(REST.pose, k)
		arm.from, arm.now = from, arm.joint.Transform
	else
		if arm.now and from ~= now then arm.joint.Transform = from end
		arm.now = nil
	end
end
RunService.PreSimulation:Connect(function(dt)
	local on = NEW_SET.on and NEW_SET.old:GetAttribute("StraightArmsOff") ~= true
	if not on and not REST.used then return end
	REST.used = on
	local swings = NEW_SET.old:GetAttribute("StraightSwingOff") ~= true
	local eye = workspace.CurrentCamera.CFrame.Position
	for character, st in pairs(states) do
		local root = character.Parent and st.base and character:FindFirstChild("HumanoidRootPart")
		if not root or (on and (root.Position - eye).Magnitude > REST.reach) then continue end
		local rest = st.rest
		if not rest then rest = { w = 1, swing = 0, v = 0, at = root.Position } st.rest = rest end
		local way = (root.Position - rest.at) * Vector3.new(1, 0, 1)
		rest.at = root.Position
		rest.v += (math.min(way.Magnitude / math.max(dt, 1e-3), 40) - rest.v) * math.min(1, dt * 8) -- (smoothed: other players' bodies move in small jumps)
		if rest.v ~= rest.v then rest.v = 0 end -- (a position that was no number for a moment)
		rest.moves = rest.v > (if rest.moves then 1 else 2)
		rest.swing = math.clamp(rest.swing + (if swings and rest.moves then dt / 0.08 else -dt / 0.25), 0, 1) -- (in before the run's own bend is there)
		local placed = Body.HandsPlaced[character]
		rest.w = if placed and os.clock() - placed < 0.1 then 0 else math.min(1, rest.w + dt / 0.2)
		REST.arm(character, st, rest, "Left", on, dt)
		REST.arm(character, st, rest, "Right", on, dt)
	end
end)

local npcProxies = setmetatable({}, { __mode = "k" })
-- (21 Dec, body-limbs) a "Script timeout" inside ONE body's update (a fresh stage mesh downloading in ApplyMesh) killed this
-- whole loop: every NPC stayed the plain stock body (v4536 Play, Doctor NPCSTAGE). Each update now runs in its own thread: the
-- loop waits for it (max 3 s) and goes on; a body whose update is still running is skipped, and one stuck 15 s (its thread
-- was killed) is tried again.
-- (22 Dec, body-limbs) it still died: task.spawn runs the update inside the LOOP's own time slice, so one update's timeout
-- killed the loop too (every body stayed stock in Play). task.defer = its own slice; a watchdog restarts a dead loop.
local busy = setmetatable({}, { __mode = "k" })
local loopBeat, loopGen = os.clock(), 0
local function guarded(fn, arg, key, label: string)
	local since = busy[key]
	if since and os.clock() - since < 15 then return end
	busy[key] = os.clock()
	local done = false
	task.defer(function()
		local ok, err = pcall(fn, arg)
		if not ok then warn("[StageBody] " .. label .. ": " .. tostring(err)) end
		busy[key] = nil
		done = true
	end)
	local t0 = os.clock()
	while not done and os.clock() - t0 < 3 do task.wait() end
	loopBeat = os.clock()
end
wakeUp = function(player, character: Model) -- a body whose meshes just loaded: finish it now, not on the loop's next round
	if not character.Parent then return end
	guarded(update, player, if typeof(player) == "Instance" then player else character, character.Name)
end
-- (26 Dec) a new body that is dressed waits, not seen, for its real shape: put it on now, not on the loop's next round
;(require(Shared:WaitForChild("DressedFirst")) :: any).Shape = function(character: Model, ask: boolean): boolean
	local st = states[character]
	local player = Players:GetPlayerFromCharacter(character)
	if st and st.base and not (player and busy[player]) and dressed(character, st) then return true end -- (busy: the last mesh is on, its size and the joints are not)
	if ask and player then task.spawn(wakeUp, player, character) end
	return false
end
local function bodyLoop(gen: number)
	while gen == loopGen do
		loopBeat = os.clock()
		for _, player in ipairs(Players:GetPlayers()) do
			guarded(update, player, player, player.Name)
			task.wait()
		end
		-- (14 Dec v4, owner: "the npcs and trainers no longer have muscles") Blocky NPCs and trainers wear the stages too
		-- (17 Dec, owner: "make all npcs robloxian 2.0 r15") every NPC with a look wears the stages: gym NPCs, trainers, the
		-- runway judges, Hall of Fame statues, the shop keeper and the Frost Titan (BlockyBody no longer needed)
		local town = workspace:FindFirstChild("Town")
		local yard = workspace:FindFirstChild("Gym") and workspace.Gym:FindFirstChild("StarterGym")
		yard = yard and yard:FindFirstChild("Xmas") and yard.Xmas:FindFirstChild("Yard")
		local holders = { workspace:FindFirstChild("NPCs"), workspace:FindFirstChild("LocalTrainers"), workspace:FindFirstChild("HallStatues"),
			town and town:FindFirstChild("Runway") and town.Runway:FindFirstChild("JudgesTable"), town and town:FindFirstChild("PumpShop"),
			yard and yard:FindFirstChild("TitanPedestal") }
		for _, folder in pairs(holders) do
			if folder then
				for _, model in ipairs(folder:GetChildren()) do
					if model:IsA("Model") and model:GetAttribute("MuscleG") and model:FindFirstChildOfClass("Humanoid") and model:FindFirstChild("UpperTorso") then
						local proxy = npcProxies[model]
						if not proxy then
							proxy = { npc = true, Character = model, Name = model.Name }
							function proxy.GetAttribute(_, key) return model:GetAttribute(key) end
							npcProxies[model] = proxy
						end
						guarded(update, proxy, model, model.Name)
						task.wait() -- (16 Dec) swapping 14 meshes per body is heavy: one body per frame (a full gym timed the script out)
					end
				end
			end
		end
		task.wait(CHECK_EVERY)
	end
end
task.spawn(bodyLoop, 0)
task.spawn(function()
	while true do
		task.wait(5)
		if os.clock() - loopBeat > 20 then
			loopGen += 1
			loopBeat = os.clock()
			warn("[StageBody] body loop was dead, restarted (" .. loopGen .. ")")
			task.spawn(bodyLoop, loopGen)
		end
	end
end)

-- (23 Dec, vanished body) Shared.BodyMeshKeeper says why
task.spawn(function()
	local module = Shared:WaitForChild("BodyMeshKeeper", 10)
	if not module then warn("[StageBody] Shared.BodyMeshKeeper is missing: a body can vanish for a moment") return end
	Keeper = require(module) :: any
	local function stand(character, also)
		local ok, err = pcall(function()
			Keeper.Stand(Keeper.Worn(character))
			if also then Keeper.Stand(also) end
		end)
		if not ok then warn("[StageBody] keeper: " .. tostring(err)) end
	end
	local me = Players.LocalPlayer
	me.CharacterRemoving:Connect(function(character) stand(character) end) -- (a respawn puts the same meshes on again)
	-- (the new look comes 0.1 s before the gold figure goes away: put it on then, not on the loop's next round)
	me:GetAttributeChangedSignal("MuscleG"):Connect(function()
		if me.Character then task.defer(wakeUp, me, me.Character) end
	end)
	while true do
		local character = me.Character
		local charge = character and character:FindFirstChild("GrowthCharge") -- (GrowthFX's gold outline: your growth starts)
		if character and (charge or module:GetAttribute("KeepWorn")) then
			stand(character, charge and states[character] and states[character].nextUp)
		end
		task.wait(0.1)
	end
end)

-- (17 Dec, owner: "look, the skin is showing" between the tank top and the shorts) the classic templates stretched over a big
-- stage torso leave a band at the waist; under our shorts the LowerTorso's own colour is the shorts' black, so any gap reads
-- as waistband, not skin. Only bodies wearing Body.SafeClothes' shorts.
task.spawn(function()
	while true do
		for character in pairs(states) do pcall(shortsUp, character) end
		task.wait(0.5)
	end
end)
-- (24 Dec) the long pants go on in the same step as the server's clothes: the loops come round up to half a second (full gym: more)
-- later, and until then a player who joins or respawns stood there with bare shins
do
	local function watchLegs(p: Player)
		local function on(c: Model)
			c:GetAttributeChangedSignal("LongPants"):Connect(function() shortsUp(c) end)
			shortsUp(c)
		end
		p.CharacterAdded:Connect(on)
		if p.Character then task.spawn(on, p.Character) end
	end
	Players.PlayerAdded:Connect(watchLegs)
	for _, p in ipairs(Players:GetPlayers()) do task.spawn(watchLegs, p) end
end
