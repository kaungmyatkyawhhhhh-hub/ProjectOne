--!strict
--[[
	TeamCars (client, 2 Jan 2027, owner: "in the cars tab, there will be a team cars tab too. and u can choose ur cars from ur team"):
	the second tab of CARS. All cars of your team side by side, the next one with the rank it needs; a press brings it to you.
	Without a team it leads to the jobs. The server decides (server/Jobs: "vehicle"), the list comes with its state (team).
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Data = require(Shared:WaitForChild("DepartmentData")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local Ask = require(script.Parent:WaitForChild("Ask")) :: any
local Audio = require(script.Parent:WaitForChild("Audio")) :: any
local MarketKit = require(script.Parent:WaitForChild("MarketKit")) :: any
local Pack = require(script.Parent:WaitForChild("PackKit")) :: any
local RankStrip = require(script.Parent:WaitForChild("RankStrip")) :: any
local UI = require(script.Parent:WaitForChild("UI")) :: any

local TeamCars = {}
local new, text = Pack.new, Pack.text

local function q(pc: number, ph: number): number
	return if Pack.phone then ph else pc
end

-- win = PackKit's open window (client/CarsPage made it), leave(after) closes it, jobs() opens the jobs
function TeamCars.fill(win: any, leave: (() -> ()) -> (), jobs: (() -> ())?)
	local wait = text(Strings.get("work.wait"), q(30, 16), q(6, 4), { Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = win.page })
	task.spawn(function()
		local call = Ask.remote("JobCall")
		local st = Ask.table(call, "state")
		if not win.page.Parent then
			return
		end
		wait:Destroy()
		local team = st and st.team
		local dept = st and st.job and Data.Jobs[st.job]
		if not team or #team == 0 then
			text(Strings.get("team.none"), q(38, 19), q(8, 5), { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.new(0.9, 0, 0, q(60, 30)), ZIndex = 4, Parent = win.page })
			if jobs then
				local b = Pack.button("go", Strings.get("team.jobs"), q(36, 19), { Name = "Jobs", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.54), Size = UDim2.fromOffset(q(340, 170), q(92, 48)), ZIndex = 4, Parent = win.page })
				b.Activated:Connect(function()
					Audio.click()
					leave(jobs)
				end)
			end
			return
		end
		-- who you are here, over the cars
		local headH = q(70, 34)
		local who = text((if dept then dept.name .. "  ·  " else "") .. RankStrip.title(st.job, st.rank), q(38, 19), q(8, 5), { Name = "Who", TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(q(8, 4), 0), Size = UDim2.new(1, -q(16, 8), 0, headH - q(10, 5)), ZIndex = 4, Parent = win.page })
		if dept then
			who.TextColor3 = dept.tint
		end
		local gap = q(20, 9)
		local n = math.max(#team, 2)
		local w = math.min((win.w - gap * (n - 1)) / n, win.w * 0.42)
		local h = win.h - headH
		local x0 = (win.w - w * #team - gap * (#team - 1)) / 2
		local busy = false
		for i, car in team do
			local card = Pack.card(if car.now then Pack.LOOK.grey else Pack.LOOK.dark, { Name = car.car, Position = UDim2.fromOffset(x0 + (i - 1) * (w + gap), headH), Size = UDim2.fromOffset(w, h), ZIndex = 2, Parent = win.page })
			local pad, btnH = q(20, 9), q(84, 44)
			local name = text(car.label, q(32, 15), q(7, 4), { Name = "Name", Position = UDim2.fromOffset(pad, pad), Size = UDim2.new(1, -2 * pad, 0, q(46, 22)), ZIndex = 4, Parent = card })
			Pack.fit(name, q(32, 15))
			local picH = h - pad * 3 - q(46, 22) - btnH
			local pic = MarketKit.carPicture(card, car.car, pad, pad + q(46, 22), w - 2 * pad, picH, car.paint and Color3.fromRGB(car.paint[1], car.paint[2], car.paint[3]))
			if not car.open then
				for _, d in pic:GetDescendants() do
					if d:IsA("ImageLabel") or d:IsA("ViewportFrame") then
						d.ImageColor3 = Color3.fromRGB(26, 28, 33)
					end
				end
				if pic:IsA("ImageLabel") or pic:IsA("ViewportFrame") then
					(pic :: any).ImageColor3 = Color3.fromRGB(26, 28, 33)
				end
				local need = text(Strings.get("team.from", RankStrip.title(st.job, car.from)), q(28, 14), q(6, 4), { Name = "Need", TextColor3 = Pack.GOLD, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, pad, 1, -pad), Size = UDim2.new(1, -2 * pad, 0, btnH), ZIndex = 4, Parent = card })
				Pack.fit(need, q(28, 14))
				continue
			end
			local b = Pack.button(if car.now then "dark" else "gold", Strings.get(if car.now then "team.again" else "team.drive"), q(36, 19), { Name = "Drive", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, pad, 1, -pad), Size = UDim2.new(1, -2 * pad, 0, btnH), ZIndex = 4, Parent = card })
			b.Activated:Connect(function()
				if busy then
					return
				end
				busy = true
				Audio.click()
				local res = Ask.table(call, "vehicle", car.car)
				busy = false
				if res and res.ok then
					leave(function()
						Audio.ui("Confirm")
					end)
				else
					Audio.ui("Error")
					UI.toast((res and res.message) or "Try again", Pack.RED)
				end
			end)
		end
	end)
end

return TeamCars
