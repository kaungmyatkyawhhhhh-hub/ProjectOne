"""into_game.py (28 Dec 2026): puts the code rows of four new cars into the game: bentz_cls63s, bentz_cla45, bentz_g63, lexis_lx570.
  python tools/newcar/into_game.py --dry      prints the diff, writes nothing
  python tools/newcar/into_game.py --apply    writes. Refuses to run twice
  --root <folder>                             another copy (a folder with src/, tools/economy/model.py and tools/cars/test_lamps.lua in it)
Every old text must stand in its file exactly once; if one doesn't, nothing at all is written. Line endings stay as they are.
Rows measured on the OLD bodies (badge covers, tail spots, windscreen, dials, steering wheel) are taken out.
Lamp part names: lamp_names.json next to this file (the import step renames the parts). Run this only when the new
models are ready to go in: the code takes the cars off Cars.OLD_MODELS, so they are sold at once."""
import difflib, os, re, sys

NEW = 'lexis_lx570'
E = []  # (file, old text, new text)


def rep(f, old, new):
    E.append((f, old, new))


def add_after(f, old, more):
    rep(f, old, old + more)


def cut(f, start, lines):
    """takes out a table block: from the line `start` to its closing line, which must be `lines` lines long"""
    E.append((f, ('BLOCK', start, lines), ''))


def field(f, line_start, *pairs):
    """changes several values on the ONE line that starts with line_start"""
    E.append((f, ('LINE', line_start, pairs), ''))


# ---------------------------------------------------------------- the roster
F = 'src/shared/Cars.lua'
field(F, '\t{ Id = "bentz_cla45",', ('C118 Turbo', 'C117 Turbo'), ('ZeroToSixty = 4.0', 'ZeroToSixty = 4.5'),
      ('Price = 95000,', 'Price = 19000, PriceSource = "used", StatPrice = 95000, NoCrate = true,'))
field(F, '\t{ Id = "bentz_cls63s",', ('TopSpeed = 186', 'TopSpeed = 155'), ('ZeroToSixty = 3.6', 'ZeroToSixty = 3.5'), (' Price = 42500,', ' Price = 24000,'),
      ('StatPrice = 160000,', 'StatPrice = 160000, NoCrate = true,'))
field(F, '\t{ Id = "bentz_g63",', ('TopSpeed = 149', 'TopSpeed = 130'), ('ZeroToSixty = 4.4', 'ZeroToSixty = 5.3'), (' Price = 197000,', ' Price = 55000,'),
      ('PriceSource = "new"', 'PriceSource = "used"'), ('StatPrice = 260000,', 'StatPrice = 260000, NoCrate = true,'))
rep(F, '\t{ Id = "bentz_g63",', '\t-- J200: 2016 LX 570, 5.7 V8 (383 hp, 2,680 kg)\n\t{ Id = "lexis_lx570", Name = "Stealth-Apex J200", Class = "SUV", Tier = "Mid", TopSpeed = 137, ZeroToSixty = 7.3, Handling = 0.48, '
    'Price = 47000, PriceSource = "used", NoCrate = true, Color = Color3.fromRGB(12, 12, 14), Order = 32.5 },\n\t{ Id = "bentz_g63",')
add_after(F, '\tRarity: string?, -- Common / Uncommon / Rare / Epic / Legendary / Mythic / Hypercar (crate tiers); CarMeta\n',
          '\tNoCrate: boolean?, -- (28 Dec 2026) a dealership car that never comes out of a crate (CrateLogic.pools)\n')
rep(F, 'bnw_530i = true, bentz_cla45 = true, chevo_c6 = true, --', 'bnw_530i = true, chevo_c6 = true, -- (28 Dec: bentz_cla45 is back, its new C117 model)')
rep(F, 'bnw_m8gc = true, bentz_cla45 = true,\n\tbentz_cls63s = true, dodger_challenger', 'bnw_m8gc = true,\n\tdodger_challenger')
rep(F, 'bentz_gle53 = true, bentz_g63 = true, byt_u8 = true, porsha_panamera', 'bentz_gle53 = true, byt_u8 = true, porsha_panamera')
rep(F, '\t{ Name = "TRI-STAR SILBER C118", Ids = { "bentz_cla45" } },\n', '')
add_after(F, '\t{ Name = "TRI-STAR SILBER W177", Ids = { "bentz_a45s" } },\n', '\t{ Name = "TRI-STAR SILBER C117", Ids = { "bentz_cla45" } },\n')
add_after(F, '\t{ Name = "STEALTH-APEX J310", Ids = { "lexis_lx700" } },\n', '\t{ Name = "STEALTH-APEX J200", Ids = { "lexis_lx570" }, NoTrims = true },\n')

F = 'src/shared/CrateLogic.lua'
rep(F, '\t\tif spec.Rarity and pools[spec.Rarity] then', '\t\tif spec.Rarity and pools[spec.Rarity] and not spec.NoCrate then')
rep(F, '-- rarity -> the ids of its cars on sale. `list`: Cars.List', '-- rarity -> the ids of its cars on sale (not the dealership-only ones: NoCrate, 28 Dec). `list`: Cars.List')

F = 'src/shared/CarMeta.lua'
WHY = ' -- (2026-12-28: new model; model.py today x 1.107 = the frozen run\'s scale, as the CP9A)\n'
rep(F, '\tbentz_cls63s = { p = 520000, s = "I", r = "Rare" },\n',
    '\tbentz_cla45 = { p = @cla45P, s = "L", r = "@cla45R" },' + WHY + '\tbentz_cls63s = { p = @cls63sP, s = "L", r = "@cls63sR" },' + WHY)
rep(F, '\tbentz_g63 = { p = 460000, s = "L", r = "Rare" },\n', '\tbentz_g63 = { p = @g63P, s = "L", r = "@g63R" },' + WHY)
rep(F, '\tlexis_lx700 = {', '\tlexis_lx570 = { p = @lx570P, s = "L", r = "@lx570R" },' + WHY + '\tlexis_lx700 = {')

# the price model: the CLS is a dealer car now, or its next run makes it an import again
F = 'tools/economy/model.py'
rep(F, '"bnw_m8gc": "M cars not sold in MM", "bentz_cls63s": "AMG import",', '"bnw_m8gc": "M cars not sold in MM",')
rep(F, '    "bentz_gls": "GLS Maybach: a few",', '    "bentz_cls63s": "owner: Local (28 Dec)", "bentz_cla45": "owner: Local (28 Dec)", "lexis_lx570": "owner: Local (28 Dec)",\n    "bentz_gls": "GLS Maybach: a few",')

# ---------------------------------------------------------------- numbers
F = 'src/shared/CarStats.lua'
rep(F, 'porsha_panamera = true, bentlee_contgt = true,\n', 'porsha_panamera = true, bentlee_contgt = true, bentz_cls63s = true, lexis_lx570 = true,\n')
rep(F, 'lexis_lx700 = 2600,', 'lexis_lx700 = 2600, lexis_lx570 = 2680,')
rep(F, 'bentz_cla45 = 1650,', 'bentz_cla45 = 1585,')
rep(F, '\txiaomo_su7 = 2200, bnw_x6 = 2250, bnw_x7 = 2450, bentz_gle53 = 2300, bentz_g63 = 2560,', '\txiaomo_su7 = 2200, bnw_x6 = 2250, bnw_x7 = 2450, bentz_gle53 = 2300, bentz_g63 = 2550,')
rep(F, 'lexis_lx700 = 409,', 'lexis_lx700 = 409, lexis_lx570 = 383,')
rep(F, 'bentz_cls63s = 603,', 'bentz_cls63s = 577,')
rep(F, 'bentz_g63 = 577,', 'bentz_g63 = 536,')
rep(F, 'bentz_cla45 = 416,', 'bentz_cla45 = 355,')
rep(F, 'lexis_lx700 = 7 }', 'lexis_lx700 = 7, lexis_lx570 = 7, bentz_cls63s = 4 }')
rep(F, 'lexis_lx700 = 5.8,', 'lexis_lx700 = 5.8, lexis_lx570 = 6.0,')
rep(F, 'bentz_cls63s = 7.0,', 'bentz_cls63s = 6.5,')

F = 'src/shared/CarPhysicsData.lua'
rep(F, '(C118, 2.0 turbo, 8-speed DCT)', '(C117, 2015, 2.0 turbo, 7-speed DCT)')
rep(F, 'CLA 45 4MATIC+ ', 'CLA 45 4MATIC ')
field(F, '\tbentz_cla45 = {', ('gears = 8', 'gears = 7'), ('tyreF = 255, tyreR = 255, aspectF = 35, aspectR = 35, rimF = 19, rimR = 19', 'tyreF = 235, tyreR = 235, aspectF = 40, aspectR = 40, rimF = 18, rimR = 18'),
      ('caliper = "grey"', 'caliper = "red"'), ('z60 = 4,', 'z60 = 4.5,'), ('hp = 382, nm = 480', 'hp = 355, nm = 450'))
rep(F, "7-speed MCT, Driver's Package)", '7-speed MCT, 2014)')
field(F, '\tbentz_cls63s = {', ('z60 = 3.6', 'z60 = 3.5'), ('top = 186', 'top = 155'))
rep(F, "Mercedes-AMG G 63 (W463A, 4.0 V8 biturbo, 9-speed auto, Driver's Package)", 'Mercedes G 63 AMG (W463, the old body, 2015, 5.5 V8 biturbo, 7-speed auto)')
field(F, '\tbentz_g63 = {', ('gears = 9', 'gears = 7'), ('tyreF = 295, tyreR = 295, aspectF = 40, aspectR = 40, rimF = 21, rimR = 21', 'tyreF = 275, tyreR = 275, aspectF = 50, aspectR = 50, rimF = 20, rimR = 20'),
      ('caliper = "silver"', 'caliper = "red"'), ('z60 = 4.4, top = 149, hp = 577, nm = 850', 'z60 = 5.3, top = 130, hp = 536, nm = 760'))
rep(F, '\t-- Lexus LX 700h (J310,', '\t-- Lexus LX 570 (J200, 2016, 5.7 V8, 8-speed auto; stop: Edmunds 60-0 mph 119 ft, scaled)\n'
    '\tlexis_lx570 = { front = 0.53, drive = "AWD", rear = 0.6, gears = 8, box = "auto", shift = 0.35, tyreF = 275, tyreR = 275, aspectF = 50, aspectR = 50, rimF = 21, rimR = 21, tyre = "allseason", brakes = "steel", '
    'pistons = 4, caliper = "grey", lugs = 5, stop = 39, z60 = 7.3, top = 137, hp = 383, nm = 546, redline = 6, cg = 0.78, downforce = 0 },\n\t-- Lexus LX 700h (J310,')

F = 'src/shared/CarBuilder.lua'
rep(F, 'lexis_lx700 = 2.85,', 'lexis_lx700 = 2.85, lexis_lx570 = 2.85,')
rep(F, ' bentz_g63 = 2.89,', ' bentz_g63 = 2.85,')

rep('src/shared/ConfigFeel.lua', 'toyoka_lc300 = true, lexis_lx700 = true, bnw_x6', 'toyoka_lc300 = true, lexis_lx700 = true, lexis_lx570 = true, bentz_cls63s = true, bnw_x6')
F = 'src/shared/Config.lua'
rep(F, 'lexis_lx700 = 3600,', 'lexis_lx700 = 3600, lexis_lx570 = 3500,')
add_after(F, '\tlambrini_revuelto = true, -- scissor\n', '\t-- (28 Dec 2026) the four new models, four doors each\n\tbentz_cls63s = true,\n\tbentz_cla45 = true,\n\tbentz_g63 = true,\n\tlexis_lx570 = true,\n')

# ---------------------------------------------------------------- sound and dials
add_after('src/shared/ConfigSounds.lua', '\t\t\tpleiad_zc6 = { family = "B4_FA20", volume = 0.95 },\n',
          '\t\t\t-- (2026-12-28) four new cars on sets the game has (stand-ins until the owner has listened)\n'
          '\t\t\tbentz_cls63s = { family = "V8_M177", volume = 1.05, tone = { low = 1, drive = 0.05 }, bands = { shots = { Pops = 1.1 } } },\n'
          '\t\t\tbentz_g63 = { family = "V8_M177", volume = 1.1, tone = { low = 3, high = -1 }, bands = { shots = { Pops = 0.8 } } }, -- deeper: side pipes\n'
          '\t\t\tbentz_cla45 = { family = "I4_ECOBOOST", tone = { low = 1, drive = 0.06 } }, -- raspy, pops\n'
          '\t\t\tlexis_lx570 = { family = "V8_CROSSPLANE", volume = 0.55, tone = { high = -6 }, bands = { liftPops = false, coast = { mid = -5, high = -14 } } }, -- quiet, smooth, no pops\n')
F = 'src/client/EngineSim.lua'
add_after(F, '\tbentz_sls = na(5.5, 116, 90, 22),\n', '\tbentz_cls63s = tb(1.0, 1700, 2250, 5.0, 112, 92, 10),\n\tbentz_cla45 = tb(1.7, 1700, 2400, 5.0, 112, 90, 14),\n\tbentz_g63 = tb(0.9, 1700, 2200, 5.0, 110, 92, 10),\n')
add_after(F, '\tlexis_lfa_circuit = na(6.0, 114, 90, 18),\n', '\tlexis_lx570 = na(4.5, 108, 88, 8),\n')
F = 'src/shared/ExhaustTips.lua'
for tail in ('{ 0.1326, 0.0629, 0.0227 } },', '{ 0.1353, 0.0698, 0.0236 } },', '{ { -0.0919, 0.0724, 0.0195 } },'):
    rep(F, tail + ' -- from build/new4, not in the game yet', tail)

# ---------------------------------------------------------------- lamps, paint, plates
F = 'src/client/CarLamps.lua'
add_after(F, '\tbentz_sls = true, ferrara_599 = true, mclaran_12c = true, nisun_350z = true, -- (the same, 2026-11-21)\n',
          '\tbentz_cls63s = true, bentz_cla45 = true, bentz_g63 = true, lexis_lx570 = true, -- (the new models\' own lamps, 2026-12-28; names: tools/newcar/lamp_names.json)\n')
rep(F, '\tbentz_gls = true,\n} :: { [string]: boolean }', '\tbentz_gls = true, bentz_cls63s = true, bentz_cla45 = true, bentz_g63 = true,\n} :: { [string]: boolean }')
rep(F, 'lexis_lfa = XENON, lexis_lfa_circuit = XENON,', 'lexis_lfa = XENON, lexis_lfa_circuit = XENON, bentz_cla45 = XENON, bentz_g63 = XENON,')
rep(F, 'bentz_gls = LED, bentz_s680 = LED,', 'bentz_gls = LED, bentz_s680 = LED, bentz_cls63s = LED, lexis_lx570 = LED,')
add_after(F, '\tlocal lit = beam == "low" or beam == "high"\n',
          "\t-- (28 Dec) LampFx_HeadLow: the low beam's own lens on a car whose HeadCore is only the day strip (G63, CLS): dark by day\n"
          '\tlocal k = if beam == "high" then 1 else L.LowCoreLit\n'
          '\tset(c, "HeadLow", if lit then 0 else 1, Color3.new(colour.R * k, colour.G * k, colour.B * k))\n')
F = 'src/client/LampLife.lua'
rep(F, '"bentz_sls", "lexis_lfa", "lexis_lfa_circuit" })\n-- tail', '"bentz_sls", "lexis_lfa", "lexis_lfa_circuit", "bentz_cls63s", "lexis_lx570" })\n-- tail')
rep(F, '"ronin_cz4a", "pleiad_zc6", "nisun_350z" })', '"ronin_cz4a", "pleiad_zc6", "nisun_350z", "bentz_cls63s", "bentz_cla45", "lexis_lx570" })')
add_after('src/client/CarFinish.lua', '\tpleiad_zc6 = true,\n', '\tbentz_cls63s = true, -- (28 Dec 2026: these four)\n\tbentz_cla45 = true,\n\tbentz_g63 = true,\n\tlexis_lx570 = true,\n')
F = 'src/shared/PlateSpots.lua'
rep(F, '} :: { [string]: { rear: { number }?, front: { number }? } }',
    '\t-- (28 Dec 2026) the four new models, worked out from the shape; the G63\'s spare wheel sticks out, so its rear plate is far in\n'
    '\tbentz_cla45 = { rear = { 0.1720, 0.0314, 21.8, 0.0669, 0.0305 }, front = { 0.0941, 0.0003, 0.0, 0.0669, 0.0305 } },\n'
    '\tbentz_cls63s = { rear = { 0.1610, 0.0259, 8.3, 0.0664, 0.0302 }, front = { 0.0781, 0.0035, 0.0, 0.0664, 0.0302 } },\n'
    '\tbentz_g63 = { rear = { 0.1106, 0.0578, 0.0, 0.0730, 0.0333 }, front = { 0.1335, 0.0000, 0.0, 0.0730, 0.0333 } },\n'
    '\tlexis_lx570 = { rear = { 0.1682, 0.0260, 0.7, 0.0645, 0.0294 }, front = { 0.1211, 0.0025, 0.0, 0.0645, 0.0294 } },\n'
    '} :: { [string]: { rear: { number }?, front: { number }? } }')

# the lamp test's own list of cars whose inner lamp is only the day strip
rep('tools/cars/test_lamps.lua', 'lambrini_revuelto bentz_gls")', 'lambrini_revuelto bentz_gls bentz_cls63s bentz_cla45 bentz_g63")')

# ---------------------------------------------------------------- rows of the OLD bodies: out
cut('src/client/BrandMarks.lua', '\tbentz_cls63s = {\n', 21)
cut('src/client/TailLights.lua', '\tbentz_cls63s = {\n', 8)
cut('src/client/DialLooks.lua', '\tbentz_cls63s = {\n', 4)
cut('src/client/DialLooks.lua', '\tbentz_g63 = {\n', 4)
rep('src/client/Windscreens.lua', '\tbentz_g63 = { 0.211, 0.397, 0.871, 0.491, 0.502, 0.166 },\n', '')
rep('src/client/Windscreens.lua', '\tbentz_cls63s = { 0.206, 0.275, 0.465, 0.886, 0.696, 0.381 },\n', '')
F = 'src/client/CarSkin.lua'
cut(F, '\tbentz_cls63s = { -- CLS 63 S\n', 4)
cut(F, "\tbentz_g63 = { -- 2015 G63 (its own cluster, like the owner's photo)\n", 4)
rep(F, '\tbentz_cla45 = "AMG",\n', '')
rep(F, '\tbentz_cla45 = { from = "bentz_c63c", rear = 1.8 },\n', '')
rep(F, "the CLA 45 and the GLE take the 2017 C63 AMG coupe's cockpit", "the GLE takes the 2017 C63 AMG coupe's cockpit")
rep(F, '\tbentz_cla45 = "AMGFlat", bentz_cls63s = "AMGFlat", bentz_gle53 = "AMGFlat", bentz_g63 = "AMGFlat", brabos_g63 = "AMGFlat",\n',
    '\tbentz_gle53 = "AMGFlat", brabos_g63 = "AMGFlat", -- (28 Dec: the CLA 45, CLS 63 and G63 have their new cabins\' own wheels)\n')

# ---------------------------------------------------------------- thanks
rep('src/shared/Credits.lua', '\t"Car trailer: ',
    '\t"Tri-Star Silber C218 V8 S: body based on a model by tonielpro520 (CC BY), changed by us",\n'
    '\t"Tri-Star Silber C117 Turbo: body based on a model by snowcappedandescrash (Sketchfab Free Standard), changed by us",\n'
    '\t"Tri-Star Silber W463 V8: sizes and inside after models by Sxi.Sai and Lexyc16 (CC BY), changed by us",\n'
    '\t"Stealth-Apex J200: body based on a model by VladGolik (CC BY), changed by us",\n\t"Car trailer: ')

# game price and rarity (tools/economy/model.py on the new numbers x 1.107, two figures)
PRICES = {'cla45': (290000, 'Uncommon'), 'cls63s': (430000, 'Rare'), 'g63': (460000, 'Rare'), 'lx570': (85000, 'Common')}


def one(text, old, f, errs):
    n = text.count(old)
    if n != 1:
        errs.append('%s: found %d times, not once: %s' % (f, n, old.strip()[:110].replace('\n', ' / ')))
    return n == 1


def work(root):
    was, now, eol, errs = {}, {}, {}, []
    for f, old, new in E:
        if f not in now:
            with open(os.path.join(root, f), 'rb') as h:
                raw = h.read()
            crlf, lf = raw.count(b'\r\n'), raw.count(b'\n')
            if crlf not in (0, lf):
                errs.append('%s: mixed line endings' % f)
            eol[f] = '\r\n' if crlf else '\n'
            was[f] = now[f] = raw.decode('utf-8').replace('\r\n', '\n')
        t = now[f]
        for k, (p, r) in PRICES.items():
            new = new.replace('@%sP' % k, str(p)).replace('@%sR' % k, r)
        if isinstance(old, str):
            if one(t, old, f, errs):
                now[f] = t.replace(old, new)
            continue
        kind, start, rest = old
        if not one(t, '\n' + start, f, errs):
            continue
        a = t.index('\n' + start) + 1
        if kind == 'BLOCK':
            b = t.index('\n\t},\n', a) + 5
            if t[a:b].count('\n') != rest:
                errs.append('%s: block %s has %d lines, not %d' % (f, start.strip(), t[a:b].count('\n'), rest))
            now[f] = t[:a] + t[b:]
        else:
            b = t.index('\n', a)
            line = t[a:b]
            for o, n in rest:
                if one(line, o, f + ' ' + start.strip(), errs):
                    line = line.replace(o, n)
            now[f] = t[:a] + line + t[b:]
    return was, now, eol, errs


def main():
    a = sys.argv[1:]
    if ('--dry' in a) == ('--apply' in a):
        sys.exit(__doc__)
    root = a[a.index('--root') + 1] if '--root' in a else os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..')
    with open(os.path.join(root, 'src/shared/Cars.lua'), encoding='utf-8') as h:
        if 'Id = "%s"' % NEW in h.read():
            sys.exit('STOP: %s is in Cars.lua already, this ran before. Nothing written.' % NEW)
    was, now, eol, errs = work(root)
    if errs:
        sys.exit('STOP, nothing written:\n  ' + '\n  '.join(errs))
    if '--dry' in a:
        sys.stdout.reconfigure(encoding='utf-8')
        for f in now:
            sys.stdout.writelines(difflib.unified_diff(was[f].splitlines(True), now[f].splitlines(True), f, f + ' (new)', n=1))
    else:
        for f in now:
            with open(os.path.join(root, f), 'wb') as h:
                h.write(now[f].replace('\n', eol[f]).encode('utf-8'))
    print('%d changes in %d files %s' % (len(E), len(now), 'written' if '--apply' in a else '(dry run, nothing written)'))


main()
