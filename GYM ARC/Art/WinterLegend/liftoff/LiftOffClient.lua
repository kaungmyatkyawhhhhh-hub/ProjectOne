-- DROPPED 10 Dec (founder/owner: Blizzard stays as it is). Not applied; kept for the record.
-- LiftOffClient (10 Dec, SERVER LIFT-OFF; study "GYM ARC/2026-12-10 Boredom + 1k CCU study" fix #1). BlizzardService runs it;
-- BlizzardClient keeps the countdown chip (now LIFT-OFF, always on). This script:
--  * TOP 3 board while it's on (and 8 s after): a kit hud_box under the chip, 3 rows "1  Rong  42" + YOUR line "You #5 · 18".
--  * the CROWN: a kit crown image over the head of whoever has LiftOffCrownUntil in the future (+ a soft gold Highlight glow).
--  * the result toast (PlayerEvent "LiftOffResult"): "YOU WON THE LIFT-OFF!" / "#2 IN THE LIFT-OFF!" / "LIFT-OFF DONE" +
--    the free rolls. One sound (the toast's QuestClaim), nothing else stacked.
-- Kit only: Theme.Panel hud_box, Kit.Text, Kit.IconTile; no drawn pills.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Advent = require(Shared.Config.Advent)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local UIBus = require(Shared.UI.UIBus)
local Notify = require(Shared.UI.Notify)
local New = Theme.New

local GOLD = Color3.fromHex("#F2B51F")
local ICE = Color3.fromHex("#7FD4FF")
local CROWN_IMAGE = "rbxassetid://102485338284122" -- (the kit crown, XmasPassClient)
local MEDAL = { GOLD, Color3.fromHex("#D9E2EC"), Color3.fromHex("#E39A5B") }

while not Advent.Active(player) do task.wait(5) end

local function now() return Workspace:GetServerTimeNow() end

-- TOP 3 board
local gui = Theme.ScreenGui({ Name = "LiftOff", DisplayOrder = 12, Parent = playerGui })
local board = Theme.Panel({ Name = "Board", Piece = "hud_box", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 10),
	Size = UDim2.fromOffset(200, 132), Visible = false, Active = false, Parent = gui })
Kit.UnderTopbar(board, 84) -- (below the Blizzard chip's lane, at the right: never over JOIN GROUP in the centre)
Kit.Text({ Name = "Head", Text = "TOP LIFTERS", Font = "Display", TextSize = 16, TextColor3 = GOLD,
	Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 20), TextXAlignment = Enum.TextXAlignment.Left, Parent = board })
local rows = {}
for i = 1, 3 do
	local y = 28 + (i - 1) * 24
	local place = Kit.Text({ Name = "Place" .. i, Text = tostring(i), Font = "Number", TextSize = 18, TextColor3 = MEDAL[i],
		Position = UDim2.fromOffset(12, y), Size = UDim2.fromOffset(20, 22), Parent = board })
	local name = Kit.Text({ Name = "Name" .. i, Text = "", Font = "Title", TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(36, y), Size = UDim2.new(1, -96, 0, 22), Parent = board })
	local reps = Kit.Text({ Name = "Reps" .. i, Text = "", Font = "Number", TextSize = 16, TextColor3 = GOLD, AnchorPoint = Vector2.new(1, 0),
		TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -12, 0, y), Size = UDim2.fromOffset(50, 22), Parent = board })
	rows[i] = { place = place, name = name, reps = reps }
end
local mine = Kit.Text({ Name = "You", Text = "", Font = "Title", TextSize = 14, TextColor3 = ICE, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(12, 104), Size = UDim2.new(1, -24, 0, 20), Parent = board })

local function readTop(): { any }
	local raw = ReplicatedStorage:GetAttribute("LiftOffTop")
	if type(raw) ~= "string" then return nil end
	local ok, t = pcall(HttpService.JSONDecode, HttpService, raw)
	return if ok and type(t) == "table" then t else nil
end

-- the CROWN over #1's head (a BillboardGui per character, made and removed as LiftOffCrownUntil comes and goes)
local crowns = {} -- [Player] = { bill, glow }
local function crownOf(p: Player, on: boolean)
	local have = crowns[p]
	local head = p.Character and p.Character:FindFirstChild("Head")
	if on and head and (not have or have.bill.Adornee ~= head) then
		if have then have.bill:Destroy() have.glow:Destroy() end
		local bill = New("BillboardGui", { Name = "LiftOffCrown", Adornee = head, Size = UDim2.fromOffset(46, 46), StudsOffset = Vector3.new(0, 2.6, 0),
			AlwaysOnTop = false, MaxDistance = 120, LightInfluence = 0, Parent = gui })
		New("ImageLabel", { Image = CROWN_IMAGE, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Fit, Parent = bill })
		local glow = New("Highlight", { Name = "LiftOffGlow", Adornee = p.Character, FillColor = GOLD, FillTransparency = 0.82, OutlineColor = GOLD,
			OutlineTransparency = 0.35, DepthMode = Enum.HighlightDepthMode.Occluded, Parent = gui })
		crowns[p] = { bill = bill, glow = glow }
	elseif not on and have then
		have.bill:Destroy() have.glow:Destroy()
		crowns[p] = nil
	end
end
Players.PlayerRemoving:Connect(function(p) crownOf(p, false) end)

local nextCrownCheck = 0
RunService.Heartbeat:Connect(function()
	local t = os.clock()
	if t >= nextCrownCheck then
		nextCrownCheck = t + 0.5
		for _, p in ipairs(Players:GetPlayers()) do
			local untilT = p:GetAttribute("LiftOffCrownUntil")
			crownOf(p, type(untilT) == "number" and now() < untilT)
		end
	end
	local top = readTop()
	local quiet = (UIBus.InQuietStart and UIBus.InQuietStart()) or player:GetAttribute("WindowOpen") == true or UIBus.MomentOn()
	local show = top ~= nil and not quiet
	if board.Visible ~= show then board.Visible = show end
	if not show then return end
	for i = 1, 3 do
		local e = top[i]
		rows[i].name.Text = if e then tostring(e.n) else "—"
		rows[i].reps.Text = if e then tostring(e.r) else ""
		rows[i].name.TextColor3 = if e and e.u == player.UserId then ICE else Color3.new(1, 1, 1)
	end
	local rank, reps = player:GetAttribute("LiftOffRank"), player:GetAttribute("LiftOffReps")
	mine.Text = if type(rank) == "number" then "You: #" .. rank .. " · " .. tostring(reps or 0) .. " reps" else "Lift to get on the board!"
end)

-- the result: one toast, one sound
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
Remotes:WaitForChild("PlayerEvent").OnClientEvent:Connect(function(kind, info)
	if kind ~= "LiftOffResult" or type(info) ~= "table" then return end
	local rolls = tonumber(info.rolls) or 0
	local rollText = if rolls == 1 then "+1 FREE trainer roll" elseif rolls > 1 then "+" .. rolls .. " FREE trainer rolls" else "Lift 10+ reps next time for a FREE roll"
	if info.rank == 1 and rolls > 0 then
		Notify.Reward("YOU WON THE LIFT-OFF!", rollText .. " · Crown + 2x EXP for 10 min", "trophy", GOLD, "QuestClaim", "liftoff")
	elseif rolls > 0 and info.rank <= 3 then
		Notify.Reward("#" .. info.rank .. " IN THE LIFT-OFF!", rollText, "trophy", GOLD, "QuestClaim", "liftoff")
	else
		Notify.Reward("LIFT-OFF DONE", rollText, "trophy", ICE, if rolls > 0 then "QuestClaim" else nil, "liftoff")
	end
end)
