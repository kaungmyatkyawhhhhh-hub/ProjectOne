-- THE WHOLE FIRST MINUTE IN ONE INSTALL (gym-arc-first-minute, 26 Dec). gen_all.py makes the pieces that fill shared.FM; paste this file first (Edit), then the pieces.
-- shared.FMrun("dry") reads only: every edit of all six parts, one on top of the other, on the live text. "apply" writes all or nothing. "undo" only while Studio stays open.
-- Round2: some scripts hand over to a child "Round2" (Config/GlowUI). An edit of the parent goes into the child too when its text is there once ("mirror").
shared.FM = shared.FM or { edits = {}, src = {} }
local FM = shared.FM
local ROOT = { Shared = "ReplicatedStorage.Shared", Server = "ServerScriptService.Server", Client = "StarterPlayer.StarterPlayerScripts" }
local function at(path)
	local a, b = path:match("^(%w+)%.(.+)$")
	if ROOT[a] then path = ROOT[a] .. "." .. b end
	local x = game
	for _, n in string.split(path, ".") do x = x and x:FindFirstChild(n) end
	return x
end
local function count(s, f) local n, i = 0, 1 while true do local a, b = s:find(f, i, true) if not a then return n end n += 1 i = b + 1 end end
function shared.FMsum(s) local a = 0 for i = 1, #s, 4096 do for _, c in { string.byte(s, i, i + 4095) } do a = (a * 31 + c) % 1000003 end end return #s .. ":" .. a end
local function write(s, src)
	if #src < 199000 then s.Source = src else game:GetService("ScriptEditorService"):UpdateSourceAsync(s, function() return src end) end
end
shared.FMrun = function(mode)
	if mode == "undo" then
		for _, b in FM.before or {} do write(b[1], b[2]) end
		for _, s in FM.made or {} do s:Destroy() end
		FM.before, FM.made = nil, nil
		return "undone"
	end
	local out, src, order, bad, places, mirrors = {}, {}, {}, 0, 0, 0
	local half = {}
	local function say(t, fault) if fault then bad += 1 end table.insert(out, t) end
	local function swap(s, old, new) local a, b = src[s]:find(old, 1, true) src[s] = src[s]:sub(1, a - 1) .. new .. src[s]:sub(b + 1) end
	for _, part in FM.order do
		for i, e in FM.edits[part] do
			local s = at(e[1])
			if not s then say(part .. " " .. i .. " MISSING " .. e[1], true) continue end
			if not src[s] then src[s] = s.Source:gsub("\r\n", "\n") table.insert(order, s) end
			local n = count(src[s], e[2])
			if n ~= 1 then say(part .. " " .. i .. " " .. e[1] .. " found " .. n .. "x: " .. e[2]:sub(1, 80), true) else swap(s, e[2], e[3]) places += 1 end
			local child = part ~= "onboarding" and s:FindFirstChild("Round2")
			if child and child:IsA("LuaSourceContainer") then
				if not src[child] then src[child] = child.Source:gsub("\r\n", "\n") table.insert(order, child) end
				local m = count(src[child], e[2])
				local h = half[part .. " " .. e[1]] or { 0, 0 }
				half[part .. " " .. e[1]] = h
				if m == 1 then swap(child, e[2], e[3]) mirrors += 1 h[1] += 1 else say(part .. " " .. i .. " not in " .. e[1] .. ".Round2 (" .. m .. "x)") h[2] += 1 end
			end
		end
	end
	for name, h in half do if h[1] > 0 and h[2] > 0 then say("HALF " .. name .. ".Round2: " .. h[1] .. " edits fit, " .. h[2] .. " don't", true) end end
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
		for _, s in order do if (s.Source:gsub("\r\n", "\n")) ~= src[s] then say("NOT WRITTEN " .. s.Name, true) end end
	end
	return ("%s: bad=%d edits=%d mirrored=%d scripts=%d new=%d\n%s"):format(mode, bad, places, mirrors, #order, #FM.new, table.concat(out, "\n"))
end
return "ready"
