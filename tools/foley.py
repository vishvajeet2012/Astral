"""Original non-musical effects. From project root, run with numpy, scipy and ffmpeg."""
import numpy as np, json,subprocess,re
from scipy.io.wavfile import write
from scipy.signal import butter,sosfilt
rng=np.random.default_rng(817)
sr=44100
spec=open('audio/catalog.gd').read()
sounds=json.loads(spec.split('const SFX=')[1].split('const MUSIC=')[0])
warn=json.loads(spec.split('const WARN=')[1])
def filt(x,a,b):
 return sosfilt(butter(3,[a,b],btype='bandpass',fs=sr,output='sos'),x)
def sound(key,v):
 warning=key in warn
 magic=any(k in key for k in ['ui','lit','bolt','pickup','switch','heal','lantern','dialogue','veil','return'])
 clash=any(k in key for k in ['hit','blocked','wall','stunned','rock_fall'])
 airy=any(k in key for k in ['swing','jump','dash','rush','step','land'])
 long=any(k in key for k in ['defeat','death','beacon','roar','slam','blast','door','lift'])
 dur=1.05 if long else .46 if warning or magic else .27
 if key in ['blastcap_beep','dialogue_tick','footstep','ui_move']:dur=.115
 t=np.arange(round(dur*sr))/sr
 u=t/dur
 m=1+v*.09
 rand=rng.normal(size=t.size)
 f=220+(sum((j+1)*ord(ch) for j,ch in enumerate(key))%880)
 def glide(a,b): return np.sin(2*np.pi*np.cumsum((a*(1-u)+b*u)*m/sr))
 if warning:
  x=glide(535+f*.4,1400+f*.65)*.38+glide(900+f*.5,2350)*.22
  x+=filt(rand,490,2600)*(.25 if key=='blastcap_beep' else .64)
  env=np.sin(np.pi*u)**.6*(.68+.32*np.cos(u*5*np.pi))
 elif magic:
  x=.55*glide(f+430,f+582)+.23*glide(f*1.87+450,f*1.95+564)+.23*filt(rand,2200,4800)
  if key in ['bolt_cast','veil_pass']:x=x*.4+filt(rand,300,1500)*2
  env=np.exp(-u*6)
 elif airy:
  base=145 if key in ['footstep','land'] else 620
  x=filt(rand,base,base+820*m)*1.7+filt(rand,1600,5600)*.4*(1-u)
  if key=='jump':x+=.18*glide(320,740)
  env=np.sin(np.pi*u)**2 if base==620 else np.exp(-u*6)
 elif clash:
  x=filt(rand,540,5500)*np.exp(-u*14)+.48*glide(320,90)*np.exp(-u*9)
  x+=.16*glide(f+900,f+830)*np.exp(-u*5)
  if key=='sword_blocked':x+=.23*glide(1820,1800)
  env=1
 else:
  x=1.8*filt(rand,125,680)+.45*filt(rand,700,2900)*np.exp(-u*6)
  x+=.22*glide(200+f*.15,65)+.13*glide(780,105)
  if 'hurt' in key or 'roar' in key:x=np.tanh(2*x)*(0.72+0.28*np.cos(t*99))
  env=np.exp(-u*4)
 x=x*env*np.clip(t*400,0,1)*np.clip((dur-t)*80,0,1)
 return np.int16(x*23196/np.max(np.abs(x)))
for key,count in sounds.items():
 for v in range(count):
  name=key+(str(v+1) if count>1 else '')
  write('audio/sfx/'+name+'.wav',sr,sound(key,v))
def ogg(path,x):
 subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ar','44100','-ac','2','-i','-','-c:a','libvorbis','-q:a','5','audio/ambience/'+path+'.ogg'],input=x.astype('<i2').tobytes(),check=True)
# Looping beds of filtered wind, water droplets, tunnel rattle and leaf rustles.
for j,(name,low,high) in enumerate([('village_wind',125,580),('forest_night',340,1780),('shrine_water',225,1300),('mine_rumble',92,370),('hollow_breath',112,630),('summit_wind',151,980)]):
 n=30*sr
 t=np.arange(n)/sr
 wind=filt(rng.normal(size=n),low,high)
 wind=wind/np.std(wind)*(0.7+0.25*np.sin(t*np.pi*(j+1)/3)+.15*np.sin(t*np.pi*2/5))
 for i in range([10,65,108,28,5,8][j]):
  offset=rng.integers(n-sr)
  length=rng.integers(2400,21000)
  f=rng.uniform(520,2320)
  a=filt(rng.normal(size=length),f,f+([380,1100,170,280,90,90][j]))
  wind[offset:offset+length]+=a*np.sin(np.pi*t[:length]*sr/length)**2*(22 if j==2 else 12)
 wind*=np.minimum(1,np.minimum(t,30-t)*12)
 stereo=np.array([wind,wind*.84+np.roll(wind,385)*.16]).T
 ogg(name,stereo*18000/np.max(np.abs(stereo)))
