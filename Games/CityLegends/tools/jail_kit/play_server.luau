-- play_server (26 Dec 2026): the server's half of play_test.luau; Script _ServerTmp in ServerScriptService while testing
local S = game:GetService("ServerScriptService"):WaitForChild("Server")
local Players = game:GetService("Players")
local Police, PlayerData = require(S:WaitForChild("Police")), require(S:FindFirstChild("PlayerData", true))
local T = {}
local function me() return Players:GetPlayers()[1] end
local function root(p) return p.Character and p.Character:FindFirstChild("HumanoidRootPart") end
function T.wanted(n) Police.setWanted(me(), n, "test") return me():GetAttribute("Wanted") end
function T.catch()
	local p = me()
	local r = root(p)
	if not r then return "not on foot" end
	Police.setWanted(p, 2, "test")
	workspace:SetAttribute("TestCop", r.Position)
	local t = os.clock()
	while not p:GetAttribute("Lockup") and os.clock() - t < 12 do task.wait(0.1) end
	workspace:SetAttribute("TestCop", nil)
	return "Lockup " .. tostring(p:GetAttribute("Lockup")) .. " after " .. math.floor(os.clock() - t) .. " s"
end
function T.cash(n) PlayerData.get(me()).Cash = n return n end
function T.state()
	local p = me()
	local r = root(p)
	local o = {}
	for k, v in p:GetAttributes() do if type(v) ~= "table" then table.insert(o, k .. "=" .. tostring(v)) end end
	table.sort(o)
	return (r and "on foot " .. tostring(r.Position) or "in the car") .. " | " .. table.concat(o, " ")
end
local f = Instance.new("BindableFunction")
f.Name = "_JS"
f.OnInvoke = function(w, ...) local ok, r = pcall(T[w], ...) return tostring(r) end
f.Parent = game:GetService("ServerStorage")
