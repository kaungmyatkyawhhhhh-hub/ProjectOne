--!nonstrict
-- FrameStats: C4 frame-time maths (assignment §10). Pure logic, no Instances.
--   Average FPS = frames / sum of frame times.
--   1%-low FPS  = 1000 / mean of the slowest ceil(0.01 * n) frame times in ms
--                 (NOT the slowest frame).
--   p50 / p95 / p99 = nearest-rank percentiles of the frame times in ms.
--   Measured frames start Frames.WarmupSeconds after load. Frames between
--   WindowFocusReleased and WindowFocused are excluded and counted as suspended.
-- Two groups are kept: all measured frames, and the play group (play clock running).

local FrameStats = {}
FrameStats.__index = FrameStats

-- timesMs: array of frame times in ms. Returns the statistics table (all numbers).
function FrameStats.compute(timesMs, config)
	local n = #timesMs
	local f = config.Frames
	local bins = table.create(#f.BinEdgesMs + 1, 0)
	local out = { frames = n, avgFps = 0, lowFps = 0, p50 = 0, p95 = 0, p99 = 0, bins = bins }
	if n == 0 then
		return out
	end
	local sorted = table.clone(timesMs)
	table.sort(sorted)
	local sum = 0
	for _, ms in sorted do
		sum += ms
		local b = #f.BinEdgesMs + 1
		for i, edge in f.BinEdgesMs do
			if ms < edge then
				b = i
				break
			end
		end
		bins[b] += 1
	end
	out.avgFps = n / (sum / 1000)
	local k = math.ceil(f.LowFraction * n - 1e-9)
	local slow = 0
	for i = n - k + 1, n do
		slow += sorted[i]
	end
	out.lowFps = 1000 / (slow / k)
	local function rank(q: number): number
		return sorted[math.clamp(math.ceil(q * n - 1e-9), 1, n)]
	end
	out.p50, out.p95, out.p99 = rank(0.50), rank(0.95), rank(0.99)
	return out
end

function FrameStats.new(config)
	return setmetatable({
		cfg = config,
		loadSeconds = 0, -- time since load, from the frame times themselves
		all = {},
		play = {},
		memAll = 0,
		memPlay = 0,
		focused = true,
		lostAt = nil,
		skipNext = false, -- the first frame after a focus loss spans the gap
		suspendedSeconds = 0,
		focusLosses = 0,
		unmeasured = 0, -- warm-up frames
	}, FrameStats)
end

-- One rendered frame: dt seconds, isPlay = the play clock is running.
function FrameStats:frame(dt: number, isPlay: boolean)
	if not self.focused then
		return -- excluded; the gap is counted by focusGained
	end
	if self.skipNext then
		self.skipNext = false
		return -- the frame that spans the suspension is part of it, not a measurement
	end
	self.loadSeconds += dt
	if self.loadSeconds <= self.cfg.Frames.WarmupSeconds then
		self.unmeasured += 1
		return
	end
	local ms = dt * 1000
	table.insert(self.all, ms)
	if isPlay then
		table.insert(self.play, ms)
	end
end

-- Memory sample in MB, same grouping as frames.
function FrameStats:memory(mb: number, isPlay: boolean)
	if self.loadSeconds <= self.cfg.Frames.WarmupSeconds then
		return
	end
	self.memAll = math.max(self.memAll, mb)
	if isPlay then
		self.memPlay = math.max(self.memPlay, mb)
	end
end

-- Timestamps come from the caller's clock (os.clock / tick), in seconds.
function FrameStats:focusLost(now: number)
	if not self.focused then
		return
	end
	self.focused = false
	self.lostAt = now
	self.focusLosses += 1
end

function FrameStats:focusGained(now: number)
	if self.focused then
		return
	end
	self.focused = true
	self.suspendedSeconds += math.max(now - (self.lostAt or now), 0)
	self.lostAt = nil
	self.skipNext = true
end

function FrameStats:summary()
	local all = FrameStats.compute(self.all, self.cfg)
	all.memMax = self.memAll
	local play = FrameStats.compute(self.play, self.cfg)
	play.memMax = self.memPlay
	return { all = all, play = play, suspendedSeconds = self.suspendedSeconds, focusLosses = self.focusLosses }
end

return FrameStats
