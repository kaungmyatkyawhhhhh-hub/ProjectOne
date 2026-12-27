-- Runs the real src/client/RoadWear.lua outside Studio (27 Dec 2026): small stand-ins for Roblox's types, the real lanes, a
-- flat-sided road under them. Called by look.py, which writes mod.lua (converted) and lanes.lua into build/road_wear/.
--   lua offline.lua <build dir> count                      marks per 100 m over the whole town
--   lua offline.lua <build dir> drive normal|low <n>       240 s along the n-th longest lane: Beams, writes, rays, jumps
--   lua offline.lua <build dir> dump normal|low <lane> <point> <chase|photo>   what lies round one camera, for the picture
local dir = arg[1]
local V = {}
local function vec(x,y,z) return setmetatable({X=x,Y=y,Z=z},V) end
V.__index = function(v,k)
  if k=='Magnitude' then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) end
  if k=='Unit' then local m=math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) return vec(v.X/m,v.Y/m,v.Z/m) end
  return V[k]
end
function V.Dot(a,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end
function V.Cross(a,b) return vec(a.Y*b.Z-a.Z*b.Y,a.Z*b.X-a.X*b.Z,a.X*b.Y-a.Y*b.X) end
V.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
V.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
V.__unm=function(a) return vec(-a.X,-a.Y,-a.Z) end
V.__mul=function(a,b) if type(a)=='number' then a,b=b,a end if type(b)=='number' then return vec(a.X*b,a.Y*b,a.Z*b) end return vec(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end
V.__div=function(a,b) return vec(a.X/b,a.Y/b,a.Z/b) end
V.__eq=function(a,b) return a.X==b.X and a.Y==b.Y and a.Z==b.Z end
Vector3={new=function(x,y,z) return vec(x or 0,y or 0,z or 0) end,zero=vec(0,0,0),xAxis=vec(1,0,0),yAxis=vec(0,1,0),zAxis=vec(0,0,1)}
__iter=pairs
VKEY=function(v) return string.format('%.3f,%.3f,%.3f',v.X,v.Y,v.Z) end
CFrame={fromMatrix=function(p,x,y,z) return {Position=p,XVector=x,YVector=y,ZVector=z} end,
 fromAxisAngle=function(ax,t) return {VectorToWorldSpace=function(_,v) local c,s=math.cos(t),math.sin(t) return vec(v.X*c+v.Z*s,v.Y,-v.X*s+v.Z*c) end} end}
math.clamp=function(x,a,b) return math.max(a,math.min(b,x)) end
table.clear=function(t) for k in pairs(t) do t[k]=nil end end
bit32={bxor=function(a,b) return (math.tointeger(a)~math.tointeger(b))&0xffffffff end}
Enum=setmetatable({},{__index=function(_,k) return setmetatable({},{__index=function(_,j) return k..'.'..j end}) end})
NumberSequenceKeypoint={new=function(t,v) assert(v>=0 and v<=1,'transparency '..v) return {Time=t,Value=v} end}
WRITES,SEQS=0,0
NumberSequence={new=function(a,b) SEQS=SEQS+1 if type(a)=='table' then assert(a[1].Time==0 and a[#a].Time==1) return a end
 b=b or a assert(a>=0 and a<=1 and b>=0 and b<=1) return {NumberSequenceKeypoint.new(0,a),NumberSequenceKeypoint.new(1,b)} end}
MADE=0
local function inst(c) MADE=MADE+1 local raw={ClassName=c,kids={}} return setmetatable({},{__index=function(_,k) if k=='FindFirstChild' then return function(_,n) return raw.kids[n] end end if k=='GetAttribute' then return function(_,n) return raw['@'..n] end end return raw[k] end,__newindex=function(_,k,v) WRITES=WRITES+1 raw[k]=v end}) end
BEAMS={}
Instance={new=function(c) local i=inst(c) if c=='Beam' then table.insert(BEAMS,i) end return i end}
RaycastParams={new=function() return {} end}
-- the road: the lane pieces, 5.4 studs to each side; else pavement
local lanes=dofile(dir..'/lanes.lua')
local grid={}
local G=32
for li,l in ipairs(lanes) do local p=l.pts for k=1,#p//3-1 do
  local x0,y0,z0,x1,y1,z1=p[3*k-2],p[3*k-1],p[3*k],p[3*k+1],p[3*k+2],p[3*k+3]
  local s={x0,y0,z0,x1-x0,y1-y0,z1-z0}
  for gx=math.floor((math.min(x0,x1)-7)/G),math.floor((math.max(x0,x1)+7)/G) do for gz=math.floor((math.min(z0,z1)-7)/G),math.floor((math.max(z0,z1)+7)/G) do
    local key=gx*100000+gz local t=grid[key] if not t then t={} grid[key]=t end t[#t+1]=s end end
end end
RAYS=0
local roadbox={GetAttribute=function() return 'R' end}
local pave={GetAttribute=function() return 'P' end}
local ws={Terrain=inst('Terrain')}
local names={}
function ws.FindFirstChild(_,n) return names[n] end
function ws.GetAttribute(_,n) return ws['@'..n] end
function ws.Raycast(_,from,d)
  RAYS=RAYS+1
  local best,by=1e9,nil
  for _,s in ipairs(grid[math.floor(from.X/G)*100000+math.floor(from.Z/G)] or {}) do
    local L=s[4]*s[4]+s[6]*s[6]
    if L>0 then local t=math.clamp(((from.X-s[1])*s[4]+(from.Z-s[3])*s[6])/L,0,1)
    local y=s[2]+s[5]*t local dx,dz=from.X-s[1]-s[4]*t,from.Z-s[3]-s[6]*t local q=dx*dx+dz*dz
    if q<best and y<=from.Y and y>=from.Y+d.Y then best,by=q,y end end
  end
  if not by or best>7*7 then return nil end
  return {Position=vec(from.X,by,from.Z),Instance=best<5.4*5.4 and roadbox or pave}
end
workspace=ws
local collide={Parent=true} local roads={FindFirstChild=function() return collide end}
local root={FindFirstChild=function() return roads end}
local clock=0
local realclock=os.clock
os.clock=function() return clock end
REAL=realclock
local co
task={spawn=function(f) co=coroutine.create(f) end,wait=function(t) coroutine.yield(t or 1/60) end}
local sig={}
for li,l in ipairs(lanes) do local n=#l.pts//3 if n>30 then for k=25,n-3,60 do sig[#sig+1]={pos=vec(l.pts[3*k-2],l.pts[3*k-1],l.pts[3*k])} end end end
MODS={Config={mapRoot=function() return root end,RoadWear=true},RivieraTraffic={build=function() return {lanesData=lanes,signals=sig} end},WorldFx={daylight=1},LowEnd={on=false},Driving={wet=0}}
local function node() return {WaitForChild=function(_,n) return n end} end
game={GetService=function(_,s) if s=='ReplicatedStorage' then return {WaitForChild=function() return node() end} end return {IsStudio=function() return true end} end}
script={Parent=node()}
require=function(n) return assert(MODS[n],n) end
warn=print
LANES=lanes
function STEP(run) -- advance to the next wake-up; run(dt) moves the camera; returns real seconds used
  local t0=realclock() local ok,w=coroutine.resume(co) local used=realclock()-t0
  if not ok then error(debug.traceback(co,w)) end
  if coroutine.status(co)=='dead' then error('the module stopped') end
  clock=clock+w run(w) return used,w
end
local M=dofile(dir..'/mod.lua')
if arg[2]=='drive' then
local low=arg[3]=='low' MODS.LowEnd.on=low
-- camera: chase, along the longest lanes at 80 studs/s
table.sort(LANES,function(a,b) return false end)
local order={} for i,l in ipairs(LANES) do order[i]=l end table.sort(order,function(a,b) return #a.pts>#b.pts end)
local l=order[tonumber(arg[4] or 1)] local n=#l.pts//3 local s=1
local function P(k) k=math.max(1,math.min(n,k)) return vec(l.pts[3*k-2],l.pts[3*k-1],l.pts[3*k]) end
local function cam() local k=math.floor(s) local f=s-k local p=P(k)*(1-f)+P(k+1)*f local d=(P(k+2)-P(k)).Unit
  workspace.CurrentCamera={CFrame={Position=p-d*20+vec(0,8,0),LookVector=(d-vec(0,0.2,0)).Unit},FieldOfView=70} end
cam() M.start()
for i=1,400 do STEP(function() end) if #BEAMS>0 then break end end
for i=1,40 do STEP(function() end) end
local mades,w0,q0,r0=MADE,WRITES,SEQS,RAYS local used,T,most,on,cnt,worst,jump=0,0,0,0,0,0,0
local prev={} for i,b in ipairs(BEAMS) do local top=0 if b.Enabled then for _,q in ipairs(b.Transparency) do top=math.max(top,1-q.Value) end end prev[i]=top end
local hist={}
while s<n-3 and T<240 do
  local u,w=STEP(function(dt) s=s+80*dt/24 cam() end)
  used=used+u T=T+w hist[#hist+1]=u*1000 worst=math.max(worst,u)
  local c=0 for i,b in ipairs(BEAMS) do local k=b.Enabled and 1-b.Transparency[2 <= #b.Transparency and 1 or 1].Value or 0 if b.Enabled then c=c+1 end
     local top=0 if b.Enabled then for _,q in ipairs(b.Transparency) do top=math.max(top,1-q.Value) end end
     jump=math.max(jump,math.abs(top-(prev[i] or 0))) prev[i]=top end
  on=on+c cnt=cnt+1 most=math.max(most,c)
end
print(string.format('%s %s: %.0f s, %.0f studs | Beams lit mean %.1f most %d of %d | made while driving %d | property writes %.0f/s, sequences %.0f/s, rays %.0f/s | Lua time %.3f ms per second, longest look %.2f ms | biggest strength jump %.2f',low and 'LOW' or 'NORMAL',l.road,T,(s-1)*24,on/cnt,most,#BEAMS,MADE-mades,(WRITES-w0)/T,(SEQS-q0)/T,(RAYS-r0)/T,used*1000/T,worst*1000,jump))
table.sort(hist) print(string.format('  looks: median %.1f, 90%% %.1f, 99%% %.1f ms (mock, slow vectors)',hist[#hist//2],hist[#hist*9//10],hist[#hist*99//100]))
-- standing still
local w1,u1,t1=WRITES,0,0 for i=1,60 do STEP(function() end) end w1=WRITES
for i=1,60 do local u,w=STEP(function() end) u1=u1+u t1=t1+w end
print(string.format('  standing: %d writes, %.4f ms per second',WRITES-w1,u1*1000/t1))
elseif arg[2]=='count' then
-- how many marks of each kind there are per 100 m of road, over the whole town; and how dense it gets
workspace.CurrentCamera={CFrame={Position=vec(35400,53,30000),LookVector=vec(0,0,1)}}
M.start()
for i=1,400 do STEP(function() end) if #BEAMS>0 then break end end
local U={}
local f for lv=1,60 do local ok,n,v=pcall(debug.getupvalue,M.start,lv) if ok and n then U[n]=v end end
local fill,runs,marks=U.fill,U.runs,U.marks
local t0=REAL() local cells,worst=0,0 local by={} local total=0
for key in pairs(runs) do local a=REAL() fill(key) local d=REAL()-a worst=math.max(worst,d) cells=cells+1 for _,m in ipairs(marks[key]) do by[m.kind]=(by[m.kind] or 0)+1 total=total+1 end end
local pieces=0 for _,l in ipairs(LANES) do pieces=pieces+#l.pts//3-1 end
print(string.format('cells %d, fill mean %.2f ms worst %.1f ms (mock) | lane pieces %d = %.0f km of lane | marks %d',cells,(REAL()-t0)*1000/cells,worst*1000,pieces,pieces*24/3000,total))
for k,v in pairs(by) do print(string.format('  %-6s %6d = %.2f per 100 m of a six-lane road',k,v,v/pieces*6*300/24)) end
U.roadHere()
local ok,no,all={},{},{} for key in pairs(runs) do for _,m in ipairs(marks[key]) do all[#all+1]=m end end
math.randomseed(5)
for r=1,3000 do local m=all[math.random(#all)] local s=U.shapeOf(m) local t=s and ok or no t[m.kind]=(t[m.kind] or 0)+1
  if s then local d=(s.a1.Position-s.a0.Position).Magnitude assert(d==d and d<200) end end
for _,k in ipairs({'strip','patch','cut','crack','joint','heavy'}) do print(string.format('  %-6s lies on the road: %d of %d tried',k,ok[k] or 0,(ok[k] or 0)+(no[k] or 0))) end
else
MODS.LowEnd.on=arg[3]=='low'
local l,k=LANES[tonumber(arg[4])],tonumber(arg[5]) local photo=arg[6]=='photo'
local function P(i) return vec(l.pts[3*i-2],l.pts[3*i-1],l.pts[3*i]) end
local p=P(k) local d=P(k+1)-p d=vec(d.X,0,d.Z).Unit
local at=p+vec(0,photo and 3.6 or 8,0)
workspace.CurrentCamera={CFrame={Position=at,LookVector=d}}
M.start() for i=1,900 do STEP(function() end) end
local function n(...) local o={...} for i=1,#o do o[i]=string.format('%.3f',o[i]) end return '['..table.concat(o,',')..']' end
local out={}
for _,b in ipairs(BEAMS) do if b.Enabled then
  local a0,a1=b.Attachment0.CFrame,b.Attachment1.CFrame
  local p0,p3=a0.Position,a1.Position local p1,p2=p0+a0.XVector*b.CurveSize0,p3-a1.XVector*b.CurveSize1
  local q={} for _,x in ipairs(b.Transparency) do q[#q+1]=n(x.Time,1-x.Value) end
  out[#out+1]=string.format('{"p":[%s,%s,%s,%s],"w":%.3f,"t":"%s","n":%d,"q":[%s]}',n(p0.X,p0.Y,p0.Z),n(p1.X,p1.Y,p1.Z),n(p2.X,p2.Y,p2.Z),n(p3.X,p3.Y,p3.Z),b.Width0,b.Texture,b.Segments,table.concat(q,','))
end end
print('{"at":'..n(at.X,at.Y,at.Z)..',"dir":'..n(d.X,d.Y,d.Z)..',"road":"'..l.road..'","beams":['..table.concat(out,',')..']}')
end
