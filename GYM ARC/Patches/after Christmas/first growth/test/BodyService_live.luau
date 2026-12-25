-- BodyService: everyone's body.
--  * Every player wears the Robloxian 2.0 body (Config.Body): the five body parts are replaced through the
--    HumanoidDescription on every spawn/respawn, whatever avatar they joined with (blocky, Rthro, UGC); the body shape
--    scales are reset so everyone has the same proportions. Head, face, hair, accessories, skin color and animations stay
--    the player's own. If anything resets the body (wardrobe, emotes, outfit changes) it is put back.
--  * Height comes from Growth Spurts (Humanoid BodyHeightScale).
--  * Widths (Config.Body.Widths, muscle_v8 growth_spurt_width): Roblox's height scale only makes the body taller, so each
--    region gets its own width factor from the height (1 + k * (s - 1)), with k blending from skinny to the maxed V-taper
--    as the muscles grow and on to the mass monster. The shoulders also carry the genetics Frame (Genetics.ShoulderWidth:
--    Narrow 0.9 ... V-Taper 1.2). Parts and their attachments are widened (the arms move out with the shoulders, the legs
--    with the hips); re-applied whenever they change or Roblox rescales the body. The character attributes FrameWidth (the
--    shoulders) and WaistWidth (the hips) tell the clients, whose torso meshes taper from one to the other (a V).
--  * Golden ratio proportions (Config.Body.Proportions, BodyShape.ApplyProportions): longer legs, shorter torso, same
--    height; re-applied with the frame whenever Roblox rebuilds the body.
--  * Muscles (muscle v9 unified) are drawn on every client (Shared.MuscleRig / MuscleClient): this service only PUBLISHES the
--    numbers as player attributes: MuscleG (18 look values in Config.Muscles order: Muscles.LookG of level / Growth Spurt
--    goal, each muscle its own), Top and Shorts (the wardrobe choices; ids from Config.Body). A Growth Spurt resets the muscles, so they shrink back on their own.
--  * When the muscle progress passes 25/50/75/100%, the owner gets a "Grew" event (the "you grew" pulse + sound).
local AssetService = game:GetService("AssetService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Body = require(Shared.Config.Body)
local DarkOutfit = require(Shared.DarkOutfit) -- (24 Dec) dark tank + long black pants for every player
local BLOCKY_PLAIN = Body.StageRigs == true -- (14 Dec) plain Blocky players
local GrowthSpurts = require(Shared.Config.GrowthSpurts)
local Muscles = require(Shared.Config.Muscles)
local Genetics = require(Shared.Config.Genetics)
local BodyShape = require(Shared.BodyShape)
local PlayerData = require(script.Parent.PlayerData)

local Remotes = ReplicatedStorage.Remotes

local BodyService = {}

local REFRESH_EVERY = 1     -- seconds between checks
local SETTLE_TIME = 0.35    -- wait for Roblox to finish rescaling after a height change
local THRESHOLDS = { 0.25, 0.5, 0.75, 1 }
local FALLBACK_SKIN = Color3.fromHex("#E0A878")

-- [player] = { character, original = the avatar's own HumanoidDescription, skin, step, torsoMesh, busy }
local states = {}

local function targetHeight(data)
	-- heightInches: only the giant NPC's made-up data (taller than any player can get; saves never have it)
	if type(data.heightInches) == "number" then return data.heightInches / BodyShape.BaseHeight end
	-- (24 Oct: + 4" per finished alter tier; 28 Oct: the height picked in Settings, GrowthSpurts.ShownHeight)
	return GrowthSpurts.ShownHeight(data) / BodyShape.BaseHeight
end

-- (16 Dec, owner: "ok lets do r6") R6 has no Body*Scale values: the whole character is scaled (Model:ScaleTo). A stock R6
-- rig is 5.00 studs, the Blocky R15 player 5.19 studs at the same height scale (measured in Edit), so R6 scale = 1.038 x the
-- R15 height scale: every player keeps the height they had on R15 (5'0" stock .. 6'6").
local R6_PER_HEIGHT = 5.19 / 5.00
local function isR6(character): boolean
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.RigType == Enum.HumanoidRigType.R6
end
local function r6Scale(data): number
	return targetHeight(data) * R6_PER_HEIGHT
end
local function scaleR6(character: Model, data)
	local want = r6Scale(data)
	if math.abs(character:GetScale() - want) > 0.001 then pcall(function() character:ScaleTo(want) end) end
end
BodyService.R6Scale = r6Scale

local function heightChanges(humanoid, data)
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		local character = humanoid.Parent
		return character ~= nil and math.abs(character:GetScale() - r6Scale(data)) > 0.001
	end
	local value = humanoid:FindFirstChild("BodyHeightScale")
	return value ~= nil and math.abs(value.Value - Body.DrawScale(targetHeight(data))) > 0.001 -- (18 Dec: drawn = readout)
end

-- (owner, 3 Nov) the head grows 3% with every alter, like the height (GrowthSpurts.HeadScaleFor: from the shown height)
local function targetHead(data)
	if type(data.heightInches) == "number" then return Body.Scales.Head end -- (the giant NPC)
	-- (16 Dec, owner: "for beginner ... head smaller") the two beginner body stages (Growth Spurt 0-5 / 6-8) wear a smaller head
	if BLOCKY_PLAIN then return 1 end -- (17 Dec, owner: "head size should stay same throughout the entire progression. a 6'6 guy can have a 5'0 guy's head size")
	if false then local gs = data.growthSpurts or 0 return math.min(targetHeight(data), 1) * (if gs <= 5 then 0.85 elseif gs <= 8 then 0.9 else 1) end -- (owner: big bodies grow, the head stays stock size) -- (14 Dec, owner: "why is my head so big when im small") the head scales with the body
	return Body.Scales.Head * GrowthSpurts.HeadScaleFor(GrowthSpurts.ShownHeight(data))
end

local function headChanges(humanoid, data)
	if humanoid.RigType == Enum.HumanoidRigType.R6 then return false end -- (R6: the head scales with the whole body)
	local value = humanoid:FindFirstChild("HeadScale")
	return value ~= nil and math.abs(value.Value - targetHead(data)) > 0.001
end

-- { [muscleId] = level } from the player's data.
local function levelsOf(data)
	local levels = {}
	for id, entry in pairs(data.muscles or {}) do levels[id] = entry.level or 0 end
	return levels
end

-- the look's goal (and whether it's an alter's: at 6'0" the next alter's goal; Muscles.LookGoal, 27 Oct)
local function goalOf(data)
	-- lookGoal: only the giant NPCs' made-up data (their levels are built against their own spurt goal, 29 Nov)
	if type(data.lookGoal) == "number" then return data.lookGoal, false end
	return Muscles.LookGoal(data)
end

-- Total muscle progress 0..1 (the average of all muscles' level toward the goal).
local function progressOf(levels, goal)
	local total, count = 0, 0
	for _, level in pairs(levels) do
		total += math.clamp(level / math.max(goal, 1), 0, 1)
		count += 1
	end
	return count > 0 and total / count or 0
end

-- The growth numbers as text for an attribute: the look g (Muscles.LookG: full aesthetic at 2x the goal, mass monster
-- at 5x) for each muscle in Config.Muscles order, 3 decimals.
function BodyService.EncodeLevels(levels, goal, alter, floor)
	local shown = Muscles.LooksFromLevels(levels, goal, alter, floor)
	local parts = {}
	for index, muscle in ipairs(Muscles.List) do
		parts[index] = string.format("%.3f", shown[muscle.id])
	end
	return table.concat(parts, ",")
end

-- Every muscle at the same share of the maximum (NPC presets, the statue).
-- (4 Dec) a share per muscle GROUP (a trainer's body type, Config/Trainers.Builds): { Arms = 1.45, ... }
function BodyService.EncodeShapedShare(share, mults)
	local parts = {}
	for index, muscle in ipairs(Muscles.List) do
		parts[index] = string.format("%.3f", share * ((type(mults) == "table" and mults[muscle.group]) or 1))
	end
	return table.concat(parts, ",")
end
function BodyService.EncodeShare(share)
	local parts = {}
	for index = 1, #Muscles.List do parts[index] = string.format("%.3f", share) end
	return table.concat(parts, ",")
end

-- Put the muscle numbers and the look on any model/player that shows muscles (clients read these attributes).
function BodyService.PublishData(target, data)
	local settings = data.settings or {}
	local goal, alter = goalOf(data)
	local g = BodyService.EncodeLevels(levelsOf(data), goal, alter, Muscles.LookFloor(data)) -- (12 Nov: the spurt's kept look)
	-- (10 Dec, owner: "muscles look very jacked quickly") a player's DRAWN look follows the whole journey (Muscles.DrawLooksFromLevels)
	if target:IsA("Player") then
		local drawn = Muscles.DrawLooksFromLevels(levelsOf(data), goal, alter, data)
		local parts = {}
		local milestone = tonumber(data.alter and data.alter.highest) or 0
		local silhouette = if milestone >= 20 then { Shoulders = 1.13, Back = 1.08 }
			elseif milestone >= 15 then { Legs = 1.12 } elseif milestone >= 10 then { Arms = 1.12 } else {}
		for index, muscle in ipairs(Muscles.List) do
			parts[index] = string.format("%.3f", drawn[muscle.id] * (silhouette[muscle.group] or 1))
		end
		g = table.concat(parts, ",")
	end
	if target:GetAttribute("MuscleG") ~= g then target:SetAttribute("MuscleG", g) end
	-- (prompt 19) a PUMP SHOP try-on wins for a few seconds (PumpShopService sets TryOnTop / TryOnShorts on the player)
	local top = target:GetAttribute("TryOnTop") or settings.top or Body.DefaultTop
	-- (owner, 24 Oct) players are never shirtless: no top = the black tank top (NPCs keep their own look)
	if top == "Shirtless" and target:IsA("Player") then top = Body.PlayerTop end
	local shorts = target:GetAttribute("TryOnShorts") or settings.shorts or Body.DefaultShorts
	if target:GetAttribute("Top") ~= top then target:SetAttribute("Top", top) end
	-- (prompt 75) a tank top chosen at the clothing store's mirror (or being tried on there) goes over the player's own
	-- Roblox shirt; "Mine" there (settings.top = "Shirtless") shows that shirt again (MuscleRig.StyleFrom)
	local chosen = target:IsA("Player") and (target:GetAttribute("TryOnTop") ~= nil or (settings.top ~= nil and settings.top ~= "Shirtless")) or nil
	-- (2 Nov hotfix, Body.AllowShirtless off) "Mine" is gone: a player always wears the game's tank top
	if target:IsA("Player") and not Body.AllowShirtless then chosen = true end
	if target:GetAttribute("TopOverShirt") ~= chosen then target:SetAttribute("TopOverShirt", chosen) end
	if target:GetAttribute("Shorts") ~= shorts then target:SetAttribute("Shorts", shorts) end
	-- (prompt 21) the Body Alter skin worn ("Alter_<id>", MuscleRig: it replaces the skin stages), and the alter number
	local Alters = require(ReplicatedStorage.Shared.Config.Alters)
	local state = Alters.State(data)
	-- (owner, 27 Oct) a worn alter VARIANT shows over the worn alter (Config/Alters.Variants)
	local variant = Alters.WornVariant(data)
	local skin = if variant then Alters.VariantSkinName(variant.id) else Alters.SkinName(state.equipped or 0)
	if target:GetAttribute("Alter") ~= skin then target:SetAttribute("Alter", skin) end
	if target:GetAttribute("AlterNumber") ~= (state.highest or 0) then target:SetAttribute("AlterNumber", state.highest or 0) end
	-- (7 Dec, owner: skins with PERKS) the worn Robux skin's perk (Config/Alters.SkinPerks), only while it's worn: a BoostService
	-- source "Skin"; "SkinPerk" (the skin id) tells the client which perk is on
	if target:IsA("Player") then
		local perkId = if variant and Alters.SkinPerks and Alters.SkinPerks[variant.id] then variant.id else nil
		if target:GetAttribute("SkinPerk") ~= perkId then
			target:SetAttribute("SkinPerk", perkId)
			local BoostService = require(script.Parent.BoostService)
			if perkId then
				BoostService.SetPlayer(target, "Skin", { gains = 1 + Alters.VariantPerk(perkId, "exp"), coins = 1 + Alters.VariantPerk(perkId, "coins"),
					repSpeed = 1 + Alters.VariantPerk(perkId, "autoRep") })
			else
				BoostService.SetPlayer(target, "Skin", nil)
			end
		end
	end
	-- (owner, 5 Nov) the old STYLE alter tints are gone for good (skins replace them; refunded in DataMigrations step 3)
	if target:GetAttribute("AlterTint") ~= nil then target:SetAttribute("AlterTint", nil) end
end

-- The player's muscle levels and goal (for rigs that show them: the progress mirror).
function BodyService.LevelsOf(data) return levelsOf(data), goalOf(data) end

-- (owner, 1 Nov: "the faces still dont show") Roblox's default head (a player who never picked a head: Head 0) now
-- comes as a plain head with no face texture at all (no SurfaceAppearance, no Decal) and a classic face id isn't put on
-- it, so those players were faceless in the game (checked: a rig from HEINHEIN1922's avatar). Such a head gets Roblox's
-- classic smile (the built-in rbxasset face). A head with its own face (a dynamic head's SurfaceAppearance, or a face
-- Decal) is left as the player made it.
-- (owner, 2 Nov: "just make them their original head") a player's head is left as their avatar made it; only a head
-- with no face at all (no SurfaceAppearance, no Decal, no face in its own texture) gets the classic smile.
local CLASSIC_FACE = "rbxasset://textures/face.png"
function BodyService.EnsureFace(model: Instance?)
	local head = model and model:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then return end
	if head:FindFirstChildOfClass("SurfaceAppearance") or head:FindFirstChildOfClass("Decal") then return end
	if head:IsA("MeshPart") and head.TextureID ~= "" then return end -- (a dynamic head: its face is in its texture)
	local face = Instance.new("Decal")
	face.Name = "face"
	face.Face = Enum.NormalId.Front
	face.Texture = CLASSIC_FACE
	face.Parent = head
end

-- The body for a rig that is built from a HumanoidDescription (mirror rigs, NPCs, the statue).
function BodyService.PrepareDescription(desc, skin, heightScale, headGrowth)
	Body.ApplyTo(desc, skin, heightScale, headGrowth)
	return desc
end

-- Ask Roblox for the body part ids once, and keep the stored ones if that fails.
local function refreshBodyIds()
	local ok, details = pcall(AssetService.GetBundleDetailsAsync, AssetService, Body.BundleId)
	if not ok or type(details) ~= "table" or not details.Items then
		warn("[BodyService] couldn't look up the Robloxian 2.0 bundle; using the stored body ids")
		return
	end
	local found = {}
	for _, item in ipairs(details.Items) do
		if item.Type == "Asset" then
			local name = string.lower(item.Name or "")
			if string.find(name, "left arm", 1, true) then found.LeftArm = item.Id
			elseif string.find(name, "right arm", 1, true) then found.RightArm = item.Id
			elseif string.find(name, "left leg", 1, true) then found.LeftLeg = item.Id
			elseif string.find(name, "right leg", 1, true) then found.RightLeg = item.Id
			elseif string.find(name, "torso", 1, true) then found.Torso = item.Id end
		end
	end
	for part, id in pairs(found) do
		if Body.Parts[part] ~= id then
			warn("[BodyService] bundle " .. Body.BundleId .. " " .. part .. " is " .. id .. " (stored " .. tostring(Body.Parts[part]) .. "); using the lookup")
			Body.Parts[part] = id
		end
	end
end

-- Put the Robloxian body on a player's character (retries; never leaves the original body in place on purpose).
-- (owner, 1 Nov: "my character is not changed to the robloxian 2.0": Roblox's asset servers timed out on the five parts,
-- ApplyDescription still returned fine and the player kept their own body) it only counts once the torso really changed
-- (or the avatar already wore this body); otherwise again with a full reapply (ApplyDescriptionReset: the same
-- description twice is skipped), `tries` tries (default 8, about a minute).
local function torsoMeshOf(character): string?
	local torso = character and character:FindFirstChild("UpperTorso")
	return if torso and torso:IsA("MeshPart") then torso.MeshId else nil
end
local function applyBody(state, humanoid, data, tries: number?)
	local firstMesh, wore = state.firstMesh or torsoMeshOf(state.character), state.wore
	state.firstMesh = firstMesh
	for attempt = 1, tries or 8 do
		if humanoid.Parent ~= state.character or not state.character.Parent then return false end -- (respawned / left)
		local ok, desc = pcall(humanoid.GetAppliedDescription, humanoid)
		if ok and desc then
			if wore == nil then wore = desc.Torso == Body.Parts.Torso state.wore = wore end -- (their own avatar already has this torso)
			Body.ApplyTo(desc, state.skin, targetHeight(data), targetHead(data) / Body.Scales.Head)
			-- (17 Dec, owner: every player wears the same tank top + shorts) the avatar's own clothes never go on (EnsureSafeClothes
			-- adds ours): classic Shirt / Pants / T-shirt and layered clothing are dropped from the description
			desc.Shirt, desc.Pants, desc.GraphicTShirt = 0, 0, 0
			local keep = {}
			for _, acc in ipairs(desc:GetAccessories(true)) do if not acc.IsLayered then table.insert(keep, acc) end end
			pcall(desc.SetAccessories, desc, keep, true)
			-- (14 Dec, owner: "set me to blocky r15 avatar") with the growth-stage bodies (Config.Body.StageRigs) players wear the
			-- default Blocky R15 body under them (the stages start from the exact Blocky); NPCs / mirrors keep the Robloxian body
			-- (16 Dec, owner: "use the robloxian 2.0 as the starter character and put on muscle on it") players wear Robloxian 2.0
			-- (Body.ApplyTo's parts): it is stage 0 (BodyStagesR15 GS0-5), the muscle stages replace its meshes on each client
			-- (was: the default Blocky body, 0, 0, 0, 0, 0)
			if BLOCKY_PLAIN then desc.WidthScale, desc.DepthScale, desc.HeadScale, desc.BodyTypeScale, desc.ProportionScale = desc.HeightScale, desc.HeightScale, 1, 0, 0 end -- (17 Dec: head stays 1 at every height, owner)
			local applied
			-- Studio test hook: Workspace attribute TestBodyFail = n: the next n tries "succeed" without changing anything (like
			-- Roblox's asset timeouts)
			local fail = game:GetService("RunService"):IsStudio() and tonumber(workspace:GetAttribute("TestBodyFail")) or 0
			if fail > 0 then
				workspace:SetAttribute("TestBodyFail", if fail > 1 then fail - 1 else nil)
				applied = true
			else
				applied = pcall(if attempt == 1 and not state.retried then humanoid.ApplyDescription else humanoid.ApplyDescriptionReset, humanoid, desc)
				state.retried = true
			end
			-- (24 Dec, body-limbs) the swap took the avatar's clothes off: ours go on in this same step (they came SETTLE_TIME later: 0.35 s bare on film)
			local wearer = Players:GetPlayerFromCharacter(state.character)
			if wearer then BodyService.EnsureSafeClothes(state.character, wearer) end
			local mesh = torsoMeshOf(state.character)
			if applied and isR6(state.character) then
				-- R6: no body meshes to wait for (plain blocks); the height is the whole-character scale
				scaleR6(state.character, data)
				BodyService.EnsureFace(state.character)
				state.r6Applied = true
				return true
			end
			if applied and (wore or (mesh ~= nil and mesh ~= firstMesh)) then
				BodyService.EnsureFace(state.character)
				state.torsoMesh = mesh
				if attempt > 1 or state.retrying then print("[BodyService] Robloxian body on " .. state.character.Name .. " (after a retry)") end
				return true
			end
		end
		if attempt < (tries or 8) then task.wait(math.min(2 * attempt, 12)) end
	end
	if not tries then warn("[BodyService] couldn't apply the Robloxian body to " .. state.character.Name) end -- (setup's quick tries go on in the background)
	return false
end

local function smoothstep(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- (10 Dec, slower look) the stage meshes' girth at look g over their g 0 girth (Config.BodyStages: the widest object per
-- stage, linear between stages): how much of a region's width the muscle meshes already add
local StagesConfig = require(Shared.Config.BodyStages)
local GIRTH = { shoulders = { "UpperTorso", "X" }, depth = { "UpperTorso", "Z" }, hips = { "LowerTorso", "X" }, arms = { "RightUpperArm", "X" }, legs = { "RightUpperLeg", "X" } }
local girthTable = {}
local function girthAt(region: string, g: number): number
	local list = girthTable[region]
	if not list then
		list = {}
		local spec = GIRTH[region]
		for _, r in ipairs(StagesConfig.Regions) do
			if r.part == spec[1] then
				for _, st in ipairs(r.stages) do
					if type(st.g) == "number" and st.g <= 1 then
						local w = 0
						for _, ob in pairs(st.objects) do if ob.size then w = math.max(w, ob.size[spec[2]]) end end
						if w > 0 then table.insert(list, { st.g, w }) end
					end
				end
			end
		end
		table.sort(list, function(a, b) return a[1] < b[1] end)
		girthTable[region] = list
	end
	if #list < 2 then return 1 end
	g = math.clamp(g, list[1][1], list[#list][1])
	for i = 2, #list do
		local a, b = list[i - 1], list[i]
		if g <= b[1] then return (a[2] + (b[2] - a[2]) * (g - a[1]) / math.max(b[1] - a[1], 1e-6)) / list[1][2] end
	end
	return list[#list][2] / list[1][2]
end

-- The width factors for a player's data: { shoulders, hips, arms, legs, depth } (Config.Body.Widths). s = the height over
-- the starting height; k goes from Skinny to Maxed with the muscle progress (the average look g up to the full aesthetic
-- size, eased) and on to MassMonster with the average monster progress. The shoulders get the genetics frame on top.
-- (owner, 4 Nov) fullLegs = true (gym goer NPCs): the legs widen all the way; players' legs keep Muscles.LegWidthShare of
-- the mass monster widening (their legs are drawn at 80% of the mass monster, Muscles.DrawLook)
function BodyService.WidthFactors(data, fullLegs: boolean?)
	local W = Body.Widths
	local s = targetHeight(data) / (GrowthSpurts.GetHeight(0) / BodyShape.BaseHeight)
	local levels = levelsOf(data)
	local goal, alter = goalOf(data)
	local shown = Muscles.LooksFromLevels(levels, goal, alter, Muscles.LookFloor(data))
	local grown, monster = 0, 0
	for _, muscle in ipairs(Muscles.List) do
		local g = shown[muscle.id]
		grown += math.min(g, 1)
		monster += math.clamp((g - 1) / math.max(Muscles.MonsterG(muscle.id) - 1, 0.01), 0, 1)
	end
	local p, m = smoothstep(grown / #Muscles.List), monster / #Muscles.List
	-- (10 Dec, owner: "height can make ur muscles look longer = look smaller") PROPORTIONS, not widths: a player's girth /
	-- height ratio R follows the slower look curve (monotonic in x), width = s x R / M(g) (+ today's monster widening, which
	-- grows with s). A spurt never moves x, so the ratio stays and the width rises with the height. At Alter 25 these are
	-- today's widths exactly; from Alter 25 done (x = nil) and for NPCs: today's formula. Vault: 2026-12-10 Slower muscle look.
	local x = if fullLegs then nil else Muscles.CurveX(levels, goal, alter, data)
	local last = Muscles.LookCurve[#Muscles.LookCurve][1]
	local sTop = (GrowthSpurts.MaxHeightInches + GrowthSpurts.AlterInches * (last - GrowthSpurts.MaxSpurts())) / GrowthSpurts.GetHeight(0)
	local factors = {}
	for _, region in ipairs({ "shoulders", "hips", "arms", "legs", "depth" }) do
		local k = W.Skinny[region] + (W.Maxed[region] - W.Skinny[region]) * p
		local kMon = k + (W.MassMonster[region] - k) * m * (if region == "legs" and not fullLegs then Muscles.LegWidthShare() else 1)
		local f
		if x then
			-- (10 Dec v2, owner: "why am i so wide while i have 29.3k xp only") v1 (s x R / M from the 4'0" ratio) widened
			-- every region with the full height. Now today's frame rule with k blended by the drawn share F (thin and lanky
			-- early, never wider than the old max build below Alter 25); F steps at each spurt (Muscles.DrawKnots) so the
			-- torso never looks thinner right after one. Monster widening on top as today.
			local F = Muscles.DrawShare(x)
			local kF = W.Skinny[region] + (W.Maxed[region] - W.Skinny[region]) * F
			local kMonF = kF + (W.MassMonster[region] - kF) * m * (if region == "legs" and not fullLegs then Muscles.LegWidthShare() else 1)
			f = 1 + kMonF * (s - 1)
		else
			f = 1 + kMon * (s - 1)
		end
		factors[region] = math.floor(f / W.Step + 0.5) * W.Step
	end
	factors.shoulders *= Genetics.ShoulderWidth(data.genetics and data.genetics.frame)
	-- the shoulders always stay wider than the hips (whatever the frame and the blend)
	factors.shoulders = math.max(factors.shoulders, factors.hips * 1.3752 / 1.9966 * W.ShouldersOverHips)
	return factors
end

-- (14 Dec, owner: "turn off the body stretching too if its unrealistic") plain Blocky players (Body.StageRigs on,
-- Body.StageOverlay off): no per-part widening, and the height grows the whole body evenly (width + depth follow it)
local function applyFrame(character: Model, data, fullLegs: boolean?)
	if BLOCKY_PLAIN then return end
	local factors = BodyService.WidthFactors(data, fullLegs)
	BodyShape.ApplyWidths(character, factors)
	if character:GetAttribute("FrameWidth") ~= factors.shoulders then character:SetAttribute("FrameWidth", factors.shoulders) end
	if character:GetAttribute("WaistWidth") ~= factors.hips then character:SetAttribute("WaistWidth", factors.hips) end
end
BodyService.ApplyFrame = applyFrame

-- Is the Robloxian body still on? (something may have applied another outfit)
local function bodyIntact(state)
	if isR6(state.character) then return state.r6Applied == true end
	local torso = state.character:FindFirstChild("UpperTorso")
	if not torso or not torso:IsA("MeshPart") then return false end
	-- no remembered body means the swap never succeeded: try again (refresh runs every second)
	if not state.torsoMesh then return false end
	if torso.MeshId ~= state.torsoMesh then return false end
	return true
end

-- (owner, 2 Nov URGENT: players suspended by Roblox for "Sexual Content - your avatar broke the rules") the real character
-- on the server wears classic clothes: the game's tank top Shirt and gym shorts Pants (Config/Body.SafeClothes). The body
-- swap strips the avatar's own clothes and the muscles are only drawn on the clients, so the server's body was bare
-- skin. Checked every second (publish); a gym fit's own Shirt (CosmeticService) is left alone and only the shorts added.
-- Clients ignore these two (MuscleRig.StyleFrom).
function BodyService.EnsureSafeClothes(model: Model?, player: Player?)
	if not model or not model.Parent then return end
	local safe = Body.SafeClothes
	-- (17 Dec, owner: "everyone has to wear that same shirt and pants ... not trainers and npcs") every PLAYER wears the
	-- tank top + shorts: their own Shirt / Pants / T-shirt decal and layered clothing come off. A bought gym fit (CosmeticService
	-- "GymArcFit") stays. (Called for players only; was: the player's own classic clothes stayed.)
	local otherShirt, otherPants = false, false
	for _, child in ipairs(model:GetChildren()) do
		if child:IsA("Shirt") and child.Name == "GymArcFit" then otherShirt = true
		elseif (child:IsA("Shirt") and child.Name ~= safe.ShirtName) or (child:IsA("Pants") and child.Name ~= safe.PantsName) or child:IsA("ShirtGraphic") then child:Destroy()
		elseif child:IsA("Accessory") and child:FindFirstChild("Handle") and child.Handle:FindFirstChildOfClass("WrapLayer") then child:Destroy() end
	end
	local function ensure(className: string, name: string, property: string, image: string, wanted: boolean)
		local item = model:FindFirstChild(name)
		if not wanted then
			if item then item:Destroy() end
			return
		end
		if item and not item:IsA(className) then item:Destroy() item = nil end
		if not item then
			item = Instance.new(className)
			item.Name = name
			;(item :: any)[property] = image
			item.Parent = model
		elseif (item :: any)[property] ~= image then
			(item :: any)[property] = image
		end
	end
	ensure("Shirt", safe.ShirtName, "ShirtTemplate", safe.Shirt, not otherShirt)
	ensure("Pants", safe.PantsName, "PantsTemplate", safe.Pants, not otherPants)
	DarkOutfit.Put(player, model, model:FindFirstChild(safe.ShirtName)) -- (24 Dec, owner: always the dark grey sleeveless shirt + long pants)
end

-- Publish the numbers and fire the "you grew" moment when the overall progress passes a step.
local function publish(player, state, data)
	BodyService.EnsureSafeClothes(state.character, player)
	BodyService.PublishData(player, data)
	BodyService.EnsureSafeClothes(state.character, player) -- (24 Dec) again: a skin put on or off and the clothes change together, one change of the body
	local levels = levelsOf(data)
	local goal, alter = goalOf(data)
	local progress = progressOf(levels, goal)
	local step = 0
	for index, threshold in ipairs(THRESHOLDS) do
		if progress >= threshold - 1e-6 then step = index end
	end
	if state.step ~= nil and step > state.step then Remotes.PlayerEvent:FireClient(player, "Grew", { tier = step }) end
	state.step = step
	player:SetAttribute("SkinColor", state.skin)
end

local function setup(player, character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local data = PlayerData.WaitFor(player)
	if not humanoid or not data or not player.Parent then return end -- (26 Oct, memory: left while loading)
	local state = { character = character, busy = true }
	states[player] = state
	-- (14 Dec, owner: "when we get taller, only height gets taller, our entire character scaling is supposed to be bigger")
	-- plain Blocky players: no golden-ratio reshape, no width stretch (BodyShape skips BlockyBody), width = depth = height
	if BLOCKY_PLAIN then character:SetAttribute("BlockyBody", true) end
	local ok, original = pcall(humanoid.GetAppliedDescription, humanoid)
	state.original = ok and original or nil
	-- (owner, 31 Oct: "make it so that players start with normal skin color (not their avatar skin color) so that they
	-- can't mess up with alter colors later") everyone's body uses the same standard skin; the alter skins tint from it
	state.skin = FALLBACK_SKIN
	-- (1 Nov) two quick tries; if Roblox's asset servers are slow, the rest carry on in the background (below) so the
	-- muscles and the frame never wait a minute
	local bodyOn = player.Character == character and applyBody(state, humanoid, data, 2)
	task.wait(SETTLE_TIME)
	if player.Character == character then
		applyFrame(character, data)
		BodyShape.ApplyProportions(character)
		publish(player, state, data)
		character:SetAttribute("BodyVersion", (character:GetAttribute("BodyVersion") or 0) + 1) -- gear rebuilds on this
	end
	state.busy = false
	if not bodyOn and player.Character == character then
		state.retrying = true
		task.spawn(function()
			task.wait(3)
			local fixed = player.Character == character and applyBody(state, humanoid, data, 7)
			state.retrying = false
			if not fixed then
				warn("[BodyService] couldn't apply the Robloxian body to " .. character.Name)
				return
			end
			task.wait(SETTLE_TIME)
			if player.Character ~= character then return end
			local now = PlayerData.Get(player) or data
			applyFrame(character, now)
			BodyShape.ApplyProportions(character)
			publish(player, state, now)
			character:SetAttribute("BodyVersion", (character:GetAttribute("BodyVersion") or 0) + 1)
		end)
	end
end

local function refresh(player)
	local state = states[player]
	local data = PlayerData.Get(player)
	if not state or state.busy or not data then return end
	-- (prompt 66) during the Hall of Fame ceremony the body stays at its peak; HallOfFameService rebuilds it after
	if player:GetAttribute("HallCeremony") then return end
	local character = state.character
	if player.Character ~= character or not character.Parent then return end
	state.busy = true
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		local changed = false
		local taller, head = heightChanges(humanoid, data), headChanges(humanoid, data)
		if taller or head then
			-- a Growth Spurt or an alter: taller (the muscles are already reset, the clients shrink them), and an alter's
			-- bigger head (3 Nov)
			if taller and isR6(character) then
				scaleR6(character, data)
			elseif taller then
				local value = humanoid:FindFirstChild("BodyHeightScale")
				if value then value.Value = Body.DrawScale(targetHeight(data)) end -- (18 Dec: drawn = readout)
				if BLOCKY_PLAIN then -- (14 Dec) even growth: width + depth follow the height
					for _, n in ipairs({ "BodyWidthScale", "BodyDepthScale" }) do local v = humanoid:FindFirstChild(n) if v then v.Value = Body.DrawScale(targetHeight(data)) end end
				end
			end
			if BLOCKY_PLAIN then character:SetAttribute("BlockyBody", true) end
			if head then
				local value = humanoid:FindFirstChild("HeadScale")
				if value then value.Value = targetHead(data) end
			end
			task.wait(SETTLE_TIME)
			changed = true
		end
		if not bodyIntact(state) and not state.retrying then
			applyBody(state, humanoid, data)
			task.wait(SETTLE_TIME)
			changed = true
		end
		if changed then character:SetAttribute("BodyVersion", (character:GetAttribute("BodyVersion") or 0) + 1) end
		applyFrame(character, data) -- (also after a reroll, and after a rescale reset the widths)
		BodyShape.ApplyProportions(character) -- (only re-applies what a rescale / new body reset)
	end
	publish(player, state, data)
	state.busy = false
end

-- A copy of the player's own avatar description (their real head, hair, colors and clothes, before the Robloxian body),
-- or nil.
function BodyService.OriginalDescription(player)
	local state = states[player]
	return state and state.original and state.original:Clone() or nil
end

function BodyService.Rebuild(player)
	task.spawn(refresh, player)
end

-- The player's skin color (the avatar's own head color).
function BodyService.SkinOf(player)
	local state = states[player]
	return state and state.skin or FALLBACK_SKIN
end

local function onCharacter(player, character)
	states[player] = nil
	if not player:HasAppearanceLoaded() then
		player.CharacterAppearanceLoaded:Wait()
	end
	task.wait(0.1)
	if player.Character == character then setup(player, character) end
end

function BodyService.Start()
	task.spawn(refreshBodyIds)
	local function hook(player)
		player.CharacterAdded:Connect(function(character) onCharacter(player, character) end)
		if player.Character then task.spawn(onCharacter, player, player.Character) end
	end
	Players.PlayerAdded:Connect(hook)
	for _, player in ipairs(Players:GetPlayers()) do hook(player) end
	Players.PlayerRemoving:Connect(function(player) states[player] = nil end)

	task.spawn(function()
		while true do
			task.wait(REFRESH_EVERY)
			for player in pairs(states) do
				task.spawn(refresh, player)
			end
		end
	end)
end

return BodyService
