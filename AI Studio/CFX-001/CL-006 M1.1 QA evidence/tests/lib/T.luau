--!nocheck
-- CL-006 mini test framework. Results are only "PASS" when every check ran and held.
local Sim = require("./Sim")
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local T = { results = {}, filter = nil }

function T.test(id, title, area, fn, opts)
	opts = opts or {}
	if T.filter and not string.find(id, T.filter, 1, true) then return end
	Sim.reset()
	local r = { id = id, title = title, area = area, checks = 0, failures = {}, notes = {}, label = opts.label }
	local ctx = {}
	function ctx.check(cond, msg)
		r.checks += 1
		if not cond then table.insert(r.failures, msg) end
		return cond
	end
	function ctx.eq(a, b, msg)
		r.checks += 1
		if a ~= b then table.insert(r.failures, ("%s: expected %s, got %s"):format(msg, tostring(b), tostring(a))) end
		return a == b
	end
	function ctx.note(s) table.insert(r.notes, tostring(s)) end
	local finished, fatal = false, nil
	Sim.spawn(function()
		local ok, err = xpcall(fn, function(e) return debug.traceback(tostring(e), 2) end, ctx)
		if not ok then fatal = err end
		finished = true
	end, "test")
	local why = Sim.run(opts.maxTime or 1e8)
	for _, e in Sim.errors do table.insert(r.notes, "UNCAUGHT THREAD ERROR: " .. e.err) ; r.threadError = true end
	if fatal then r.status = "ERROR"; r.error = fatal
	elseif not finished then r.status = "ERROR"; r.error = "test did not finish (" .. why .. ") - deadlock or time limit"
	elseif #r.failures > 0 then r.status = "FAIL"
	elseif r.threadError then r.status = "ERROR"; r.error = "uncaught error in a spawned thread"
	elseif r.checks == 0 then r.status = "ERROR"; r.error = "test performed zero checks"
	else r.status = "PASS" end
	table.insert(T.results, r)
	local line = ("[%s] %-9s %s  (%d checks)"):format(r.status, id, title, r.checks)
	print(line)
	for _, f in r.failures do print("        FAIL: " .. f) end
	if r.error then print("        ERROR: " .. r.error) end
	for _, n in r.notes do print("        note: " .. n) end
end

function T.summary(path)
	local c = { PASS = 0, FAIL = 0, ERROR = 0 }
	for _, r in T.results do c[r.status] += 1 end
	print(("\nTOTAL %d  PASS %d  FAIL %d  ERROR %d"):format(#T.results, c.PASS, c.FAIL, c.ERROR))
	if path then fs.writeFile(path, serde.encode("json", { summary = c, results = T.results }, true)) end
	return c
end

return T
