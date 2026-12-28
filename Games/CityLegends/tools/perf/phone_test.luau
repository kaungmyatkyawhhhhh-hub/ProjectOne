--[[ (28 Dec 2026) THE WEAK PHONE TEST (owner: "do the ultimate fps test checker on a 2gb free ram simulation").
Studio can't slow down to a phone (the map's memory can be limited: Performance Simulator, note "Automatic quality" part 3), so this counts what a phone must do and holds it against limits.
SERVER, in a Play started with workspace attribute TestLowEnd = true and settings().Rendering.QualityLevel = Level03
(put Automatic back after). Needs _WhatIf (WhatIf.server(), tools/perf/what_if.luau) for the camera and the streaming point.
Set PLACE, HOUR. One place a call, about 45 s. Prints per place:
  draws, triangles	engine counters at that spot				limit 600 / 800k at 60 fps (Roblox's own advice, frame_cost.luau)
  script			ms of our scripts per frame on this PC, x SLOW for a phone	limit 5 ms of the 16.7
  things, lua		instances on the client, script memory
  pictures			different pictures in the loaded part, x size at 1024 (Android ASTC about 1.4 MB with small copies): upper bound ]]
local PLACE, HOUR = "Start", 22
local SLOW = 5 -- a cheap phone's one core against this PC's: a guess, say so in every report
local plr = game.Players:GetPlayers()[1]
local W = game.ReplicatedStorage:WaitForChild("_WhatIf", 5)
assert(W, "WhatIf.server() first")
local SPS, HS = game:GetService("ScriptProfilerService") :: any, game:GetService("HttpService")
local got: string? = nil
local c = SPS.OnNewData:Connect(function(p, j) if p == plr then got = j end end)
SPS:ClientStart(plr, 1000)
task.wait(8)
SPS:ClientStop(plr)
SPS:ClientRequestData(plr)
local t0 = os.clock()
while not got and os.clock() - t0 < 20 do task.wait(0.1) end
c:Disconnect()
if not got then return "no profile" end
local d = HS:JSONDecode(got)
-- a call tree with the TOTAL: a function's own time hides what the engine calls inside it cost
local out, total = {}, 0
local function show(id: number, depth: number)
	local n = d.Nodes[id]
	local ms = (n.TotalDuration or 0) / 8000
	if ms < 1 or depth > 4 then return end
	local f = d.Functions[(n.FunctionIds or n.FunctionId and { n.FunctionId } or {})[1] or 0]
	table.insert(out, string.rep("  ", depth) .. string.format("%.1f %s", ms, f and ((f.Source or "?"):match("[^%.]+$") .. ":" .. tostring(f.Line) .. " " .. (f.Name or "")) or "?"))
	for _, k in n.NodeIds or {} do show(k, depth + 1) end
end
for _, c in d.Categories or {} do
	local n = d.Nodes[c.NodeId]
	total += (n and n.TotalDuration or 0) / 8000
	table.insert(out, "== " .. tostring(c.Name))
	for _, k in n and n.NodeIds or {} do show(k, 1) end
end
table.insert(out, 1, string.format("TOTAL %.0f ms of every second (= %.1f ms a frame at 60; x%d for a cheap phone, a guess: %.1f of 16.7)", total, total / 60, SLOW, total / 60 * SLOW))
return table.concat(out, "\n")
