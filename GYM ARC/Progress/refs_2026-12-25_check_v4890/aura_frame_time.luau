-- run on the Client in Play (A06, quality Level01, old auras 25 Dec); then read the player attribute AudFr
workspace:SetAttribute("TestOpenWindow","x") task.wait(.3) workspace:SetAttribute("TestOpenWindow","") for _,d in game.Players.LocalPlayer.PlayerGui:GetDescendants() do if d:IsA("SurfaceGui") and d.Name=="MenuPlate" then d.AlwaysOnTop=true end end local m=Instance.new("LocalScript") m.Name="AudFr" m.Source=[[
local P=game.Players.LocalPlayer local RS=game:GetService("RunService") local St=game:GetService("Stats")
local A=require(game.ReplicatedStorage.Shared.VFX.AuraVFX)
pcall(function() require(game.ReplicatedStorage.Shared.VFX.AuraPrestige) end)
local function meas(tag) local n,g,c,d,tr,fr=0,0,0,0,0,{} local t=os.clock() while os.clock()-t<8 do local dt=RS.RenderStepped:Wait() n+=1 fr[n]=dt*1000 g+=St.RenderGPUFrameTime c+=St.RenderCPUFrameTime d+=St.SceneDrawcallCount tr+=St.SceneTriangleCount end table.sort(fr) return string.format("%s: frame avg %.1f ms p95 %.1f | gpu %.2f cpu %.2f | draws %d tris %d n %d",tag,8000/n,fr[math.floor(n*.95)],g/n,c/n,d/n,tr/n,n) end
local out={} local function put(s) out[#out+1]=s P:SetAttribute("AudFr",table.concat(out,"\n")) end
P.CameraMode=Enum.CameraMode.Classic
local ch=P.Character local hrp=ch.HumanoidRootPart local cam=workspace.CurrentCamera
local base=hrp.CFrame ch.Archivable=true
local names={"golden","storm","forged","gemstone","elemental","living_legend"} local cl={}
for i,n in names do local k=ch:Clone() for _,s in k:GetDescendants() do if s:IsA("LuaSourceContainer") or s:IsA("BillboardGui") then s:Destroy() end end k.Name="AudClone"..i k.HumanoidRootPart.Anchored=true k:PivotTo(base*CFrame.new((i-3.5)*5,0,-14)*CFrame.Angles(0,math.pi,0)) k.Parent=workspace cl[i]=k end
RS:BindToRenderStep("AudCam",Enum.RenderPriority.Last.Value,function() cam.CFrame=CFrame.lookAt((base*CFrame.new(0,3,4)).Position,(base*CFrame.new(0,0,-14)).Position) end)
task.wait(6) put(meas("6 bodies, no aura"))
local hs={} for i,n in names do local ok,h=pcall(A.Build,cl[i],n,{others=true}) if ok and h then hs[i]=h pcall(h.SetPower,h,1) pcall(h.SetLOD,h,0) else put("no "..n.." "..tostring(h)) end end
task.wait(5) put(meas("6 auras, power 1"))
P:SetAttribute("AudReady",true) task.wait(25) RS:UnbindFromRenderStep("AudCam") for i,h in hs do pcall(h.Destroy,h) cl[i]:Destroy() end for _,k in cl do k:Destroy() end put("done")
]] m.Parent=game.Players.LocalPlayer.PlayerScripts return 1
