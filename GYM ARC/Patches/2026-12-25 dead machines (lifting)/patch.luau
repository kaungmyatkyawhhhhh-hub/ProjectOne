-- Dead machines (25 Dec 2026). Run in Edit. MODE = "dry" (nothing written), "apply" or "undo". Put edits.luau's text in
-- _G.EDITS first (same Edit execute_luau). Every old text must be there exactly once in both scripts, else nothing is written.
local MODE = MODE or "dry"
local edits = assert(loadstring(_G.EDITS), "put edits.luau's text in _G.EDITS")()
local scripts = {
	MachineClient = game:GetService("StarterPlayer").StarterPlayerScripts.MachineClient,
	MachineHud = game:GetService("ReplicatedStorage").Shared.UI.MachineHud,
}
local text, out = {}, {}
for name, scr in scripts do text[name] = scr.Source end
for _, e in edits do
	local name = e[4] or "MachineClient"
	local src, old, new = text[name], e[2], e[3]
	if MODE == "undo" then old, new = new, old end
	local a, b = string.find(src, old, 1, true)
	assert(a, "not found: " .. e[1])
	assert(not string.find(src, old, b + 1, true), "found twice: " .. e[1])
	text[name] = string.sub(src, 1, a - 1) .. new .. string.sub(src, b + 1)
end
for name, src in text do
	local ok, err = loadstring(src)
	assert(ok, name .. " does not compile: " .. tostring(err))
	table.insert(out, ("%s %d -> %d"):format(name, #scripts[name].Source, #src))
end
if MODE ~= "dry" then
	for name, src in text do game:GetService("ScriptEditorService"):UpdateSourceAsync(scripts[name], function() return src end) end
end
return MODE .. " " .. #edits .. " edits: " .. table.concat(out, ", ")
