local mod = game.ReplicatedStorage.Shared.VFX.NorthStarFX
local s = mod.Source
local n = 0
local function rep(a, b) local i, j = s:find(a, 1, true); assert(i and not s:find(a, j + 1, true), 'anchor: ' .. a:sub(1, 60)); s = s:sub(1, i - 1) .. b .. s:sub(j + 1); n += 1 end
rep([==[local LOOK_A = {
	Crown_IceL = { SP, C("#BDE6FF") }, Crown_IceM = { SP, C("#7FC6F0") }, Crown_IceD = { SP, C("#3E86C8") },
	Crown_GoldL = { NEON, C("#FFD04A") }, Crown_GoldM = { NEON, C("#FFB627") }, Crown_GoldD = { SP, C("#C8740E") },
}]==], [==[-- (7 Dec, CHRISTMAS palette, owner: "the north star aura rn dont have christmas theme colors"): the North Star is the
-- gold tree-top star (its old ice facets are gold now, its gem red); the second star is a red sun with a snow-white core;
-- path, tails, shells and sigil are evergreen + deep red; the sparkle is snow white. (was ice-blue + gold)
local LOOK_A = {
	Crown_IceL = { SP, C("#FFE28A") }, Crown_IceM = { SP, C("#F2B630") }, Crown_IceD = { SP, C("#B87412") },
	Crown_GoldL = { NEON, C("#FF5A66") }, Crown_GoldM = { NEON, C("#D21E34") }, Crown_GoldD = { SP, C("#7E0E1C") },
}]==])
rep([==[local LOOK_B = { NS_SunCore = { NEON, C("#FFE7A0") }, NS_SunRays = { NEON, C("#FFB627") } }]==], [==[local LOOK_B = { NS_SunCore = { NEON, C("#FFF4E6") }, NS_SunRays = { NEON, C("#C8102E") } }]==])
rep([==[local GOLD, ICE, WHITE = C("#FFE999"), C("#A8E2FF"), Color3.new(1, 1, 1)]==], [==[local GOLD, RED, GREEN, SNOW, WHITE = C("#FFD45A"), C("#C8102E"), C("#1E9E4A"), C("#F4FBFF"), Color3.new(1, 1, 1)]==])
rep([==[	NS_PathRing = { NEON, C("#7FC6F0") }, NS_PathStars = { NEON, C("#FFC94D") },
	NS_ShellA = { FF, C("#A8E2FF") }, NS_ShellAStars = { NEON, C("#FFC94D") },
	NS_ShellB = { FF, C("#82C8F4") }, NS_ShellBStars = { NEON, C("#FFC94D") },
	NS_SigilRing = { NEON, C("#7FC6F0") }, NS_SigilStars = { NEON, C("#FFC94D") }, NS_SigilTicks = { NEON, C("#DDF5FF") },
	NS_CrownRing = { NEON, C("#FFC94D") }, NS_Shard = { NEON, C("#FFC94D") }, NS_Blade = { NEON, C("#7FC6F0") },]==], [==[	NS_PathRing = { NEON, C("#1E9E4A") }, NS_PathStars = { NEON, C("#FFC94D") },
	NS_ShellA = { FF, C("#E0263A") }, NS_ShellAStars = { NEON, C("#FFC94D") },
	NS_ShellB = { FF, C("#23A455") }, NS_ShellBStars = { NEON, C("#FFC94D") },
	NS_SigilRing = { NEON, C("#1E9E4A") }, NS_SigilStars = { NEON, C("#FFC94D") }, NS_SigilTicks = { NEON, C("#F4FBFF") },
	NS_CrownRing = { NEON, C("#FFC94D") }, NS_Shard = { NEON, C("#FFC94D") }, NS_Blade = { NEON, C("#F4FBFF") },
	NS_ShardRed = { NEON, C("#C8102E") },]==])
rep([==[local TAIL_A, TAIL_B = { NEON, C("#7FC6F0") }, { NEON, C("#FFB627") }]==], [==[local TAIL_A, TAIL_B = { NEON, C("#C8102E") }, { NEON, C("#1E9E4A") } -- gold star: red tail; red sun: green tail]==])
rep([==[img.BackgroundTransparency, img.Size, img.Image = 1, UDim2.fromScale(1, 1), if i == 1 then NorthStarFX.Images.glowA else NorthStarFX.Images.glowB]==], [==[img.BackgroundTransparency, img.Size, img.Image = 1, UDim2.fromScale(1, 1), NorthStarFX.Images.glowB -- (Christmas: the gold bloom; red-tinted behind the red sun)
			img.ImageColor3 = if i == 1 then Color3.new(1, 1, 1) else C("#FF6A78")]==])
rep([==[light.Color, light.Range, light.Brightness, light.Shadows = ICE:Lerp(GOLD, 0.5), 10 * k, 1.6, false]==], [==[light.Color, light.Range, light.Brightness, light.Shadows = GOLD:Lerp(RED, 0.25), 10 * k, 1.6, false]==])
rep([==[for i = 1, (if reduced then 6 else 8) do table.insert(self._shards, piece("NS_Shard", PIECE.NS_Shard, k)) end]==], [==[for i = 1, (if reduced then 6 else 8) do table.insert(self._shards, piece("NS_Shard", if i % 2 == 0 then PIECE.NS_ShardRed else PIECE.NS_Shard, k)) end]==])
rep([==[			tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.4), NumberSequenceKeypoint.new(1, 1) })]==], [==[			tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.4), NumberSequenceKeypoint.new(1, 1) })
			tr.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, SNOW), ColorSequenceKeypoint.new(0.35, RED), ColorSequenceKeypoint.new(1, GREEN) })]==])
local f, e = loadstring(s)
assert(f, e)
mod.Source = s
return 'xmas pairs ' .. n .. ', len ' .. #s
