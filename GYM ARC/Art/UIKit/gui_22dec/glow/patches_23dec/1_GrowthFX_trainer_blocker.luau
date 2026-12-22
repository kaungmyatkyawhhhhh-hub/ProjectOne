local m=game.ReplicatedStorage.Shared.VFX.GrowthFX local s=m.Source
local a=s:find("\t\t-- (23 Nov sweep: an NPC beside you stayed a big",1,true) local b=s:find("\t\tlocal ghostHold = game:GetService",1,true) local at=s:find("\t\t-- (10 Nov playtest: growing while on the barbell row",1,true)
assert(a and b and at and at<a and a<b) local block=s:sub(a,b-1)
local n=s:sub(1,at-1)..block:gsub("\t\tlocal ghosts = {}","\t\t-- (23 Dec, onboarding: trainers and bosses stayed invisible after a growth) this list is made BEFORE `faded` hides\n\t\t-- anything: made after it, it saved \"hidden\" as their normal look and put that back\n\t\tlocal ghosts = {}",1)..s:sub(at,a-1)..s:sub(b)
assert(loadstring(n)) m.Source=n
local U=game.ReplicatedStorage.Shared.UI local function c(m,a,b) local s=m.Source:split("\n") return table.concat(s,"\n",a,math.min(b,#s)) end
local o={"growth "..#s.." -> "..#n,"#HUD",c(U.GlowHud,1,175),"#BODY",c(U.GlowBody,165,215),"#WALK",c(U.GlowWalk,130,200)}
return table.concat(o,"\n")