import strip
from strip import luau
d=strip.mods(); src=open(strip.G+'/src/client/CrateOpening.lua',encoding='utf-8').read().replace('\r\n','\n')
for name,a,b in(('SKIP keeps the old picture','			calm = true -- (nothing moves any more)\n			draw(at.stop)\n','			calm = true\n'),
  ('closing gives nothing back','		open = false\n		give()\n	end)','		open = false\n	end)'),
  ('OK gives nothing back','		win.back = nil\n		give()\n','		win.back = nil\n		undo = {}\n'),
  ('SKIP pressed twice closes','		if not ended and open then\n			-- (the sounds','		if ended then\n			done(false)\n		elseif open then\n			-- (the sounds'),
  ('the car does not wait for the container',' or (parts and kitState ~= "ready" and late < LOAD)',''),
  ('the camera step stays bound','	table.insert(undo, function()\n		RunService:UnbindFromRenderStep(HOLD)\n	end)\n',''),
  ('a second light throws shadows','		lamp("Head1", HEAD)','		lights.Rim.l.Shadows = true\n		lamp("Head1", HEAD)'),
  ('an error keeps the camera','		warn("[CrateOpening] " .. tostring(err))\n		give()','		warn("[CrateOpening] " .. tostring(err))')):
    assert src.count(a)==1,(name,src.count(a))
    print('BROKEN:',name,flush=True)
    open(d+'/CrateOpening.lua','w',encoding='utf-8').write(luau.convert(src.replace(a,b),'CrateOpening')[0]); strip.lua(d,'phone',TEST='1',TIER='Common')
