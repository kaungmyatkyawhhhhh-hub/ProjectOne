# North Star Christmas recolour (7 Dec, owner via founder: "the north star aura rn dont have christmas theme colors").
# Gold tree-top North Star, a red sun, evergreen + deep red trails / shells / path, snow-white sparkle. Meshes unchanged.
# Applies the pairs to NorthStarFX.luau and writes patch_xmas.lua (same pairs, for Studio execute_luau).
import io

PAIRS = [
    # star A = the gold tree-top North Star with a red gem
    ('''local LOOK_A = {
	Crown_IceL = { SP, C("#BDE6FF") }, Crown_IceM = { SP, C("#7FC6F0") }, Crown_IceD = { SP, C("#3E86C8") },
	Crown_GoldL = { NEON, C("#FFD04A") }, Crown_GoldM = { NEON, C("#FFB627") }, Crown_GoldD = { SP, C("#C8740E") },
}''',
     '''-- (7 Dec, CHRISTMAS palette, owner: "the north star aura rn dont have christmas theme colors"): the North Star is the
-- gold tree-top star (its old ice facets are gold now, its gem red); the second star is a red sun with a snow-white core;
-- path, tails, shells and sigil are evergreen + deep red; the sparkle is snow white. (was ice-blue + gold)
local LOOK_A = {
	Crown_IceL = { SP, C("#FFE28A") }, Crown_IceM = { SP, C("#F2B630") }, Crown_IceD = { SP, C("#B87412") },
	Crown_GoldL = { NEON, C("#FF5A66") }, Crown_GoldM = { NEON, C("#D21E34") }, Crown_GoldD = { SP, C("#7E0E1C") },
}'''),
    ('local LOOK_B = { NS_SunCore = { NEON, C("#FFE7A0") }, NS_SunRays = { NEON, C("#FFB627") } }',
     'local LOOK_B = { NS_SunCore = { NEON, C("#FFF4E6") }, NS_SunRays = { NEON, C("#C8102E") } }'),
    ('local GOLD, ICE, WHITE = C("#FFE999"), C("#A8E2FF"), Color3.new(1, 1, 1)',
     'local GOLD, RED, GREEN, SNOW, WHITE = C("#FFD45A"), C("#C8102E"), C("#1E9E4A"), C("#F4FBFF"), Color3.new(1, 1, 1)'),
    ('''	NS_PathRing = { NEON, C("#7FC6F0") }, NS_PathStars = { NEON, C("#FFC94D") },
	NS_ShellA = { FF, C("#A8E2FF") }, NS_ShellAStars = { NEON, C("#FFC94D") },
	NS_ShellB = { FF, C("#82C8F4") }, NS_ShellBStars = { NEON, C("#FFC94D") },
	NS_SigilRing = { NEON, C("#7FC6F0") }, NS_SigilStars = { NEON, C("#FFC94D") }, NS_SigilTicks = { NEON, C("#DDF5FF") },
	NS_CrownRing = { NEON, C("#FFC94D") }, NS_Shard = { NEON, C("#FFC94D") }, NS_Blade = { NEON, C("#7FC6F0") },''',
     '''	NS_PathRing = { NEON, C("#1E9E4A") }, NS_PathStars = { NEON, C("#FFC94D") },
	NS_ShellA = { FF, C("#E0263A") }, NS_ShellAStars = { NEON, C("#FFC94D") },
	NS_ShellB = { FF, C("#23A455") }, NS_ShellBStars = { NEON, C("#FFC94D") },
	NS_SigilRing = { NEON, C("#1E9E4A") }, NS_SigilStars = { NEON, C("#FFC94D") }, NS_SigilTicks = { NEON, C("#F4FBFF") },
	NS_CrownRing = { NEON, C("#FFC94D") }, NS_Shard = { NEON, C("#FFC94D") }, NS_Blade = { NEON, C("#F4FBFF") },
	NS_ShardRed = { NEON, C("#C8102E") },'''),
    ('local TAIL_A, TAIL_B = { NEON, C("#7FC6F0") }, { NEON, C("#FFB627") }',
     'local TAIL_A, TAIL_B = { NEON, C("#C8102E") }, { NEON, C("#1E9E4A") } -- gold star: red tail; red sun: green tail'),
    ('img.BackgroundTransparency, img.Size, img.Image = 1, UDim2.fromScale(1, 1), if i == 1 then NorthStarFX.Images.glowA else NorthStarFX.Images.glowB',
     'img.BackgroundTransparency, img.Size, img.Image = 1, UDim2.fromScale(1, 1), NorthStarFX.Images.glowB -- (Christmas: the gold bloom; red-tinted behind the red sun)\n\t\t\timg.ImageColor3 = if i == 1 then Color3.new(1, 1, 1) else C("#FF6A78")'),
    ('light.Color, light.Range, light.Brightness, light.Shadows = ICE:Lerp(GOLD, 0.5), 10 * k, 1.6, false',
     'light.Color, light.Range, light.Brightness, light.Shadows = GOLD:Lerp(RED, 0.25), 10 * k, 1.6, false'),
    ('for i = 1, (if reduced then 6 else 8) do table.insert(self._shards, piece("NS_Shard", PIECE.NS_Shard, k)) end',
     'for i = 1, (if reduced then 6 else 8) do table.insert(self._shards, piece("NS_Shard", if i % 2 == 0 then PIECE.NS_ShardRed else PIECE.NS_Shard, k)) end'),
    ('			tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.4), NumberSequenceKeypoint.new(1, 1) })',
     '			tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.4), NumberSequenceKeypoint.new(1, 1) })\n\t\t\ttr.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, SNOW), ColorSequenceKeypoint.new(0.35, RED), ColorSequenceKeypoint.new(1, GREEN) })'),
]

if __name__ == "__main__":
    p = "NorthStarFX.luau"
    s = open(p, encoding="utf-8").read()
    for a, b in PAIRS:
        assert s.count(a) == 1, a[:60]
        s = s.replace(a, b)
    assert " ICE" not in s and "ICE:" not in s
    open(p, "w", encoding="utf-8", newline="\n").write(s)
    # Studio patch: the same pairs
    def lua_str(x):
        return "[==[" + x + "]==]"
    out = ["local mod = game.ReplicatedStorage.Shared.VFX.NorthStarFX", "local s = mod.Source", "local n = 0",
           "local function rep(a, b) local i, j = s:find(a, 1, true); assert(i and not s:find(a, j + 1, true), 'anchor: ' .. a:sub(1, 60)); s = s:sub(1, i - 1) .. b .. s:sub(j + 1); n += 1 end"]
    for a, b in PAIRS:
        out.append("rep(" + lua_str(a) + ", " + lua_str(b) + ")")
    out += ["local f, e = loadstring(s)", "assert(f, e)", "mod.Source = s", "return 'xmas pairs ' .. n .. ', len ' .. #s"]
    open("patch_xmas.lua", "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
    print(len(s.encode()), "bytes; patch_xmas.lua written")
