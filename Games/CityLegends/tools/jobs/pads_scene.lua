-- pads_scene.lua: the plates of the hands-on jobs for tools/ui_pack/preview.py (out "work"): every phase with made-up states
return function(R, page, PHONE)
	local UI, Pad = require("UI"), require("WorkPad")
	local P1, P2, W = require("WorkPads"), require("WorkPads2"), require("WorkData")
	local V = Vector3.new
	Pad.picture = function(parent, name, props)
		local v = Instance.new("ImageLabel")
		v.BackgroundTransparency, v.Image, v.ScaleType, v.ZIndex = 1, "kit:" .. name, Enum.ScaleType.Fit, 15
		for k, x in pairs(props) do v[k] = x end
		v.Parent = parent
		return v
	end
	UI.showHud(true) UI.setOnFoot(true)
	Pad.stop = function() end -- (the stand-in has no sounds)
	local now = workspace:GetServerTimeNow()
	local ask = function() end
	local function show(name, fn, v, after)
		fn(v, ask) if after then after() end
		Pad.visible(true) Pad.step() R.run(0.6) Pad.visible(true) page("work_" .. name)
	end
	local S = require("WorkShift")
	local function shift(name, fn, job, v) Pad.top(false) S[fn](job, v, ask) Pad.visible(true) Pad.step() R.run(1.2) Pad.visible(true) page("work_" .. name) end
	shift("0_clock", "clock", "valet", { phase = "clock", n = 4, untilAt = now + 9 })
	shift("1_call", "call", "fire", { phase = "call", untilAt = now + 14, calls = { { pos = V(0, 0, 0), far = 420 }, { pos = V(0, 0, 0), far = 1500, extra = 160, secs = 40 } } })
	shift("2_slip", "slip", "epc", { phase = "slip", n = 3, lost = 0, cash = 2480, bonus = 297, secs = 190, rank = { job = "epc", n = 2, share = 0.45 } })
	shift("3_slip_lost", "slip", "dealer", { phase = "slip", n = 3, lost = 1, cash = 1310, bonus = 78, secs = 260, rank = { job = "dealer", n = 1, share = 0.8 } })
	show("cafe_make", P1.cafe, { phase = "make", drink = 6, table = 2, done = 2, row = 2 })
	show("cafe_ice", P1.cafe, { phase = "make", drink = 6, table = 2, done = 2, row = 0, noIce = true })
	show("cafe_pour", P1.cafe, { phase = "pour", drink = 6, pourAt = now - 0.9, pourTime = 1.7, line = 0.72 })
	show("cafe_carry", P1.cafe, { phase = "carry", table = 2 })
	show("epc_go", P1.epc, { phase = "drive", pos = V(0, 0, 0) })
	local box = { phase = "fix", pos = V(0, 0, 0), main = true, fuse = true, fused = false, wires = true, left = { 2, 4, 1, 3 }, right = { 1, 2, 3, 4 }, joined = { 0, 0, 0, 0 }, read = { 230, 0, -1, -1, -1, -1 } }
	show("epc_fuse", P1.epc, box)
	box.main, box.fused, box.joined = false, true, { 2, 0, 0, 0 }
	show("epc_wires", P1.epc, box)
	box.phase, box.onAt, box.mid = "on", now - 0.4, 0.6
	show("epc_on", P1.epc, box)
	show("epc_kick", P1.epc, { phase = "kick", pos = V(0, 0, 0), foot = V(40, 0, 0), close = true })
	show("fire_pick", P2.fire, { phase = "fight", what = "oil", pos = V(0, 0, 0), at = {} })
	show("fire_spray", P2.fire, { phase = "fight", what = "oil", tool = "powder", pos = V(0, 0, 0), at = {} }, function() P2.flames({ hp = { 40, 60 }, tank = 62, burnt = 18 }) end)
	local mess = { { kind = "spill", left = 20 }, { kind = "spill", left = 0 }, { kind = "litter", left = 1 }, { kind = "litter", left = 1 }, { kind = "gum", left = 0 } }
	show("janitor_go", P2.janitor, { phase = "clean", mess = mess, holding = 0, ends = now + 68, done = 2 })
	show("janitor_throw", P2.janitor, { phase = "clean", mess = mess, holding = 3, ends = now + 12, done = 2, needle = { what = "throw", at = now - 0.5, mid = 0.45 } })
	show("dealer_find", P2.dealer, { phase = "find", clues = { { k = "class", v = "SUV" }, { k = "under", v = 140000 }, { k = "fast", v = 130 }, { k = "quick", v = 5.5 } }, specs = 6 })
	show("dealer_drive", P2.dealer, { phase = "drive", goal = "brake", car = "x" }, function() Pad.top(true) end)
	Pad.top(false)
	show("janitor_gum", P2.janitor, { phase = "clean", mess = mess, gum = true, holding = 0, ends = now + 68, done = 2 })
	show("valet_key", P2.valet, { phase = "key", what = "in" })
	show("valet_park", P2.valet, { phase = "park", what = "in" }, function() Pad.top(true) end)
	Pad.top(false)
	show("valet_bags", P2.valet, { phase = "push", what = "bag" })
	show("dealer_deal", P2.dealer, { phase = "deal", clues = {}, sum = 205, more = 60, face = 2 })
end
