-- runs the real DressedFirst.luau with a tiny stand-in: a body leaves (streams out) after 0.3 s, comes back at 2 s, clothes at LATE s
local fs,process,luau,task=require("@lune/fs"),require("@lune/process"),require("@lune/luau"),require("@lune/task")
local src=fs.readFile(process.args[1]) local leaves=process.args[2]=="leaves"
local function sig() local s={f={}} function s:Connect(f) table.insert(self.f,f) end function s:Wait() task.wait(0.02) end return s end
local Shirt={ClassName="Shirt",Name="GymShirt",ShirtTemplate="x"} function Shirt:IsA(n) return n=="Shirt" end
local Pants={Name="GymPants"} function Pants:IsA(n) return n=="Pants" end
local part={Name="UpperTorso",Transparency=0,Color="skin"} function part:IsA(n) return n=="BasePart" end function part:GetAttribute() return nil end
local c={Parent={},kids={UpperTorso=part},ChildRemoved=sig()}
function c:FindFirstChild(n) return self.kids[n] end function c:GetDescendants() return {part} end
local services={ContentProvider={GetAssetFetchStatus=function() return "ok" end},RunService={PreRender=sig()},ReplicatedStorage={GetAttribute=function() return true end}}
local cfg={Body={SafeClothes={ShirtName="GymShirt",PantsName="GymPants"}}} local dark={Has=function() return true end,Shown=function() return true end,Cloth="dark"}
local function node(v) return {v=v,WaitForChild=function(_,n) return n=="Config" and {WaitForChild=function() return {v=cfg.Body} end} or {v=dark} end} end
local env={game={GetService=function(_,n) return services[n] end},script={Parent=node(),GetAttribute=function() return nil end},require=function(x) return x.v end,Enum={AssetFetchStatus={Success="ok"}},task=task,os=os,setmetatable=setmetatable,pcall=pcall,ipairs=ipairs,pairs=pairs,table=table,warn=warn,tostring=tostring}
local M=luau.load(luau.compile(src),{debugName="DressedFirst",environment=env})()
M.Watch(c) task.wait(0.3) print("0.3 s  transparency",part.Transparency)
if leaves then c.Parent=nil end task.wait(0.3) c.kids.GymShirt=Shirt c.kids.GymPants=Pants task.wait(1.4)
if leaves then c.Parent={} M.Watch(c) end task.wait(3) print("5 s, dressed, "..(if leaves then "left and came back" else "stayed")..": transparency",part.Transparency, if part.Transparency==0 then "VISIBLE" else "INVISIBLE")
