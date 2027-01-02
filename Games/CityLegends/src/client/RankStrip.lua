--!strict
--[[
	RankStrip (client, 2 Jan 2027, owner: "as a firefighter, i cannot see my rank"): while you have a job your callsign, your
	rank and the bar to the next one stand under your level (PC: over your money), in the place of the car's level. It stays while you
	drive. The bar moves when work brought you further. Reads the player's attributes of server/Departments and server/Jobs.
]]
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Data = require(Shared:WaitForChild("DepartmentData")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local Audio = require(script.Parent:WaitForChild("Audio")) :: any
local Pack = require(script.Parent:WaitForChild("PackKit")) :: any
local UI = require(script.Parent:WaitForChild("UI")) :: any

local RankStrip = {}
local player = Players.LocalPlayer

-- his rank's name in his language, by the job he has
function RankStrip.title(job: string, rank: number): string
	return string.split(Strings.get("jobRank." .. job), "|")[rank] or ""
end

function RankStrip.init()
	local hud = UI.screen():WaitForChild("HUD", 30)
	local wallet = hud and hud:WaitForChild("Wallet", 30)
	if not wallet then
		return
	end
	local touch = UI.isTouch
	local wide, high = if touch then 190 else 330, if touch then 24 else 30
	local strip = Instance.new("Frame")
	strip.Name, strip.BackgroundTransparency, strip.Visible = "RankStrip", 1, false
	strip.Position, strip.Size = if touch then UDim2.fromOffset(2, 62) else UDim2.fromOffset(166, -52), UDim2.fromOffset(wide, high)
	local words = Pack.text("", if touch then 16 else 20, if touch then 4 else 5.5, { Name = "Rank", TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(0, if touch then -5 else -7), Size = UDim2.fromScale(1, 0.6), Parent = strip })
	local back, fill = Pack.bar({ Position = UDim2.new(0, 0, 1, if touch then -5 else -9), Size = UDim2.new(1, 0, 0, if touch then 5 else 9), Parent = strip }, if touch then 1.6 else 3)
	strip.Parent = wallet

	local was: number? = nil
	local function draw()
		local job, sign, rank = player:GetAttribute("RankJob"), player:GetAttribute("Callsign"), player:GetAttribute("RankNow")
		local on = type(job) == "string" and type(rank) == "number"
		UI.rankShown = on
		strip.Visible = on
		if not on then
			was = nil
			return
		end
		local car = wallet:FindFirstChild("CarStrip")
		if car then
			car.Visible = false
		end
		words.Text = (if sign then sign .. " · " else "") .. RankStrip.title(job, rank)
		words.TextColor3 = if Data.Jobs[job] then Data.Jobs[job].tint else Pack.WHITE
		Pack.fit(words, if touch then 16 else 20)
		-- (the whole bar counts all five ranks: it never falls back to nothing at a promotion)
		local share = math.clamp(tonumber(player:GetAttribute("RankShare")) or 0, 0, 1)
		local all = rank + share
		if was and all > was then
			TweenService:Create(fill, TweenInfo.new(0.7, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(math.max(share, 0.02), 1) }):Play()
			Pack.hop(back, 1.06)
			if math.floor(all) == math.floor(was) then
				Audio.ui("Cash")
			end
		else
			fill.Size = UDim2.fromScale(math.max(share, 0.02), 1)
		end
		was = all
	end
	for _, name in { "RankJob", "Callsign", "RankNow", "RankShare" } do
		player:GetAttributeChangedSignal(name):Connect(draw)
	end
	draw()
end

return RankStrip
