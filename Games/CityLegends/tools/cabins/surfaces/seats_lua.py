"""build/swarm33/cabins/out/seats.json (seats.py) -> src/shared/CabinSeats.lua, and the list of seats per car (seats.txt beside the json).
Studs from the middle of the steering wheel. Rear: the measured place, held in by what a seated head can be: not higher than the driver's eye, 2.0 to 3.7 behind it."""
import json, os, re, sys
R = os.path.abspath(os.path.dirname(os.path.abspath(__file__))+'/../../..')+'/'; sys.path[:0] = [R+'build/swarm31/cabins', R+'tools/cabins', R+'tools/cars']
import scene
S = json.load(open(R+'build/swarm33/cabins/out/seats.json')); cfg = open(R+'src/shared/Config.lua', encoding='utf8').read(); two = set(re.findall(r'(\w+) = true', cfg[cfg.index('TwoSeaters = {'):][:420])); t = open(R+'src/shared/Cars.lua', encoding='utf8').read()
cars = [(m[1], (re.search(r'Class = "(\w+)"', t[m.start():m.start()+900]) or [0, '?'])[1]) for m in re.finditer(r'Id = "(\w+)"', t)]; cars = list(dict.fromkeys(cars)); rows, txt = [], []
for c, k in cars:
    rear = k in ('Sedan', 'SUV', 'Coupe') and c not in two; note = 'not measured: the driver\'s eye moved'
    if c in S:
        s = S[c]; e = s['eye']; hub = scene.load(c)['hub']; d = [e[i]-hub[i] for i in range(3)]; row = 'eye = v(%.2f, %.2f, %.2f)' % tuple(d)
        if rear:
            r = [b for b in s['rear'] if b]; note = 'measured'
            if r: y = min(sum(b[1] for b in r)/len(r), e[1]); z = sum(b[2] for b in r)/len(r)-e[2]; note += '' if 2.0 <= z <= 3.7 else ', held in'; z = min(max(z, 2.0), 3.7 if k != 'Coupe' else 2.7)
            else: y, z, note = e[1]-.1, 2.6, 'a guess: no rear seat found in the model'
            row += ', rear = v(%.2f, %.2f, %.2f)' % (abs(e[0])*.95, y-hub[1], z+d[2])
        rows.append('\t%s = { %s },' % (c, row))
    txt.append('%-26s %-10s %d seats (driver, front%s)  %s' % (c, k, 4 if rear else 2, ', two rear' if rear else '', note if rear else ''))
open(R+'src/shared/CabinSeats.lua', 'w', encoding='utf8', newline='\n').write('''--!strict
--[[
	CabinSeats: where the eyes of everybody in a car are (written by tools/cabins/surfaces/seats.py + seats_lua.py).
	Studs from the middle of the car's steering wheel (the attribute SteerMount), x right, y up, z back.
	eye = the driver's, rear = a rear passenger's (x: how far from the car's middle line, on both sides; the wheel's own x is added there).
	A car that is not here: the driver's eye, mirrored and moved back.
]]
local v = Vector3.new
local CabinSeats = {}

CabinSeats.Rows = {
'''+'\n'.join(rows)+'''
} :: { [string]: { eye: Vector3, rear: Vector3? } }

-- seat 1 = front passenger, 2 = behind the driver, 3 = behind the front passenger (server/OnFoot). In the root's space.
-- mount = the middle of the steering wheel in the root's space; eye = the car's own Eye attribute (for a car without a row)
function CabinSeats.eyeAt(id: string, seat: number, eye: Vector3, mount: Vector3?): Vector3
	local r = CabinSeats.Rows[id]
	local d = if r and mount then mount + r.eye else eye
	local side = if d.X < 0 then -1 else 1 -- (where the driver sits)
	if seat == 1 then
		return v(-d.X, d.Y, d.Z)
	end
	local x = math.abs(d.X) * 0.95 * (if seat == 2 then side else -side)
	if r and r.rear then
		return v(x, d.Y + r.rear.Y - r.eye.Y, d.Z + r.rear.Z - r.eye.Z)
	end
	return v(x, d.Y - 0.1, d.Z + 2.8)
end

return CabinSeats
''')
open(R+'build/swarm33/cabins/out/seats.txt', 'w').write('\n'.join(txt)+'\n'); print(len(rows), 'rows'); print('\n'.join(x for x in txt if 'measured' != x[-8:] and x[-1] != ' '))
