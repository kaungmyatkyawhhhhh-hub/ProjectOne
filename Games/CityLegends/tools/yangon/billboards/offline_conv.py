import sys
G=sys.argv[1];sys.path.insert(0,G+'/tools/ui_pack')
import luau
src=open(f'{G}/src/client/YangonRoadside.lua',encoding='utf-8').read()
i=src.index('return YangonRoadside',src.index('function YangonRoadside.start'))
src=src[:i]+'''YangonRoadside._plan = plan
YangonRoadside._boards = BOARDS
YangonRoadside._try = function(ctx, b, kind)
	local y0 = b.pos.Y
	ground = function(at) return y0, kind end
	solidAt = function() return false end
	blocked = function() return false end
	return boardClear(ctx, {}, b)
end
'''+src[i:]
open('mods/YangonRoadside.lua','w',encoding='utf-8').write(luau.convert(src,'YangonRoadside')[0])
