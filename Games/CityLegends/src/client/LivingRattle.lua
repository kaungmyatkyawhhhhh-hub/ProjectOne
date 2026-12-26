--[[
	LivingRattle (26 Dec 2026), item "loudwake" of LivingMap: a loud car wakes the street. An exhaust pop, a crash or a fast
	pass close to closed shops: the steel shutter nearest to you rattles from where it is, a little dust falls from its top.
	The shutters are baked into the wall pieces (they cannot move), so DATA says which kit pieces have one and where: made
	with tools/yangon/city/kit_panels.py (every ground-floor opening filled with "KRS"), only pieces that are in the kit.
]]

local Rattle = { id = "loudwake", ready = false }

local LOUD_R, PASS_R = 60, 40 -- studs: a pop or a crash reaches this far; a fast pass this far
local PASS_SPEED = 85 -- studs/s (66 mph)
local REST, REST_SAME = 6, 20 -- s between two rattles, and for the same shutter
local SPECKS = 6

-- kit piece, then the middle of each closed shutter along the wall in studs
local DATA = [[
84fd8753 4.5;d78081d9 4.5;6e7b5a31 4.5 13.5;38d23738 4.5 22.5;8129ecd0 4.5 22.5;d9fc3d5c 4.5 13.5 31.5;
6007e6b4 4.5 22.5 31.5;dc2856df 31.5 49.5;65d38d37 4.5 40.5;54e1dae3 4.5;ed1a010b 4.5;be670781 4.5 13.5;079cdc69 4.5;
5135b160 13.5 22.5;e8ce6a88 4.5 13.5 22.5;b01bbb04 4.5 22.5 31.5;09e060ec 4.5 31.5;b5cfd087 49.5;
0c340b6f 4.5 22.5 31.5 40.5 49.5;cb3b597d 4.5;72c08295 4.5;21bd841f 4.5;98465ff7 13.5;ceef32fe 4.5 13.5 22.5;
7714e916 4.5 22.5;2fc1389a 4.5;963ae372 4.5 31.5;2a155319 13.5 22.5 49.5;93ee88f1 4.5 40.5;b025db9e 4.5;09de0076 4.5;
5aa306fc 13.5;e358dd14 4.5 13.5;b5f1b01d 4.5 13.5 22.5;0c0a6bf5 4.5 13.5 22.5;54dfba79 4.5 31.5;ed246191 4.5 22.5;
510bd1fa 22.5 49.5;e8f00a12 4.5 13.5 22.5 49.5;960483e8 4.5;c5798562 4.5 13.5;7c825e8a 4.5;2a2b3383 4.5 22.5;
93d0e86b 4.5 13.5 22.5;cb0539e7 4.5 13.5 31.5;72fee20f 4.5 13.5 31.5;ced15264 4.5 13.5 49.5;772a898c 4.5 22.5 49.5;
63ead72e 4.5;da110cc6 4.5;896c0a4c 4.5;663ebcad 4.5 22.5;dfc56745 4.5;8710b6c9 4.5 13.5 22.5 31.5;3eeb6d21 4.5 31.5;
82c4dd4a 22.5 49.5;3b3f06a2 22.5 31.5 40.5 49.5;956c275e 7.5;2c97fcb6 7.5;7feafa3c 7.5 22.5;c61121d4 7.5 22.5;
90b84cdd 7.5 37.5;29439735 7.5 37.5;719646b9 7.5 37.5 52.5;c86d9d51 7.5 22.5 52.5;74422d3a 7.5 37.5 67.5 82.5;
cdb9f6d2 7.5 37.5 82.5;0ab6a4c0 7.5;b34d7f28 7.5;e03079a2 7.5 22.5;59cba24a 7.5 22.5;0f62cf43 7.5 22.5 37.5;
b69914ab 7.5 37.5;ee4cc527 7.5 22.5 52.5;57b71ecf 7.5 22.5 37.5 52.5;eb98aea4 7.5 67.5 82.5;
5263754c 7.5 37.5 52.5 82.5;63512298 7.5;daaaf970 7.5;89d7fffa 7.5 22.5;302c2412 7.5 22.5;6685491b 7.5 37.5;
df7e92f3 7.5 37.5;87ab437f 7.5 52.5;3e509897 7.5 22.5 52.5;827f28fc 7.5 37.5 82.5;3b84f314 7.5 67.5 82.5;
2fe7b069 3.6;7c9ab6e3 10.8;c5616d0b 10.8;93c80002 18;2a33dbea 10.8 18;72e60a66 3.6 25.2;cb1dd18e 3.6;
773261e5 10.8 18 39.6;cec9ba0d 3.6;fffbedd9 3.6;46003631 3.6;157d30bb 3.6 10.8;ac86eb53 3.6;fa2f865a 18;
43d45db2 3.6 18;1b018c3e 3.6 10.8 25.2;a2fa57d6 3.6 18 25.2;1ed5e7bd 3.6 25.2 32.4 39.6;a72e3c55 25.2 32.4 39.6;
60216e47 3.6;d9dab5af 3.6;8aa7b325 10.8;335c68cd 3.6 10.8;65f505c4 3.6 10.8 18;dc0ede2c 18;84db0fa0 3.6 25.2;
3d20d448 3.6 25.2;810f6423 39.6;38f4bfcb 3.6 10.8 39.6;f1b931c6 3.6 10.8;4842ea2e 10.8;a7105ccf 3.6 10.8 18;
ffc58d43 3.6 18 25.2;463e56ab 3.6 25.2;fa11e6c0 3.6 10.8 25.2;43ea3d28 3.6;788670c0 6.8;dbd0f669 20.2;0c327631 20.2;
460cfd7a 33.8;32b8fb8b 47.2;
]]
Rattle.DOORS = {} :: { [string]: { number } }
for piece, at in string.gmatch(DATA, "(%x+) ([%d%. ]+);") do
	local xs = {}
	for x in string.gmatch(at, "%S+") do
		table.insert(xs, tonumber(x) :: number)
	end
	Rattle.DOORS[piece] = xs
end

local dust: ParticleEmitter
local ledge: BasePart
local wait, nextAt, heard = 0, 0, -1e9
local rattles = 0

function Rattle.start(L: any): boolean
	ledge = L.part(Instance.new("Part"), "ShutterDust")
	ledge.Transparency = 1
	ledge.Size = Vector3.new(6, 0.2, 0.4)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Rate = 0
	e.EmissionDirection = Enum.NormalId.Bottom
	e.Lifetime = NumberRange.new(0.8, 1.5)
	e.Speed = NumberRange.new(0.5, 2)
	e.SpreadAngle = Vector2.new(25, 25)
	e.Acceleration = Vector3.new(0, -5, 0)
	e.Rotation = NumberRange.new(0, 360)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1.1) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(Color3.fromRGB(150, 142, 128))
	e.LightInfluence = 1
	e.Parent = ledge
	dust = e
	return true
end

function Rattle.step(L: any, dt: number)
	wait -= dt
	if wait > 0 then
		return
	end
	wait = 0.1
	local loud = L.loudAt > heard and L.now - L.loudAt < 0.5
	heard = L.loudAt
	if L.now < nextAt or not (loud or (L.driving and L.speed > PASS_SPEED)) then
		return
	end
	local best, bd = nil, if loud then LOUD_R else PASS_R
	for _, door in L.doors do
		local d = (door.at - L.pos).Magnitude
		if d < bd and L.now - door.last > REST_SAME then
			best, bd = door, d
		end
	end
	if best and L.shot("Rattle", best.at, if loud then 1 else 0.7) then
		nextAt, best.last = L.now + REST, L.now
		rattles += 1
		if not L.low then
			ledge.CFrame = CFrame.lookAt(best.top, best.top + best.out) -- (at once: the specks come out in this frame)
			L.emit(dust, SPECKS)
		end
	end
end

function Rattle.reset(L: any)
	L.put(ledge, L.PARK)
	heard = L.loudAt
end

function Rattle.stats(): any
	return { rattles = rattles }
end

return Rattle
