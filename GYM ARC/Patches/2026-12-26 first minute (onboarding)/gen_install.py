# makes install.luau from the files here (change those, not install.luau). Run in Edit: MODE = "dry", "apply" or "undo"
import re
rd=lambda f: open(f,encoding="utf-8").read().replace("\r\n","\n")
q=lambda s: "[====[\n"+s+"]====]"
core=rd("FirstMinuteCore.luau"); a='require("./FirstMinuteFlow") -- (in the game: require(ReplicatedStorage.Shared.FirstMinuteFlow), set by install.luau)'
assert core.count(a)==1; core=core.replace(a,'require(game:GetService("ReplicatedStorage").Shared.FirstMinuteFlow)')
edits=rd("order_edits.luau"); edits=edits[edits.index("\nreturn {")+8:]
new=[("ReplicatedStorage.Shared","FirstMinuteFlow","ModuleScript",rd("FirstMinuteFlow.luau")),("ServerScriptService.Server","FirstMinuteCore","ModuleScript",core),
 ("ServerScriptService","FirstMinuteServer","Script",rd("FirstMinuteServer.server.luau")),("StarterPlayer.StarterPlayerScripts","FirstMinuteClient","LocalScript",rd("FirstMinuteClient.client.luau"))]
o='-- made by gen_install.py. Goes in LAST, after money, bodies, lifting, auras and menus. Everything stays off while FirstMinute_Share is 0\nlocal MODE = "dry" -- "dry" only reads, "apply", "undo"\nlocal EDITS = '+edits.strip()+"\nlocal NEW = {\n"
for w,n,c,s in new: o+=f'\t{{ "{w}", "{n}", "{c}", {q(s)} }},\n'
o+='''}
local function at(path) local x = game for part in path:gmatch("[^.]+") do x = x:FindFirstChild(part) or error("not found: " .. path) end return x end
local sources, order, report, faults = {}, {}, {}, {}
for i, e in EDITS do
	local script = at(e[1])
	if not sources[script] then sources[script] = script.Source table.insert(order, script) end
	local from, to = e[2], e[3]
	if MODE == "undo" then from, to = to, from end
	local a, b = sources[script]:find(from, 1, true)
	if not a then table.insert(faults, "edit " .. i .. " " .. script.Name .. ": text not found")
	elseif sources[script]:find(from, b + 1, true) then table.insert(faults, "edit " .. i .. " " .. script.Name .. ": text found twice")
	else sources[script] = sources[script]:sub(1, a - 1) .. to .. sources[script]:sub(b + 1) end
end
for _, s in order do
	local ok, err = loadstring(sources[s]) if not ok then table.insert(faults, s.Name .. " does not compile: " .. tostring(err)) end
	table.insert(report, s.Name .. " " .. #s.Source .. " -> " .. #sources[s])
end
for _, n in NEW do
	local ok, err = loadstring(n[4]) if not ok then table.insert(faults, n[2] .. " does not compile: " .. tostring(err)) end
	if MODE ~= "undo" and at(n[1]):FindFirstChild(n[2]) then table.insert(faults, n[2] .. " is already there") end
end
if #faults > 0 then return MODE .. ": NOTHING CHANGED. " .. table.concat(faults, " | ") end -- all or nothing
if MODE ~= "dry" then
	for _, s in order do game:GetService("ScriptEditorService"):UpdateSourceAsync(s, function() return sources[s] end) end
	for _, n in NEW do
		local old = at(n[1]):FindFirstChild(n[2])
		if MODE == "undo" then if old then old:Destroy() end
		else local m = Instance.new(n[3]) m.Name, m.Source = n[2], n[4] m.Parent = at(n[1]) end
	end
end
return MODE .. " ok: " .. table.concat(report, ", ")
'''
open("install.luau","w",encoding="utf-8",newline="\n").write(o); print(len(o))
