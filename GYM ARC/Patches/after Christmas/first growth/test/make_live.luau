-- puts together the live text (v4988, 25 Dec) of the two body scripts out of the copies and patches in the vault: lune run make_live.luau <a copy of BodyService of 23 or 24 Dec>
local fs, process = require("@lune/fs"), require("@lune/process")
local P = "../../../"
local luau = require("@lune/luau")
local function list(folder) return luau.load(fs.readFile(P .. folder .. "/edits.luau"))() end
local function build(path, src, folders)
	src = src:gsub("\r\n", "\n")
	for _, folder in folders do for _, e in list(folder) do if e[1] == path then local n = 0
		for i, p in e[2] do local a, b = src:find(p[1], 1, true)
			if not a and src:find(p[2], 1, true) then continue end -- (this copy has it already)
			assert(a and not src:find(p[1], b + 1, true), folder .. ", edit " .. i .. " of " .. path) src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1) n += 1 end
		print(path, folder, n .. " edits") end end end
	luau.compile(src) return src
end
fs.writeFile("StageBodyClient_live.luau", build("StarterPlayer.StarterPlayerScripts.StageBodyClient", fs.readFile(P .. "2026-12-26 bodies before the publish/test/StageBodyClient_v4935.luau"), { "2026-12-26 bodies before the publish", "2026-12-26 body v19" }))
if process.args[1] then fs.writeFile("BodyService_live.luau", build("ServerScriptService.Server.BodyService", fs.readFile(process.args[1]), { "2026-12-24 dark outfit", "2026-12-24 dressed at spawn", "2026-12-26 bodies before the publish", "2026-12-26 body v19" })) end
