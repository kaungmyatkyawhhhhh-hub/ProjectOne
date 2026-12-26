--[[ (26 Dec 2026) Which steps of the engine take the frame? Run with execute_luau on the CLIENT in any Play. Reads the
MicroProfiler (LibMP): ms per frame of the dearest scopes per thread, what a scope calls included. Changes nothing. ]]
local FRAMES = 60
local LibMP = require("@rbx/LibMP")
LibMP.Control:SetFrameLimit(FRAMES)
LibMP.Control:EnableProfiler(true)
LibMP.Control:EnableCapture(true)
task.wait(3)
local session = LibMP.Session.OpenFromBuffer(LibMP.Control:CaptureToBufferSync())
local a, b = session:GetFrameIdMin(), session:GetFrameIdMax()
local g = session:FetchGlobalDesc()
local cpu, gpuK = g.TickToMsCpu, g.TickToMsGpu
local iter = session:CreateLogIterator()
iter:Configure({ SkipEvents = true, EmitThreadFrameEnd = true })
local st = iter:GetState()
iter:RewindTo(a, b)
local sums, count, tname, gname = {}, {}, {}, {}
local n, t0 = 0, os.clock()
while iter:Step() do
	n += 1
	if n % 40000 == 0 then
		if os.clock() - t0 > 40 then break end
	end
	if not st:IsThreadFrameEnd() and st:IsExit() and not st:ThreadStackIsUnderflowed() and not st:ThreadStackWasOverflowed() then
		local el = iter:GetCurrentThreadStackElement(st:ThreadStackDepth())
		if el then
			local th, id = st:ThreadId(), st:TimerId()
			local gpu = st:IsGpuThread()
			local key = th * 100000 + id
			sums[key] = (sums[key] or 0) + (st:Timestamp() - el:EnterTimestamp()) * (if gpu then gpuK else cpu)
			count[key] = (count[key] or 0) + 1
		end
	end
end
local frames = b - a + 1
local fd0, fd1 = session:FetchFrameDesc(a), session:FetchFrameDesc(b)
local out = { string.format("%d frames, %.2f ms a frame", frames, (fd1.TickEndCpu - fd0.TickStartCpu) * cpu / frames) }
local per = {}
for key, v in sums do
	local th = math.floor(key / 100000)
	per[th] = per[th] or {}
	table.insert(per[th], { v / frames, key % 100000, count[key] / frames })
end
local order = {}
for th, l in per do
	table.sort(l, function(x, y) return x[1] > y[1] end)
	table.insert(order, { th, l })
end
table.sort(order, function(x, y) return x[2][1][1] > y[2][1][1] end)
for i, o in order do
	if i > 7 then break end
	local s = {}
	for k = 1, math.min(if i <= 3 then 34 else 9, #o[2]) do
		local r = o[2][k]
		if r[1] < 0.08 then break end
		table.insert(s, string.format("%s %.2f (%.0f)", session:FetchTimerDesc(r[2]).TimerName, r[1], r[3]))
	end
	table.insert(out, "[" .. session:FetchThreadDesc(o[1]).ThreadName .. "] " .. table.concat(s, ", "))
end
iter:Dispose()
session:Dispose()
return table.concat(out, "\n")
