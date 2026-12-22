-- Preload (owner, 27 Oct: "how about u load while its in loading screen for textures, meshes, sounds, inventory, coach
-- dex, store and others"): what the loading screen loads before it fades, so nothing has to download the first time you
-- walk somewhere, hear something or open a window (those first-time loads were the short freezes).
--   Preload.Assets(onProgress, deadline): the world around you (every distinct mesh + texture, decal, particle image),
--     every sound effect (Config/Sounds, not the music: it streams), and the art the game shows later (alter skins +
--     variants, alter backgrounds, item art, court effects). At the deadline it stops waiting; the rest keeps loading in
--     the background.
--   Preload.Windows(deadline, buildOnly): Kit.PrewarmAll (each window built + drawn once behind the loading screen;
--     buildOnly after a SKIP: built, never drawn over the game).
-- (owner, 27 Oct: "even if player skips the loading screen, dont stop loading the stuff") the loading screen's SKIP keeps
-- all of it going behind the game (LoadingScreen preloadAll).
local ContentProvider = game:GetService("ContentProvider")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Preload = {}
local CHUNK = 40

local function list()
	local items, seen = {}, {}
	local function addInstance(instance, key)
		if key and key ~= "" and not seen[key] then
			seen[key] = true
			table.insert(items, instance)
		end
	end
	local function addImage(id)
		if type(id) == "number" then id = "rbxassetid://" .. id end
		if type(id) == "string" and id ~= "" and not seen[id] then
			seen[id] = true
			local image = Instance.new("ImageLabel")
			image.Image = id
			table.insert(items, image)
		end
	end
	local function addSound(id)
		if type(id) == "number" then id = "rbxassetid://" .. id end
		if type(id) == "string" and id ~= "" and not seen[id] then
			seen[id] = true
			local sound = Instance.new("Sound")
			sound.SoundId = id
			table.insert(items, sound)
		end
	end
	-- (look E, slow-phone check: the CHANGE button had no face for a second) our own GUI pictures come first
	pcall(function()
		local GlowUI = require(ReplicatedStorage.Shared.Config.GlowUI)
		if GlowUI.On("Hud") or GlowUI.On("MyBody") or GlowUI.On("Windows") then
			for _, id in pairs(GlowUI.Art) do addImage(id) end
			-- (23 Dec) the goal card's boss stood as an empty dark square until his picture was fetched
			for _, id in pairs(require(ReplicatedStorage.Shared.Config.UI).BossPortraits or {}) do addImage(id) end
		end
	end)
	-- the world
	for _, item in ipairs(Workspace:GetDescendants()) do
		if item:IsA("MeshPart") then
			addInstance(item, item.MeshId .. "|" .. item.TextureID)
		elseif item:IsA("Decal") then -- (Texture is a Decal too)
			addInstance(item, item.Texture)
		elseif item:IsA("ParticleEmitter") then
			addInstance(item, item.Texture)
		end
	end
	local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
	-- sound effects (the music streams by itself)
	pcall(function()
		local Sounds = require(Config.Sounds)
		for _, def in pairs(Sounds) do
			if type(def) == "table" and type(def.ids) == "table" and def.group ~= "Music" then
				for _, id in ipairs(def.ids) do addSound(id) end
			end
		end
	end)
	-- the art shown later
	pcall(function()
		local Alters = require(Config.Alters)
		for _, alter in ipairs(Alters.List) do
			if alter.textures then for _, map in pairs(alter.textures) do addImage(map) end end
		end
		for _, variant in ipairs(Alters.Variants or {}) do
			if variant.textures then addImage(variant.textures.color) end
			if variant.emblem then addImage(variant.emblem) end
		end
	end)
	pcall(function()
		local AlterThemes = require(Config.AlterThemes)
		for n = 1, 30 do
			local theme = AlterThemes.Get(n)
			if theme and theme.bg then addImage(theme.bg) end
		end
	end)
	pcall(function()
		local Boosts = require(Config.Boosts)
		for _, id in pairs(Boosts.Art or {}) do addImage(id) end
	end)
	pcall(function()
		local Court = require(Config.Court)
		for _, id in pairs(Court.VFX or {}) do addImage(id) end
	end)
	-- (5 Dec founder playtest: the trainer card's stamina icon was a blank red dot on a cold first roll) the UI icon sets
	pcall(function()
		local UI = require(Config.UI)
		for _, set in ipairs({ UI.Icons, UI.IconArt, UI.Icon3D, UI.BoostIcons, UI.MenuIcons }) do
			for _, id in pairs(set or {}) do if type(id) == "string" then addImage(id) end end
		end
	end)
	return items
end

function Preload.Assets(onProgress: ((number) -> ())?, deadline: number?)
	local items = list()
	local total = #items
	local done = 0
	local finished = false
	task.spawn(function()
		for start = 1, total, CHUNK do
			local chunk = table.move(items, start, math.min(start + CHUNK - 1, total), 1, {})
			pcall(function() ContentProvider:PreloadAsync(chunk) end)
			done = math.min(start + CHUNK - 1, total)
			if onProgress then pcall(onProgress, done / math.max(total, 1)) end
		end
		finished = true
	end)
	while not finished and (not deadline or os.clock() < deadline) do task.wait(0.1) end
	return total, done
end

function Preload.Windows(deadline: number?, buildOnly: boolean?)
	local ok, Kit = pcall(require, ReplicatedStorage.Shared.UI.Kit)
	-- (10 Dec) windows are built on their first open now (Kit.Modal); this only downloads their pictures, after the fade
	if ok and Kit.PreloadWindowArt then Kit.PreloadWindowArt() end
end

return Preload
