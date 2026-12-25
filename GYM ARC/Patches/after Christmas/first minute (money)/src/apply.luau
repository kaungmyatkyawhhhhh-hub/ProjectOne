-- Puts the money part of the new first minute into Studio (Edit). test/build.py joins src/ into build/patch.luau.
-- shared.First("dry")   finds every place, compiles every result, writes nothing
-- shared.First("apply") writes nothing if one place is not found exactly once
-- shared.First("undo")  every script back as it was, the new one gone (only while Studio stays open)
local EDITS, NEW = ...
local SES = game:GetService("ScriptEditorService")
local ROOT = { Shared = game.ReplicatedStorage.Shared, Server = game.ServerScriptService.Server, ServerScriptService = game.ServerScriptService, Client = game.StarterPlayer.StarterPlayerScripts }
local function at(path, make)
	local parts = string.split(path, ".")
	local node = ROOT[parts[1]]
	for i = 2, #parts - (if make then 1 else 0) do node = node and node:FindFirstChild(parts[i]) end
	return node, parts[#parts]
end
local function count(s, f) local n, i = 0, 1 while true do local a, b = s:find(f, i, true) if not a then return n end n += 1 i = b + 1 end end
local function write(s, src) SES:UpdateSourceAsync(s, function() return src end) end

shared.First = function(mode)
	if mode == "undo" then
		for _, b in shared.FirstBefore or {} do write(b[1], b[2]) end
		for _, s in shared.FirstNew or {} do s:Destroy() end
		local n = #(shared.FirstBefore or {})
		shared.FirstBefore, shared.FirstNew = nil, nil
		return "undone " .. n
	end
	local out, todo, bad, places = {}, {}, 0, 0
	for _, e in EDITS do
		local s = at(e[1])
		if not s then bad += 1 table.insert(out, "MISSING " .. e[1]) continue end
		local src = s.Source
		local crlf = src:find("\r\n", 1, true) ~= nil
		for i, c in e[2] do
			local f, t = c[1], c[2]
			if crlf then f, t = f:gsub("\n", "\r\n"), t:gsub("\n", "\r\n") end
			places += 1
			local n = count(src, f)
			if n ~= 1 then bad += 1 table.insert(out, "BAD " .. e[1] .. " #" .. i .. " found " .. n .. ": " .. c[1]:sub(1, 70)) continue end
			local a, b = src:find(f, 1, true)
			src = src:sub(1, a - 1) .. t .. src:sub(b + 1)
		end
		local fn, err = loadstring(src)
		if not fn then bad += 1 table.insert(out, "SYNTAX " .. e[1] .. " " .. tostring(err)) end
		table.insert(todo, { s, src })
	end
	for _, n in NEW do
		local parent, name = at(n[1], true)
		if not parent then bad += 1 table.insert(out, "NO PLACE for " .. n[1]) elseif parent:FindFirstChild(name) then bad += 1 table.insert(out, "ALREADY THERE " .. n[1]) end
		local fn, err = loadstring(n[3])
		if not fn then bad += 1 table.insert(out, "SYNTAX " .. n[1] .. " " .. tostring(err)) end
	end
	if mode == "apply" then
		if bad > 0 then return "NOT applied, nothing written:\n" .. table.concat(out, "\n") end
		shared.FirstBefore, shared.FirstNew = {}, {}
		for _, n in NEW do -- the new modules first: the edited scripts need them
			local parent, name = at(n[1], true)
			local s = Instance.new(n[2])
			s.Name, s.Source = name, n[3]
			s.Parent = parent
			table.insert(shared.FirstNew, s)
		end
		for _, t in todo do table.insert(shared.FirstBefore, { t[1], t[1].Source }) write(t[1], t[2]) end
		for _, t in todo do if t[1].Source ~= t[2] then bad += 1 table.insert(out, "NOT WRITTEN " .. t[1].Name) end end
	end
	return ("%s bad=%d scripts=%d places=%d new=%d\n%s"):format(mode, bad, #todo, places, #NEW, table.concat(out, "\n"))
end
return shared.First("dry")
