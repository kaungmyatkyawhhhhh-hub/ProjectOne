-- lune run v2/pack.luau : LoadedAura + LoadedReveal -> v2/loaded.rbxm (upload as Model, insert, copy the Sources)
local fs, rbx = require("@lune/fs"), require("@lune/roblox")
local m = rbx.Instance.new("Model") m.Name = "LoadedSrc"
for _, n in { "LoadedAura", "LoadedReveal" } do
	local s = rbx.Instance.new("ModuleScript") s.Name = n s.Source = fs.readFile(n .. ".luau") s.Parent = m
end
fs.writeFile("v2/loaded.rbxm", rbx.serializeModel({ m }))
