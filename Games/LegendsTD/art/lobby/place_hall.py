# Writes the Luau that stands the hall up in Studio from layout.json (models: LTD.Models.Hall).   python place_hall.py > hall.luau
import json,os
L=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"layout.json")))["pieces"]
rows=",".join('{"%s",%g,%g,%g,%g}'%(p["piece"],p["x"],p["y"],p["z"],p["turn"]) for p in L)
print("--LTDHALL2 stands the hall up in LTD.Maps.Lobby (made by art/lobby/place_hall.py)\nlocal L={"+rows+"}")
print(r'''local LTD=game.ReplicatedStorage.LTD local K,rgb,EM=LTD.Models.Hall,Color3.fromRGB,Enum.Material
local old=LTD.Maps:FindFirstChild("Lobby") local M=Instance.new("Model") M.Name="Lobby" M:SetAttribute("Map","Lobby")
local function light(p,kind,b,r,c,s) local l=Instance.new(kind) l.Brightness,l.Range,l.Color,l.Shadows=b,r,c,s or false l.Parent=p return l end
local function block(name,cf,size,shape) local p=Instance.new("Part") p.Name,p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.Transparency,p.CastShadow="Block_"..name,true,true,false,true,1,false p.Shape=shape or Enum.PartType.Block p.Size,p.CFrame=size,cf p.Parent=M return p end
local UP=CFrame.Angles(0,0,math.pi/2) local WARM=rgb(255,190,110)
for _,q in L do local n=q[1] local at=CFrame.new(q[2],q[3],q[4])*CFrame.Angles(0,math.rad(q[5]),0) local plains=q[2]<0
 local p=K[n]:Clone() p.CFrame=at*CFrame.Angles(0,math.pi,0)*p.CFrame p.PivotOffset=CFrame.new() p.CastShadow=not (n:find("Glow") or n:find("Sky") or n:find("Pad") or n=="Floor" or n:find("Banner"))
 if n:find("Glow") then p.Material=EM.Neon p.Color=if n=="Roof_Glow" then rgb(190,214,236) elseif n=="Pad_Glow" and not plains then rgb(110,205,255) elseif n=="Pad_Glow" then rgb(255,196,70) else rgb(255,196,110) end
 if n=="Lantern_Glow" then light(p,"PointLight",.7,15,WARM) elseif n=="Pad_Glow" then light(p,"PointLight",.8,12,p.Color) end
 if n:find("^Sky_") then local a=Instance.new("Part") a.Name,a.Anchored,a.CanCollide,a.CanQuery,a.CanTouch,a.Transparency,a.Size="Light",true,false,false,false,1,Vector3.one a.CFrame=at*CFrame.new(0,9,-3) a.Parent=M light(a,"PointLight",.55,22,if plains then rgb(255,196,120) else rgb(170,214,255)) end
 if n=="Wall" or n=="WallGate" then p.CanCollide,p.CanQuery=n=="Wall",true block("Wall",at*CFrame.new(0,23,-1.6),Vector3.new(27,46,3)) end
 if n=="Column" then block("Column",at*CFrame.new(0,14,1),Vector3.new(6,28,6)) end
 if n=="Floor" then block("Floor",at*CFrame.new(0,-1,0),Vector3.new(100,2,100)) end
 if n=="Dais" then for _,c in {{16,.55},{13.4,1.1}} do block("Dais",at*CFrame.new(0,c[2]/2,0)*UP,Vector3.new(c[2],c[1]*2,c[1]*2),Enum.PartType.Cylinder) end end
 if n=="Podium" then block("Podium",at*CFrame.new(0,.5,0)*UP,Vector3.new(1,11.6,11.6),Enum.PartType.Cylinder) end
 if n=="Hard_Gate" then for i=0,4 do local d=3.2+1.5*(4-i) block("Step",at*CFrame.new(0,.3+.6*i,(d-2.9)/2),Vector3.new(17.6+1.5*(4-i),.6,d+2.9)) end block("Doors",at*CFrame.new(0,12,.4),Vector3.new(19,20,3.4)) for s=-1,1,2 do block("Rail",at*CFrame.new(s*10.4,3,6.6)*CFrame.Angles(0,s*math.rad(17.7),0),Vector3.new(1.4,7,8)) end end
 if n=="Plains_Gate" or n=="Snow_Gate" then for s=-1,1,2 do block("Post",at*CFrame.new(s*8.6,8,0),Vector3.new(5,16,4)) end end
 if n=="Stage" then local C=at*CFrame.new(0,0,25) for k=-2,2 do local a=math.rad(k*11.6) block("Stage",CFrame.lookAt((at*CFrame.new(math.sin(a)*23.6,.9,25-math.cos(a)*23.6)).Position,C.Position+Vector3.yAxis*.9),Vector3.new(5.1,1.8,6)) end end
 if n=="Ball" then p.Anchored,p.CanCollide,p.CanQuery=false,true,true p.CustomPhysicalProperties=PhysicalProperties.new(.12,.4,.75) p.CFrame+=Vector3.yAxis*.3 end
 if (n:find("Gate$") and n~="WallGate") or n:find("^Word") or n:find("^Sky") or n:find("Doors") or n:find("Snow_") or n=="Ball" or n=="Podium" or n=="Stage" then p.RenderFidelity=Enum.RenderFidelity.Precise end
 if n=="Stage" then local a=Instance.new("Part") a.Name,a.Anchored,a.CanCollide,a.CanQuery,a.CanTouch,a.Transparency,a.Size="StageLight",true,false,false,false,1,Vector3.one a.CFrame=at*CFrame.new(0,9,12) a.Parent=M light(a,"PointLight",.9,24,rgb(255,226,190)) end
 p.Parent=M end
if old then old:Destroy() end M.Parent=LTD.Maps
return #M:GetChildren().." pieces, floor "..tostring(M.Floor.Position).." gate "..tostring(M.Hard_Gate.Position).." stage "..tostring(M.Stage.Position)''')
