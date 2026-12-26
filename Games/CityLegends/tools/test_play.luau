--[[ test_play (27 Dec 2026, Edit, your Studio turn): everything a test Play needs, in one call. Before this the switches lived in Studio's
	memory only and were gone after a restart.
	Pack: python tools/pack_tools.py <stamp> tools/test_play.luau tools/ui_pack/test_switches.luau tools/ui_pack/play_kit.luau <your tools...>
	-> PATCH asset 133014134133489 -> in Edit:
	  return loadstring(game:GetService("InsertService"):LoadAsset(133014134133489):FindFirstChild("test_play", true).Source)()("<stamp>")
	Then:
	  _G.run("Patch27")          runs a tool of the pack in Edit (loadstring)
	  _G.testOn(true)            test store, _PlayKit, a new player   (scripts first: testOff puts the texts of testOn back)
	  _G.freshOn()               a brand new save, nothing unlocked
	  _G.client({"hide","look"}) tools for the Client of a Play, where loadstring is off: require(game.ReplicatedStorage._T27.hide)()
	  _G.testOff()               after the Play, always; then tools/leave_studio.luau, then save ]]
return function(stamp: string)
	local g
	for _ = 1, 10 do
		local ok, got = pcall(function() return game:GetService("InsertService"):LoadAsset(133014134133489) end)
		if ok and got:FindFirstChild("Tools_" .. stamp, true) then g = got break end
		task.wait(3)
	end
	if not g then return "the pack " .. stamp .. " is not there yet" end
	local pack = {}
	for _, m in g:GetDescendants() do if m:IsA("ModuleScript") then pack[m.Name] = m.Source end end
	g:Destroy()
	_G.Pack = pack
	_G.run = function(name, ...)
		local f, why = loadstring(pack[name] or error("not in the pack: " .. name))
		if not f then error(name .. ": " .. tostring(why)) end
		return f(...)
	end
	_G.client = function(names)
		local RS = game:GetService("ReplicatedStorage")
		local old = RS:FindFirstChild("_T27")
		if old then old:Destroy() end
		local f = Instance.new("Folder")
		f.Name = "_T27"
		for _, n in names do
			local m = Instance.new("ModuleScript")
			m.Name = n
			m.Source = "return function(...)\n" .. (pack[n] or error("not in the pack: " .. n)) .. "\nend"
			m.Parent = f
		end
		f.Parent = RS
		return #names .. " client tools in"
	end
	local kit = Instance.new("ModuleScript")
	kit.Source = pack.play_kit
	_G.run("test_switches")(kit)
	local list = {}
	for n in pack do table.insert(list, n) end
	table.sort(list)
	return "ready: " .. table.concat(list, " ")
end
