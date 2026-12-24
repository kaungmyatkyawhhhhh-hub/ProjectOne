# City Legends icon set: real things in gold, steel, glass. python ic.py -> svg/*.svg + sheet
import os,math,subprocess,json
os.makedirs('svg',exist_ok=True)
DEF='''<defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff0b8"/><stop offset=".35" stop-color="#ffc743"/><stop offset=".72" stop-color="#ee9516"/><stop offset="1" stop-color="#b8650a"/></linearGradient>
<linearGradient id="gh" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#c97a10"/><stop offset=".28" stop-color="#ffe9a3"/><stop offset=".6" stop-color="#ffb52e"/><stop offset="1" stop-color="#b4600a"/></linearGradient>
<linearGradient id="gd" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#e08d18"/><stop offset="1" stop-color="#8f4a05"/></linearGradient>
<linearGradient id="s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset=".45" stop-color="#c3cad8"/><stop offset="1" stop-color="#6c7689"/></linearGradient>
<linearGradient id="d" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5b657c"/><stop offset=".5" stop-color="#2d3445"/><stop offset="1" stop-color="#171b26"/></linearGradient>
<linearGradient id="d2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8d98b2"/><stop offset="1" stop-color="#3a4359"/></linearGradient><linearGradient id="gl" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#c8ecff"/><stop offset=".45" stop-color="#4b9fe0"/><stop offset="1" stop-color="#123a6b"/></linearGradient>
<linearGradient id="r" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff8a80"/><stop offset=".4" stop-color="#ee3a44"/><stop offset="1" stop-color="#94101f"/></linearGradient>
<linearGradient id="n" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#a8f5bf"/><stop offset=".45" stop-color="#3fc873"/><stop offset="1" stop-color="#14713a"/></linearGradient>
<linearGradient id="b" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7cc0ff"/><stop offset=".5" stop-color="#2a6fe0"/><stop offset="1" stop-color="#123479"/></linearGradient>
<linearGradient id="w" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#cfd6e4"/></linearGradient>
<linearGradient id="k" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#eebf85"/><stop offset="1" stop-color="#c08545"/></linearGradient>
<filter id="sh" x="-20%" y="-20%" width="140%" height="150%"><feDropShadow dx="0" dy="3" stdDeviation="2.4" flood-color="#000" flood-opacity=".6"/></filter></defs>'''
E='stroke="#0b0d14" stroke-width="1.6" stroke-linejoin="round"'
def p(d,f,x=E): return f'<path d="{d}" fill="{f}" {x}/>'
def hi(d,w=2.2,o=.8): return f'<path d="{d}" fill="none" stroke="#fff" stroke-width="{w}" stroke-linecap="round" opacity="{o}"/>'
def c(x,y,r,f,x2=E): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{f}" {x2}/>'
def rr(x,y,w,h,r,f,x2=E): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{f}" {x2}/>'
def poly(cx,cy,R,rn,n,a0=-90): return 'M'+'L'.join(f'{cx+(R if i%2==0 else rn)*math.cos(math.radians(a0+i*180/n)):.1f} {cy+(R if i%2==0 else rn)*math.sin(math.radians(a0+i*180/n)):.1f}' for i in range(2*n))+'Z'
I={}
I['cars']=(rr(8,66,19,20,4,'#1b1e27')+rr(73,66,19,20,4,'#1b1e27')
 +p('M8 42L20 40V47H10Z','url(#gd)')+p('M92 42L80 40V47H90Z','url(#gd)')
 +p('M18 47L32 26Q35 22 42 22H58Q65 22 68 26L82 47Z','url(#g)')+p('M25 46L36 29.500Q38 27 42 27H58Q62 27 64 29.500L75 46Z','url(#gl)')+'<path d="M42 27L31 46H42L51 27Z" fill="#fff" opacity=".38"/>'
 +p('M8 54Q12 45 24 45H76Q88 45 92 54L97 64V74Q96 79 90 79H10Q4 79 3 74V64Z','url(#g)')+hi('M15 50.500Q20 48.500 27 48.500H73Q80 48.500 85 50.500')
 +'<path d="M36 47L41 60H59L64 47" fill="none" stroke="#b8650a" stroke-width="1.800"/>'
 +p('M27 66H73L67 77H33Z','#12151d')+'<path d="M31 70H69M34 74H66" stroke="#566079" stroke-width="1.700"/>'
 +p('M8 57L31 62.500L27 67L10 65.500Z','url(#w)')+p('M92 57L69 62.500L73 67L90 65.500Z','url(#w)')+'<path d="M11 60L26 63.800M89 60L74 63.800" stroke="#8fd0ff" stroke-width="2"/>'
 +p('M6 70H20L23 77H11Q7 76 6 70Z','#12151d')+p('M94 70H80L77 77H89Q93 76 94 70Z','#12151d'))
I['dealer']='<g transform="rotate(-38 50 50)">'+p('M46 50H54V94L50 98L46 94V90L49 88L46 85V80L49 78L46 75Z','url(#s)')+c(50,8,9,'none','stroke="#0b0d14" stroke-width="8"')+c(50,8,9,'none','stroke="url(#gh)" stroke-width="5"')+rr(31,14,38,46,13,'url(#gh)')+rr(35,18,30,38,10,'url(#d)')+hi('M39 27Q40 21.500 46 21.500H54',2,.6)+c(50,30,5.500,'url(#g)')+rr(42.500,39,15,4.600,2.300,'#8f99ae','')+rr(42.500,46.500,15,4.600,2.300,'#8f99ae','')+'</g>'
I['shop']=(p('M36 34V24C36 6 64 6 64 24V34','none','stroke="#0b0d14" stroke-width="8.500"')+p('M36 34V24C36 6 64 6 64 24V34','none','stroke="url(#s)" stroke-width="5"')
 +p('M20 31H80L87 86Q87 92 81 92H19Q13 92 13 86Z','url(#g)')+p('M80 31L87 86Q87 92 81 92H70L68 31Z','url(#gd)','opacity=".55"')+hi('M23.500 35H64')+p('M15.500 60H84.500L86.300 74H13.700Z','url(#d)')+p(poly(50,67,9,4,5),'url(#g)','')+c(36,40,2.600,'#5a3206')+c(64,40,2.600,'#5a3206'))
I['race']='<g transform="rotate(9 50 50)">'+(lambda f:f)('<clipPath id="fc"><path d="M26 12Q42 4 57 12T92 11V56Q76 64 61 56T26 57Z"/></clipPath>'+p('M26 12Q42 4 57 12T92 11V56Q76 64 61 56T26 57Z','#f6f8fc')+'<g clip-path="url(#fc)">'+''.join(f'<rect x="{26+i*11}" y="{4+j*11}" width="11" height="11" fill="#161a24"/>' for i in range(7) for j in range(6) if (i+j)%2==0)+'<path d="M48 0H60V70H46Z" fill="#000" opacity=".22"/><path d="M30 0H44V70H30Z" fill="#fff" opacity=".28"/></g>'+rr(18,6,7.500,88,3.700,'url(#gh)')+c(21.700,7,6.500,'url(#g)'))+'</g>'
I['homes']=(p('M18 46L50 20L82 46V88H18Z','url(#w)')+p('M50 9L95 45L88 53L50 23L12 53L5 45Z','url(#g)')+hi('M13 44.500L50 14.500L86 43.500')+p('M70 14H80V32L70 24Z','url(#gd)')
 +rr(25,58,28,30,2,'url(#d)')+'<path d="M27 65H51M27 72H51M27 79H51" stroke="#8a94a9" stroke-width="1.800"/>'+rr(60,55,15,14,2,'#ffe27a')+'<path d="M67.500 55V69M60 62H75" stroke="#a85f0a" stroke-width="1.800"/>'+rr(60,74,15,14,1,'url(#gd)'))
I['jobs']=(p('M50 8L91 27V72L50 94L9 72V27Z','url(#k)')+p('M50 8L91 27L50 47L9 27Z','#f6d3a0')+p('M50 47L91 27V72L50 94Z','#a56c33')+p('M29.500 17.500L70.500 37V52L61 57V42L20 22Z','url(#g)')+hi('M13 28.500L49 46',1.800,.6)+rr(17,58,20,12,2,'url(#w)','transform="skewY(27) translate(0 -16)"'))
I['map']=(p('M6 30L35 18L65 30L94 18V78L65 90L35 78L6 90Z','#bfe8c6')+p('M35 18L65 30V90L35 78Z','#8fd0a0')+p('M65 30L94 18V78L65 90Z','#c9ecd0')+'<path d="M6 70Q22 52 35 60T65 62T94 48" fill="none" stroke="#4aa3ea" stroke-width="8"/><path d="M14 38L35 46L65 48L88 34" fill="none" stroke="#fff" stroke-width="4.500"/>'
 +p('M50 70Q28 44 28 28A22 22 0 0 1 72 28Q72 44 50 70Z','url(#g)')+c(50,28,9.500,'url(#d)')+hi('M34 26Q36 14 47 11'))
I['trophy']=(p('M27 18H10Q8 46 34 50L32 42Q19 40 19 26H27ZM73 18H90Q92 46 66 50L68 42Q81 40 81 26H73Z','url(#gd)')+p('M24 8H76Q77 52 57 60V70H43V60Q23 52 24 8Z','url(#gh)')+p('M22 6H78V14H22Z','url(#g)')+p(poly(50,33,13,5.600,5),'url(#w)')+p('M36 69H64L68 79H32Z','url(#g)')+rr(24,78,52,16,3,'url(#d)')+rr(38,82.500,24,7,1.500,'url(#g)',''))
t=''.join(f'<rect x="43" y="3" width="14" height="20" rx="3.500" transform="rotate({a} 50 50)" fill="url(#s)" {E}/>' for a in range(0,360,45))
I['settings']=t+c(50,50,34,'url(#s)')+c(50,50,24,'url(#d)')+c(50,50,14,'url(#g)')+c(50,50,6.500,'#12151d')+hi('M24 41Q29 26 45 22')
I['gift']=(rr(14,44,72,48,5,'url(#d2)')+rr(9,30,82,17,4,'#a4aec6')+hi('M14 33.500H86',1.800,.5)+rr(42,30,16,62,0,'url(#gh)')+p('M50 30C32 32 20 24 24 14C28 5 44 10 50 28C56 10 72 5 76 14C80 24 68 32 50 30Z','url(#g)')+p('M46 25C38 26 30 22 32 17C35 13 42 17 46 25ZM54 25C62 26 70 22 68 17C65 13 58 17 54 25Z','#8f4a05','')+rr(43,22,14,11,4,'url(#g)'))
def note(y): return p(f'M8 {y}L58 {y-18}L94 {y}L44 {y+19}Z','url(#n)')+p(f'M8 {y}L44 {y+19}V{y+27}L8 {y+8}Z','#2f9d59')+p(f'M94 {y}L44 {y+19}V{y+27}L94 {y+8}Z','#1b7a40')
I['cash']=note(66)+note(52)+note(38)+f'<ellipse cx="51" cy="38.500" rx="13" ry="7" fill="#e9fff0" stroke="#14713a" stroke-width="1.500"/><path d="M51 33.500V43.500M55 36Q51 33.500 48 36T51 38.500T54 41T47 41" stroke="#14713a" stroke-width="2" fill="none"/>'+p('M22 33L30 30L66 49V77L58 80V52Z','url(#g)')
cr='M12 76L6 32L29 50L50 14L71 50L94 32L88 76Z'
I['vip']=p('M18 74Q50 40 82 74Z','url(#r)')+p(cr,'url(#g)')+hi('M10 38L28 54L50 20')+c(6.500,30,6,'url(#g)')+c(50,12,7,'url(#g)')+c(93.500,30,6,'url(#g)')+p('M11 74H89L86 91H14Z','url(#gh)')+c(50,82.500,5.500,'url(#r)')+c(30,82.500,4,'url(#w)')+c(70,82.500,4,'url(#w)')
I['police']=p('M50 5Q66 16 88 16Q92 66 50 95Q8 66 12 16Q34 16 50 5Z','url(#g)')+p('M50 14Q64 23 80.500 24Q82 60 50 84.500Q18 60 19.500 24Q36 23 50 14Z','url(#b)')+p(poly(50,47,20,8.600,5),'url(#w)')+hi('M17 21Q34 20 49 10.500')
I['phone']='<g transform="rotate(8 50 50)">'+rr(24,4,52,92,11,'url(#gh)')+rr(27.500,7.500,45,85,8.500,'#0e1119')+rr(30.500,14,39,68,4,'url(#gl)')+''.join(rr(35+i*11,20+j*11,8,8,2,['#ffc743','#fff','#5be08e','#ee3a44'][(i+j)%4],'') for i in range(3) for j in range(3))+rr(35,64,30,9,3,'#fff','opacity=".35"')+rr(43,86,14,2.600,1.300,'#8f99ae','')+'</g>'
I['menu']=''.join(rr(x,y,39,39,10,f)+hi(f'M{x+8} {y+6}H{x+29}',2.4,.65) for x,y,f in((8,8,'url(#g)'),(53,8,'url(#s)'),(8,53,'url(#s)'),(53,53,'url(#g)')))
def cont():
    f=p('M6 34L62 50V88L6 68Z','url(#o)')+p('M62 50L94 36V70L62 88Z','#b4440a')+p('M6 34L40 22L94 36L62 50Z','#ffb06a')
    for i in range(1,9): f+=f'<path d="M{6+i*6.200:.1f} {36+i*1.770:.1f}V{67+i*2.200:.1f}" stroke="#8f3300" stroke-width="2"/>'
    return '<linearGradient id="o" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff9a4a"/><stop offset="1" stop-color="#d1500a"/></linearGradient>'+f+p('M6 48L62 65V73L6 55Z','url(#b)','')+'<path d="M70 48V83M78 44.500V79M86 41V75" stroke="#f2d3bd" stroke-width="2.200"/>'+hi('M8 34L62 49.500L93 36',1.600,.6)
I['crates']=cont()
for n,b in I.items(): open(f'svg/{n}.svg','w').write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="-3 -3 106 108" width="512" height="522">{DEF}<g filter="url(#sh)">{b}</g></svg>')
if __name__=='__main__':
    S=os.getcwd().replace('\\','/')
    h='<body style="margin:0;background:#12151e;font:700 20px Arial;color:#fff"><div style="display:grid;grid-template-columns:repeat(8,190px)">'+''.join(f'<div style="text-align:center;padding:14px 0"><img src="svg/{n}.svg" width=150><img src="svg/{n}.svg" width=34 style="margin-left:4px"><br>{n}</div>' for n in I)+'</div>'
    open('sheet.html','w').write(h)
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files',f'--user-data-dir={S}/prof','--window-size=1530,500',f'--screenshot={S}/sheet.png',f'file:///{S}/sheet.html'],capture_output=True,timeout=30)
    print(len(I))
