import struct,sys,json,collections
def lz4(s,n):
    o=bytearray();i=0
    while i<len(s):
        t=s[i];i+=1;l=t>>4
        if l==15:
            while 1:
                b=s[i];i+=1;l+=b
                if b!=255:break
        o+=s[i:i+l];i+=l
        if i>=len(s):break
        d=s[i]|s[i+1]<<8;i+=2;m=t&15
        if m==15:
            while 1:
                b=s[i];i+=1;m+=b
                if b!=255:break
        m+=4;p=len(o)-d
        for k in range(m):o.append(o[p+k])
    assert len(o)==n,(len(o),n);return bytes(o)
def il(b,n,w=4): return [int.from_bytes(bytes(b[i+j*n] for j in range(w)),'big') for i in range(n)]
zz=lambda v:(v>>1)^-(v&1)
def refs(b,n):
    r=[];a=0
    for v in il(b,n):a+=zz(v);r.append(a)
    return r
def rf(v): v=((v>>1)|((v&1)<<31))&0xffffffff;return struct.unpack('>f',struct.pack('>I',v))[0]
def load(f):
    d=open(f,'rb').read();assert d[:8]==b'<roblox!';i=32;C={};inst={};par={};props=collections.defaultdict(dict);kinds=collections.Counter()
    while i<len(d):
        k=d[i:i+4].rstrip(b'\0').decode();c,u,_=struct.unpack('<III',d[i+4:i+16]);i+=16;raw=d[i:i+(c or u)];i+=c or u
        if c:
            assert raw[:4]!=b'\x28\xb5\x2f\xfd','zstd';raw=lz4(raw,u)
        kinds[k]+=1
        if k=='INST':
            t,l=struct.unpack('<II',raw[:8]);n=raw[8:8+l].decode();cnt=struct.unpack('<I',raw[9+l:13+l])[0];R=refs(raw[13+l:13+l+4*cnt],cnt);C[t]=(n,R)
            for r in R:inst[r]=n
        elif k=='PROP':
            t,l=struct.unpack('<II',raw[:8]);p=raw[8:8+l].decode();n,R=C[t];T=raw[8+l] if len(raw)>8+l else 0;b=raw[9+l:];N=len(R)
            try:
                if T==1:
                    j=0;V=[]
                    for _ in R:
                        q=struct.unpack('<I',b[j:j+4])[0];V.append(b[j+4:j+4+q]);j+=4+q
                elif T==2:V=list(b[:N])
                elif T==3:V=[zz(x) for x in il(b,N)]
                elif T==4:V=[rf(x) for x in il(b,N)]
                elif T==0x12:V=il(b,N)
                else:V=None
            except Exception as e:V=None
            if V:
                for r,v in zip(R,V):props[r][p]=v
        elif k=='PRNT':
            n=struct.unpack('<I',raw[1:5])[0];a=refs(raw[5:5+4*n],n);e=refs(raw[5+4*n:],n);par.update(zip(a,e))
        elif k=='END':break
    return d,C,inst,par,props,kinds
