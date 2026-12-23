-- Offline: lune run test_lift_screen_on_notch_phones.luau <LiftSoul source>. Does every piece stay on the display, off the notch, off its neighbours?
-- Boxes are the real pieces' own numbers in LiftSoul.build, in the pictures' px.
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local src = fs.readFile(process.args[1]):gsub("\r\n", "\n")
local V2 = require("@lune/roblox").Vector2
local soul = luau.load("local LiftSoul = {}\n" .. src:match("(function LiftSoul%.SafeSides.-\nend\n)") .. src:match("(function LiftSoul%.Room.-\nend\n)") .. "return LiftSoul", { environment = { math = math } })()
local bad = 0
for _, d in { { "Galaxy A06 (onboarding's)", 798, 358, 47, 47, 20 }, { "iPhone 844x390", 844, 390, 47, 47, 21 }, { "iPhone 932x430", 932, 430, 59, 59, 21 }, { "notch left only", 844, 390, 47, 0, 0 },
	{ "iPhone SE", 667, 375, 0, 0, 0 }, { "wide phone", 915, 412, 40, 0, 0 }, { "PC 976x596", 976, 596, 0, 0, 0 }, { "PC 1920x1080", 1920, 1080, 0, 0, 0 }, { "tablet 1024x768", 1024, 768, 0, 0, 20 } } do
	local name, w, h, l, r, b = table.unpack(d)
	local phone = math.min(w, h) < 500
	local base = if phone then V2.new(844, 390) else V2.new(1220, 745)
	local scale = math.min(w / base.X, h / base.Y)
	-- the layers as Roblox gives them: measured from the safe corner, 58 px under the top
	local left, right, bottom = soul.SafeSides({ AbsolutePosition = V2.new(-l, -58), AbsoluteSize = V2.new(w, h) }, { AbsolutePosition = V2.new(0, -58), AbsoluteSize = V2.new(w - l - r, h - b) }, scale)
	local k = if phone then 1 / 1.441 else 0.8
	local up = math.max(0, bottom / k - 14)
	local W, H = w / scale / k, h / scale / k - up
	local L, R = math.max(0, left / k - 20), math.max(0, right / k - 20)
	local sx, sw = soul.Room(W, L, R, 640)
	local tx = soul.Room(W, L, R, 560)
	local bx, bw = soul.Room(W, L + 40, R, 560)
	local lift, stop = { W - 148 - R - 123, H - 108 - 59, W - 148 - R + 123, H - 108 + 63 }, { W - 88 - R - 69, 12, W - 88 - R + 69, 85 }
	local shoutX = math.min(W / 2 + 390, W - R - 205)
	local boxes = {
		pick = { { "you", L + 28, H - 164, L + 156, H - 16 }, { "pump", L + 156, H - 88, L + 256, H - 50 }, { "plates", sx - sw / 2, H - 184, sx + sw / 2, H - 2 }, { "LIFT!", table.unpack(lift) }, { "Stop", table.unpack(stop) }, { "shout", shoutX - 160, 112, shoutX + 160, 188 },
			{ "Max Undo", W - 211 - R - 60, H - 249, W - 85 - R + 60, H - 177 }, { "faces", L + 18, H - 408 + up - 56, L + 300, H - 192 } },
		steps = { { "pump", L + 156, H - 88, L + 256, H - 50 }, { "- number +", tx - 274, H - 131, tx + 277, H - 37 }, { "LIFT!", table.unpack(lift) } },
		lift = { { "pump", L + 204, H - 92, L + 300, H - 54 }, { "timing bar", bx - bw / 2, H - 94, bx + bw / 2, H - 10 }, { "Change", W - 150 - R - 122, H - 136, W - 150 - R + 122, H - 8 }, { "Stop", table.unpack(stop) }, { "shout", shoutX - 195, 104, shoutX + 195, 180 } },
	}
	local faults = {}
	for state, list in boxes do
		for i, a in list do
			if a[2] < left / k - 21 or a[4] > W - right / k + 21 or a[3] < 0 or a[5] > H + up - math.max(0, bottom / k - 20) then table.insert(faults, state .. ": " .. a[1] .. " off the safe area") end
			for j = i + 1, #list do
				local c = list[j]
				if a[2] < c[4] and c[2] < a[4] and a[3] < c[5] and c[3] < a[5] then table.insert(faults, state .. ": " .. a[1] .. " on " .. c[1]) end
			end
		end
	end
	bad += #faults
	print(string.format("%s: canvas %d x %d, sides %d %d, up %d, plates %d wide: %s", name, W, H, L, R, up, sw, if #faults == 0 then "PASS" else "FAIL " .. table.concat(faults, "; ")))
end
print(if bad == 0 then "ALL PASS" else bad .. " faults")
