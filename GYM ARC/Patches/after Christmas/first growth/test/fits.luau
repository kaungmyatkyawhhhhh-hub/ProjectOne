-- do the edits fit next to the other sessions' patches, does everything compile, and does taking them out give the old text back? lune run fits.luau [folder with script copies named like ReplicatedStorage.Shared.X.luau]
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local edits = require("../edits")
local read = function(f) return (fs.readFile(f):gsub("\r\n", "\n")) end
local bad = 0
for _, e in edits do
	local name = string.match(e[1], "[^%.]+$")
	local places = if name == "GrowthFX" then {} else { if name == "StageBodyClient" or name == "BodyService" then name .. "_live.luau" else "../../../2026-12-23 vanished body/test/config/" .. name .. ".luau" }
	for i = 1, #process.args do local f = process.args[i] .. "/" .. e[1] .. ".luau" if name ~= "StageBodyClient" and fs.isFile(f) then table.insert(places, f) end end -- (their StageBodyClient is from before the new bodies)
	for _, f in places do
		local old = read(f) local src, ok = old, true
		local function swap(from, to, i) local a, b = src:find(from, 1, true) if not a or src:find(from, b + 1, true) then ok = false bad += 1 print("FAIL  " .. e[1] .. " edit " .. i .. (if a then " twice in " else " not in ") .. f) return end src = src:sub(1, a - 1) .. to .. src:sub(b + 1) end
		for i, p in e[2] do swap(p[1], p[2], i) end
		luau.compile(src)
		for i = #e[2], 1, -1 do swap(e[2][i][2], e[2][i][1], i) end
		if ok and src ~= old then ok = false bad += 1 print("FAIL  " .. e[1] .. ": taking it out does not give the old text back") end
		if ok then print("PASS  " .. e[1] .. ": " .. #e[2] .. " edits go in, compile and come out again  (" .. string.sub(f, -70) .. ")") end
	end
end
for _, f in { "../install.luau", "../remove.luau", "../dry_run.luau" } do if fs.isFile(f) then luau.compile(read(f)) print("PASS  " .. f .. " compiles") end end
print(if bad == 0 then "== ALL PASS" else "== " .. bad .. " FAIL")
