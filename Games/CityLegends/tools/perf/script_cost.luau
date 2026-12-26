--[[ (26 Dec 2026) Which script functions take the time on the client? Run with execute_luau on the SERVER, in a Play of the
one-button check with { hold = seconds }; drive meanwhile (or stand: traffic and people run anyway). Prints ms per second of
play (60 = 1 ms a frame at 60) for the 36 dearest functions; a number includes what the function calls. ]]
local SEC = 12
local SPS = game:GetService("ScriptProfilerService") :: any
local HS = game:GetService("HttpService")
local plr = game.Players:GetPlayers()[1]
local got: string? = nil
local conn = SPS.OnNewData:Connect(function(p, json) if p == plr then got = json end end)
SPS:ClientStart(plr, 1000)
task.wait(SEC)
SPS:ClientStop(plr)
SPS:ClientRequestData(plr)
local t0 = os.clock()
while not got and os.clock() - t0 < 20 do task.wait(0.1) end
conn:Disconnect()
if not got then return "no data" end
local data = HS:JSONDecode(got)
local fns = {}
for i, f in data.Functions or {} do
	local own = f.TotalDuration or 0 -- (microseconds, with everything the function calls; checked 26 Dec)
	table.insert(fns, { own, (f.Source or "?"):match("[^%.]+$") .. ":" .. tostring(f.Line) .. " " .. (f.Name or "") .. (if f.IsNative then " <native>" else "") })
end
table.sort(fns, function(a, b) return a[1] > b[1] end)
local out = { "ms per second of play, " .. SEC .. " s measured (a caller's number includes what it calls)" }
for i = 1, math.min(36, #fns) do table.insert(out, string.format("%8.2f  %s", fns[i][1] / 1000 / SEC, fns[i][2])) end
return table.concat(out, "\n")
