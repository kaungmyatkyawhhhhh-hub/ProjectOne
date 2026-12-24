"""mutate.py [first [last]]: broken copies of the opening; every one must be caught by the tests"""
import strip,luau,sys,io,contextlib
d=strip.mods(); src=open(strip.G+'/src/client/CrateOpening.lua',encoding='utf-8').read().replace('\r\n','\n')
B=(('SKIP keeps the old picture','			bare = true -- (nothing moves any more)\n			draw(at.stop)\n','			bare = true\n'),
  ('closing gives nothing back','		open = false\n		give()\n	end)','		open = false\n	end)'),
  ('OK gives nothing back','		win.back = nil\n		give()\n','		win.back = nil\n		undo = {}\n'),
  ('the car does not wait for the container',' and (not parts or kitState == "ready")',''),
  ('the camera step stays bound','	table.insert(undo, function()\n		RunService:UnbindFromRenderStep(HOLD)\n	end)\n',''),
  ('a second light throws shadows','		lamp("Head1", HEAD)','		lights.Rim.l.Shadows = true\n		lamp("Head1", HEAD)'),
  ('an error keeps the camera','		warn("[CrateOpening] " .. tostring(err))\n		give()','		warn("[CrateOpening] " .. tostring(err))'),
  ('OK works at once',' or not since or os.clock() - since < READ',''),
  ('the words do not wait for the car (short version)','		elseif ready then\n			veil(black + dt / 0.15)','		elseif clock > 0.9 then\n			veil(black + dt / 0.15)'),
  ('the scene does not wait for the car','(not ready or (stir > 0 and','(false or (stir > 0 and'),
  ('no dark shape after SKIP','			standIn()\n			bare = true','			bare = true'),
  ('no dark shape after 6 s','		if clock >= LATE then\n			standIn()\n		end\n',''),
  ('the doors open on half a car','(loaded or t < at.swing)','true'),
  ('a failed car counts as loaded','			if good >= all * 0.8 then','			if true then'),
  ('the first of equal cars','worth > wasWorth or (worth == wasWorth and r.new and not was.new)','r.new and not was.new'),
  ('buttons at the edge','	local edge = math.max(v.p, EDGE / k)','	local edge = v.p / 2'),
  ('the import\'s turn stays',' * CFrame.Angles(0, math.pi, 0)\n			p.Anchored','\n			p.Anchored'),
  ('the floor wears pictures it has not got','if wetState == "ready" and ground','if ground'),
  ('the floor loads after the container','		load(list, function()\n','		load({}, function()\n'),
  ('the shop window stays up','		Pack.hide(win.pack.back, true)\n',''),
  ('the shop window stays away','			Pack.hide(win.pack.back, false)\n',''),
  ('the paper stays','			for _, q in ipairs(papers) do\n				q.o:Destroy()\n			end\n',''),
  ('the glints go on under the buttons','local GLINT_GAP = 0.34','local GLINT_GAP = 0.6'),
  ('too many glints at once','local GLINT_GAP = 0.34','local GLINT_GAP = 0.01'))
a=[int(x) for x in sys.argv[1:]]; lo=a[0] if a else 0; hi=a[1] if len(a)>1 else len(B)
for name,x,y in B: assert src.count(x)==1,(name,src.count(x))
for name,x,y in B[lo:hi]:
    open(d+'/CrateOpening.lua','w',encoding='utf-8').write(luau.convert(src.replace(x,y),'CrateOpening')[0]); o=io.StringIO()
    with contextlib.redirect_stdout(o): strip.lua(d,'phone',TEST='1',TIER='Common')
    L=[l for l in o.getvalue().splitlines() if l.strip() and not l.startswith('WARN')]; f=[l for l in L if l.startswith('FAIL')]
    bad=[l for l in L if 'checks' in l]; caught=bool(f) or not bad
    print(('caught ' if caught else 'MISSED '),name,'|',(bad or ['stopped with an error'])[0],'|',(f or L[-1:])[0][:150],flush=True)
