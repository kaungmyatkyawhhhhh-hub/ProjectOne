-- lune run fits.luau : every edit's old text is in the v4935 copies exactly once, alone and after bodies' own edits, and the result compiles
local fs, luau = require("@lune/fs"), require("@lune/luau")
local T = "../../../../Patches/2026-12-26 bodies before the publish/"
local mine, theirs = require("./edits"), luau.load(fs.readFile(T .. "edits.luau"))()
local bad = 0
local function put(list, path, src, who) for _, e in list do if e[1] == path then for i, p in e[2] do local a, b = src:find(p[1], 1, true) local ok = a and not src:find(p[1], b + 1, true) if not ok then bad += 1 end print((if ok then "PASS " else "FAIL ") .. who .. " " .. path:match("[^.]+$") .. " " .. i) if ok then src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1) end end end end return src end
for path, file in { ["StarterPlayer.StarterPlayerScripts.StageBodyClient"] = "StageBodyClient_v4935", ["StarterPlayer.StarterPlayerScripts.AlterSkinClient"] = "AlterSkinClient_v4935" } do
	local src = fs.readFile(T .. "test/" .. file .. ".luau"):gsub("\r\n", "\n")
	luau.compile(put(mine, path, src, "alone"))
	luau.compile(put(mine, path, put(theirs, path, src, "bodies"), "after bodies"))
end
print(if bad == 0 then "ALL FIT" else bad .. " DO NOT FIT")
