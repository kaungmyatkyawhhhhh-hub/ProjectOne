# New icon set for look D: chunky, two-tone, one light side + one shade side, no outlines, no clay. python icons.py -> icons/*.svg + *.png (512)
import os,subprocess
from concurrent.futures import ThreadPoolExecutor
D=os.path.dirname(os.path.abspath(__file__)).replace("\\","/")
W='#ffffff'
def two(shape,main,shade,extra='',split='M50 -5H120V110H34Z',i='c'):
    return f'<defs><clipPath id="{i}">{shape}</clipPath></defs><g fill="{main}">{shape}</g><path clip-path="url(#{i})" fill="{shade}" d="{split}"/>{extra}'
star=lambda x,y,r,c:'<path fill="%s" d="M%s Z"/>'%(c,' L'.join(f'{x+__import__("math").sin(k*.62832)*(r if k%2==0 else r*.48):.1f} {y-__import__("math").cos(k*.62832)*(r if k%2==0 else r*.48):.1f}' for k in range(10)))
I={
 'shop':'<path d="M33 40V29a17 17 0 0 1 34 0V40" fill="none" stroke="#fff" stroke-width="9" stroke-linecap="round"/>'+two('<path d="M19 34H81L89 85Q90 94 81 94H19Q10 94 11 85Z"/>',W,'#ffc2c9',star(50,64,19,'#d11a3c'),i='a'),
 'body':two('<rect x="38" y="4" width="24" height="25" rx="7"/><path d="M33 34H67Q88 32 93 53Q97 74 90 92H74L72 66L68 94H32L28 66L26 92H10Q3 74 7 53Q12 32 33 34Z"/>',W,'#d9c4ff','<path d="M50 42V94M33 61Q42 68 50 61Q58 68 67 61M37 76H63" stroke="#6420d8" stroke-width="5" fill="none" stroke-linecap="round"/>',i='b'),
 'items':'<path d="M37 20V14a13 9 0 0 1 26 0V20" fill="none" stroke="#fff" stroke-width="8"/><rect x="5" y="52" width="16" height="32" rx="7" fill="#fff"/><rect x="79" y="52" width="16" height="32" rx="7" fill="#b9d8ff"/>'+two('<path d="M17 46Q17 16 50 16Q83 16 83 46V84Q83 95 72 95H28Q17 95 17 84Z"/>',W,'#b9d8ff','<rect x="33" y="33" width="34" height="9" rx="4.500" fill="#1656d6"/><path d="M28 58H72V79Q72 85 66 85H34Q28 85 28 79Z" fill="#1656d6"/><rect x="45" y="53" width="10" height="17" rx="4" fill="#fff"/>',i='d'),
 'more':'<g transform="translate(7 0) skewX(-7)"><rect x="8" y="8" width="38" height="38" rx="8" fill="#fff"/><rect x="54" y="8" width="38" height="38" rx="8" fill="#c5cedd"/><rect x="8" y="54" width="38" height="38" rx="8" fill="#c5cedd"/><rect x="54" y="54" width="38" height="38" rx="8" fill="#ffb81f"/></g>',
 'gift':two('<rect x="12" y="46" width="76" height="48" rx="7"/><rect x="6" y="29" width="88" height="22" rx="6"/>',W,'#ffc2c9','<path d="M41 29H59V94H41Z" fill="#d11a3c"/><path d="M50 28Q20 30 24 14Q29 1 50 28Q71 1 76 14Q80 30 50 28Z" fill="none" stroke="#fff" stroke-width="8" stroke-linejoin="round"/>',i='e'),
 'coin':two('<circle cx="50" cy="50" r="45"/>','#ffd23f','#f5a300','<circle cx="50" cy="50" r="31" fill="none" stroke="#b86a00" stroke-width="5"/><path d="M29 50H71M37 37V63M63 37V63" stroke="#8a4b00" stroke-width="9" stroke-linecap="round"/>',i='f'),
 'exp':'<g transform="rotate(-28 50 50)">'+two('<rect x="4" y="38" width="12" height="24" rx="5"/><rect x="14" y="22" width="19" height="56" rx="7"/><rect x="30" y="43" width="40" height="14"/><rect x="67" y="22" width="19" height="56" rx="7"/><rect x="84" y="38" width="12" height="24" rx="5"/>','#4fb4ff','#1c78ea',split='M0 50H100V100H0Z',i='g')+'</g>',
 'zap':two('<path d="M60 3L14 57Q12 61 17 61H42L32 97L86 40Q89 36 83 36H58L68 5Z"/>','#ffe14d','#ffab0f',split='M66 0L42 61L32 97L95 40V0Z',i='h'),
 'flame':two('<path d="M53 3Q58 23 74 38Q88 53 86 68Q83 97 50 97Q17 97 14 68Q13 50 28 36Q29 48 38 50Q35 22 53 3Z"/>','#ff9a2e','#ff5a1f','<path d="M52 47Q55 60 63 67Q70 75 66 84Q62 93 50 93Q38 93 34 84Q31 74 41 65Q50 58 52 47Z" fill="#ffe14d"/>',i='j'),
 'timer':'<rect x="41" y="2" width="18" height="12" rx="4" fill="#fff"/><rect x="74" y="15" width="16" height="11" rx="4" transform="rotate(42 82 20)" fill="#c5cedd"/>'+two('<circle cx="50" cy="56" r="41"/>',W,'#c5cedd','<path d="M50 56V26A30 30 0 0 1 80 56Z" fill="#25cf82"/><path d="M50 56V33" stroke="#1a1f2a" stroke-width="8" stroke-linecap="round"/><circle cx="50" cy="56" r="7" fill="#1a1f2a"/>',i='k'),
}
svg=lambda n:f'<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="-2 -2 104 104">{I[n]}</svg>'
def go(n):
    p=f'{D}/icons/{n}.svg';open(p,'w').write(svg(n))
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--default-background-color=00000000','--window-size=512,512',f'--screenshot={D}/icons/{n}.png',f'--user-data-dir={os.environ["TEMP"]}/mg_i{n}',f'file:///{p}'],capture_output=True,timeout=40)
if __name__=='__main__':
    with ThreadPoolExecutor(2) as ex: list(ex.map(go,I))
