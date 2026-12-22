-- NKWorld.Snapshot: decodes the Snap buffer and gives a smooth view a little in the past. No instances here.
local Snapshot = {}
Snapshot.__index = Snapshot

Snapshot.SLOWED, Snapshot.EXPOSED, Snapshot.HIDDEN, Snapshot.STUNNED = 1, 2, 4, 8
Snapshot.AWAY, Snapshot.FOUND = 16, 32 -- only on a boss visit: he runs off, and he was found first
local DELAY, KEEP, MAX_AHEAD, TELEPORT = 0.12, 8, 0.25, 8

-- f32 clock, u8 n, n x { u16 id, u8 kind, u16 dist*50, u8 hp, u8 flags }; nil when the buffer is malformed
function Snapshot.decode(b: any): (number?, { [number]: any }?)
	if typeof(b) ~= "buffer" or buffer.len(b) < 5 then
		return nil, nil
	end
	local clock, n = buffer.readf32(b, 0), buffer.readu8(b, 4)
	if clock ~= clock or buffer.len(b) < 5 + n * 7 then
		return nil, nil
	end
	local map = {}
	for i = 0, n - 1 do
		local o = 5 + i * 7
		map[buffer.readu16(b, o)] = {
			kind = buffer.readu8(b, o + 2),
			dist = buffer.readu16(b, o + 3) / 50,
			hp = buffer.readu8(b, o + 5) / 255,
			flags = buffer.readu8(b, o + 6),
		}
	end
	return clock, map
end

function Snapshot.new()
	return setmetatable({ list = {}, rate = 1, render = 0, last = 0 }, Snapshot) :: any
end

function Snapshot:reset()
	self.list, self.rate, self.render, self.last = {}, 1, 0, 0
end

-- now = local time. Returns false when the snapshot was dropped.
function Snapshot:push(clock: number, map: any, now: number): boolean
	local list = self.list
	local newest = list[#list]
	if newest then
		if clock < newest.clock - 3 then
			-- too old to be a late packet: the run was restarted and RunId has not arrived yet
			self:reset()
			list, newest = self.list, nil
		elseif clock <= newest.clock then
			return false
		end
	end
	if newest then
		local dl = now - self.last
		if dl > 0.02 and dl < 0.5 then
			self.rate += (math.clamp((clock - newest.clock) / dl, 0.1, 30) - self.rate) * 0.2
		end
	end
	table.insert(list, { clock = clock, map = map })
	if #list > KEEP then
		table.remove(list, 1)
	end
	self.last = now
	if #list == 1 then
		self.render = clock - DELAY
	end
	return true
end

function Snapshot:idle(now: number): number
	return if #self.list == 0 then math.huge else now - self.last
end

-- Moves the render clock on and returns the two snapshots around it and the blend (above 1 = short extrapolation)
function Snapshot:view(now: number, dt: number): (any, any, number)
	local list = self.list
	local n = #list
	if n == 0 then
		return nil, nil, 0
	end
	local rate = self.rate
	local newest = list[n]
	local target = newest.clock + math.min(now - self.last, MAX_AHEAD) * rate - DELAY * rate
	local err = target - (self.render + dt * rate)
	if math.abs(err) > 1 * math.max(rate, 1) then
		self.render = target
	else
		self.render += dt * rate + err * math.min(dt * 6, 1)
	end
	local t = self.render
	if n == 1 then
		return newest, newest, 0
	end
	local i = n
	while i > 2 and list[i - 1].clock > t do
		i -= 1
	end
	local a, b = list[i - 1], list[i]
	return a, b, math.clamp((t - a.clock) / math.max(b.clock - a.clock, 0.001), 0, 3)
end

function Snapshot.blend(a: any, b: any, k: number): number
	if not a then
		return b.dist
	end
	local d = b.dist - a.dist
	if math.abs(d) > TELEPORT then
		return b.dist
	end
	return a.dist + d * k
end

return Snapshot
