--!nocheck
-- GymArcLint: Edit-time STATIC checks (money-system). Run the whole file with execute_luau in Edit. It only READS
-- sources (ScriptEditorService:GetEditorSource, so scripts over 200k are read in full) and changes nothing.
-- Every run first proves itself on planted copies held as strings (never put in the place): "selftest OK" or it stops.
--
-- Code.InlineComment (19 Dec): a `--` comment that swallowed code (Silver plate v4049, OfferClient 16 Dec).
--   FAIL cut-close: the line's code opens a bracket and its comment closes more than it opens ("(note)" is balanced);
--   FAIL cut-entry: the comment ends with a table entry (`{ ... },` or `a = 1, b = 2,`). WARN: `x = { -- note`.
-- Code.RolledBack (22 Dec): a live script or model identical to a parked older copy in ServerStorage. Model case: live
--   PlayerData == StaminaRegen_Before18Dec.PlayerData, so HoldStaminaRegen was gone and every rep threw.
--   FAIL: identical to a dated/numbered backup. WARN: identical to a whole-tree copy (TREE), which also means "never
--   changed since". Deliberate reverts go in REVERTED with the Decisions.md line that says so.
--   It can NOT see a fix lost by a rollback to a copy that isn't parked in the place: check the fix's key line for that.
-- Code.MissingFunction (22 Dec): a call to a function that the required module never defines.
--   FAIL: no definition anywhere. WARN: the name exists in the module but not on the returned table, the module is
--   built dynamically, the call is guarded (`if M.f then`), or the variable name is reused in that script.

local REVERTED = {} -- ["live path|backup path"] = "reason (Decisions.md date)"
local TREE = { Shared = true, FutureWorlds = true }

local SES = game:GetService("ScriptEditorService")
local SS = game:GetService("ServerStorage")
local WORD = "[%a_][%w_]*"

---------------------------------------------------------------- lexer: lines of { code, comment }
-- strings are blanked, except plain-word ones ("PlayerData"), which the require() resolver needs
local function lex(src)
	local lines, code, comment, i, n = {}, {}, nil, 1, #src
	local function newline() lines[#lines + 1] = { code = table.concat(code), comment = comment } code, comment = {}, nil end
	local function skip(a, b) for _ in string.gmatch(string.sub(src, a, b), "\n") do newline() end end
	local function long(at)
		local eq = string.match(src, "^%[(=*)%[", at)
		if not eq then return nil end
		local c = string.find(src, "]" .. eq .. "]", at, true)
		return c and c + #eq + 1 or n
	end
	while i <= n do
		local p = string.find(src, "[%-\"'`%[\n]", i)
		if not p then code[#code + 1] = string.sub(src, i) break end
		if p > i then code[#code + 1] = string.sub(src, i, p - 1) end
		local c = string.sub(src, p, p)
		if c == "\n" then newline() i = p + 1
		elseif c == "-" then
			if string.sub(src, p + 1, p + 1) ~= "-" then code[#code + 1] = "-" i = p + 1
			else
				local stop = long(p + 2)
				if stop then skip(p, stop) i = stop + 1
				else local e = string.find(src, "\n", p, true) or n + 1 comment = string.sub(src, p + 2, e - 1) i = e end
			end
		elseif c == "[" then
			local stop = long(p)
			if stop then code[#code + 1] = '""' skip(p, stop) i = stop + 1 else code[#code + 1] = "[" i = p + 1 end
		else
			local j = p + 1
			while j <= n do
				local d = string.sub(src, j, j)
				if d == "\\" then j += 2 elseif d == c or (d == "\n" and c ~= "`") then break else j += 1 end
			end
			local body = string.sub(src, p + 1, j - 1)
			code[#code + 1] = string.find(body, "^[%w_]+$") and '"' .. body .. '"' or '""'
			if c == "`" then skip(p, j) end
			i = j + 1
		end
	end
	newline()
	return lines
end

---------------------------------------------------------------- Code.InlineComment
local function net(s)
	local _, o = string.gsub(s, "[%{%(%[]", "") local _, c = string.gsub(s, "[%}%)%]]", "")
	return o - c
end
local function inlineComment(entries)
	local fails, warns = {}, 0
	for _, e in entries do for ln, line in e.lines do
		local cm = line.comment
		if cm and string.find(line.code, "%S") then
			local plain = string.gsub(string.gsub(cm, '"[^"]*"', ""), "'[^']*'", "")
			local t = string.gsub(cm, "%s+$", "")
			local open = net(line.code) > 0
			if open and net(plain) < 0 then fails[#fails + 1] = e.path .. ":" .. ln .. " cut-close | --" .. string.sub(cm, 1, 80)
			elseif string.match(t, "%b{}%s*,$") or (string.match(t, WORD .. "%s*=%s*[^=,]+,$") and string.match(t, ",.*=")) then
				fails[#fails + 1] = e.path .. ":" .. ln .. " cut-entry | --" .. string.sub(cm, 1, 80)
			elseif open then warns += 1 end
		end
	end end
	return fails, warns
end

---------------------------------------------------------------- Code.RolledBack
local function norm(s) return (string.gsub(string.gsub(string.gsub(s, "\r", ""), "[ \t]+\n", "\n"), "%s+$", "")) end
local function rolledBack(entries, backups)
	local fails, warns, bySrc = {}, {}, {}
	for _, e in entries do local k = norm(e.src) if #k > 0 then bySrc[k] = bySrc[k] or {} table.insert(bySrc[k], e) end end
	for _, b in backups do for _, e in bySrc[norm(b.src)] or {} do
		-- same script: PlayerData, PlayerData_v4601, PlayerData_Before17Dec ...
		if b.name == e.name or string.sub(b.name, 1, #e.name + 1) == e.name .. "_" then
			local why = REVERTED[e.path .. "|" .. b.path]
			local list = (b.tree or why) and warns or fails
			list[#list + 1] = e.path .. " == " .. b.path .. (why and " (deliberate: " .. why .. ")" or "")
		end
	end end
	return fails, warns
end
-- models: ServerStorage.<Live>_<suffix> against ReplicatedStorage.<Live>, by every part's mesh and size
local function print3d(root)
	local t = {}
	for _, d in root:GetDescendants() do if d:IsA("BasePart") then
		local s = d.Size
		t[#t + 1] = string.format("%s/%s|%s|%.2f,%.2f,%.2f", d.Parent.Name, d.Name, d:IsA("MeshPart") and d.MeshId or "", s.X, s.Y, s.Z)
	end end
	table.sort(t)
	return #t, table.concat(t, "\n")
end

---------------------------------------------------------------- Code.MissingFunction
local SKIPID = { WaitForChild = 1, FindFirstChild = 1, GetService = 1, script = 1, Parent = 1, game = 1, any = 1 }
local function missingFunction(entries)
	local mods, fails, warns, calls, unresolved = {}, {}, {}, 0, 0
	for _, e in entries do
		local t = {} for i, l in e.lines do t[i] = l.code end
		e.code = "\n" .. table.concat(t, "\n") .. "\n"
		if e.module then mods[e.name] = mods[e.name] or {} table.insert(mods[e.name], e) end
	end
	local function info(m) -- what the returned table defines
		if m.defs then return m end
		m.defs, m.loose = {}, {}
		local ret for r in string.gmatch(m.code, "\nreturn%s+([^\n]*)") do ret = r end
		local R = ret and string.match(ret, "^(" .. WORD .. ")%s*;?%s*$") or (ret and string.match(ret, "^(" .. WORD .. ")%s*::"))
		m.open = not R and not (ret and string.find(ret, "^{"))
		for k in string.gmatch(m.code, "(" .. WORD .. ")%s*=[^=]") do m.loose[k] = true end
		for k in string.gmatch(m.code, "function%s+[%w_%.]*[%.:](" .. WORD .. ")") do m.loose[k] = true end
		if R then
			for k in string.gmatch(m.code, "%f[%w_]" .. R .. "[%.:](" .. WORD .. ")%s*[=,][^=]") do m.defs[k] = true end
			for k in string.gmatch(m.code, "function%s+" .. R .. "[%.:](" .. WORD .. ")") do m.defs[k] = true end
			if string.find(m.code, "setmetatable%(%s*" .. R .. "%f[^%w_]") or string.find(m.code, "%f[%w_]" .. R .. "%[[^\n]-%]%s*=[^=]") then m.open = true end
		end
		local ctor = R and string.match(m.code, "local%s+" .. R .. "%s*:?[^=\n]*=%s*(%b{})") or string.match(m.code, "\nreturn%s+(%b{})")
		if ctor then for k in string.gmatch(ctor, "(" .. WORD .. ")%s*=[^=]") do m.defs[k] = true end
			for k in string.gmatch(ctor, "[{,\n]%s*(" .. WORD .. ")%s*[,}\n]") do m.defs[k] = true end end
		return m
	end
	local uses = {}
	for _, e in entries do
		local alias = {}
		local function bind(a, expr)
			local ids = {} for id in string.gmatch(expr, WORD) do if not SKIPID[id] then ids[#ids + 1] = id end end
			local list = mods[ids[#ids] or ""]
			if not list then unresolved += 1 return end
			local near = {} for _, m in list do if m.parent == ids[#ids - 1] then near[#near + 1] = m end end
			local got = #near > 0 and near or list
			alias[a] = alias[a] or {}
			for _, m in got do if not table.find(alias[a], m) then table.insert(alias[a], m) end end
		end
		-- `A, B = require(x), require(y)`; `require(x).New()` or `require(x)[k]` is not the module itself, so it isn't bound
		for names, pos in string.gmatch(e.code, "([%a_][%w_, \t:%.]*)=%s*()require%s*%(") do
			for part in string.gmatch(names, "[^,]+") do
				local dot, a = string.match(string.match(part, "^[^:]*"), "(%.?)(" .. WORD .. ")%s*$")
				local expr, after = string.match(e.code, "^%s*require%s*(%b())()", pos)
				if not expr then break end
				if a and dot == "" and (not string.find(e.code, "^[%.:%(%[]", after) or string.find(e.code, "^::", after)) then bind(a, expr) end
				pos = string.match(e.code, "^[^,\n]*,()", after)
				if not pos then break end
			end
		end
		for a, ms in alias do
			-- functions other scripts add to the module
			for k in string.gmatch(e.code, "%f[%w_%.]" .. a .. "%.(" .. WORD .. ")%s*=[^=]") do for _, m in ms do info(m).defs[k] = true end end
			for k in string.gmatch(e.code, "function%s+" .. a .. "[%.:](" .. WORD .. ")") do for _, m in ms do info(m).defs[k] = true end end
			local reused = false
			for rest in string.gmatch(e.code, "local%s+" .. a .. "%f[^%w_]([^\n]*)") do
				if string.find(rest, "%S") and not string.find(rest, "=%s*require") then reused = true end
			end
			for params in string.gmatch(e.code, "function[^%(\n]*(%b())") do if string.find(params, "%f[%w_]" .. a .. "%f[^%w_]") then reused = true end end
			uses[#uses + 1] = { e = e, a = a, ms = ms, reused = reused }
		end
	end
	for _, u in uses do
		local seen = {}
		local function check(k, at)
			calls += 1
			if seen[k] then return end
			seen[k] = true
			local soft = u.reused and "name reused" or nil
			for _, m in u.ms do
				info(m)
				if m.defs[k] then return end
				if m.open then soft = soft or "dynamic module" elseif m.loose[k] then soft = soft or "defined elsewhere in module" end
			end
			-- guarded: read somewhere without calling it, or rawget / type()
			if string.find(u.e.code, "%f[%w_%.]" .. u.a .. "%." .. k .. "%f[^%w_]%s*[^%(%s%w,%.:]") or string.find(u.e.code, "%f[%w_%.]" .. u.a .. "%." .. k .. "%s+[ato][nhr]") then soft = soft or "guarded" end
			local _, ln = string.gsub(string.sub(u.e.code, 2, at), "\n", "")
			local list = soft and warns or fails
			list[#list + 1] = u.e.path .. ":" .. (ln + 1) .. " " .. u.a .. "." .. k .. " missing in " .. u.ms[1].path .. (soft and " (" .. soft .. ")" or "")
		end
		for at, k in string.gmatch(u.e.code, "%f[%w_%.]()" .. u.a .. "[%.:](" .. WORD .. ")%s*[%({\"]") do check(k, at) end
		-- passed as a function: pcall(M.f, ...), task.spawn(M.f, ...), :Connect(M.f)
		for _, call in { "pcall", "spawn", "defer", "Connect" } do
			for at, k in string.gmatch(u.e.code, "%f[%w_]" .. call .. "%s*%(%s*()" .. u.a .. "%.(" .. WORD .. ")%s*[,%)]") do check(k, at) end
		end
	end
	return fails, warns, calls, unresolved
end

---------------------------------------------------------------- reading
local function entry(path, name, parent, module, src, tree)
	return { path = path, name = name, parent = parent, module = module, src = src, tree = tree }
end
local function read(roots, withLines)
	local out, unread = {}, 0
	for _, root in roots do for k, d in root:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			local ok, src = pcall(function() return SES:GetEditorSource(d) end)
			if ok and type(src) == "string" then
				local top = d while top.Parent and top.Parent ~= SS and top.Parent ~= game do top = top.Parent end
				local e = entry(d:GetFullName(), d.Name, d.Parent.Name, d:IsA("ModuleScript"), src, TREE[top.Name])
				if withLines then e.lines = lex(src) end
				out[#out + 1] = e
				if #out % 60 == 0 then task.wait() end
			else unread += 1 end
		end
	end end
	return out, unread
end

---------------------------------------------------------------- self-test on strings
local function selftest()
	local function mk(path, name, module, src) local e = entry(path, name, "Server", module, src) e.lines = lex(src) return e end
	local new = "local P = {}\nfunction P.Get() end\nfunction P.HoldStaminaRegen(p, t) end\nreturn P\n"
	local old = "local P = {}\nfunction P.Get() end\nreturn P\n"
	local user = 'local PD = require(Server:WaitForChild("PlayerData"))\nPD.Get()\nPD.HoldStaminaRegen(1, 2) -- PD.Fake()\nlocal A, B = require(Server.Other), require(Server.PlayerData)\nB.Get()\nA.Ping()\nlocal made = require(Server.PlayerData).New()\nmade.Thing()\nlocal s = "PD.Nope()"\nif PD.Maybe then PD.Maybe() end\n'
	local function run(pd)
		local es = { mk("plant.PlayerData", "PlayerData", true, pd), mk("plant.Other", "Other", true, "return { Ping = print }\n"), mk("plant.MachineService", "MachineService", false, user) }
		local a = rolledBack(es, { entry("plant.StaminaRegen_Before18Dec.PlayerData", "PlayerData", "x", true, old) })
		local b = missingFunction(es)
		return #a, #b, b[1]
	end
	local a1, b1, msg = run(old)
	local a2, b2 = run(new)
	local bad = { mk("plant.Plates", "Plates", true, 'local T = {\n\t{ id = "Silver", price = 6000, -- (note) gateExp = 50, color = "#C0C0C0" },\n}\nprint(math.max(1, -- (16 Dec) 2))\nlocal U = { -- (a note)\n}\nreturn T\n') }
	local c1, w1 = inlineComment(bad)
	local ok = a1 == 1 and b1 == 1 and a2 == 0 and b2 == 0 and #c1 == 2 and w1 == 1
	return ok, string.format("selftest %s | planted old copy: RolledBack %d FAIL, MissingFunction %d FAIL (%s) | good copy: %d, %d | InlineComment %d FAIL %d WARN",
		ok and "OK" or "BROKEN", a1, b1, tostring(msg), a2, b2, #c1, w1)
end

---------------------------------------------------------------- run
local out = {}
local function report(name, fails, warns, note, showWarns)
	out[#out + 1] = string.format("%s %s fails=%d warns=%d %s", name, #fails == 0 and "PASS" or "FAIL", #fails, type(warns) == "table" and #warns or warns, note or "")
	for i, f in fails do if i <= 80 then out[#out + 1] = "  FAIL " .. f end end
	if showWarns then for i, f in warns do if i <= showWarns then out[#out + 1] = "  warn " .. f end end end
end
local ok, line = selftest()
out[1] = line
if not ok then return line end
local live, unread = read({ workspace, game:GetService("ReplicatedStorage"), game:GetService("ReplicatedFirst"), game:GetService("ServerScriptService"),
	game:GetService("StarterPlayer"), game:GetService("StarterGui"), game:GetService("StarterPack") }, true)
local backups = read({ SS })
out[#out + 1] = string.format("live scripts %d, parked %d, unreadable %d", #live, #backups, unread)
report("Code.InlineComment", inlineComment(live))
local rf, rw = rolledBack(live, backups)
for _, c in SS:GetChildren() do
	for _, l in game:GetService("ReplicatedStorage"):GetChildren() do
		if not c:IsA("LuaSourceContainer") and string.sub(c.Name, 1, #l.Name + 1) == l.Name .. "_" then
			local n1, p1 = print3d(l) local n2, p2 = print3d(c)
			if n1 > 0 and n1 == n2 and p1 == p2 then
				-- the newest numbered set (_M49) is the parked copy of what is live; an older number is a rollback
				local num, newest = tonumber(string.match(c.Name, "_M(%d+)$")), true
				for _, o in SS:GetChildren() do
					local m = string.sub(o.Name, 1, #l.Name + 1) == l.Name .. "_" and tonumber(string.match(o.Name, "_M(%d+)$"))
					if num and m and m > num then newest = false end
				end
				local list = num and newest and rw or rf
				list[#list + 1] = l:GetFullName() .. " == " .. c:GetFullName() .. " (" .. n1 .. " parts)"
			end
		end
	end
	task.wait()
end
report("Code.RolledBack", rf, rw, "(warn = same as a whole-tree copy: unchanged since, or rolled back)")
local mf, mw, calls, unres = missingFunction(live)
report("Code.MissingFunction", mf, mw, string.format("(%d calls checked, %d requires not resolved)", calls, unres), 60)
return table.concat(out, "\n")
