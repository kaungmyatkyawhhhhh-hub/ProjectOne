-- Test entry point:  lune run tests/run.luau [logDir]   (from the CFX folder)
-- Writes <logDir>/test-results.md and test-results.json; exit code 1 on any failure.
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local datetime = require("@lune/datetime")

local T = require("./TestKit")

local suites = {
	{ "core", require("./spec_core") },
	{ "acceptance", require("./spec_at") },
	{ "m1.1", require("./spec_m11") },
}

local started = os.clock()
for _, suite in suites do
	local ok, err = pcall(suite[2])
	if not ok then
		T.case("runner", "suite " .. suite[1] .. " crashed", "suite runs", function()
			error(err)
		end)
	end
end
local elapsed = os.clock() - started

-- Acceptance tests of later milestones: listed so the report is complete, never counted as passes.
local later = {
	{ "AT4/5/6", "Full column refused; balance M and topple; unsafe sail", "M2 (needs Machine)" },
	{ "AT10", "Retry resets the ship", "M2 (Lune) + M3 (Studio)" },
	{ "AT12/16/27/40", "Phone layouts, DROP safe area, hotspot", "M3 (Studio Device Simulator)" },
	{ "AT17 (Studio)", "Topple direction seen on screen", "M3 (Studio)" },
	{ "AT30", "No banned services / Remotes (static search)", "M2" },
	{ "AT32", "2,000-drop collision bot (GetPartsInPart)", "M3 (Studio)" },
	{ "AT33", "Input walker over every state", "M2 (needs Machine)" },
	{ "AT34", "Cutoff / moderator end / app close in every state", "M2 (needs Session)" },
	{ "AT35a-b", "FrameStats formulas, 300 ms stall", "M2 (needs FrameStats)" },
	{ "AT35c", "Backgrounding on a phone", "M4 (phone)" },
	{ "AT38", "Summary equals independent event log", "M2 (needs Recorder)" },
	{ "AT39", "Session clocks and 22:00 maximum", "M2 (needs Session)" },
	{ "AT41", "Tap lands within 0.3 studs of the column", "M3 (Device Simulator) + M4 (phone)" },
	{ "AT42", "CHOICE screen meets C4", "M4 (phone)" },
	{ "C4", "Phone performance, graphics level 1", "M4 (owner phone)" },
}
for _, l in later do
	T.notRun(l[1], l[2], "not in M1 scope: " .. l[3])
end

local pass, fail, notRun = T.summary()
local lines = {
	"# CFX M1 automated test run",
	"",
	("Run at: %s  |  Runtime: Lune %s  |  %d passed, %d failed, %d not run  |  %.2f s"):format(
		datetime.now():toIsoDate(),
		_VERSION,
		pass,
		fail,
		notRun,
		elapsed
	),
	"",
	"Everything marked PASS or FAIL was executed in Lune. NOT RUN means the test belongs to a later milestone and was not executed.",
	"",
	"| # | ID | Case | Expected | Actual | Result |",
	"|---|---|---|---|---|---|",
}
for i, r in T.results do
	local function esc(s)
		return (tostring(s):gsub("|", "\\|"):gsub("\n", " "))
	end
	table.insert(lines, ("| %d | %s | %s | %s | %s | %s |"):format(i, r.id, esc(r.name), esc(r.expected), esc(r.actual), r.status))
	print(("[%s] %-14s %s -> %s"):format(r.status, r.id, r.name, r.actual))
end

local outDir = process.args[1] or "logs"
if not fs.isDir(outDir) then
	fs.writeDir(outDir)
end
fs.writeFile(outDir .. "/test-results.md", table.concat(lines, "\n") .. "\n")
fs.writeFile(outDir .. "/test-results.json", serde.encode("json", T.results, true))
print(("\n%d passed, %d failed, %d not run (%.2f s)"):format(pass, fail, notRun, elapsed))
process.exit(if fail > 0 then 1 else 0)
