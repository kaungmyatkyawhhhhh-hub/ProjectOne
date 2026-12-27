-- NOT APPLIED YET (28 Dec 2026, gym-arc-three-fixes). Edit datamodel, on v5210 or later. Undo: swap the two texts of a pair.
local SES=game:GetService("ScriptEditorService") local out={}
local function patch(m,list) local src=m.Source for i,p in list do local a,b=src:find(p[1],1,true) assert(a,m.Name.." not found "..i) assert(not src:find(p[1],b+1,true),m.Name.." twice "..i) src=src:sub(1,a-1)..p[2]..src:sub(b+1) end
	SES:UpdateSourceAsync(m,function() return src end) if m.Source~=src then m.Source=src end out[#out+1]=m.Name.." "..#m.Source.." "..tostring(SES:GetEditorSource(m)==src) end
-- 1. EventService went to the archive on 16 Dec (owner's wish), its name stayed in the start list
patch(game.ServerScriptService.Main,{{[["MegaLiftService", "EventService" }]],[["MegaLiftService" }]]}})
-- 2. alters add no height, and nobody is over 6'6"
patch(game.ReplicatedStorage.Shared.Config.LiveEvents,{{[[Lava, Toxic and Plasma, up to 7'8\".",]],[[Lava, Toxic and Plasma.",]]}})
-- 3. two catalogue numbers loaded as if they were pictures; the real pictures (17424992648, 97403092995181) are on the line above
patch(game.StarterPlayer.StarterPlayerScripts.StageBodyClient,{{[[{ "Pants", Body.SafeClothes.Pants },
		{ "Shirt", "rbxassetid://17424992678" }, { "Pants", "rbxassetid://91812183024408" } }) do]],[[{ "Pants", Body.SafeClothes.Pants } }) do]]}})
return table.concat(out,"\n")
