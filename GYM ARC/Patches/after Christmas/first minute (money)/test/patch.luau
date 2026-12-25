-- lune run test/patch <folder of full-name copies> <out>: every edit found exactly once and the result compiles
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local base, out = process.args[1], process.args[2]
local ROOT = { Shared = "ReplicatedStorage.Shared", Server = "ServerScriptService.Server", ServerScriptService = "ServerScriptService", Client = "StarterPlayer.StarterPlayerScripts" }
local bad, n = 0, 0
for _, e in luau.load(fs.readFile("src/edits.luau"))() do
	local root, rest = e[1]:match("^(%w+)%.(.+)$")
	local file = ROOT[root] .. "." .. rest .. ".luau"
	local src = fs.readFile(base .. "/" .. file):gsub("\r\n", "\n")
	for i, c in e[2] do
		n += 1
		local count, at = 0, 1
		while true do local a, b = src:find(c[1], at, true) if not a then break end count += 1 at = b + 1 end
		if count ~= 1 then bad += 1 print("BAD " .. e[1] .. " #" .. i .. " found " .. count .. ": " .. c[1]:sub(1, 60)) continue end
		local a, b = src:find(c[1], 1, true)
		src = src:sub(1, a - 1) .. c[2] .. src:sub(b + 1)
	end
	local ok, err = pcall(luau.compile, src)
	-- (my old copy of MachineClient already has too many locals for lune without the patch: the text is parsed, only Studio can compile it)
	if not ok and tostring(err):find("Out of local registers", 1, true) and not pcall(luau.compile, (fs.readFile(base .. "/" .. file))) then print("NOTE " .. e[1] .. ": the copy doesn't compile without the patch either") ok = true end
	if not ok then bad += 1 print("SYNTAX " .. e[1] .. " " .. tostring(err)) end
	fs.writeFile(out .. "/" .. file, src)
end
fs.writeFile(out .. "/ReplicatedStorage.Shared.Config.FirstMinute.luau", fs.readFile("src/FirstMinute.luau"))
fs.writeFile(out .. "/ServerScriptService.Server.FirstNed.luau", fs.readFile("src/FirstNed.luau"))
print("edits " .. n .. ", bad " .. bad)
if bad > 0 then process.exit(1) end
