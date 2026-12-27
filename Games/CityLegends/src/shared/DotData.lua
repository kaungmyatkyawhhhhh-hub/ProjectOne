--[[
	DotData (shared, 27 Dec 2026): the other players on the maps, as sent by server/PlayerDots and read by client/PlayerDots.
	One packet = 1 byte (its number) + 7 bytes a player: slot (player attribute Dot), x and z in whole studs, heading, state.
	30 players who all move: 211 bytes, once a second (round map) or twice (big map open).
]]

local DotData = {}

DotData.FREE, DotData.POLICE, DotData.WANTED, DotData.PRISON = 0, 1, 2, 3
DotData.MAX = 40 -- dots at most
DotData.SIZE = 7
local OFF = 8192 -- (2 bytes hold 0 to 65,535; both maps lie between -8,192 and 57,343)

export type Dot = { slot: number, x: number, z: number, h: number, flags: number }

-- the state byte: the side, the stars, on his feet, indoors (the place is where he went in), gone (no car, no body)
function DotData.flags(side: number, stars: number, foot: boolean, inside: boolean, gone: boolean): number
	return side + math.clamp(stars, 0, 7) * 4 + (if foot then 32 else 0) + (if inside then 64 else 0) + (if gone then 128 else 0)
end

-- a look direction -> 0 to 255 (0 = north, clockwise) and back to degrees
function DotData.heading(look: Vector3): number
	return math.floor(math.atan2(look.X, -look.Z) / (2 * math.pi) * 256 + 0.5) % 256
end
function DotData.degrees(h: number): number
	return h * 360 / 256
end

function DotData.pack(number: number, list: { Dot }): buffer
	local b = buffer.create(1 + #list * DotData.SIZE)
	buffer.writeu8(b, 0, number % 256)
	for i, d in list do
		local at = 1 + (i - 1) * DotData.SIZE
		buffer.writeu8(b, at, d.slot)
		buffer.writeu16(b, at + 1, math.clamp(d.x + OFF, 0, 65535))
		buffer.writeu16(b, at + 3, math.clamp(d.z + OFF, 0, 65535))
		buffer.writeu8(b, at + 5, d.h)
		buffer.writeu8(b, at + 6, d.flags)
	end
	return b
end

function DotData.number(b: buffer): number
	return buffer.readu8(b, 0)
end

-- each(slot, x, z, heading, side, stars, foot, inside, gone)
function DotData.unpack(b: buffer, each: (number, number, number, number, number, number, boolean, boolean, boolean) -> ())
	for at = 1, buffer.len(b) - DotData.SIZE, DotData.SIZE do
		local f = buffer.readu8(b, at + 6)
		each(
			buffer.readu8(b, at),
			buffer.readu16(b, at + 1) - OFF,
			buffer.readu16(b, at + 3) - OFF,
			buffer.readu8(b, at + 5),
			f % 4,
			f // 4 % 8,
			f // 32 % 2 == 1,
			f // 64 % 2 == 1,
			f >= 128
		)
	end
end

return DotData
