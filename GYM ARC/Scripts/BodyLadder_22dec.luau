--[[ BodyLadder_22dec (body-limbs): a row of players at chosen growth stages, in Play, on temp data, clothed. Nothing here is saved.
SERVER first (PART 1), then CLIENT camera (PART 2). Edit STAGES or MIX, then _G.row(yaw) turns them. ]]
--[=====[ PART 1: server ]=====]
local Players=game:GetService("Players") local RS=game.ReplicatedStorage
local B=require(RS.Shared.Config.Body) local C=require(RS.Shared.Config.Muscles)
local function lookOf(gs) local p=C.LookCurve for i=2,#p do local a,b=p[i-1],p[i] if gs<=b[1] then return a[2]+(b[2]-a[2])*(gs-a[1])/(b[1]-a[1]) end end return p[#p][2] end
local skin=Color3.fromHex("#E0A878")
-- one entry per body: a number = every muscle at that stage; a table = {all=stage, Forearms=stage, ...} for uneven players
local STAGES={0,4,8,12,16,20,25}
for _,m in _G.ladder or {} do m:Destroy() end _G.ladder={}
for i,s in STAGES do local t=if type(s)=="table" then s else {all=s} local top=0 for _,v in t do top=math.max(top,v) end
 local inches=60+18*top/25 local h=B.DrawScale(inches/60) local d=Instance.new("HumanoidDescription") pcall(B.ApplyTo,d,skin,inches/60,1)
 d.HeightScale,d.WidthScale,d.DepthScale,d.HeadScale,d.BodyTypeScale,d.ProportionScale=h,h,h,1,0,0 d.Shirt,d.Pants,d.GraphicTShirt=0,0,0
 local m=Players:CreateHumanoidModelFromDescription(d,Enum.HumanoidRigType.R15) m.Name="LAD_"..i local parts={}
 for q,e in C.List do parts[q]=string.format("%.4f",lookOf(t[e.id] or t.all or 0)) end
 m:SetAttribute("MuscleG",table.concat(parts,",")) m:SetAttribute("BodyVersion",1) m:SetAttribute("R8Test",true) m:SetAttribute("Col",i)
 m.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None for _,x in m:GetChildren() do if x:IsA("Shirt") or x:IsA("Pants") then x:Destroy() end end
 local sh=Instance.new("Shirt") sh.ShirtTemplate=B.SafeClothes.Shirt sh.Parent=m local pa=Instance.new("Pants") pa.PantsTemplate=B.SafeClothes.Pants pa.Parent=m
 for _,p in m:GetDescendants() do if p:IsA("BasePart") then p.CanCollide=false p.Anchored=p.Name=="HumanoidRootPart" end end m.Humanoid.EvaluateStateMachine=false m.Parent=workspace.NPCs table.insert(_G.ladder,m) end
_G.row=function(yaw,gap) for _,m in _G.ladder do local i=m:GetAttribute("Col") m.HumanoidRootPart.CFrame=CFrame.new(((#_G.ladder+1)/2-i)*(gap or 5.2),0.1+m.Humanoid.HipHeight+m.HumanoidRootPart.Size.Y/2,-30)*CFrame.Angles(0,math.rad(yaw),0) end end
_G.row(28) for _,m in _G.ladder do local an=m.Humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator",m.Humanoid) local a=Instance.new("Animation") a.AnimationId="rbxassetid://114302219876492" local t=an:LoadAnimation(a) t.Looped=true t:Play(0) end
return "bodies "..#_G.ladder
