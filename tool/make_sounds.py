"""Synthesises every sound in assets/audio from scratch (no recordings, no samples).
Each file fades in/out over FADE s; the app overlaps two players, so loops never click.
Run: python3 tool/make_sounds.py [name ...]   (needs numpy, scipy, ffmpeg)"""
import sys, subprocess, zlib, os
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
SR=44100; FADE=4.0
OUT=os.path.join(os.path.dirname(__file__),'..','assets','audio')
R=None
def n(d): return int(d*SR)
def T(d): return np.arange(n(d))/SR
def white(d): return R.standard_normal((n(d),2))
def colored(d,p):
    N=n(d); X=np.fft.rfft(R.standard_normal((N,2)),axis=0); f=np.fft.rfftfreq(N,1/SR); f[0]=f[1]
    g=f**(-p/2); g[f<25]=0; y=np.fft.irfft(X*g[:,None],N,axis=0); return y/y.std()
def bp(x,lo,hi,o=2):
    if lo<=0: s=butter(o,hi,'low',fs=SR,output='sos')
    elif hi>=SR/2: s=butter(o,lo,'high',fs=SR,output='sos')
    else: s=butter(o,[lo,hi],'band',fs=SR,output='sos')
    return sosfilt(s,x,axis=0)
def lfo(d,rate,lo=0.,hi=1.):
    """smooth random curve between lo and hi, changing about `rate` times a second"""
    k=max(4,int(d*rate)+3); y=R.random(k); x=np.linspace(0,k-1.001,n(d)); i=x.astype(int); f=x-i; f=f*f*(3-2*f)
    return (lo+(hi-lo)*(y[i]*(1-f)+y[np.minimum(i+1,k-1)]*f))[:,None]
def norm(x): return x/(x.std()+1e-9)
def put(o,s,t,g=1.,pan=0.):
    i=int(t*SR); e=min(len(o),i+len(s))
    if i<0 or e<=i: return
    a=(pan+1)*np.pi/4; o[i:e,0]+=s[:e-i]*g*np.cos(a); o[i:e,1]+=s[:e-i]*g*np.sin(a)
def reverb(x,sec=1.8,mix=.25,dark=4000):
    t=T(sec); ir=R.standard_normal((len(t),2))*np.exp(-6*t/sec)[:,None]; ir=bp(ir,150,dark); ir/=np.sqrt((ir**2).sum(0))
    w=np.stack([fftconvolve(x[:,c],ir[:,c])[:len(x)] for c in (0,1)],1); return x*(1-mix)+w*mix
def tone(f,d,partials,att=.003):
    """struck body: partials = (ratio, amp, decay seconds)"""
    t=T(d); y=sum(a*np.sin(2*np.pi*f*r*t+R.random()*6.28)*np.exp(-t/dc) for r,a,dc in partials)
    return y*np.minimum(1,t/att)*np.minimum(1,(d-t)/.05)
def times(d,gap,jit=.5):
    t=R.random()*gap; out=[]
    while t<d: out.append(t); t+=gap*(1+jit*(2*R.random()-1))
    return out
def drops(d,rate,flo,fhi,dec=(.004,.02),amp=1.2):
    """many short resonant ticks, for rain hitting a surface"""
    o=np.zeros((n(d),2)); bank=[]
    for _ in range(60):
        f=np.exp(R.uniform(np.log(flo),np.log(fhi))); dc=R.uniform(*dec); t=T(dc*6)
        bank.append(np.sin(2*np.pi*f*t)*np.exp(-t/dc))
    for _ in range(int(rate*d)): put(o,bank[R.integers(60)],R.random()*d,R.lognormal(-1,amp*.7),R.uniform(-.9,.9))
    return o
def rainbed(d,lo=400,hi=9000): return norm(bp(colored(d,.8),lo,hi))*lfo(d,.3,.8,1.1)
def chirps(d,f,pulses,pl,gap,rest,voices,jit=.04):
    o=np.zeros((n(d),2))
    for v in range(voices):
        fv=f*(1+R.normal()*jit); pan=R.uniform(-.9,.9); g=R.uniform(.25,1); t=T(pl); p=np.sin(np.pi*t/pl)**2*np.sin(2*np.pi*fv*t)
        s=np.zeros(n(pulses*gap+pl))
        for k in range(pulses): i=n(k*gap); s[i:i+len(p)]+=p*(.6+.4*k/pulses)
        for t0 in times(d,rest,.25): put(o,s,t0,g,pan)
    return o

def rain(d): return rainbed(d)*.8+norm(drops(d,260,1800,7000))*.35
def heavy_rain(d):
    y=norm(bp(colored(d,1.1),150,8000))*lfo(d,.4,.8,1.15)+norm(drops(d,400,900,5000))*.4
    for t0 in (9,31):
        L=9; t=T(L); r=norm(bp(colored(L,2),30,220))*(np.minimum(1,t/.9)*np.exp(-t/2.6))[:,None]*lfo(L,3,.3,1); i=n(t0); y[i:i+len(r)]+=r*2.2
    return y
def waves(d):
    o=np.zeros((n(d),2)); a=norm(bp(colored(d,1.2),60,900)); b=norm(bp(colored(d,.6),900,8000)); e=np.zeros(n(d)); h=np.zeros(n(d))
    for t0 in np.arange(-6,d,8.3):
        c=t0+R.uniform(-.8,.8)+4; t=T(d)-c; g=R.uniform(.7,1.1)
        e+=g*np.where(t<0,np.exp(-(t/2.2)**2),np.exp(-t/2.4)); h+=g*np.where(t<0,np.exp(-(t/.8)**2),np.exp(-t/1.9))
    return a*(.18+e)[:,None]+b*(.05+.75*h)[:,None]
def stream(d):
    y=norm(bp(colored(d,1),300,5000))*.5
    o=np.zeros((n(d),2))
    for _ in range(int(d*55)):
        f=np.exp(R.uniform(np.log(350),np.log(1900))); L=R.uniform(.02,.09); t=T(L); put(o,np.sin(2*np.pi*(f*t+f*R.uniform(1,5)*t*t))*np.sin(np.pi*t/L)**2,R.random()*d,R.lognormal(-1,.8),R.uniform(-.8,.8))
    return y+norm(o)*.8
def wind(d):
    y=norm(bp(colored(d,1.6),60,700))*lfo(d,.25,.35,1.3)
    for lo,hi in ((380,520),(620,840),(950,1250)): y+=norm(bp(white(d),lo,hi,2))*lfo(d,.3,0,.32)**1.5
    return y
def campfire(d):
    y=norm(bp(colored(d,1.7),50,900))*lfo(d,1.5,.4,.9)
    o=np.zeros((n(d),2))
    for _ in range(int(d*13)):
        L=R.uniform(.003,.022); s=R.standard_normal(n(L*5))*np.exp(-T(L*5)[:n(L*5)]/L); s=bp(s,R.uniform(600,1800),R.uniform(3000,8000),1); put(o,s,R.random()*d,R.lognormal(-1.2,1.1),R.uniform(-.7,.7))
    return y*.7+norm(o)*.65
def fan(d):
    t=T(d); y=norm(bp(colored(d,1.2),90,3500))*(1+.10*np.sin(2*np.pi*14.6*t))[:,None]*lfo(d,.12,.9,1.05)
    h=sum(a*np.sin(2*np.pi*f*t) for f,a in ((58.5,.35),(117,.2),(175.5,.08))); return y+h[:,None]*.6
def white_noise(d): return bp(white(d),60,15000)
def pink_noise(d): return colored(d,1)
def brown_noise(d): return colored(d,2)
def window_rain(d):
    return norm(bp(rainbed(d),100,1700))*.7+norm(drops(d,34,500,2600,(.006,.03)))*.65+norm(bp(colored(d,2),40,200))*.12
def tin_roof(d):
    bed=norm(bp(colored(d,.9),500,6500))*lfo(d,.4,.7,1.15); hit=drops(d,480,700,4200,(.008,.05)); body=bp(hit,250,1100)
    return bed*.45+norm(hit)*.75+norm(body)*.35
def paddy_frogs(d):
    o=norm(chirps(d,4300,3,.02,.035,.55,9))*.16
    q=np.zeros((n(d),2))
    for v in range(9):
        f=R.uniform(260,900); pan=R.uniform(-.9,.9); g=R.uniform(.25,1); L=R.uniform(.12,.3); t=T(L); rate=R.uniform(28,60)
        s=np.sign(np.sin(2*np.pi*f*t))*np.exp(-((t*rate)%1)*3)*np.sin(np.pi*t/L); s=bp(s,f*.8,f*3.2,1)
        for t0 in times(d,R.uniform(.7,2.6),.5): put(q,s,t0,g,pan)
    return reverb(o+norm(q)*.55,1.2,.25)+norm(bp(colored(d,1.4),80,900))*.12
def furin(d):
    o=norm(bp(colored(d,1.5),80,800))*lfo(d,.3,.1,.35)*.5; q=np.zeros((n(d),2))
    for t0 in times(d,3.2,.7):
        for k in range(R.integers(1,4)): put(q,tone(R.choice([2093,2349,2637]),3.5,((1,1,1.3),(2.74,.35,.6),(5.2,.12,.2))),t0+k*R.uniform(.12,.4),R.uniform(.3,1),R.uniform(-.4,.4))
    return o+norm(reverb(q,2.2,.3,9000))*.4
def shishi_odoshi(d):
    y=norm(stream(d))*.33; o=np.zeros((n(d),2))
    for t0 in (6,18.5,31,43):
        if t0<d: put(o,tone(410,.9,((1,1,.07),(2.6,.6,.04),(5.1,.3,.015),(.5,.5,.1)),.001),t0,1,-.15); put(o,tone(400,.6,((1,1,.05),(2.6,.4,.03)),.001),t0+.33,.25,-.15)
    return y+reverb(o,1.6,.3)*2.6
def higurashi(d):
    o=norm(bp(colored(d,1.3),150,2500))*.2; q=np.zeros((n(d),2))
    for v in range(4):
        pan=R.uniform(-.9,.9); g=R.uniform(.25,1); f=R.uniform(3700,4300)
        for t0 in times(d,R.uniform(9,13),.3):
            L=R.uniform(4,6); t=T(L); r=9*t+.5*t*t/L; f1=f*(1+.05*np.sin(np.pi*t/L)); p=(r%1); s=np.sin(2*np.pi*np.cumsum(f1)/SR)*np.exp(-p*3)*np.minimum(1,p*12)*np.sin(np.pi*t/L)**.7; put(q,s,t0,g,pan)
    return o+norm(reverb(q,2,.35,8000))*.4
def temple_wind_bell(d):
    o=norm(wind(d))*.35; q=np.zeros((n(d),2))
    for t0 in times(d,5,.6):
        for k in range(R.integers(1,4)): put(q,tone(1175*R.choice([1,1.01]),5,((1,1,2.2),(2.41,.5,1.1),(3.9,.25,.5),(6.1,.1,.2))),t0+k*R.uniform(.35,.9),R.uniform(.35,1),R.uniform(-.3,.3))
    return o+norm(reverb(q,3,.35,7000))*.42
def gamelan(d):
    o=norm(chirps(d,4600,4,.015,.028,.8,6))*.10; q=np.zeros((n(d),2)); sc=[293.7,316,349,440,466]
    p=((1,1,2.6),(2.76,.35,1),(5.4,.12,.35)); s=0
    for i,t0 in enumerate(np.arange(1,d-1,1.35)):
        s=int(np.clip(s+R.integers(-2,3),0,4)); f=sc[s]
        if R.random()<.85: put(q,tone(f,5,p)+.7*tone(f*1.012,5,p),t0+R.normal()*.02,R.uniform(.4,.8),R.uniform(-.5,.5))
        if i%8==0: put(q,tone(73.4,9,((1,1,4),(2.02,.4,2.5),(3.01,.2,1.5)),.02),t0,1.6,0)
    return o+norm(reverb(q,3,.35))*.75
def ceiling_fan(d):
    t=T(d); r=3.1; e=.72+.28*np.cos(2*np.pi*r*t)**3+.1*np.cos(2*np.pi*3*r*t); y=norm(bp(colored(d,1.5),50,1500))*e[:,None]; o=np.zeros((n(d),2))
    for k in range(int(d*r)): put(o,tone(1350,.08,((1,1,.012),(1.9,.5,.008)),.001),k/r,.8+.2*R.random(),.2)
    return y+o*.22+(.18*np.sin(2*np.pi*50*t)+.07*np.sin(2*np.pi*100*t))[:,None]
def tanpura(d):
    q=np.zeros((n(d),2)); seq=[196,261.6,261.6,130.8]
    for i,t0 in enumerate(np.arange(0,d,1.25)):
        f=seq[i%4]; L=7; t=T(L); y=np.zeros(len(t))
        for k in range(1,26):
            pk=.25+k*.075; y+=np.sin(2*np.pi*f*k*(1+R.normal()*2e-4)*t)*(np.exp(-t/2.6)*(.25+np.exp(-((t-pk)/.5)**2)))/k**.75
        put(q,y*np.minimum(1,t/.02)*np.minimum(1,(L-t)/.3),t0,1,(-.35,.1,.3,-.05)[i%4])
    return norm(reverb(bp(q,60,5000),2.5,.3))*.9
def singing_bowl(d):
    q=np.zeros((n(d),2)); o=norm(bp(colored(d,1.8),60,500))*.08
    for i,t0 in enumerate(np.arange(.5,d,9.5)):
        f=(176,220,176,198,176)[i%5]; L=16
        for det,pan in ((1,-.5),(1.006,.5)): put(q,tone(f*det,L,((1,1,6.5),(2.71,.55,4),(5.15,.22,2),(8.4,.06,.8)),.03),t0,1,pan)
    return o+norm(reverb(q,3.5,.3))*.9
def coqui(d):
    o=norm(chirps(d,5200,5,.012,.022,.9,7))*.09+norm(bp(colored(d,1.4),100,1500))*.16; q=np.zeros((n(d),2))
    t1=T(.10); t2=T(.16); co=np.sin(2*np.pi*1180*t1)*np.sin(np.pi*t1/.1)**.6
    qui=np.sin(2*np.pi*(1850*t2+1500*t2*t2))*np.sin(np.pi*t2/.16)**.6; s=np.concatenate([co,np.zeros(n(.05)),qui*1.15])
    for v in range(8):
        k=R.uniform(.93,1.07); w=np.interp(np.arange(0,len(s),k),np.arange(len(s)),s); g=R.uniform(.12,.8); pan=R.uniform(-.95,.95)
        for t0 in times(d,R.uniform(2.2,3.4),.12): put(q,w,t0,g,pan)
    return o+norm(reverb(q,1.8,.35,6000))*.4
def rainforest(d):
    y=norm(bp(colored(d,1),200,4000))*.28+norm(drops(d,26,700,3000,(.008,.03)))*.3+norm(chirps(d,4800,7,.013,.021,.7,8))*.14+norm(chirps(d,3100,2,.05,.12,2.4,4))*.10
    q=np.zeros((n(d),2))
    for t0 in times(d,7,.5):
        f=R.uniform(700,1300); t=T(.35); w=np.sin(2*np.pi*(f*t+R.choice([-1,1])*300*t*t))*np.sin(np.pi*t/.35)**2; p=R.uniform(-.9,.9)
        for k in range(R.integers(1,4)): put(q,w,t0+k*.5,.7,p)
    return y+norm(reverb(q,2.5,.6))*.22
def med_cicadas(d):
    q=np.zeros((n(d),2)); t=T(d)
    for v in range(6):
        c=bp(R.standard_normal(n(d)),R.uniform(4200,4800),R.uniform(5400,6400),2); rt=R.uniform(4.5,6.5); p=(t*rt+R.random())%1; put(q,c*np.exp(-p*4)*np.minimum(1,p*15)*lfo(d,.25,.2,1)[:,0],0,1,R.uniform(-.9,.9))
    return norm(q)*.4+norm(waves(d))*.35
def cowbells(d):
    o=norm(bp(colored(d,1.3),100,1500))*lfo(d,.3,.3,.7)*.4+norm(stream(d))*.12; q=np.zeros((n(d),2))
    for v in range(6):
        f=R.uniform(420,1050); pan=R.uniform(-.9,.9); g=R.uniform(.2,.9)
        for t0 in times(d,R.uniform(1.8,5),.7):
            for k in range(R.integers(1,4)): put(q,tone(f,1.3,((1,1,.35),(1.51,.6,.25),(2.63,.4,.15),(4.1,.2,.06))),t0+k*R.uniform(.18,.4),g*R.uniform(.4,1),pan)
    return o+norm(reverb(q,2.5,.4,5000))*.42
def sauna(d):
    y=norm(campfire(d))*.6
    for t0 in (7,22,37):
        L=7; t=T(L)
        if t0+L<d: i=n(t0); s=norm(bp(colored(L,.5),1500,9000))*(np.minimum(1,t/.12)*np.exp(-t/1.9)*np.minimum(1,(L-t)/.5))[:,None]; y[i:i+len(s)]+=s*.75
    return y
def night_train(d):
    t=T(d); y=norm(bp(colored(d,1.9),35,500))*lfo(d,.5,.85,1.1)+norm(bp(colored(d,1),500,2500))*.12; o=np.zeros((n(d),2))
    s=norm(bp(R.standard_normal(n(.16)),70,700)[:,None])[:,0]*np.exp(-T(.16)[:n(.16)]/.035)
    for t0 in np.arange(.3,d,1.42):
        for k,g in ((0,1),(.17,.8),(.62,.55),(.79,.45)): put(o,s,t0+k,g*R.uniform(.85,1.1),.1)
    return y+o*.5
def crickets(d): return norm(chirps(d,4500,3,.018,.03,.62,8))*.5+norm(chirps(d,3900,12,.011,.019,1.5,3))*.15+norm(bp(colored(d,1.5),80,900))*.22
def mbira(d):
    q=np.zeros((n(d),2)); hi=[466,392,349,311,349,392]; lo=[116.5,155.6,130.8,174.6]
    st=.31
    for i,t0 in enumerate(np.arange(.5,d-1,st)):
        p=((1,1,.9),(2.0,.12,.5),(5.4,.22,.09),(8.9,.08,.04))
        if i%3!=2 and R.random()<.8: put(q,tone(hi[(i//2+i//24)%6]*R.choice([1,1,.5]),2.2,p),t0+R.normal()*.008,R.uniform(.35,.8),.35)
        if i%4==0: put(q,tone(lo[(i//12)%4],2.6,((1,1,1.1),(2,.4,.7),(5.4,.15,.08))),t0,.95,-.3)
    return norm(reverb(q,1.8,.28))*.75+norm(bp(colored(d,1.5),80,700))*.05

# length in seconds, loudness target (dB RMS)
S={f.__name__:(f,d,l) for f,d,l in [(rain,49,-24),(heavy_rain,53,-23),(waves,58,-24),(stream,47,-25),(wind,55,-24),(campfire,51,-25),(fan,43,-24),
 (white_noise,40,-28),(pink_noise,42,-25),(brown_noise,44,-22),(window_rain,52,-24),(tin_roof,50,-24),(paddy_frogs,54,-27),(furin,56,-28),(shishi_odoshi,54,-27),
 (higurashi,57,-29),(temple_wind_bell,58,-27),(gamelan,60,-25),(ceiling_fan,45,-24),(tanpura,54,-24),(singing_bowl,57,-24),(coqui,52,-28),(rainforest,56,-27),
 (med_cicadas,53,-28),(cowbells,55,-27),(sauna,52,-25),(night_train,48,-22),(crickets,50,-30),(mbira,58,-25)]}
def main():
    global R; os.makedirs(OUT,exist_ok=True)
    for k in (sys.argv[1:] or S):
        f,d,l=S[k]; R=np.random.default_rng(zlib.crc32(k.encode())); y=f(d); y=bp(y,28,SR); y=y/y.std(); y=np.where(np.abs(y)>4,np.sign(y)*(4+3*np.tanh((np.abs(y)-4)/3)),y); y=y/y.std()*10**(l/20)  # no startling peaks
        pk=np.abs(y).max(); y=np.where(np.abs(y)>.5,np.sign(y)*(.5+.4*np.tanh((np.abs(y)-.5)/.4)),y)
        w=np.linspace(0,np.pi/2,n(FADE)); y[:len(w)]*=np.sin(w)[:,None]; y[-len(w):]*=np.cos(w)[:,None]
        p=os.path.join(OUT,k+'.ogg')
        subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(SR),'-ac','2','-i','-','-map_metadata','-1','-c:a','libvorbis','-q:a','3',p],input=y.astype('<f4').tobytes(),check=True)
        print(f'{k:18}{d:4}s rms{20*np.log10(y.std()):6.1f} rawpeak{pk:5.2f} {os.path.getsize(p)//1024:5}KB',flush=True)
if __name__=='__main__': main()
