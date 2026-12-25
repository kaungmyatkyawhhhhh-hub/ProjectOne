# builds install.luau (the script changes; the switch stays OFF), remove.luau and dry_run.luau (changes nothing) out of edits.luau. Run in this folder.
import os
rd = lambda f: open(f, encoding='utf-8').read().replace('\r\n', '\n')
old = rd('../../2026-12-24 dressed at spawn/install.luau'); HELP = old[:old.index('local RS = game:GetService')]
EDITS = 'local edits = (function()\n' + rd('edits.luau') + 'end)()\n'
w = lambda f, s: open(f, 'w', encoding='utf-8', newline='\n').write(s)
SWITCH = 'game.ReplicatedStorage.Shared.Config.GrowthSpurts'
w('install.luau', HELP + EDITS + f'swap(edits, false)\nassert({SWITCH}:GetAttribute("FirstGrowth") == nil, "the switch is on already")\nreturn "first growth patch in, switch off"\n')
w('remove.luau', HELP + EDITS + f'for _, e in ipairs(edits) do local l = e[2] for i = 1, #l // 2 do l[i], l[#l + 1 - i] = l[#l + 1 - i], l[i] end end -- (from the last edit to the first)\nswap(edits, true)\n{SWITCH}:SetAttribute("FirstGrowth", nil)\nreturn "first growth patch out"\n')
dry = rd('../../2026-12-26 bodies before the publish/dry_run.luau'); i = dry.index('local edits = (function()'); j = dry.index('end)()\n') + 7
w('dry_run.luau', dry[:i] + EDITS + dry[j:])
print({f: os.path.getsize(f) for f in ('install.luau', 'remove.luau', 'dry_run.luau')})
