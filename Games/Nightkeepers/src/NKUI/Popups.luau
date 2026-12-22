--!nonstrict
-- NKUI.Popups: the result screen and the teaching arrow.
local Kit = require(script.Parent.Kit)
local C = Kit.C
local Popups = {}

function Popups.result(root: any, hours: { string }, onAgain: () -> ())
	local shade = Kit.make("Frame", root, { Name = "Result", Active = true, Size = UDim2.new(1, 400, 1, 400), Position = UDim2.fromOffset(-200, -200), BackgroundColor3 = Kit.Ink, BackgroundTransparency = 0.45, Visible = false, ZIndex = 10 })
	local p = Kit.panel(shade, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(430, 316) }, nil, 16, 7)
	local head = Kit.panel(p.face, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.new(1, -28, 0, 54), ZIndex = 2 }, C.Green, 12, 5)
	local title = Kit.text(head.face, "", 36, { Size = UDim2.new(1, -20, 1, -6), Position = UDim2.fromOffset(10, 3), ZIndex = 3 })
	local stars = {}
	for i = 1, 3 do
		stars[i] = Kit.text(p.face, "★", i == 2 and 66 or 54, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, (i - 2) * 74, 0, i == 2 and 104 or 108), Size = UDim2.fromOffset(72, 72), ZIndex = 3 })
	end
	-- a loss shows how far the night went instead of three empty stars
	local pips = {}
	for i = 1, #hours do
		pips[i] = Kit.panel(p.face, { Size = UDim2.fromOffset(38, 22), Position = UDim2.new(0.5, (i - 1 - #hours / 2) * 46 + 4, 0, 96), ZIndex = 2 }, C.Yellow, 6, 3)
	end
	local hour = Kit.text(p.face, "", 24, { Size = UDim2.new(1, -40, 0, 28), Position = UDim2.fromOffset(20, 142), ZIndex = 3 })
	local cheer = Kit.text(p.face, "", 22, { Size = UDim2.new(1, -32, 0, 28), Position = UDim2.fromOffset(16, 170), ZIndex = 3, TextColor3 = Color3.fromRGB(255, 226, 120) })
	-- a Hunter that opens with the next night: its own colour and icon, in place of the "next night" line
	local new = Kit.panel(p.face, { Name = "New", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 173), Size = UDim2.fromOffset(290, 38), ZIndex = 3, Visible = false }, C.Purple, 9, 4)
	local newT = Kit.text(new.face, "", 22, { Size = UDim2.new(1, -54, 1, -6), Position = UDim2.fromOffset(46, 3), ZIndex = 3 })
	local newIcon, newKind = nil, nil
	local again = Kit.button(p.face, { Name = "Again", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(300, 66), ZIndex = 3 }, { Color = C.Green, Text = "PLAY AGAIN", TextSize = 32, Corner = 14, Lip = 7 }, onAgain)
	local self = { button = again }
	function self.set(r: any?)
		if not r then
			shade.Visible = false
			Kit.pulse(again, false)
			return
		end
		local win = r.Win
		title.Text = win and "YOU WIN!" or r.Wave >= 7 and "SO CLOSE!" or "GOOD TRY!"
		head.paint(win and C.Green or C.Purple)
		for i, s in stars do
			s.Visible = win
			s.TextColor3 = i <= r.Stars and Color3.fromRGB(255, 208, 40) or Color3.fromRGB(84, 86, 130)
		end
		for i, q in pips do
			q.root.Visible = not win
			q.paint(i <= r.Wave and C.Yellow or Color3.fromRGB(38, 38, 70))
		end
		-- a missing star always says why
		hour.Text = win and (r.Need > 0 and `Save {r.Need} more heart{r.Need == 1 and "" or "s"} for 3 stars!` or "Perfect night!") or `You got to {hours[math.clamp(r.Wave, 1, #hours)]}!`
		cheer.Text = win and `Next is {r.Next}` or r.Tip
		local gift = win and r.New or nil
		new.root.Visible, cheer.Visible = gift ~= nil, gift == nil
		if gift and gift.Kind ~= newKind then
			newKind = gift.Kind
			if newIcon then
				newIcon:Destroy()
			end
			newIcon = Kit.icon(new.face, gift.Kind, 28, { Position = UDim2.fromOffset(12, 3), ZIndex = 3 })
			new.paint(gift.Color)
			newT.Text = `New Hunter: {gift.Name}!`
		end
		again.label.Text = r.Voted and r.Players > 1 and `WAITING {r.Votes}/{r.Players}` or win and `PLAY NIGHT {r.Night + 1}` or "PLAY AGAIN"
		again.paint(r.Voted and C.Grey or C.Green)
		if not shade.Visible then
			shade.Visible = true
			Kit.pop(p, 0.8)
		end
		Kit.pulse(again, not r.Voted)
	end
	return self
end

-- a bouncing arrow that points down at a spot (root points); nil hides it
function Popups.arrow(root: any)
	local a = Kit.icon(root, "arrow", 54, { Name = "Arrow", AnchorPoint = Vector2.new(0.5, 1), ZIndex = 8, Visible = false })
	return {
		set = function(at: Vector2?)
			a.Visible = at ~= nil
			if at then
				local bounce = Kit.still() and 0 or math.abs(math.sin(os.clock() * 5)) * 14
				a.Position = UDim2.fromOffset(at.X, at.Y - 2 - bounce)
			end
		end,
	}
end

return Popups
