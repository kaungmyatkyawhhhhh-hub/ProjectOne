-- 6th value = the legend for a normal match ("Kappa" is played on the Forest road until his own is there), 7th = true: bows to the Kappa.
-- 5th value in a row = "Yaga"/"Silbon" plays ENDLESS of that legend.
-- Plays Hard El Silbon many times: put this in a ModuleScript, then require(it)({{true,1.22,"mid","good"}}, 8) in Edit. Rows: hard, toughness (nil = as set), team (starter, mid, late), style (good, casual, never).
return function(rows, N)
local C=require(game.ReplicatedStorage.LTD.Config:Clone()) local Sim=require(game.ServerScriptService.LTDServer.Sim:Clone())
local function run(hard,tough,load,style,seed,endless,plain,bow)
 C.use(plain or endless or "Silbon",hard,plain=="Kappa" and "Forest" or nil,endless~=nil) if tough then C.Tough=tough end local s=Sim.new(C,seed) s:join(1,load) local r=Random.new(seed) local t,think=0,0
 local good=style=="good" local delay=good and .3 or 2 local tap=style=="never" and 99 or good and 1.5 or 4
 local function spot() for i=1,400 do local p=C.pointAt(r:NextNumber(good and .12 or 0,good and .8 or 1)*C.PathLength)+Vector3.new(r:NextNumber(-7,7),0,r:NextNumber(-7,7)) local o={} for _,u in s.units do table.insert(o,u.pos) end if C.canPlace(p,o) then
   if not good then return p end local best=p local score=-1 for j=1,12 do local q=C.pointAt(r:NextNumber(.1,.85)*C.PathLength)+Vector3.new(r:NextNumber(-7,7),0,r:NextNumber(-7,7)) if C.canPlace(q,o) then local n=0 for d=0,C.PathLength,2 do if (C.pointAt(d)-q).Magnitude<12 then n+=1 end end if n>score then best,score=q,n end end end return best end end end
 while s.result=="" and t<1800 do t+=.05 s:step(.05) if bow and s.bowTill>s.clock and s.bowTill-s.clock<C.Bow.Open-1.5 then s:act(1,"Bow") end
  for _,u in s.units do if u.hat and s.clock-(u.hat-C.Throw.Time)>tap then s:act(1,"Unhat",u.id) end end
  if t>=think then think=t+delay local n=0 for _ in s.units do n+=1 end local coins=s.players[1].coins
   local kinds={} for k in load do table.insert(kinds,k) end table.sort(kinds,function(a,b) return C.Units[a].Cost>C.Units[b].Cost end)
   if n<(good and 9 or 7) then for _,k in kinds do if coins>=C.Units[k].Cost and (k=="Llanero" or n>=2) then local p=spot() if p then s:act(1,"Place",p,k) end break end end
   else local bu,bc for id,u in s.units do local c=C.Units[u.kind].Up[u.level] if c and (not bc or c<bc) then bu,bc=id,c end end if bu and coins>=bc then s:act(1,"Upgrade",bu) end end end end
 return s.result,s.wave,math.ceil(s.baseHP),t end
local loads={starter={Llanero=1,Abuela=1},mid={Llanero=2,Abuela=2,Capybara=1},late={Llanero=3,Abuela=2,Capybara=2,Gallo=1,Silbon=1}}
local out={}
for _,q in rows do local w,hp,tt,wv=0,0,0,0 local lost={} for i=1,N do local r,a,b,c=run(q[1],q[2],loads[q[3]],q[4],i,q[5],q[6],q[7]) w+=r=="Win" and 1 or 0 hp+=b tt+=c wv+=a if r~="Win" then lost[a]=(lost[a] or 0)+1 end task.wait() end
 local ls="" for k,v in lost do ls..=` w{k}:{v}` end table.insert(out,`{q[1] and "HARD "..tostring(q[2]) or "normal"} {q[3]} {q[4]}: wins {w}/{N} base {math.floor(hp/N)} wave {wv/N} time {tt//N}s lost{ls}`) end
return table.concat(out,"\n") end
