import json,sys,os,subprocess,gzip,time,urllib.request
import numpy as np
from concurrent.futures import ThreadPoolExecutor
S=os.path.dirname(os.path.abspath(__file__));R=48000
def ff():
    import shutil
    if shutil.which('ffmpeg'): return 'ffmpeg'
    import imageio_ffmpeg;return imageio_ffmpeg.get_ffmpeg_exe()
FF=ff()
def get(ids):
    os.makedirs(S+'/au',exist_ok=True)
    ids=[i for i in ids if not os.path.exists(f'{S}/au/{i}')]
    for k in range(0,len(ids),25):
        req=urllib.request.Request('https://assetdelivery.roblox.com/v1/assets/batch',json.dumps([{"requestId":str(i),"assetId":int(i)} for i in ids[k:k+25]]).encode(),{'content-type':'application/json'})
        for t in range(5):
            try: r=json.load(urllib.request.urlopen(req,timeout=30));break
            except Exception as e: time.sleep(5*(t+1))
        else: print('batch failed');continue
        def dl(x):
            if 'location' not in x: print('no',x);return
            for t in range(6):
                try: b=urllib.request.urlopen(x['location'],timeout=60).read();break
                except Exception: time.sleep(1.5*(t+1))
            else: print('no file',x['requestId']);return
            if b[:2]==b'\x1f\x8b': b=gzip.decompress(b)
            open(f"{S}/au/{x['requestId']}",'wb').write(b)
        with ThreadPoolExecutor(3) as ex: list(ex.map(dl,r))
def load(i):
    p=subprocess.run([FF,'-hide_banner','-nostdin','-i',f'{S}/au/{i}','-f','f32le','-ac','1','-ar',str(R),'-'],capture_output=True)
    k=1 if b' mono' in p.stderr.split(b'Output #')[0] else 0.7071 # ffmpeg adds two channels at 0.707, the mean is 3 dB less
    return np.frombuffer(p.stdout,'<f4').reshape(-1,1).astype(float)*k
def db(v): return 10*np.log10(v+1e-12)
def measure(i):
    x=load(i);n=len(x);w=96 # 2 ms
    e=(x**2).mean(1);m=n//w;f=e[:m*w].reshape(m,w).mean(1);fd=db(f);top=fd.max();l=int(fd.argmax())
    on=np.where(fd>top-20)[0];ends=np.where(fd>top-35)[0]
    # onsets: rise of 10 dB over the 30 ms before, within 16 dB of the top, 40 ms apart
    hits=[];sm=fd
    for k in range(m):
        if sm[k]>top-14 and sm[k]>sm[max(0,k-15):max(1,k-3)].mean()+9 and (not hits or k*2-hits[-1]>40): hits.append(k*2)
    a=int(on[0])*w;seg=x[a:a+int(.35*R)].mean(1);P=np.abs(np.fft.rfft(seg*np.hanning(len(seg)*2)[len(seg):]))**2;fr=np.fft.rfftfreq(len(seg),1/R);T=P.sum()+1e-12
    def win(t0,t1): return round(float(db(e[a+int(t0*R):a+int(t1*R)].mean() if a+int(t0*R)<n else 0)-top),1)
    return dict(sec=round(n/R,3),starts=round(on[0]*.002,3),loudest=round(l*.002,3),ends=round(ends[-1]*.002,3),peak_db=round(float(20*np.log10(abs(x).max()+1e-9)),1),rms_db=round(float(top),1),low=round(float(P[fr<250].sum()/T),2),mid=round(float(P[(fr>=250)&(fr<2500)].sum()/T),2),high=round(float(P[fr>=2500].sum()/T),2),hits=[round(h/1000,3) for h in hits[:14]],decay=[win(.05,.1),win(.15,.2),win(.3,.4),win(.6,.8),win(1,1.2)])
if __name__=='__main__':
    ids=[a.split(':')[0] for a in sys.argv[1:]];get(ids)
    M=json.load(open(S+'/m.json')) if os.path.exists(S+'/m.json') else {}
    names=json.load(open(S+'/db.json',encoding='utf-8'))
    for i in ids:
        try: r=M.get(i) or measure(i)
        except Exception as ex: print(i,'FAIL',ex);continue
        M[i]=r;print(i,names.get(i,{}).get('name','')[:34],r['sec'],'st',r['starts'],'ld',r['loudest'],'en',r['ends'],'rms',r['rms_db'],'pk',r['peak_db'],'lmh',r['low'],r['mid'],r['high'],'dec',r['decay'],'hits',r['hits'])
    json.dump(M,open(S+'/m.json','w'))
