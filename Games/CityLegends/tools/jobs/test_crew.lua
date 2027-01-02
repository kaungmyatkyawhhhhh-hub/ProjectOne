-- test_crew.lua: the radio of a department (client/CrewClient) on a phone and the server's gate (server/Crew)
local ok = 0 local function check(c, what) print((c and "ok    " or "FAIL  ") .. what) if not c then bad = bad + 1 end end
local P = R.services.Players local me = P.LocalPlayer
local Crew, Data, Client = require("Crew"), require("CrewData"), require("CrewClient")
local a = Instance.new("Folder")
check(not Crew.may(a, "help", 10), "nobody without a department speaks")
a:SetAttribute("Dept", "fire")
check(Crew.may(a, "help", 10) and not Crew.may(a, "done", 12) and Crew.may(a, "done", 14.1), "one call every four seconds")
check(not Crew.may(a, "give me robux", 30) and not Crew.may(a, 5, 30) and not Crew.may(a, nil, 30), "only the four fixed words")
local there = { me } P.GetPlayers = function() return there end
me:SetAttribute("Dept", "fire") check(not Client.mates(), "alone: no radio")
local b = Instance.new("Folder") b:SetAttribute("Dept", "police") there = { me, b } check(not Client.mates(), "another department is not yours")
b:SetAttribute("Dept", "fire") check(Client.mates(), "a colleague: the radio is there")
for _, id in ipairs(Data.Talk) do local w = require("Strings").get("crew." .. id) check(w ~= "crew." .. id and #w > 0, "the word for " .. id .. ": " .. w) end
