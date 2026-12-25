-- THE WHOLE FIRST MINUTE IN ONE INSTALL (gym-arc-first-minute, 26 Dec). gen_all.py makes the pieces that fill shared.FM; paste this file first (Edit), then the pieces.
-- shared.FMrun("dry") reads only: every edit of all six parts, one on top of the other, on the live text. "apply" writes all or nothing. "undo" only while Studio stays open.
-- Round2: some scripts hand over to a child "Round2" (Config/GlowUI). The half that runs must take every edit; the one that sleeps gets all of its edits or none.
shared.FM = shared.FM or { edits = {}, src = {} }
local FM = shared.FM
local ROOT = { Shared = "ReplicatedStorage.Shared", Server = "ServerScriptService.Server", Client = "StarterPlayer.StarterPlayerScripts" }
local function at(path)
	local a, b = path:match("^(%w+)%.(.+)$")
	path = if ROOT[path] then ROOT[path] elseif ROOT[a] then ROOT[a] .. "." .. b else path
	local x = game
	for _, n in string.split(path, ".") do x = x and x:FindFirstChild(n) end
	return x
end
local function count(s, f) local n, i = 0, 1 while true do local a, b = s:find(f, i, true) if not a then return n end n += 1 i = b + 1 end end
function shared.FMsum(s) local a = 0 for i = 1, #s, 4096 do for _, c in { string.byte(s, i, i + 4095) } do a = (a * 31 + c) % 1000003 end end return #s .. ":" .. a end
local function write(s, src)
	-- (26 Dec) Play runs the EDITOR's text of a script that is open there: with .Source alone PlayerData stayed old and the Play proved nothing
	local SES = game:GetService("ScriptEditorService")
	if #src < 199000 then s.Source = src else SES:UpdateSourceAsync(s, function() return src end) end
	if SES:FindScriptDocument(s) then SES:UpdateSourceAsync(s, function() return src end) end
end
shared.FMrun = function(mode)
	if mode == "undo" then
		for _, b in FM.before or {} do write(b[1], b[2]) end
		for _, s in FM.made or {} do s:Destroy() end
		FM.before, FM.made = nil, nil
		return "undone"
	end
	local out, src, order, bad, places, mirrors = {}, {}, {}, 0, 0, 0
	local function say(t, fault) if fault then bad += 1 end table.insert(out, t) end
	local function clean(s) return (s.Source:gsub("\r\n", "\n")) end
	local function put(text, e) -- the text with the edit in it, or nil and how often the old text was there
		local n = count(text, e[2])
		if n ~= 1 then return nil, n end
		local a, b = text:find(e[2], 1, true)
		return text:sub(1, a - 1) .. e[3] .. text:sub(b + 1)
	end
	local switch = require(game.ReplicatedStorage.Shared.Config.GlowUI:Clone()).Switch
	local other = {} -- [the half that sleeps] = its edits
	for _, part in FM.order do
		for i, e in FM.edits[part] do
			local s = at(e[1])
			if not s then say(part .. " " .. i .. " MISSING " .. e[1], true) continue end
			local child = s:FindFirstChild("Round2")
			if child and child:IsA("LuaSourceContainer") then
				local first = s.Source:match("[^\n]*")
				local on = if first:find('"Lift"', 1, true) then switch.Lift or switch.Hud elseif first:find('On("Hud")', 1, true) then switch.Hud else nil
				if on == nil then say("WHICH HALF RUNS? " .. e[1], true) end
				local sleeps = if on then s else child
				if on then s = child end
				other[sleeps] = other[sleeps] or {}
				table.insert(other[sleeps], e)
			end
			if not src[s] then src[s] = clean(s) table.insert(order, s) end
			local new, n = put(src[s], e)
			if new then src[s] = new places += 1 else say(part .. " " .. i .. " " .. s:GetFullName() .. " found " .. n .. "x: " .. e[2]:sub(1, 80), true) end
		end
	end
	for s, list in other do -- the half that sleeps: all of its edits or none
		local text, misses = clean(s), 0
		for _, e in list do local new = put(text, e) if new then text = new else misses += 1 end end
		if misses == 0 then src[s] = text table.insert(order, s) mirrors += #list else say("left alone, it doesn't run and " .. misses .. " of " .. #list .. " edits don't fit: " .. s:GetFullName()) end
	end
	for _, s in order do local fn, err = loadstring(src[s]) if not fn then say("SYNTAX " .. s:GetFullName() .. " " .. tostring(err), true) end end
	for _, n in FM.new do
		local parent, text = at(n[1]), FM.src[n[2]]
		if not parent then say("NO PLACE " .. n[1], true) continue end
		if parent:FindFirstChild(n[2]) then say("ALREADY THERE " .. n[2], true) end
		if not text then say("NOT PASTED " .. n[2], mode == "apply") continue end
		local fn, err = loadstring(text) if not fn then say("SYNTAX " .. n[2] .. " " .. tostring(err), true) end
	end
	if mode == "apply" and bad == 0 then
		FM.before, FM.made = {}, {}
		for _, n in FM.new do
			local m = Instance.new(n[3]) m.Name, m.Source = n[2], FM.src[n[2]] m.Parent = at(n[1])
			table.insert(FM.made, m)
		end
		table.sort(order, function(a, b) return #src[a] > #src[b] end) -- (the long ones first)
		for _, s in order do table.insert(FM.before, { s, s.Source }) write(s, src[s]) end
		for _, s in order do if (s.Source:gsub("\r\n", "\n")) ~= src[s] or (game:GetService("ScriptEditorService"):GetEditorSource(s):gsub("\r\n", "\n")) ~= src[s] then say("NOT WRITTEN " .. s.Name, true) end end
	end
	return ("%s: bad=%d edits=%d mirrored=%d scripts=%d new=%d\n%s"):format(mode, bad, places, mirrors, #order, #FM.new, table.concat(out, "\n"))
end
return "ready"
