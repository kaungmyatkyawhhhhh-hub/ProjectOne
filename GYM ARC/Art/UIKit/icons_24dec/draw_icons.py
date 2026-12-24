# the icons the bought pack does not have, drawn to match it: navy outline, cut facets, a diagonal shine, a small star. python draw_icons.py
import subprocess,os
D=os.path.dirname(os.path.abspath(__file__)).replace('\\','/');os.chdir(D)
N='#0b0a26'
def star(x,y,s=9): return f'<path d="M{x} {y-s}Q{x+s*.16} {y-s*.16} {x+s} {y}Q{x+s*.16} {y+s*.16} {x} {y+s}Q{x-s*.16} {y+s*.16} {x-s} {y}Q{x-s*.16} {y-s*.16} {x} {y-s}Z" fill="#fff" stroke="{N}" stroke-width=".8"/>'
def P(d,f,x=''): return f'<path d="{d}" fill="{f}" {x}/>'
L=f'stroke="{N}" stroke-width="1.6" stroke-linejoin="round"'
def icon(sil,body,shine,sp):
    # sil: outline shapes (path strings); body: colour parts; shine: which silhouettes get the diagonal shine
    o=''.join(f'<path d="{d}" fill="{N}" stroke="{N}" stroke-width="8" stroke-linejoin="round" stroke-linecap="round"/>' for d in sil)
    c=''.join(f'<path d="{d}"/>' for d in shine)
    s=f'<clipPath id="k">{c}</clipPath><g clip-path="url(#k)" fill="#fff" opacity=".22"><path d="M-10 78L62 -10H80L-10 100Z"/><path d="M20 110L100 12V24L32 110Z"/></g>' if shine else ''
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="-4 -4 108 108" width="420" height="420">{o}{body}{s}{star(*sp)}</svg>'
def tilt(a,s): return s.replace('<svg','<svg').replace('height="420">',f'height="420"><g transform="rotate({a} 50 50)">').replace('</svg>','</g></svg>')
I={}
f='M50 5C57 22 80 32 81 60C82 82 67 95 50 95C32 95 18 82 19 61C20 47 31 42 31 26C40 31 43 37 44 45C51 35 54 21 50 5Z'
I['flame']=icon([f],P(f,'#ff7a1a')+P('M50 5C57 22 80 32 81 60C82 82 67 95 50 95L62 60Z','#e8410f')+P('M31 26C40 31 43 37 44 45L30 70L19 61C20 47 31 42 31 26Z','#ffa630')+P('M52 42C55 54 68 58 67 73C66 85 58 90 50 90C41 90 34 84 34 74C34 65 41 64 43 56C47 58 48 60 49 63C52 57 54 50 52 42Z','#ffd53a',L)+P('M51 66C53 73 59 75 58 81C57 86 54 88 50 88C45 88 42 85 42 80C42 75 49 73 51 66Z','#fff6b8'),[f],(30,55,7))
c='M13 74L7 30L30 48L50 14L70 48L93 30L87 74L85 90H15Z'
I['crown']=icon([c,'M7 24a6 6 0 1 0 .1 0Z','M50 6a7 7 0 1 0 .1 0Z','M93 24a6 6 0 1 0 .1 0Z'],P(c,'#ffc21f')+P('M50 14L70 48L60 74H50Z','#f39a12')+P('M93 30L87 74H74L70 48Z','#f39a12')+P('M7 30L30 48L26 74H13Z','#ffe45c')+P('M50 14V74H40L30 48Z','#ffe45c')+P('M12 72H88L85 90H15Z','#e8850c',L)+P('M12 72H50V90H15Z','#ffb01f')+P('M50 60L59 74L50 88L41 74Z','#ff3d6e',L)+P('M50 60L59 74H50Z','#ff8fae')+P('M27 75L33 81L27 87L21 81Z','#39b8ff',L)+P('M73 75L79 81L73 87L67 81Z','#39b8ff',L)+''.join(P(f'M{x} {y}a{r} {r} 0 1 0 .1 0Z','#ffe45c',L) for x,y,r in((7,24,6),(50,6,7),(93,24,6))),[c],(24,60,7))
w='M8 32H60C82 32 94 46 94 62C94 80 80 92 64 92C46 92 35 80 35 64V58H8Z'
I['whistle']=tilt(-10,icon([w,'M58 14H72V34H58Z'],f'<circle cx="65" cy="16" r="10" fill="none" stroke="{N}" stroke-width="14"/><circle cx="65" cy="16" r="10" fill="none" stroke="#ffc21f" stroke-width="6"/>'+P(w,'#ff4d5e')+P('M94 62C94 80 80 92 64 92C46 92 35 80 35 64L64 62Z','#c9203a')+P('M8 32H60C70 32 78 35 84 40L74 44H8Z','#ff9a8f')+P('M8 32H22V58H8Z','#eef3ff',L)+P('M8 32H22V42H8Z','#fff')+P('M36 32H50V44H42Z',N)+f'<circle cx="64" cy="62" r="17" fill="#eef3ff" stroke="{N}" stroke-width="2.5"/><path d="M64 45a17 17 0 0 1 0 34Z" fill="#b9c4e6"/>'+P('M64 50L67.500 58L76 58.500L69.500 64L71.500 72.500L64 68L56.500 72.500L58.500 64L52 58.500L60.500 58Z','#ffc21f',L),[w],(29,49,6)))
b='M14 44H86V90H14Z';h='M28 44V30C28 6 72 6 72 30V44H60V32C60 20 40 20 40 32V44Z'
I['lock']=icon([b,h],P(h,'#c4cbe8')+P('M50 12C62 12 72 18 72 30V44H60V32C60 24 55 23 50 23Z','#8a93bd')+P(b,'#ffc21f',L)+P('M14 44H86L76 54H24Z','#ffe45c')+P('M86 44V90L76 80V54Z','#f39a12')+P('M14 90L24 80H76L86 90Z','#d97a08')+f'<circle cx="50" cy="63" r="7" fill="{N}"/><path d="M46 64H54L57 79H43Z" fill="{N}"/>',[b],(28,58,6))
k='M6 54L24 36L42 54L76 14L95 31L44 90Z'
I['check']=icon([k],P(k,'#39dd4e')+P('M95 31L44 90L42 72L84 23Z','#12a63a')+P('M6 54L24 36L42 54L42 64L24 47Z','#8dff7a')+P('M42 54L76 14L84 21L42 68Z','#6ff56b'),[k],(26,46,6))
cp='M34 94V38C34 8 80 8 80 38V46'
cs=lambda w,c,x='':f'<path d="{cp}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" {x}/>'
I['cane']='<svg xmlns="http://www.w3.org/2000/svg" viewBox="-4 -4 108 108" width="420" height="420"><g transform="rotate(12 50 50) translate(-6 0)">'+cs(30,N)+cs(20,'#fff')+f'<path d="{cp}" fill="none" stroke="#f0283f" stroke-width="20" stroke-dasharray="13 13" stroke-dashoffset="5"/>'+'<path d="M39 94V38C39 15 75 15 75 38V46" fill="none" stroke="#0b0a26" stroke-width="8" opacity=".16"/><path d="M28 90V38" stroke="#fff" stroke-width="3" opacity=".55"/>'+star(40,22,7)+'</g></svg>'
g='M8 46L22 32H78L92 46V84L84 92H16L8 84Z';gh='M32 34C32 6 68 6 68 34'
I['gymbag']=icon([g],f'<path d="{gh}" fill="none" stroke="{N}" stroke-width="15"/><path d="{gh}" fill="none" stroke="#5a66a8" stroke-width="7"/>'+P(g,'#2f8dff')+P('M8 46L22 32H78L92 46Z','#7cc4ff')+P('M92 46V84L84 92H70V46Z','#1a5fd6')+P('M8 74H92V84L84 92H16L8 84Z','#1a5fd6','opacity=".55"')+P('M30 46H42V92H30ZM58 46H70V92H58Z','#ffc21f',L)+P('M22 39H78',"none",f'stroke="{N}" stroke-width="3"')+P('M44 58H56V74H44Z','#eef3ff',L),[g],(18,57,7))
s1='M26 34H74L68 94H32Z';s2='M22 20H78V36H22Z';s3='M40 6H64V20H40Z'
I['shaker']=icon([s1,s2,s3],P(s1,'#3fb8ff')+P('M56 34H74L68 94H56Z','#1a7fe0')+P('M29 62H71L68 94H32Z','#eaf7ff','opacity=".9"')+P('M56 62H71L68 94H56Z','#b8dcf6')+P(s2,'#4a5490',L)+P('M22 20H78L74 27H26Z','#8b96d6')+P(s3,'#ff4d5e',L)+P('M55 6H64V20H55Z','#c9203a')+P('M50 42C55 50 58 53 58 57A8 8 0 0 1 42 57C42 53 45 50 50 42Z','#fff',L),[s1],(36,44,6)).replace('height="420">','height="420"><g transform="rotate(8 50 50)">').replace('</svg>','</g></svg>')
bw='M6 50H94C92 76 76 92 50 92C24 92 8 76 6 50Z';fd='M12 50C10 38 20 30 30 33C32 20 48 18 54 26C64 16 80 22 80 33C90 34 92 44 88 50Z'
I['meal']=icon([bw,fd],P(fd,'#fff3d6')+P('M12 50C10 38 20 30 30 33C32 20 46 20 46 34L40 50Z','#39c24a',L)+P('M20 38a5 5 0 1 0 .1 0ZM32 28a6 6 0 1 0 .1 0Z','#7df06a')+P('M44 50C42 34 54 20 66 24C80 28 84 40 80 50Z','#d9782a',L)+P('M52 46L58 28M62 48L70 30M73 48L78 36','none','stroke="#8a3d10" stroke-width="3.500" stroke-linecap="round"')+P(bw,'#ff5a4a',L)+P('M94 50C92 76 76 92 50 92L64 50Z','#cf2a35')+P('M6 50H94L92 60H8Z','#ff9a80'),[bw],(26,68,7))
fl='M38 22H62V38C80 44 90 58 86 74C82 88 68 94 50 94C32 94 18 88 14 74C10 58 20 44 38 38Z';co='M36 6H64V22H36Z'
def flask(a,b,c_,d,cork='#b5713a'): return icon([fl,co],P(fl,a)+P('M62 22V38C80 44 90 58 86 74C82 88 68 94 50 94L58 22Z',b)+P('M38 38C20 44 10 58 14 74L34 62Z',c_)+P('M15 64C30 58 42 72 56 64C68 58 78 62 87 62C90 80 74 94 50 94C26 94 11 82 15 64Z',d)+P(co,cork,L)+P('M36 6H64L60 12H40Z','#fff','opacity=".35"')+P('M34 24H66V32H34Z','#4a5490',L),[fl],(32,54,7))
I['serum']=flask('#ffe27a','#f3b81f','#fff3b8','#ff9d12')
I['beast']=flask('#ff8f9a','#d92546','#ffd0d4','#e8213f','#5a2a2a')
j='M18 30H82V86L74 94H26L18 86Z';jl='M14 12H86V30H14Z'
def jar(a,b,c_,l1,l2,mark): return icon([j,jl],P(j,a)+P('M64 30H82V86L74 94H64Z',b)+P('M18 30H28V94H26L18 86Z',c_)+P('M18 46H82V78H18Z','#fff6e0',L)+mark+P(jl,l1,L)+P('M14 12H86L80 20H20Z',l2)+''.join(P(f'M{x} 21V29','none',f'stroke="{N}" stroke-width="1.800" opacity=".6"') for x in(28,39,50,61,72)),[j],(30,39,6))
bo=P('M54 44L36 64H48L44 80L64 58H52L58 44Z','#ffc21f',L)
I['mix']=jar('#a04dff','#6d22d6','#cf9bff','#39dd4e','#a8ff8a',bo)
I['tub']=jar('#eef3ff','#b9c4e6','#ffffff','#ff4d5e','#ff9aa4',P('M44 50H56V57H63V67H56V74H44V67H37V57H44Z','#39c24a',L))
T=[(8,8,'#ff5a4a','#ff9a8f','#c9203a'),(54,8,'#2f8dff','#7cc4ff','#1a5fd6'),(8,54,'#39c24a','#8dff7a','#12862f'),(54,54,'#ffc21f','#ffe45c','#e8850c')]
sq=lambda x,y:f'M{x+6} {y}H{x+32}L{x+38} {y+6}V{y+32}L{x+32} {y+38}H{x+6}L{x} {y+32}V{y+6}Z'
I['more']=icon([sq(x,y) for x,y,*_ in T],''.join(P(sq(x,y),a)+P(f'M{x+6} {y}H{x+32}L{x+28} {y+9}H{x+10}Z',l)+P(f'M{x+38} {y+6}V{y+32}L{x+32} {y+38}H{x+6}L{x+10} {y+29}H{x+28}V{y+9}Z',d,'opacity=".75"') for x,y,a,l,d in T),[sq(x,y) for x,y,*_ in T],(20,20,7))
gb='M12 46H88V92H12Z';gl='M7 30H93V48H7Z';bow='M50 30C34 32 20 26 22 14C25 2 44 8 50 24C56 8 75 2 78 14C80 26 66 32 50 30Z'
def gift(a,l,d,r,rd): return icon([gb,gl,bow],P(gb,a)+P('M68 48H88V92H68Z',d)+P(gl,l,L)+P('M7 30H93L86 37H14Z','#fff','opacity=".4"')+P('M42 48H58V92H42Z',r,L)+P('M42 30H58V48H42Z',r,L)+P('M52 48H58V92H52Z',rd)+P(bow,r,L)+P('M50 28C40 24 30 24 28 16C32 10 44 16 50 28ZM50 28C60 24 70 24 72 16C68 10 56 16 50 28Z',rd),[gb],(24,60,7))
I['gift_red']=gift('#ff4d5e','#ff7f86','#c9203a','#ffd53a','#e8a30c')
I['gift_blue']=gift('#2f9dff','#7cc9ff','#1763d1','#fff','#c3d3f2')
I['gift_green']=gift('#35c750','#83ee86','#138536','#ff4d5e','#c9203a')
I['gift_purple']=gift('#a04dff','#c792ff','#6d22d6','#ffd53a','#e8a30c')
ar='M14 46C16 22 42 10 64 20L70 10L88 36L56 40L60 32C46 26 32 32 30 48Z';a2='M86 54C84 78 58 90 36 80L30 90L12 64L44 60L40 68C54 74 68 68 70 52Z'
I['auto']=icon([ar,a2],P(ar,'#39dd4e')+P(a2,'#39dd4e')+P('M70 10L88 36L56 40L60 32C70 34 72 24 70 10Z','#12a63a')+P('M36 80C58 90 84 78 86 54H78C74 72 56 80 38 74Z','#12a63a'),[ar,a2],(30,30,6))
dk='M4 40C8 34 14 36 20 42L80 42C86 36 92 34 96 40C98 46 90 58 80 58H20C10 58 2 46 4 40Z'
wh=lambda x:f'M{x} 58a10 10 0 1 0 .1 0Z'
I['skate']=tilt(-24,icon([dk,wh(27),wh(73)],''.join(P(wh(x),'#ffd53a',L)+f'<circle cx="{x}" cy="68" r="4" fill="#eef3ff" stroke="{N}" stroke-width="1.6"/>' for x in(27,73))+P(dk,'#ff4d5e')+P('M4 40C8 34 14 36 20 42L80 42C86 36 92 34 96 40L88 48H12Z','#ff9a8f')+P('M42 42H50L46 58H38ZM56 42H64L60 58H52Z','#ffd53a',L),[dk],(18,50,6)))
def pl(x,w,h,a,l,d): return P(f'M{x+3} {50-h}H{x+w-3}L{x+w} {53-h}V{47+h}L{x+w-3} {50+h}H{x+3}L{x} {47+h}V{53-h}Z',a,L)+P(f'M{x+3} {50-h}H{x+w-3}L{x+w-4} {58-h}H{x+4}Z',l)+P(f'M{x+w*.62} {58-h}H{x+w-1}V{49+h}H{x+w*.62}Z',d,'opacity=".7"')
bs=['M2 44H98V56H2Z','M10 18H34V82H10Z','M66 18H90V82H66Z']
I['barbell']=tilt(-24,icon(bs,P('M2 45H98V55H2Z','#c4cbe8',L)+P('M2 45H98V48H2Z','#fff')+pl(9,11,24,'#ffc21f','#ffe45c','#e8850c')+pl(21,13,33,'#ff4d5e','#ff9a8f','#c9203a')+pl(66,13,33,'#ff4d5e','#ff9a8f','#c9203a')+pl(80,11,24,'#ffc21f','#ffe45c','#e8850c'),[],(27,28,7)))
for n,s in I.items():
    open('own/_.html','w').write('<style>*{margin:0}</style>'+s)
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--default-background-color=00000000','--window-size=420,420',f'--screenshot={D}/own/{n}.png',f'--user-data-dir={os.environ["TEMP"]}/mg_ic',f'file:///{D}/own/_.html'],capture_output=True,timeout=40)
os.remove('own/_.html')
from PIL import Image
o=Image.new('RGB',(7*200,1000),(40,44,54))
for i,n in enumerate(['bag','bolt','trophy','coins','dumbbell','chest','gem']+list(I)):
    m=Image.open(('pack/' if i<7 else 'own/')+n+'.png').convert('RGBA').resize((180,180),3);o.paste(m,(i%7*200+10,i//7*200+10),m)
o.save(os.environ['TEMP']+'/own.png')
