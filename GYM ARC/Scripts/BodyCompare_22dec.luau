-- 22 Dec 2026 (body-limbs): how the A/B/C/D body comparison picture was built. Test rigs only, never wired to players.
-- 1) Edit: insert 83019283478983 as ServerStorage.Body51A_Import and 102958801103168 as Body51B_Import, run part 1 (row D = our chunky set r51).
-- 2) Edit: run part 2 (rows A and C), then swap ServerStorage.TmpCompareStages in as ReplicatedStorage.BodyStagesR15 for ONE Play; put the real folder back before saving.
-- 3) Play, server: run part 3 (all four rows; row B = catalog body parts by asset id through HumanoidDescription).
-- Row C: also clone the SurfaceAppearance of a stock foot onto its feet, or the pants picture shows through as shoes.

--[=====[ PART 1: row D ]=====]
local J={z={-0.569,0.398,-0.107,0.123,-0.572,-0.021,0.025,0.359,-0.029,0.009,-0.443,-0.012,-0.005,0.341,0.03,0.412,0.346,-0.031,0,0.478,0.024,0,-0.414,-0.058,0.168,0.33,-0.051,0.079,-0.562,-0.013,0.037,0.43,-0.024,0.068,-0.586,-0.034,-0.008,-0.12,0.175},
h={-0.577,0.4,-0.07,0.054,-0.573,-0.004,0.03,0.359,-0.021,0.019,-0.443,-0.01,-0.005,0.341,0.03,0.407,0.346,-0.002,0,0.478,0.046,0,-0.414,-0.025,0.101,0.246,-0.016,0.019,-0.556,0.019,0.03,0.43,-0.032,0.054,-0.586,-0.043,-0.008,-0.12,0.175},
p={-0.531,0.399,-0.054,0.027,-0.573,0.004,0.031,0.359,-0.019,0.021,-0.443,-0.009,-0.005,0.341,0.03,0.407,0.346,-0.008,0,0.478,0.036,0,-0.414,-0.029,0.068,0.185,-0.018,-0.011,-0.551,0.012,0.028,0.43,-0.047,0.05,-0.586,-0.056,-0.008,-0.12,0.175},
y={-0.508,0.399,-0.047,0.004,-0.573,0.007,0.029,0.359,-0.021,0.02,-0.443,-0.012,-0.005,0.341,0.03,0.407,0.346,-0.008,0,0.478,0.033,0,-0.414,-0.028,0.065,0.176,-0.015,-0.01,-0.551,0.012,0.03,0.43,-0.051,0.05,-0.586,-0.06,-0.008,-0.12,0.175}}
for g=1,25 do local l=string.char(96+g) J[l]=J[l] or (g<12 and J.h or g<21 and J.p or J.y) end -- (test build: only stages 8, 16 and 25 are used)
local W={UpperTorso={0.474,0.4776,0.4997,0.5015,0.5033,0.5213,0.5229,0.5246,0.5414,0.543,0.5446,0.5609,0.5624,0.564,0.58,0.5816,0.5831,0.599,0.6005,0.6021,0.618,0.6195,0.621,0.6369,0.6385,0.64},
LowerTorso={0.356,0.3423,0.33,0.3318,0.333,0.3622,0.3644,0.3685,0.3958,0.3979,0.4006,0.4236,0.4261,0.4277,0.4472,0.4483,0.4507,0.4713,0.4715,0.4756,0.4938,0.4962,0.4986,0.5191,0.5216,0.5191},
UpperArm={0.15,0.1692,0.1709,0.1727,0.1883,0.19,0.1917,0.2072,0.2088,0.2105,0.2264,0.2281,0.2298,0.2462,0.248,0.2498,0.2669,0.2688,0.2706,0.2885,0.2905,0.2924,0.3112,0.3132,0.3153,0.335},
LowerArm={0.152,0.1706,0.1723,0.1739,0.189,0.1906,0.1922,0.2071,0.2087,0.2103,0.2254,0.227,0.2287,0.2443,0.246,0.2477,0.2639,0.2656,0.2674,0.2843,0.2862,0.288,0.3057,0.3076,0.3095,0.328},
Hand={0.118,0.1262,0.127,0.1277,0.134,0.1347,0.1353,0.1414,0.142,0.1426,0.1486,0.1492,0.1498,0.1557,0.1564,0.157,0.1629,0.1635,0.1642,0.1702,0.1708,0.1715,0.1775,0.1782,0.1788,0.185},
UpperLeg={0.1976,0.2001,0.1982,0.2217,0.2212,0.2206,0.2395,0.2383,0.2369,0.2529,0.2524,0.2518,0.2675,0.2666,0.2658,0.2805,0.2812,0.2819,0.2981,0.2988,0.2994,0.3154,0.316,0.3165,0.3325,0.333},
LowerLeg={0.166,0.1714,0.1744,0.1934,0.1949,0.1963,0.2099,0.2111,0.2124,0.2245,0.2256,0.2267,0.2381,0.2392,0.2403,0.2512,0.2522,0.2533,0.264,0.265,0.266,0.2765,0.2776,0.2786,0.289,0.29},
Foot={0.168,0.1699,0.171,0.1774,0.1779,0.1784,0.1827,0.1831,0.1834,0.1871,0.1874,0.1878,0.1911,0.1914,0.1917,0.1948,0.195,0.1953,0.1982,0.1985,0.1988,0.2016,0.2018,0.2021,0.2047,0.205},
HX={0.117,0.119,0.1202,0.127,0.1275,0.1281,0.1328,0.1332,0.1336,0.1376,0.138,0.1384,0.1421,0.1424,0.1428,0.1462,0.1466,0.1469,0.1502,0.1505,0.1508,0.154,0.1543,0.1546,0.1577,0.158},
SW={0.752,0.8006,0.8049,0.8092,0.848,0.8521,0.8562,0.894,0.8981,0.9021,0.9403,0.9444,0.9486,0.9876,0.9918,0.9961,1.0364,1.0407,1.0451,1.0869,1.0914,1.096,1.1393,1.1441,1.1488,1.194},LT={.0951,.04495},J={el={.760,.722},wr={.570,.557},hb={.424,.426}}}
local SS,RS=game.ServerStorage,game.ReplicatedStorage
local F=Instance.new("Folder") F.Name="Body51Parts" local c=0 for _,n in {"Body51A_Import","Body51B_Import"} do for _,d in SS[n]:GetDescendants() do local q=d:IsA("MeshPart") and d.Name:match("L%l_%a+") if q then local x=d:Clone() x.Name=q x.Anchored=true x.TextureID="" x.Parent=F c+=1 end end end assert(c==364,c) F.Parent=SS
local BM=SS.ClaudeTools.BodyMassBuilder if not BM.Source:find("W.J or",1,true) then local q,n=BM.Source:gsub("\nlocal TIERS=","\nfor k,q in W.J or {} do C[k]=q end      -- r51: joint heights can come with the tables\nlocal TIERS=",1) assert(n==1,"builder patch") BM.Source=q end
local D=require(BM:Clone())(F,J,SS.BodyStagesR15_M35,"TmpSetD","m51",W)
SS.Body51A_Import:Destroy() SS.Body51B_Import:Destroy() F:Destroy()
return "D built "..#D:GetChildren().." GS25 torso "..tostring(D.GS25.UpperTorso.Size).." arm "..tostring(D.GS25.LeftUpperArm.Size)

--[=====[ PART 2: rows A and C ]=====]
local SS,RS=game.ServerStorage,game.ReplicatedStorage
local PAR={LowerTorso={"HumanoidRootPart","Root"},UpperTorso={"LowerTorso","Waist"},Head={"UpperTorso","Neck"}}
for _,s in {"Right","Left"} do PAR[s.."UpperArm"]={"UpperTorso",s.."Shoulder"} PAR[s.."LowerArm"]={s.."UpperArm",s.."Elbow"} PAR[s.."Hand"]={s.."LowerArm",s.."Wrist"} PAR[s.."UpperLeg"]={"LowerTorso",s.."Hip"} PAR[s.."LowerLeg"]={s.."UpperLeg",s.."Knee"} PAR[s.."Foot"]={s.."LowerLeg",s.."Ankle"} end
local ORDER={"LowerTorso","UpperTorso","Head","RightUpperArm","LeftUpperArm","RightLowerArm","LeftLowerArm","RightHand","LeftHand","RightUpperLeg","LeftUpperLeg","RightLowerLeg","LeftLowerLeg","RightFoot","LeftFoot"}
local function base(n) return (n:gsub("^Right",""):gsub("^Left","")) end
local function seat(r) for _,p in r:GetDescendants() do if p:IsA("BasePart") then p.Anchored=true end end local function go() for _,n in ORDER do local pp=PAR[n] local m=r[n][pp[2]] r[n].CFrame=r[pp[1]].CFrame*m.C0*m.C1:Inverse() end end r.HumanoidRootPart.CFrame=CFrame.new(r.HumanoidRootPart.Position) go() r.HumanoidRootPart.CFrame+=Vector3.new(0,-(r.RightFoot.Position.Y-r.RightFoot.Size.Y/2),0) go() if r:FindFirstChild("Bare") then for _,b in r.Bare:GetChildren() do if r:FindFirstChild(b.Name) then b.CFrame=r[b.Name].CFrame b.Size=r[b.Name].Size end end end end
-- scale each part about itself: joint points move with the part
local function scale(r,K) for _,n in ORDER do local pp=PAR[n] local m=r[n][pp[2]] local a,b=K[base(pp[1])] or Vector3.one,K[base(n)] or Vector3.one m.C0=CFrame.new(m.C0.Position*a) m.C1=CFrame.new(m.C1.Position*b) end for _,n in ORDER do local k=K[base(n)] if k and n~="Head" then r[n].Size*=k end end end
-- arms rest on the torso, thighs meet under the hips
local function close(r,armIn,legIn) for s,g in {Right=1,Left=-1} do local m=r[s.."UpperArm"][s.."Shoulder"] local want=r.UpperTorso.Size.X/2-armIn+r[s.."UpperArm"].Size.X/2 m.C0=CFrame.new(g*want+m.C1.Position.X,m.C0.Position.Y,m.C0.Position.Z) local h=r[s.."UpperLeg"][s.."Hip"] local w2=r[s.."UpperLeg"].Size.X/2-legIn h.C0=CFrame.new(g*w2+h.C1.Position.X,h.C0.Position.Y,h.C0.Position.Z) end end
local V=Vector3.new local T=RS.BodyStagesR15:Clone() T.Name="BodyStagesR15"
local function put(r,i) if T:FindFirstChild("GS"..i) then T["GS"..i]:Destroy() end r.Name="GS"..i r.Parent=T end
local A={ [3]={1.15,1.20,1.03,1.10,1.35,1.25,1.10,1.20,1.12,1.08}, [8]={1.32,1.42,1.08,1.20,1.70,1.50,1.20,1.40,1.28,1.16}, [11]={1.50,1.65,1.14,1.32,2.10,1.80,1.32,1.62,1.45,1.25}}
local out={}
for i,q in A do local r=RS.BodyStagesR15.GS0:Clone() scale(r,{UpperTorso=V(q[1],1,q[2]),LowerTorso=V(q[3],1,q[4]),UpperArm=V(q[5],1,q[5]),LowerArm=V(q[6],1,q[6]),Hand=V(q[7],q[7]^.5,q[7]),UpperLeg=V(q[8],1,q[8]),LowerLeg=V(q[9],1,q[9]),Foot=V(q[10],1,q[10])}) close(r,.10,.03) seat(r) put(r,i) table.insert(out,("A idx %d total arm width %.2f"):format(i,2*(math.abs(r.RightLowerArm.Position.X)+r.RightLowerArm.Size.X/2))) end
local stock=RS.BodyStagesR15.GS0
for i,q in { [15]={8,1.06,1.00,.90,.90}, [19]={16,1.14,1.05,.86,.86}, [22]={25,1.24,1.10,.82,.82}} do local r=SS.BodyStagesR15_M49["GS"..q[1]]:Clone() scale(r,{UpperLeg=V(q[4],1,q[4]),LowerLeg=V(q[5],1,q[5]),LowerTorso=V(.97,1,.88)})
 local H=(r.UpperTorso.CFrame*r.Head.Neck.C0).Position.Y-(r.RightFoot.Position.Y-r.RightFoot.Size.Y/2) local k=H/4.264
 for _,s in {"Right","Left"} do for part,j in {Hand="Wrist",Foot="Ankle"} do local n=s..part local ks=k*(part=="Hand" and q[2] or q[3]) for _,w in {r,r:FindFirstChild("Bare")} do local p=w:FindFirstChild(n) if p then p:ApplyMesh(stock[n]) p.Size=stock[n].Size*V(ks,k,ks) p.TextureID="" for _,sa in p:GetChildren() do if sa:IsA("SurfaceAppearance") then sa:Destroy() end end end end r[n][s..j].C1=CFrame.new(stock[n][s..j].C1.Position*V(ks,k,ks)) end end
 close(r,.12,.04) seat(r) put(r,i) end
for i,g in {[25]=8,[4]=16,[7]=25} do put(SS.TmpSetD["GS"..g]:Clone(),i) end
SS.TmpSetD:Destroy()
T.Parent=SS T.Name="TmpCompareStages"
return table.concat(out," | ").." | set "..#T:GetChildren()

--[=====[ PART 3: the rows in Play ]=====]
local Players=game:GetService("Players") local RS=game.ReplicatedStorage
local B=require(RS.Shared.Config.Body) local C=require(RS.Shared.Config.Muscles)
local function lookOf(gs) local p=C.LookCurve for i=2,#p do local a,b=p[i-1],p[i] if gs<=b[1] then return a[2]+(b[2]-a[2])*(gs-a[1])/(b[1]-a[1]) end end return p[#p][2] end
local skin=Color3.fromHex("#E0A878")
local G={0,8,16,25} local MAP={A={0,3,8,11},C={0,15,19,22},D={0,25,4,7}}
local CAT={[8]={135264631687601,77848011882998,111974306572355,119708620156202,86369998981417},[16]={80708935200794,126958744062550,138928224263888,117030322057421,91241816366267},[25]={96866140315733,76783943415302,125890176259976,93655308751707,114596726565540}}
local F=Instance.new("Folder") F.Name="TmpB" F.Parent=workspace _G.bodies={} local o={}
local function finish(m,row,i,parent) local h=m.Humanoid h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
 for _,x in m:GetChildren() do if x:IsA("Shirt") or x:IsA("Pants") then x:Destroy() end end
 local sh=Instance.new("Shirt") sh.ShirtTemplate=B.SafeClothes.Shirt sh.Parent=m local pa=Instance.new("Pants") pa.PantsTemplate=B.SafeClothes.Pants pa.Parent=m
 for _,p in m:GetDescendants() do if p:IsA("BasePart") then p.CanCollide=false p.Anchored=p.Name=="HumanoidRootPart" end end h.EvaluateStateMachine=false m.Parent=parent
 m:SetAttribute("Row",row) m:SetAttribute("Col",i) table.insert(_G.bodies,m) end
for i,g in G do local inches=60+18*g/25 local h=B.DrawScale(inches/60)
 for row,map in MAP do local d=Instance.new("HumanoidDescription") pcall(B.ApplyTo,d,skin,inches/60,1) d.HeightScale,d.WidthScale,d.DepthScale,d.HeadScale,d.BodyTypeScale,d.ProportionScale=h,h,h,1,0,0 d.Shirt,d.Pants,d.GraphicTShirt=0,0,0
  local m=Players:CreateHumanoidModelFromDescription(d,Enum.HumanoidRigType.R15) m.Name="CMP_"..row..g local parts={} for q in C.List do parts[q]=string.format("%.4f",lookOf(map[i])) end
  m:SetAttribute("MuscleG",table.concat(parts,",")) m:SetAttribute("BodyVersion",1) m:SetAttribute("R8Test",true) finish(m,row,i,workspace.NPCs) end
 local d=Instance.new("HumanoidDescription") pcall(B.ApplyTo,d,skin,1,1) for _,k in {"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"} do d[k.."Color"]=skin end local c=CAT[g] if c then d.Torso,d.LeftArm,d.RightArm,d.LeftLeg,d.RightLeg=c[1],c[2],c[3],c[4],c[5] end
 d.HeightScale,d.WidthScale,d.DepthScale,d.HeadScale,d.BodyTypeScale,d.ProportionScale=1,1,1,1,0,0 d.Shirt,d.Pants,d.GraphicTShirt=0,0,0
 local ok,m=pcall(function() return Players:CreateHumanoidModelFromDescription(d,Enum.HumanoidRigType.R15) end)
 if ok then m.Name="CMP_B"..g finish(m,"B",i,F) m.HumanoidRootPart.CFrame=CFrame.new(0,30,-80) task.wait(1) local e=m:GetExtentsSize().Y m:ScaleTo(5.43*inches/60/e) table.insert(o,("B%d ext %.2f scale %.3f"):format(g,e,5.43*inches/60/e)) else table.insert(o,"B"..g.." ERR "..tostring(m)) end
end
_G.place=function(row,yaw) for _,m in _G.bodies do local i=m:GetAttribute("Col") local on=m:GetAttribute("Row")==row local y=0.1+m.Humanoid.HipHeight+m.HumanoidRootPart.Size.Y/2 m.HumanoidRootPart.CFrame=CFrame.new((2.5-i)*6.6,y,on and -30 or -70-(string.byte(m:GetAttribute("Row"))-64)*6)*CFrame.Angles(0,math.rad(yaw),0) end end
_G.idle=function() for _,m in _G.bodies do local an=m.Humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator",m.Humanoid) local a=Instance.new("Animation") a.AnimationId="rbxassetid://114302219876492" local t=an:LoadAnimation(a) t.Looped=true t:Play(0) end end
_G.place("A",0) _G.idle()
return table.concat(o," | ").." bodies "..#_G.bodies
