-- FirstNed (ServerScriptService.Server.FirstNed): the race against Noodle Ned in the new first minute, counted on the server.
--   FirstNed.Start(player) -> true: from now on Goal accepted reps on the machine the player is on win. Call it right BEFORE the
--      client's FirstRace.Start. false: not on a machine, not grown yet, not in the new start, or Ned is beaten already.
--      Calling it again starts at 0.
--   FirstNed.Stop(player): away without a winner. Getting off ends it too: the next rep (same machine or another) stops it.
--   FirstNed.Won:Connect(function(player, coins) end): Ned is beaten for the first time, in the race or with F. The coins are in
--      the save already.
--   Player attribute NedReps: the server's count, 0 to 7; nil = no race.
--   The client hears Remotes.BossBanner "NedRace", { coins = what was really paid, total = all coins now }.
-- The client never says that it won: it can only lift, and MachineService decides what a rep is.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerData = require(script.Parent.PlayerData)
local GameEvents = require(script.Parent.GameEvents)
local FirstMinute = require(ReplicatedStorage.Shared.Config.FirstMinute)

local FirstNed = { Goal = FirstMinute.NedReps }
local won = Instance.new("BindableEvent")
FirstNed.Won = won.Event
FirstNed.Beat = nil :: ((any) -> ())? -- (BossGateServer sets it: pays, marks the win, then calls Beaten)
local races = {} -- [player] = { session, reps }

local function sessionOf(player) return require(script.Parent.MachineService).SessionOf(player) end -- (a new one every time they get on)

function FirstNed.Stop(player)
	races[player] = nil
	player:SetAttribute("NedReps", nil)
end

function FirstNed.Start(player): boolean
	FirstNed.Stop(player)
	local data = PlayerData.Get(player)
	local session = sessionOf(player)
	if not session or not FirstNed.Beat or not FirstMinute.NedNext(data) then return false end
	races[player] = { session = session, reps = 0 }
	player:SetAttribute("NedReps", 0)
	return true
end

GameEvents.On("Rep", function(player)
	local race = races[player]
	if not race then return end
	if sessionOf(player) ~= race.session or not FirstMinute.NedNext(PlayerData.Get(player)) then FirstNed.Stop(player) return end
	race.reps += 1
	if race.reps < FirstNed.Goal then player:SetAttribute("NedReps", race.reps) else FirstNed.Beat(player) end
end)
-- (BossGateServer) the first win, race or F
function FirstNed.Beaten(player, coins: number)
	FirstNed.Stop(player)
	won:Fire(player, coins)
end
Players.PlayerRemoving:Connect(function(player) races[player] = nil end)

return FirstNed
