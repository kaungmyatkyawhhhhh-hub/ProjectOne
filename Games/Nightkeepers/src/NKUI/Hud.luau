--!nonstrict
-- NKUI.Hud: hearts, coins, hour, goal line, boss bar, music and sound switches, FLARE, SKIP, short messages.
local Kit = require(script.Parent.Kit)
local C = Kit.C
local Hud = {}
Hud.BossName = "SIR GRUMBLESNORE" -- the one place his name is written

function Hud.new(root: any, cb: { flare: () -> (), skip: () -> (), music: () -> (), sound: () -> () })
	local self: any = {}
	local function chip(icon: string, x: number, y: number, w: number)
		local p = Kit.panel(root, { Name = icon, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 38) })
		Kit.icon(p.face, icon, 28, { Position = UDim2.fromOffset(6, 3) })
		local t = Kit.text(p.face, "", 22, { Size = UDim2.new(1, -44, 1, -6), Position = UDim2.fromOffset(38, 3), ZIndex = 3 })
		return p, t
	end
	local heartP, heartT = chip("heart", 8, 8, 84)
	local coinP, coinT = chip("coin", 98, 8, 100)
	local _, hourT = chip("clock", 8, 52, 132)
	local lastHP, lastCoins = nil, nil
	function self.hearts(n: number)
		if lastHP and n < lastHP then
			Kit.wobble(heartP.root)
		end
		lastHP = n
		heartT.Text = tostring(math.max(0, n))
	end
	function self.coins(n: number)
		if lastCoins and n > lastCoins then
			Kit.pop(coinP, 1.1)
		end
		lastCoins = n
		coinT.Text = tostring(n)
	end
	function self.hour(s: string)
		hourT.Text = s
	end

	local goal = Kit.panel(root, { Name = "Goal", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(236, 38) }, C.Purple)
	local goalT = Kit.text(goal.face, "", 21, { Size = UDim2.new(1, -16, 1, -6), Position = UDim2.fromOffset(8, 3), ZIndex = 3 })
	local lastWords = ""
	function self.goal(s: string?)
		if s then
			goalT.Text = s
			-- a changing countdown number is not a new goal
			local words = string.gsub(s, "%d", "")
			if words ~= lastWords then
				lastWords = words
				Kit.pop(goal)
			end
		end
		goal.root.Visible = s ~= nil
	end

	local boss = Kit.panel(root, { Name = "Boss", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 52), Size = UDim2.fromOffset(300, 42), Visible = false }, Color3.fromRGB(44, 34, 66), 11, 4)
	local track = Kit.frame(boss.face, { Name = "Track", Size = UDim2.new(1, -52, 1, -10), Position = UDim2.fromOffset(46, 5), ZIndex = 2 })
	local fill = Kit.panel(track, { Size = UDim2.fromScale(1, 1) }, C.Red, 7, 4)
	Kit.icon(boss.face, "boss", 48, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 20, 0.5, 0), ZIndex = 5 })
	Kit.text(boss.face, Hud.BossName, 21, { Size = UDim2.new(1, -60, 1, -8), Position = UDim2.fromOffset(50, 4), ZIndex = 4 })
	local bossShown = false
	function self.boss(share: number?)
		boss.root.Visible = share ~= nil
		if bossShown ~= (share ~= nil) then
			bossShown = share ~= nil
			self.placeToast()
		end
		if share then
			fill.root.Size = UDim2.fromScale(math.clamp(share, 0, 1), 1)
			fill.root.Visible = share > 0.02
		end
	end

	-- the goal and boss bar are only looked at, so they use the free middle of the Roblox top bar (inset = its height in points)
	self.topY = 8
	local musicB: any, soundB: any = nil, nil
	function self.top(inset: number)
		self.topY = 6 - inset
		goal.root.Position = UDim2.new(0.5, 0, 0, self.topY)
		boss.root.Position = UDim2.new(0.5, 0, 0, self.topY + 44)
		self.placeToast()
		musicB.place(self.topY)
		soundB.place(self.topY)
	end

	-- MUSIC and SOUND switches: in the free right end of the Roblox top bar, over nothing; above the result card
	local function switch(icon: string, x: number, tap: () -> ())
		local b = Kit.button(root, { Name = icon, AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(42, 38), ZIndex = 11 }, { Color = C.Navy, Lip = 4 }, tap)
		Kit.icon(b.face, icon, 24, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		local slash = Kit.make("Frame", b.face, { Name = "Off", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(38, 5), Rotation = -42, BackgroundColor3 = C.Red, ZIndex = 5, Visible = false })
		Kit.make("UIStroke", slash, { Color = Kit.Ink, Thickness = 1.5 })
		return {
			off = function(off: boolean)
				slash.Visible = off
				b.paint(if off then C.Grey else C.Navy)
			end,
			place = function(y: number)
				b.root.Position = UDim2.new(1, x, 0, y)
			end,
		}
	end
	musicB, soundB = switch("music", -62, cb.music), switch("sound", -12, cb.sound)
	function self.mutes(musicOff: boolean, soundOff: boolean)
		musicB.off(musicOff)
		soundB.off(soundOff)
	end
	musicB.place(self.topY)
	soundB.place(self.topY)

	-- FLARE
	local S = 94
	local flare = Kit.button(root, { Name = "Flare", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12), Size = UDim2.fromOffset(S, S) }, { Color = C.Orange, Corner = 34, Lip = 7 }, cb.flare)
	self.flareButton = flare
	Kit.icon(flare.face, "flare", 44, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10) })
	local shade = Kit.frame(flare.face, { Name = "Cool", Size = UDim2.fromScale(1, 0), ClipsDescendants = true, ZIndex = 4 })
	local dark = Kit.make("Frame", shade, { Size = UDim2.fromOffset(S, S - 7), BackgroundColor3 = Kit.Ink, BackgroundTransparency = 0.35 })
	Kit.make("UICorner", dark, { CornerRadius = UDim.new(0, 34) })
	local flareT = Kit.text(flare.face, "FLARE", 21, { Size = UDim2.new(1, -12, 0, 24), Position = UDim2.new(0, 6, 1, -31), ZIndex = 5 })
	local secs = Kit.text(flare.face, "", 34, { Size = UDim2.new(1, -20, 0, 40), Position = UDim2.fromOffset(10, 12), ZIndex = 5 })
	local key = Kit.panel(flare.body, { Name = "Key", Position = UDim2.fromOffset(-6, -6), Size = UDim2.fromOffset(28, 28), ZIndex = 6, Visible = false }, nil, 7, 3)
	local keyT = Kit.text(key.face, "F", 17, { ZIndex = 3 })
	-- left = seconds of cooldown left, burning = light is on, matters = use it now
	function self.flare(visible: boolean, left: number, total: number, burning: boolean, usable: boolean, matters: boolean)
		flare.root.Visible = visible
		local cooling = left > 0 and not burning
		shade.Size = UDim2.fromScale(1, cooling and math.clamp(left / total, 0, 1) or 0)
		secs.Text = cooling and tostring(math.ceil(left)) or ""
		flareT.Text = burning and "BURN!" or "FLARE"
		flare.paint(burning and C.Yellow or (usable and not cooling) and C.Orange or C.Grey)
		Kit.pulse(flare, visible and matters and not cooling and not burning)
	end
	function self.key(s: string?)
		key.root.Visible = s ~= nil
		keyT.Text = s or ""
	end

	-- SKIP / START NOW
	local skip = Kit.button(root, { Name = "Skip", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8), Size = UDim2.fromOffset(136, 52), Visible = false }, { Color = C.Green, Text = "SKIP", TextSize = 21 }, cb.skip)
	self.skipButton = skip
	function self.skip(s: string?, waiting: boolean)
		skip.root.Visible = s ~= nil
		if s then
			skip.label.Text = s
		end
		skip.paint(waiting and C.Grey or C.Green)
	end
	-- up = points between the screen's bottom and FLARE: over the jump button on touch, in the corner otherwise
	function self.layout(up: number)
		flare.root.Position = UDim2.new(1, -12, 1, -up)
	end

	-- one short message at a time, under the goal line and the boss bar: the middle stays free
	local toast = Kit.panel(root, { Name = "Toast", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(260, 38), Visible = false, ZIndex = 7 }, C.Red)
	function self.placeToast()
		toast.root.Position = UDim2.new(0.5, 0, 0, math.max(self.topY + (bossShown and 96 or 46), 8))
	end
	self.placeToast()
	-- where the things at the top centre end, in points
	function self.topEnd(): number
		local last = if toast.root.Visible then toast.root elseif bossShown then boss.root else goal.root
		return last.Position.Y.Offset + last.Size.Y.Offset
	end
	local toastT = Kit.text(toast.face, "", 19, { Size = UDim2.new(1, -14, 1, -6), Position = UDim2.fromOffset(7, 3), ZIndex = 3 })
	local run = 0
	function self.toast(s: string, color: Color3?, seconds: number?)
		toast.paint(color or C.Red)
		run += 1
		local mine = run
		toastT.Text = s
		toast.root.Size = UDim2.fromOffset(math.clamp(#s * 11 + 36, 130, 300), 38)
		toast.root.Visible = true
		Kit.pop(toast)
		task.delay(seconds or 1.6, function()
			if mine == run then
				toast.root.Visible = false
			end
		end)
	end
	return self
end

return Hud
