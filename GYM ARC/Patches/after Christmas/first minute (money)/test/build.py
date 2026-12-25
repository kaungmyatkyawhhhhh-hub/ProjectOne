# joins src/ into build/patch.luau (one file for Studio) and checks nothing was cut
import os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
rd = lambda f: open('src/' + f, encoding='utf-8').read()
def q(s):
    assert ']====]' not in s
    return '[====[\n' + s + ']====]'
NEW = [('Shared.Config.FirstMinute', 'ModuleScript', 'FirstMinute.luau'), ('Server.FirstNed', 'ModuleScript', 'FirstNed.luau')]
new = ',\n'.join('{ "%s", "%s", %s }' % (p, c, q(rd(f))) for p, c, f in NEW)
os.makedirs('build', exist_ok=True)
open('build/patch.luau', 'w', encoding='utf-8', newline='\n').write('local EDITS = (function()\n' + rd('edits.luau') + '\nend)()\nlocal NEW = {\n' + new + '\n}\nreturn (function(...)\n' + rd('apply.luau') + '\nend)(EDITS, NEW)\n')
print(os.path.getsize('build/patch.luau'))
