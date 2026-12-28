-- How the lamps behave (27 Dec 2026). CarLamps and Driving still say which lamp is on; this says how it comes on:
--   * a bulb glows up and dies away in 0.15 s, an LED just switches (which car has which: TURN_LED, TAIL_LED, CarLamps.TINT)
--   * unlock and lock show at a parked car when its owner comes near or walks off (rules in MoveState, everybody sees it by himself)
--   * third brake lamp, number plate lamp, front fog lamps, indicators that run from the inside out, mirror indicators
-- The extra lamps are thin copies of the car's own lens (LampFx_Stop, LampFx_Fog, LampFx_SeqRL1 ..., tools/cars/CutMoves.luau);
-- without them a car keeps the lamps it had.
-- Cost: one part a car for the third brake lamp; a small light at the plate only for your car and two more; nothing is set
-- unless it changes; the fades run only while a lamp fades.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Cars = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Cars")) :: any
local Audio = require(script.Parent:WaitForChild("Audio")) :: any
local LookFx = require(script.Parent:WaitForChild("LookFx")) :: any
local CarFinish = require(script.Parent:WaitForChild("CarFinish")) :: any
local MoveState = require(script.Parent:WaitForChild("MoveState")) :: any

local SoundPlay = require(script.Parent:WaitForChild("SoundPlay")) :: any

local LampLife = {}

-- a sound that isn't in the bank yet stays silent (Audio would take its name for an id)
-- parent nil = your own car while you drive: a sound with a place stays where it began, at speed the car would leave it behind
function LampLife.sound(key: string, volume: number, speed: number, parent: BasePart?)
	if SoundPlay.has(key) or Audio.pickCustom(key) then
		Audio.play(key, volume, speed, parent)
	end
end

local function set(list: { string }): { [string]: boolean }
	local t = {}
	for _, id in list do
		t[id] = true
	end
	return t
end
-- indicators by LED (all others: bulbs)
LampLife.TURN_LED = set({ "audy_r8_4s", "lambrini_lp700", "lambrini_lp750", "lambrini_svj", "lambrini_svj63", "lambrini_huracan", "lambrini_performante", "lambrini_sto",
	"lambrini_sterrato", "lambrini_urusp", "lambrini_revuelto", "bugotti_chiron", "bugotti_chiron_pursport", "bugotti_chiron_supersport", "bnw_m5_f90", "bnw_330i_g20",
	"bnw_m4_f82", "bentlee_bentayga", "bentz_gls", "bentz_s680", "porsha_gt3", "astin_dbx", "ferrara_458spider", "ferrara_458speciale", "ferrara_california", "mclaran_12c", "bentz_sls", "lexis_lfa", "lexis_lfa_circuit", "bentz_cls63s", "lexis_lx570", "bnw_m3_f80" })
-- tail and brake lamps by LED (all others: bulbs)
LampLife.TAIL_LED = set({ "audy_r8", "audy_r8_lw", "audy_r8_4s", "lambrini_lp560", "lambrini_lp570", "lambrini_lp640", "lambrini_lp670", "lambrini_lp700", "lambrini_lp750", "lambrini_svj",
	"lambrini_svj63", "lambrini_huracan", "lambrini_performante", "lambrini_sto", "lambrini_sterrato", "lambrini_urusp", "lambrini_revuelto", "bugotti_veyron", "bugotti_veyron_sport",
	"bugotti_veyron_top", "bugotti_chiron", "bugotti_chiron_pursport", "bugotti_chiron_supersport", "bnw_m5_e60", "bnw_m3_e92", "bnw_m5_f90", "bnw_330i_g20", "bnw_m4_f82", "bentlee_bentayga",
	"bentz_gls", "bentz_s680", "bentz_sls", "bentz_sl65bs", "porsha_gt3", "astin_dbx", "ferrara_599", "ferrara_458spider", "ferrara_458speciale", "ferrara_california", "mclaran_12c",
	"lexis_lfa", "lexis_lfa_circuit", "nisun_gtr", "ronin_cz4a", "pleiad_zc6", "nisun_350z", "bentz_cls63s", "bentz_cla45", "lexis_lx570", "bnw_m3_f80" })
-- halogen low beams
LampLife.HEAD_BULB = set({ "toyoka_ae86", "toyoka_chaser", "toyoka_supra_mk4", "ronin_cp9a", "ronin_cp9a_champ", "pleiad_gc8", "lambrini_countach" })
-- front strips that wake up with a little show when the engine starts: only where it is proven (the maker's own welcome light:
-- the W223's headlamps, the note of 27 Dec [10]; the 3 Series: bmwblog.com and NHTSA bulletin MC-10236233)
LampLife.WAKE = set({ "bentz_s680", "bnw_330i_g20" })
-- cars from before remote keys: no lamp show
LampLife.NO_SHOW = set({ "toyoka_ae86", "lambrini_countach" })

-- the LED strips inside at night (LampFx_Ambient): cool blue, and the F90's bronze
LampLife.AMBIENT = { bentz_gls = Color3.fromRGB(46, 104, 190), bnw_m5_f90 = Color3.fromRGB(190, 84, 30) }

local BULB = 0.15
local WHITE = Color3.fromRGB(190, 186, 176)
local RED = Color3.fromRGB(255, 22, 22)
local FOG = Color3.fromRGB(255, 236, 200)
local NEAR = 80

---------------------------------------------------------------------
-- one lamp part on its way from one look to the next
---------------------------------------------------------------------
type Fade = { t: number, dur: number, from: Color3, to: Color3, off: boolean, wake: boolean? }
local fades: { [BasePart]: Fade } = setmetatable({}, { __mode = "k" }) :: any
local fading = false

-- (a dark filament is a fifth of the lit colour, not black: at 0.15 s black would read as a hole)
local function dark(c: Color3): Color3
	return Color3.new(c.R * 0.2, c.G * 0.2, c.B * 0.2)
end
local function glow(p: BasePart, transparency: number, colour: Color3, dur: number, wake: boolean?)
	local was = p.Transparency
	if dur <= 0 or (was >= 1 and transparency >= 1) then
		fades[p] = nil
		p.Transparency = transparency
		p.Color = colour
		return
	end
	if transparency >= 1 then
		fades[p] = { t = 0, dur = dur, from = p.Color, to = dark(p.Color), off = true }
	else
		fades[p] = { t = 0, dur = dur, from = if was >= 1 then dark(colour) else p.Color, to = colour, off = false, wake = wake }
		p.Transparency = transparency
		p.Color = fades[p].from
	end
	fading = true
end

---------------------------------------------------------------------
-- CarLamps' own lamps
---------------------------------------------------------------------
type Lamps = { model: Model, root: BasePart, parts: { [string]: BasePart }, id: string, own: boolean, beam: string?, left: boolean?, right: boolean?, rev: boolean? }

-- a car with pop-up lamps: how far they are up (0 shut, 1 up; CarMoves says it). Shut they stay dark
LampLife.raised = setmetatable({}, { __mode = "k" }) :: any
function LampLife.popBeam(c: { model: Model }, beam: string): string
	return if (beam == "low" or beam == "high") and (LampLife.raised[c.model] or 1) < 0.75 then "off" else beam
end

-- the same lamp twice on a car (the wing mirror's indicator)
function LampLife.add(parts: { [string]: BasePart }, key: string, p: BasePart)
	-- (LampFx_PopCoreL, LampFx_PopGlassL: the lamps in the pop-up are the headlamps, they shine and carry the glow; what is left
	-- of that shell in the bumper stays dark)
	local pop, head = key:match("^Pop(%a+)$"), key:match("^Head(%a+)$")
	if pop then
		parts["Low" .. pop] = parts["Head" .. pop]
		parts["Head" .. pop], parts[key] = p, p
		return
	elseif head and parts["Pop" .. head] then
		parts["Low" .. head] = p
		return
	end
	local k, n = key, 1
	while parts[k] do
		n += 1
		k = key .. "_" .. n
	end
	parts[k] = p
end
local function twins(c: Lamps, key: string): { BasePart }
	local list = {}
	for n = 2, 3 do
		table.insert(list, c.parts[key .. "_" .. n])
	end
	return list
end

function LampLife.paint(c: Lamps, key: string, p: BasePart, transparency: number, colour: Color3?)
	local head = key:sub(1, 4) == "Head"
	local wake = head and c.own and LampLife.WAKE[c.id] and p.Transparency >= 1 and transparency < 1
	local dur = if wake then 1.1 elseif head then (if LampLife.HEAD_BULB[c.id] then BULB else 0) elseif LampLife.TURN_LED[c.id] then 0 else BULB
	glow(p, transparency, colour or p.Color, dur, wake)
	for _, q in twins(c, key) do
		glow(q, transparency, colour or q.Color, dur, wake)
	end
end

type Run = { c: Lamps, parts: { BasePart }, t: number, shown: number }
local runs: { [BasePart]: Run } = {}

-- an indicator: LED, bulb, or a strip that runs
function LampLife.turn(c: Lamps, key: string, on: boolean, colour: Color3)
	local p = c.parts[key]
	if not p then
		return
	end
	local first = c.parts["Seq" .. key:sub(5) .. "1"] -- TurnRL -> SeqRL1
	if not first then
		LampLife.paint(c, key, p, if on then 0 else 1, colour)
		return
	end
	local all = twins(c, key)
	table.insert(all, p)
	for _, q in all do
		-- (the strip itself runs in pieces; the mirror's lamp of the same name blinks as before)
		local strip = (q.Position - first.Position).Magnitude < 2
		glow(q, if on and not strip then 0 else 1, colour, 0)
	end
	local r = runs[first]
	if on and not r then
		local parts = {}
		for i = 1, 12 do
			table.insert(parts, c.parts["Seq" .. key:sub(5) .. i])
		end
		runs[first] = { c = c, parts = parts, t = 0, shown = 0 }
	elseif not on and r then
		runs[first] = nil
		for _, q in r.parts do
			q.Transparency = 1
		end
	end
end

---------------------------------------------------------------------
-- tail and brake lamps
---------------------------------------------------------------------
local bulbTail: { [BasePart]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local function isBulb(t: BasePart): boolean
	local bulb = bulbTail[t]
	if bulb == nil then
		local m: Instance? = t
		while m and not m:GetAttribute("CarId") do
			m = m.Parent
		end
		bulb = m ~= nil and not LampLife.TAIL_LED[Cars.modelOf(m:GetAttribute("CarId"))]
		bulbTail[t] = bulb
	end
	return bulb
end
-- paint = Driving.tailsLook, which sets the new look at once; a car with bulbs then goes there from the look before
function LampLife.tails(paint: (...any) -> (), tails: { BasePart }, ...: any)
	local was: { { any } } = {}
	if tails[1] and isBulb(tails[1]) then
		for i, t in tails do
			was[i] = { t.Color, if t.Material == Enum.Material.Neon then t.Transparency else 1 }
		end
	end
	paint(tails, ...)
	for i, w in was do
		local t = tails[i]
		local now, neon = t.Color, t.Material == Enum.Material.Neon
		if neon and t.Transparency < 1 then
			local from = if w[2] < 1 then w[1] else dark(now)
			fades[t] = { t = 0, dur = BULB, from = from, to = now, off = false }
			t.Color = from
			fading = true
		elseif neon and w[2] < 1 then
			t.Transparency, t.Color = w[2], w[1]
			fades[t] = { t = 0, dur = BULB, from = w[1], to = dark(w[1]), off = true }
			fading = true
		else
			fades[t] = nil
		end
	end
end

local braking: { [Model]: boolean } = setmetatable({}, { __mode = "k" }) :: any
function LampLife.brake(model: Model, on: boolean) -- (your own car, from CarMoves.drive)
	braking[model] = on
end

---------------------------------------------------------------------
-- unlock and lock
---------------------------------------------------------------------
type Show = { state: string?, kind: string?, t: number, lit: number, turn: boolean?, front: number, tail: number, tails: { BasePart }? }
local shows: { [Model]: Show } = setmetatable({}, { __mode = "k" }) :: any
local LINGER = 12 -- seconds the lamps stay on after an unlock when nobody gets in

local function tailLevel(c: Lamps, s: Show, k: number)
	if s.tail == k then
		return
	end
	s.tail = k
	local list = s.tails
	if not list or (list[1] and not list[1].Parent) then
		list = {}
		s.tails = list
		for _, d in c.model:GetDescendants() do
			if d:IsA("BasePart") and (d:GetAttribute("TailLight") or d:GetAttribute("OwnLens")) and not d:GetAttribute("Bloom") then
				table.insert(list :: any, d)
			end
		end
	end
	for _, t in list :: { BasePart } do
		local pic = t:FindFirstChild("LampOn") :: any
		local own = t:GetAttribute("OwnLens") :: number?
		if own then
			-- (as Driving.tailsLook lights it: the car's own red lens)
			t.Material = if k < 0.04 then (Enum.Material :: any)[t:GetAttribute("LensMaterial")] else Enum.Material.Neon
			t.Color = if k < 0.04 then t:GetAttribute("LensColour") :: Color3 else Color3.fromRGB(104 * k, 0, 5 * k)
			t.Transparency = if k < 0.04 then own else 0.5
		elseif pic then
			pic.Enabled = k > 0.5
			pic.Brightness = 1
		elseif t:GetAttribute("TailOff") then
			t.Transparency = if t:GetAttribute("Solid") then 0 else 1 - 0.5 * k
			t.Color = Color3.fromRGB(104 * k, 0, 5 * k)
			t.Material = Enum.Material.Neon
			if k < 0.04 then
				CarFinish.shellOff(t)
			end
		end
	end
end

-- true while the show has this parked car's lamps (CarLamps leaves them alone then)
-- core: the strips' lit colour; front = this car has daytime strips. The two sounds come from the car, softer from somebody else's
function LampLife.show(c: Lamps, dt: number, core: Color3, front: boolean): boolean
	if LampLife.NO_SHOW[c.id] then
		return false
	end
	local owner = Players:GetPlayerByUserId((c.model:GetAttribute("Owner") :: number?) or 0)
	local char = owner and owner.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local s = shows[c.model]
	if not hrp then
		return false
	end
	local driving = seat ~= nil and seat:IsDescendantOf(c.model)
	local now = MoveState.lock(if s then s.state else nil, ((hrp :: BasePart).Position - c.root.Position).Magnitude, driving)
	if not s then
		shows[c.model] = { state = now, t = 0, lit = 0, front = 0, tail = -1 }
		return false
	end
	if driving then
		if s.kind or s.lit > 0 then -- (sat down in the middle of it: the lamps go back to whoever drives)
			tailLevel(c, s, 0)
			c.beam, c.left, c.right = nil, nil, nil
		end
		s.state, s.kind, s.lit = now, nil, 0
		s.front, s.tail = 0, -1
		return false
	end
	if now ~= s.state then
		s.state, s.kind, s.t = now, if now == "open" then "unlock" else "lock", 0
		LampLife.sound(if now == "open" then "CarUnlock" else "CarLock", if owner == Players.LocalPlayer then 0.4 else 0.25, 1, c.root)
	end
	if not s.kind then
		if s.lit > 0 then
			-- (still lit after the unlock: until the owner sits down, or for a while)
			s.lit -= dt
			if s.lit <= 0 then
				s.kind, s.t = "dim", 0
			end
			return true
		end
		return false
	end
	s.t += dt
	local kind = if s.kind == "dim" then "lock" else s.kind
	local turn, f, tail, over = MoveState.show(kind, s.t)
	turn = turn and s.kind ~= "dim"
	if turn ~= s.turn then
		s.turn = turn
		for _, key in { "TurnFL", "TurnFR", "TurnRL", "TurnRR", "MirrorTurnL", "MirrorTurnR" } do
			LampLife.turn(c, key, turn, Color3.fromRGB(255, 108, 0))
		end
	end
	if front and f ~= s.front then
		s.front = f
		for _, key in { "HeadCoreL", "HeadCoreR" } do
			local p = c.parts[key]
			if p then
				p.Transparency = if f < 0.04 then 1 else 0
				p.Color = Color3.new(core.R * f, core.G * f, core.B * f)
			end
		end
	end
	tailLevel(c, s, tail)
	if over then
		s.lit = if s.kind == "unlock" then LINGER else 0
		s.kind = nil
		if s.lit == 0 then
			s.front, s.tail = 0, -1
			c.beam, c.left, c.right = nil, nil, nil -- (CarLamps sets every lamp afresh)
		end
	end
	return true
end

---------------------------------------------------------------------
-- the extra lamps, twelve times a second with CarLamps
---------------------------------------------------------------------
local extra: { [Model]: { stop: boolean?, fog: boolean?, plate: PointLight?, look: number, amb: number? } } = setmetatable({}, { __mode = "k" }) :: any

local function plateLight(c: Lamps): PointLight?
	local skin = c.model:FindFirstChild("Skin")
	local plate: BasePart? = nil
	for _, d in if skin then skin:GetChildren() else {} do
		if d:IsA("BasePart") and d.Name:sub(1, 5) == "Plate" and c.root.CFrame:PointToObjectSpace(d.Position).Z > 0 then
			plate = d
			break
		end
	end
	if not plate then
		return nil
	end
	local at = Instance.new("Attachment")
	at.Name = "PlateLamp"
	at.Position = c.root.CFrame:PointToObjectSpace((plate :: BasePart).Position) + Vector3.new(0, 0.35, 0.3)
	at.Parent = c.root
	local l = Instance.new("PointLight")
	l.Color = if LampLife.TAIL_LED[c.id] then Color3.fromRGB(236, 242, 255) else Color3.fromRGB(255, 226, 180)
	l.Range, l.Brightness, l.Shadows, l.Enabled = 2.2, 0.9, false, false
	l.Parent = at
	return l
end

function LampLife.step(c: Lamps, cam: Vector3, near: boolean, night: number, wet: number)
	local d = (c.root.Position - cam).Magnitude
	if d > NEAR and not c.own then
		return
	end
	local s = shows[c.model]
	if c.own and s then
		s.state, s.kind, s.lit, s.front, s.tail = "open", nil, 0, 0, -1
	end
	local e = extra[c.model]
	if not e then
		e = { look = 0 }
		extra[c.model] = e
	end
	local stop = c.parts.Stop
	if stop then
		local on = if c.own then braking[c.model] == true else c.model:GetAttribute("Brake") == true
		if on ~= e.stop then
			e.stop = on
			for _, p in { stop, table.unpack(twins(c, "Stop")) } do
				glow(p, if on then 0 else 1, RED, if LampLife.TAIL_LED[c.id] then 0 else BULB)
			end
		end
	end
	local lit = c.beam == "low" or c.beam == "high"
	local fog = c.parts.Fog
	if fog then
		local on = lit and (wet > 0.6 or LookFx.state.Fog == "Thick" and Lighting.ClockTime > 4.5 and Lighting.ClockTime < 9)
		if on ~= e.fog then
			e.fog = on
			for _, p in { fog, table.unpack(twins(c, "Fog")) } do
				glow(p, if on then 0 else 1, FOG, if c.id == "bnw_330i_g20" or c.id == "lambrini_sterrato" then 0 else BULB)
			end
		end
	end
	-- (a real light: your car, and the two or three nearest that CarLamps gives real beams)
	local want = lit and night > 0.3 and (c.own or near and d < 40)
	if want and not e.plate and os.clock() > e.look then
		e.look = os.clock() + 3 -- (the plate can come after the car)
		e.plate = plateLight(c)
	end
	if e.plate then
		e.plate.Enabled = want
	end
	-- LED strips in the cabin: your own car, one slow fade at dusk
	if c.own and c.parts.Ambient then
		local k = math.floor(night * 12 + 0.5) / 12
		if k ~= e.amb then
			e.amb = k
			for key, p in c.parts do
				if key:sub(1, 7) == "Ambient" then
					p.Transparency = if k < 0.05 then 1 else 0
					p.Color = Color3.new():Lerp(LampLife.AMBIENT[c.id] or WHITE, k)
				end
			end
		end
	end
end

RunService.Heartbeat:Connect(function(dt: number)
	if fading then
		fading = false
		for p, f in fades do
			f.t += dt
			local k = math.min(1, f.t / f.dur)
			if k >= 1 then
				fades[p] = nil
				p.Color = f.to
				if f.off then
					p.Transparency = 1
				end
			else
				fading = true
				local c = f.from:Lerp(f.to, k)
				if f.wake then
					local w = MoveState.wake(f.t)
					c = Color3.new(f.to.R * w, f.to.G * w, f.to.B * w)
				end
				p.Color = c
			end
		end
	end
	for first, r in runs do
		if not first.Parent then
			runs[first] = nil
			continue
		end
		r.t += dt
		local n = MoveState.run(r.t, #r.parts)
		if n ~= r.shown then
			for i = r.shown + 1, n do
				r.parts[i].Color = Color3.fromRGB(255, 108, 0)
				r.parts[i].Transparency = 0
			end
			r.shown = n
		end
	end
end)

return LampLife
