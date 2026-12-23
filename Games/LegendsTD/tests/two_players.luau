-- Two real players in one match, played by a robot. Run in Edit with execute_luau, SAVE THE PLACE FIRST: it opens three more Studio windows (about 3 GB) for a minute.
-- The report is in _G.two when it is over (wait for _G.two ~= "running"). AFTERWARDS take ServerScriptService.ZZ_Two and StarterPlayerScripts.ZZ_TwoC out again.
local a=Instance.new("Script") a.Name="ZZ_Two" a.Source=[==[
local T=game:GetService("StudioTestService")
if T:GetTestArgs()~="two" then return end
local Players,RS=game:GetService("Players"),game:GetService("ReplicatedStorage")
local L=RS:WaitForChild("LTD") local S,Act=L.State,L.Act
local ask=Instance.new("RemoteFunction") ask.Name="ZZ_Ask" ask.Parent=RS
local log={} local function say(s) table.insert(log,s) print("[two] "..s) end
local ended=false local function finish() if not ended then ended=true T:EndTest(table.concat(log,"\n")) end end
task.delay(170,function() say("TIME OUT") finish() end)
game:GetService("LogService").MessageOut:Connect(function(m,t) if t==Enum.MessageType.MessageError then say("SERVER ERROR "..m:sub(1,300)) end end)
local function call(p,...) local r=nil local got=false local n=table.pack(...) task.spawn(function() local ok,x=pcall(ask.InvokeClient,ask,p,table.unpack(n,1,n.n)) r=if ok then x else "call failed "..tostring(x) got=true end) local t=os.clock() while not got and os.clock()-t<8 do task.wait(.1) end return tostring(r) end
local function till(f,n) local t=os.clock() while not f() and os.clock()-t<n do task.wait(.2) end return f() end
local function line(k) local r={} for _,p in Players:GetPlayers() do table.insert(r,p.Name.."="..tostring(p:GetAttribute(k))) end return k.." "..table.concat(r," ") end
local function units() local r={} for _,u in S.Units:GetChildren() do table.insert(r,`#{u.Name} {u:GetAttribute("kind")} owner {u:GetAttribute("owner")} level {u:GetAttribute("level")}`) end return "units: "..table.concat(r,"; ") end
local ok,err=pcall(function()
 till(function() local n=0 for _,p in Players:GetPlayers() do if p:GetAttribute("Gold") and p.Character then n+=1 end end return n==2 end,60)
 task.wait(4)
 local P=Players:GetPlayers() table.sort(P,function(x,y) return x.UserId>y.UserId end) local A,B=P[1],P[2]
 say("players "..#P.." "..line("Gold")) say("A lobby: "..call(A,"text")) say("B lobby: "..call(B,"text"))
 local C=require(L.Config:Clone()) local g=C.Lobby.Gates.Plains
 A.Character:PivotTo(CFrame.new(g+Vector3.new(-1.5,3,0))) B.Character:PivotTo(CFrame.new(g+Vector3.new(1.5,3,0))) task.wait(1.5)
 say(line("Gate")) say("A on pad: "..call(A,"text"))
 call(A,"act","Start") say("vote? "..tostring(till(function() return S:GetAttribute("Phase")=="Vote" or S:GetAttribute("Phase")=="Count" end,25)).." phase "..tostring(S:GetAttribute("Phase")).." map "..tostring(S:GetAttribute("Map")).." options "..tostring(S:GetAttribute("Options")))
 task.wait(3) say("A vote: "..call(A,"text"))
 call(A,"act","Vote","Silbon") task.wait(1.2) say("after one vote phase "..tostring(S:GetAttribute("Phase"))) say("B vote: "..call(B,"text")) call(B,"act","Vote","Silbon")
 till(function() return S:GetAttribute("Phase")=="Count" end,25) task.wait(2) say("phase "..tostring(S:GetAttribute("Phase")))
 call(A,"act","Place",Vector3.new(-16,0,-8)*.45,"Llanero") task.wait(.5) call(B,"act","Place",Vector3.new(8,0,6)*.45,"Llanero") task.wait(.7) say(units())
 say("A count: "..call(A,"text")) say("B count: "..call(B,"text"))
 local mine for _,u in S.Units:GetChildren() do if u:GetAttribute("owner")==A.UserId then mine=tonumber(u.Name) or u:GetAttribute("id") end end
 call(B,"act","Sell",mine) task.wait(.5) say("B tried to sell A's: "..units())
 workspace:SetAttribute("LTD_Speed",4) say("wave 2 "..tostring(till(function() return (S:GetAttribute("Wave") or 0)>=2 end,40))) workspace:SetAttribute("LTD_Speed",1) task.wait(1)
 say("A wave 2: "..call(A,"text")) say("B wave 2: "..call(B,"text")) say("A errors: "..call(A,"errors")) say("B errors: "..call(B,"errors"))
 task.spawn(call,B,"leave") say("B gone "..tostring(till(function() return #Players:GetPlayers()==1 end,15))) task.wait(1) say(units().." phase "..tostring(S:GetAttribute("Phase"))) say("A alone: "..call(A,"text"))
 workspace:SetAttribute("LTD_Speed",7) say("result "..tostring(till(function() return S:GetAttribute("Phase")=="Result" end,60)).." "..tostring(S:GetAttribute("Result")).." wave "..tostring(S:GetAttribute("Wave"))) workspace:SetAttribute("LTD_Speed",1) task.wait(4)
 say("A result: "..call(A,"text")) say(line("Gold")) say("A errors: "..call(A,"errors"))
end) if not ok then say("ROBOT ERROR "..tostring(err)) end finish()
]==]
local b=Instance.new("LocalScript") b.Name="ZZ_TwoC" b.Source=[==[
local RS=game:GetService("ReplicatedStorage") local ask=RS:WaitForChild("ZZ_Ask",25) if not ask then return end
local bad={} game:GetService("LogService").MessageOut:Connect(function(m,t) if t==Enum.MessageType.MessageError then table.insert(bad,m:sub(1,240)) end end)
local pg=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local function seen(o) while o and not o:IsA("LayerCollector") do if o:IsA("GuiObject") and not o.Visible then return false end o=o.Parent end return o~=nil and (not o:IsA("ScreenGui") or o.Enabled) end
ask.OnClientInvoke=function(what,...)
 if what=="text" then local r={} for _,d in pg:GetDescendants() do if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text~="" and d.TextTransparency<.6 and seen(d) then table.insert(r,d.Text) end end return table.concat(r," | "):sub(1,900)
 elseif what=="act" then RS.LTD.Act:FireServer(...) return "ok"
 elseif what=="errors" then return #bad.." "..table.concat(bad," || "):sub(1,900)
 elseif what=="leave" then task.delay(.3,function() game:GetService("StudioTestService"):LeaveTest() end) return "bye" end end
]==]
assert(loadstring(a.Source)) assert(loadstring(b.Source)) a.Parent=game.ServerScriptService b.Parent=game:GetService("StarterPlayer").StarterPlayerScripts
_G.two="running" task.spawn(function() local ok,e=pcall(function() return game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2,"two") end) _G.two=tostring(ok).."\n"..tostring(e) end)
task.wait(2) return "ok"