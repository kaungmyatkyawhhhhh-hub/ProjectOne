local G,OUT=arg[1],arg[2]
local R=dofile(G.."/tools/ui_pack/roblox.lua")
local V3=getmetatable(Vector3.new())
V3.Cross=function(a,b) return Vector3.new(a.Y*b.Z-a.Z*b.Y,a.Z*b.X-a.X*b.Z,a.X*b.Y-a.Y*b.X) end
V3.Lerp=function(a,b,t) return a+(b-a)*t end
V3.Min=function(a,b) return Vector3.new(math.min(a.X,b.X),math.min(a.Y,b.Y),math.min(a.Z,b.Z)) end
math.clamp=math.clamp or function(x,a,b) return math.max(a,math.min(b,x)) end
workspace.p._loose=true
local real_wait=task.wait
task.wait=function() return 0 end
local loaded={}
local parent
local function desc(n) local f=io.open("mods/"..n..".lua") if f then f:close() return n end return nil end
parent={WaitForChild=function(_,n) return desc(n) or n end,FindFirstChild=function(_,n) return desc(n) end}
setmetatable(parent,{__index=function(_,k) return desc(k) or k end})
local silent silent=setmetatable({},{__index=function() return function() end end,__call=function() return nil end})
function require(n)
  if loaded[n]~=nil then return loaded[n] end
  local f=io.open("mods/"..n..".lua")
  if not f then print("stub",n) loaded[n]=silent return silent end
  f:close()
  local keep=script
  script={Parent=parent,Name=n}
  loaded[n]=assert(loadfile("mods/"..n..".lua"))()
  script=keep
  return loaded[n]
end
script={Parent=parent}
local RT=require("RivieraTraffic")
local keepgame=game game=nil local g=RT.build() game=keepgame
print("lanes",#g.lanesData,"signals",#g.signals)
-- signals out
local f=io.open(OUT.."/signals.txt","w")
local seen={}
for _,s in ipairs(g.signals) do if not seen[s.i] then seen[s.i]=true f:write(string.format("%d %.2f %.2f %.2f %.2f\n",s.i,s.center.X,s.center.Y,s.center.Z,s.radius)) end end
f:close()
f=io.open(OUT.."/lanes.txt","w")
for _,l in ipairs(g.lanesData) do if l.yangon and not l.skip then
  f:write(string.format("%s|%d|%d|%s|",l.road,l.way,l.lane,tostring(l.kind)))
  local t={} for i=1,#l.pts do t[i]=string.format("%.2f",l.pts[i]) end f:write(table.concat(t," "),"\n") end end
f:close()
game=setmetatable({GetService=function(_,n) return R.any or setmetatable({},{__index=function() return parent end}) end},{__index=function() return parent end})
local tiles={} for l in io.lines(OUT.."/p1s_tiles.txt") do tiles[l]=true end
local rs=setmetatable({},{__index=function(_,k) if k=="WaitForChild" then return function(_,n) return parent end end return function() end end})
game={GetService=function(_,n) return rs end}
local M=require("YangonRoadside")
local poles,chunks,lg,inJ=M._plan(g,function(i,j) return tiles[i.."_"..j]==true end)
local old=0 for _,c in pairs(chunks) do old=old+#(c.b or {}) end
print("boards still planned by the pole rule",old)
local ctx={laneGrid=lg,inJunction=inJ}
local n,okn,refR=0,0,0
for size,x,y,z,fx,fz in M._boards:gmatch("(%a) (%S+) (%S+) (%S+) (%S+) ([^;]+);") do
  n=n+1
  local b={pos=Vector3.new(tonumber(x),tonumber(y),tonumber(z)),dir=Vector3.new(tonumber(fx),0,tonumber(fz)).Unit,size=size,n=n}
  if M._try(ctx,b,"P") then okn=okn+1 else print("refused",n,size,x,z,"junction",inJ(b.pos)) end
  if not M._try(ctx,b,"R") then refR=refR+1 end
end
print("parsed",n,"pass lanes+junction",okn,"refused when the ground is road",refR)
local at,f=Vector3.new(28125.2,45.3,41093.2),Vector3.new(0.422,0,0.907).Unit
local r=f:Cross(Vector3.yAxis)
for key,l in pairs(lg) do for _,q in ipairs(l) do local o=q-at if math.abs(o.X)<60 and math.abs(o.Z)<60 then local a,d=o:Dot(r),o:Dot(f) if math.abs(a)<30 and math.abs(d)<24 then print(string.format("lane point a %.2f d %.2f y %.1f",a,d,q.Y)) end end end end
-- the six saved boards and the owner's kind of place: must all be refused by lanes / junction where they stood near a lane
local n,bad=0,0 for l in io.lines(OUT.."/boards_before.txt") do local v={} for w in l:gmatch("%S+") do v[#v+1]=tonumber(w) end n=n+1
 local b={pos=Vector3.new(v[2],v[3]+0.01,v[4]),dir=Vector3.new(v[5],0,v[6]).Unit,size="L",n=n} if not M._try(ctx,b,"P") then bad=bad+1 end end
print("old plan through the new lane + junction check: refused",bad,"of",n)
