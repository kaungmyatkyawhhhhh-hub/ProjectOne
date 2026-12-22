// Watch a TikTok at EVERY frame (30 fps) inside the built-in browser. Nothing is saved to disk. (22 Dec 2026)
// 1. Open the link, run this file with the javascript tool. 2. Wait until __R.n exists, then run __par(12) and poll __P.st until "done" (~7 frames/s even when the pane is hidden).
// 3. await __sh([frame numbers], columns) draws numbered frames; screenshot them. 90 frames in 15 columns fit one shot. __pick(th) = only the frames that changed.
// 4. __R.audio = level per 0.5 s and hits (measured, not heard); __R.vtt = TikTok's own captions.

window.__R={state:'start'};
(async()=>{const R=window.__R;try{
const el=document.getElementById('__UNIVERSAL_DATA_FOR_REHYDRATION__');
const it=JSON.parse(el.textContent).__DEFAULT_SCOPE__['webapp.video-detail'].itemInfo.itemStruct;
R.meta={desc:it.desc,date:new Date(it.createTime*1000).toISOString().slice(0,10),author:it.author.uniqueId,followers:it.authorStats&&it.authorStats.followerCount,stats:it.stats,music:it.music&&it.music.title+' / '+it.music.authorName,dur:it.video.duration,size:[it.video.width,it.video.height],subs:(it.video.subtitleInfos||[]).map(s=>s.LanguageCodeName+':'+s.Source),images:it.imagePost?it.imagePost.images.length:0};
document.querySelectorAll('video').forEach(v=>{try{v.pause();v.muted=true}catch(e){}});
R.vtt='';const si=(it.video.subtitleInfos||[]);const s0=si.find(s=>/eng/i.test(s.LanguageCodeName))||si[0];if(s0){try{R.vtt=await(await fetch(s0.Url)).text()}catch(e){R.vtt='ERR '+e}}
const buf=await(await fetch(it.video.playAddr,{credentials:'include'})).arrayBuffer();R.bytes=buf.byteLength;
const blob=new Blob([buf.slice(0)],{type:'video/mp4'});
const ac=new AudioContext();const ab=await ac.decodeAudioData(buf);const x=ab.getChannelData(0),sr=ab.sampleRate;
const lv=[];for(let s=0;s<x.length/sr;s+=.5){let e=0,z=0,c=0;for(let i=Math.floor(s*sr);i<Math.min(x.length,(s+.5)*sr);i++){e+=x[i]*x[i];if(i&&x[i]*x[i-1]<0)z++;c++}lv.push([Math.round(10*Math.log10(e/c+1e-9)),Math.round(z/c*sr/2)])}
const h=480,en=[];for(let f=0;f<x.length/h-1;f++){let e=0;for(let i=0;i<h;i++){const d=x[f*h+i]-(x[f*h+i-1]||0);e+=d*d}en.push(Math.log(1+1e4*e/h))}
const on=[];for(let f=4;f<en.length-2;f++){const b=(en[f-1]+en[f-2]+en[f-3])/3;if(en[f]-b>1.1&&en[f]>=en[f+1]-.2&&(!on.length||f*h/sr-on[on.length-1]>.09))on.push(+(f*h/sr).toFixed(2))}
R.audio={dur:+ab.duration.toFixed(2),level:lv,onsets:on};
const v=document.createElement('video');v.muted=true;v.playsInline=true;v.preload='auto';v.src=URL.createObjectURL(blob);await new Promise((a,b)=>{v.onloadeddata=a;v.onerror=()=>b('verr')});window.__v2=v;
const port=v.videoHeight>v.videoWidth,W=port?270:480,H=Math.round(W*v.videoHeight/v.videoWidth);const cv=new OffscreenCanvas(W,H),g=cv.getContext('2d',{willReadFrequently:true});
const fps=30,n=Math.floor(v.duration*fps),F=[],D=[];let pv=null;R.n=n;
for(let i=0;i<n;i++){v.currentTime=i/fps+.004;await new Promise(r=>{v.onseeked=r});g.drawImage(v,0,0,W,H);const a=g.getImageData(0,0,W,H).data;const y=new Uint8Array(Math.ceil(a.length/16));let s=0;for(let p=0,q=0;p<a.length;p+=16,q++){y[q]=(a[p]*3+a[p+1]*6+a[p+2])/10;if(pv)s+=Math.abs(y[q]-pv[q])}D.push(pv?+(s/y.length).toFixed(1):0);pv=y;F.push(await cv.convertToBlob({type:'image/jpeg',quality:.8}));R.i=i}
window.__F={F,D,n,fps,W,H};const cuts=[];for(let i=1;i<n-1;i++){const l=(D[i-1]+D[i+1])/2;if(D[i]>14&&D[i]>3*l+4)cuts.push(+(i/fps).toFixed(2))}
let same=0;D.forEach(d=>{if(d<.3)same++});R.video={dur:v.duration,size:[v.videoWidth,v.videoHeight],cuts,still:same};R.state='done'}catch(e){R.state='err';R.err=String(e&&e.stack||e)}})();
window.__sh=async(ids,cols,wd)=>{const f=window.__F;let o=document.getElementById('__ov');if(!o){o=document.createElement('canvas');o.id='__ov';o.style.cssText='position:fixed;left:0;top:0;z-index:2147483647;background:#222';document.documentElement.appendChild(o)}
const TW=wd||innerWidth,cw=Math.floor(TW/cols),ch=Math.round(cw*f.H/f.W),rows=Math.ceil(ids.length/cols);o.width=cols*cw;o.height=rows*ch;o.style.width=o.width+'px';o.style.height=o.height+'px';const g=o.getContext('2d');
for(let k=0;k<ids.length;k++){if(ids[k]>=f.n)break;const b=await createImageBitmap(f.F[ids[k]]);const x=(k%cols)*cw,y=Math.floor(k/cols)*ch;g.drawImage(b,x,y,cw,ch);b.close();g.fillStyle='rgba(0,0,0,.65)';g.fillRect(x,y,34,12);g.fillStyle='#0f0';g.font='10px monospace';g.fillText((ids[k]/30).toFixed(2),x+2,y+9)}return[o.width,o.height,innerWidth,innerHeight]};
window.__pick=(th)=>{const f=window.__F,out=[0];let acc=0;for(let i=1;i<f.n;i++){acc+=f.D[i];if(acc>=th){out.push(i);acc=0}}return out};

window.__par=async(K)=>{const v0=window.__v2,n=window.__R.n,port=v0.videoHeight>v0.videoWidth,W=port?270:480,H=Math.round(W*v0.videoHeight/v0.videoWidth);const F=new Array(n),G=new Array(n);const P=window.__P={st:'run',c:0,n};
await Promise.all([...Array(K).keys()].map(async w=>{const v=document.createElement('video');v.muted=true;v.playsInline=true;v.preload='auto';v.src=v0.src;await new Promise(r=>v.onloadeddata=r);const cv=new OffscreenCanvas(W,H),g=cv.getContext('2d',{willReadFrequently:true});
for(let i=Math.floor(w*n/K);i<Math.floor((w+1)*n/K);i++){await new Promise(r=>{v.onseeked=r;v.currentTime=i/30+.004});g.drawImage(v,0,0,W,H);const a=g.getImageData(0,0,W,H).data,y=new Uint8Array(Math.ceil(a.length/16));for(let p=0,q=0;p<a.length;p+=16,q++)y[q]=(a[p]*3+a[p+1]*6+a[p+2])/10;G[i]=y;F[i]=await cv.convertToBlob({type:'image/jpeg',quality:.8});P.c++}v.removeAttribute('src');v.load()}));
const D=[0];for(let i=1;i<n;i++){let s=0;for(let q=0;q<G[i].length;q++)s+=Math.abs(G[i][q]-G[i-1][q]);D.push(+(s/G[i].length).toFixed(1))}
window.__F={F,D,n,fps:30,W,H};const cuts=[];for(let i=1;i<n-1;i++){const l=(D[i-1]+D[i+1])/2;if(D[i]>14&&D[i]>3*l+4)cuts.push(+(i/30).toFixed(2))}window.__R.video={dur:v0.duration,size:[v0.videoWidth,v0.videoHeight],cuts,still:D.filter(d=>d<.3).length};P.st='done'};
