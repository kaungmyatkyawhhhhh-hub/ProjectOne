-- TestKit: minimal runner. A case PASSES only if its function runs to the end
-- without an assertion error. Cases that were not executed are recorded as
-- NOT RUN with the reason; they are never counted as passes.
local TestKit = { results = {} }

function TestKit.eq(actual, expected, what: string?)
	if actual ~= expected then
		error(("%s: expected %s, got %s"):format(what or "value", tostring(expected), tostring(actual)), 2)
	end
end

function TestKit.near(actual: number, expected: number, tol: number, what: string?)
	if math.abs(actual - expected) > tol then
		error(("%s: expected %s +/- %s, got %s"):format(what or "value", tostring(expected), tostring(tol), tostring(actual)), 2)
	end
end

function TestKit.truthy(v, what: string?)
	if not v then
		error((what or "condition") .. " was false", 2)
	end
end

-- id: acceptance-test label ("AT28") or "unit"
function TestKit.case(id: string, name: string, expected: string, fn: () -> string?)
	local ok, detail = pcall(fn)
	table.insert(TestKit.results, {
		id = id,
		name = name,
		expected = expected,
		actual = if ok then (detail or "as expected") else tostring(detail),
		status = if ok then "PASS" else "FAIL",
	})
	return ok
end

function TestKit.notRun(id: string, name: string, reason: string)
	table.insert(TestKit.results, { id = id, name = name, expected = "-", actual = reason, status = "NOT RUN" })
end

function TestKit.summary()
	local pass, fail, notRun = 0, 0, 0
	for _, r in TestKit.results do
		if r.status == "PASS" then
			pass += 1
		elseif r.status == "FAIL" then
			fail += 1
		else
			notRun += 1
		end
	end
	return pass, fail, notRun
end

return TestKit
