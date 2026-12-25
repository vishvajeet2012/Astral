"""Render original layered paper landscapes and a small launcher emblem."""
from PIL import Image,ImageDraw,ImageFilter,ImageColor
import numpy as np,random,math
R=random.randint
W,H=1440,810
pal=[
('101332','515aa1','ffac87','343a6e','1a2145','0d1131'),
('061c2a','216062','b8d780','17473f','0c2a2e','081924'),
('081835','225687','79d6d7','1e4668','0e2440','071229'),
('160e1c','813623','ff983c','4a281b','1c1210','120d15'),
('0b0a24','573981','c88be2','33205f','130d26','0c091e'),
('08151e','395e40','ffd16b','234a30','0f1e1a','091616'),
('0b1230','45548d','ffb98a','2b3a70','121d49','090f27')]
def rgb(s):return ImageColor.getrgb('#'+s) if isinstance(s,str) else s
def poly(points,c):d.polygon(points,fill=rgb(c))
def line(points,c,w=1):d.line(points,fill=rgb(c),width=w,joint='curve')
def ellipse(x,y,r,h,c):d.ellipse((x-r,y-h,x+r,y+h),fill=rgb(c))
def glow(x,y,r,c,strength=200):
 global layer
 Y,X=np.ogrid[-r:r,-r:r]
 a=(np.maximum(1-np.sqrt(X*X+Y*Y)/r,0)**2*strength).astype('uint8')
 stamp=Image.new('RGBA',(2*r,2*r),rgb(c))
 stamp.putalpha(Image.fromarray(a))
 layer.alpha_composite(stamp,(int(x-r),int(y-r)))
def star(x,y,r,c):
 poly([(x,y-r*2),(x+1,y-1),(x+r,y),(x+1,y+1),(x,y+2*r),(x-1,y+1),(x-r,y),(x-1,y-1)],c)
def pine(x,y,h,c):
 w=h*.175
 poly([(x-w*.13,y),(x,y-h),(x+w*.1,y)],c)
 for j in range(8):
  t=0.15+j*.1
  for s in [-1,1]:
   u=x+s*w*t
   v=y-h+t*h
   poly([(x,y-h),(u,v),(x+s*w*t*.55,v-6),(u+s*3,v+9),(x,v-6)],c)
def tower(x,y,h,c):
 w=h*.14
 poly([(x-w*1.7,y),(x-w*.6,y-h*.69),(x+w*.6,y-h*.69),(x+w*1.7,y)],c)
 poly([(x-w*.55,y-h*.65),(x-w*.4,y-h*.92),(x+w*.4,y-h*.92),(x+w*.55,y-h*.65)],c)
 for a in [0.65,0.71,0.9]:
  v=y-h*a
  poly([(x-w*1.3,v-8),(x+w*1.3,v-8),(x+w*.7,v+8),(x-w*.7,v+8)],c)
 for s in [-1,1]:
  line([(x+s*w*.73,y-h*.65),(x+s*w*.85,y-h*.96)],c,5)
  poly([(x+s*w*.75,y-h*.9),(x+s*w*1.12,y-h*1.08),(x+s*w*.58,y-h*.89)],c)
 for j in range(4):ellipse(x,y-h*.19-j*h*.11,2,5,'ffc777')
def village(x,y,h,c,lit):
 w=h*.52
 poly([(x-w,y),(x-w*.88,y-h*.61),(x+w*.85,y-h*.56),(x+w,y)],c)
 poly([(x-w*1.3,y-h*.52),(x-w*.48,y-h*.83),(x+w*.16,y-h*1.14),(x+w*.48,y-h*.8),(x+w*1.25,y-h*.52)],c)
 line([(x-w*.5,y-h*.61),(x-w*.54,y-h*.96)],c,int(h*.09))
 if lit:
  for i in range(-1,2):
   for j in range(2):
    if R(0,2):
     xx=x+w*.46*i; yy=y-h*(.19+.22*j)
     ellipse(xx,yy,h*.033,h*.053,'ffc279')
     glow(xx,yy,int(h*.23),'ffab46',110)
def branch(x,y,L,angle,c,w,depth):
 a=angle+R(-20,20)/100
 u=x+L*math.cos(a);v=y+L*math.sin(a)
 line([(x,y),(u,v)],c,max(1,w))
 if depth:
  branch(u,v,L*.79,a+.35,c,int(w*.68),depth-1)
  branch(u,v,L*.73,a-.5,c,int(w*.65),depth-1)
 else:
  for j in range(10):ellipse(u+R(-25,25),v+R(-20,20),R(8,32),R(6,20),c)
def hill(base,amp,c,trees=False):
 y=base;points=[]
 for x in range(-20,W+25,8):
  y=base+amp*(math.sin(x*.006+base)*.8+math.cos(x*.014+amp)*.28)+R(-4,4)
  points.append((x,y))
  if trees and R(0,2):pine(x,y+8,R(15,90),c)
 poly(points+[(W+30,H),(-20,H)],c)
def paint(a,title=False):
 global layer,d
 random.seed(a*371+22)
 sky,mid,horizon,far,dark,front=pal[a]
 layers=[]
 for index in range(5):
  layer=Image.new('RGBA',(W,H));d=ImageDraw.Draw(layer)
  c=far if index==1 else dark if index==2 else front
  if index==0:
   for y in range(H):
    color=tuple(int(np.interp(y,[0,285,500,810],chan)) for chan in zip(*map(rgb,[sky,mid,horizon,mid])))
    line([(0,y),(W,y)],color)
   for _ in range(330):
    x=R(0,W);y=R(0,365);r=R(1,3)
    if R(1,12)==1:star(x,y,r*2,'ffebad')
    else:ellipse(x,y,1,1,'cccfe8')
   x,y=1070,272 if title else 228
   r=148 if title else 86
   glow(x,y,370,horizon,196)
   for k in [1.12,1.16,1.44]:
    z=r*k;d.ellipse((x-z,y-z,x+z,y+z),outline='#d6b7b5',width=1)
   for angle in range(0,360,30):
    u=angle*math.pi/180
    star(x+math.cos(u)*r*1.44,y+math.sin(u)*r*1.44,5,'ffddad')
   ellipse(x,y,r,r,'fff2c8')
   ellipse(x-13,y-16,r*.87,r*.87,'fff6db')
   for _ in range(38):
    xx=R(-50,W);yy=R(175,430);w=R(60,280)
    poly([(xx-w,yy),(xx-32,yy-5),(xx+13,yy-13),(xx+w,yy)],'#ffcebc' if False else 'e9a897' if title else mid)
  if index==1:
   for x in range(-100,W+100,95):
    y=R(285,450)
    poly([(x-245,600),(x-65,y+108),(x,y),(x+125,y+150),(x+243,600)],c)
    poly([(x,y),(x+37,y+45),(x+10,y+30),(x-8,y+71),(x-2,y+38),(x-35,y+62)],mid)
   hill(501,45,c,True)
   if a in [0,6]: tower(1190 if title else 764,417,231,c)
   if a==2:
    for i in range(6):
     x=145+i*234
     d.arc((x-124,118,x+125,351),180,360,fill=rgb(c),width=30)
     line([(x-109,231),(x-116,580)],c,33)
   if a==3:
    for x in range(45,W,270):
     line([(x,555),(x+85,40),(x+150,550)],c,26)
     line([(x-100,240),(x+220,214)],c,18)
   if a in [1,4,5]:
    for x in range(-60,W,155):
     line([(x,590),(x+R(-49,49),180),(x-40,-50)],c,R(24,62))
     branch(x,223,90,-1.7,c,20,3)
  if index==2:
   hill(548 if title else 482,65,c,True)
   if a==0:
    for x in range(-40,W,73):village(x,R(476,620),R(75,144),c,title)
   if a==6:
    for x in range(20,W,110):pine(x,560,R(96,230),c)
   if a in [1,4,5]:
    for x in [50,330,690,1280]:
     y=R(150,340)
     line([(x-30,600),(x,y),(x-74,-45)],c,R(58,93))
     for s in [-1,1]:branch(x,y,120,-1.6+s*.68,c,28,3)
   if a==2:
    for x in range(40,W,315):
     y=R(62,341)
     poly([(x,y),(x+68,y),(x+60,600),(x-5,600)],c)
     line([(x-15,y),(x+77,y)],c,28)
     for j in range(3):line([(x+10+j*17,y+18),(x+7+j*17,y+220)],far,4)
   if a==3:
    for x in range(90,W,390):
     line([(x+25,550),(x,20),(x+14,159),(x+212,-20)],c,39)
     line([(x-20,95),(x+390,64)],c,38)
     for y in range(90,R(140,314),25):d.ellipse((x+210,y-16,x+226,y+17),outline=rgb(c),width=5)
     glow(x+219,y+15,130,'ff8b36',178)
     ellipse(x+219,y+15,9,18,'ffab43')
  if index==3:
   hill(674 if title else 583,51,c,True)
   if a in [1,4,5]:
    for x in range(0,W,35):
     y=R(20,156)
     line([(x,-5),(x+6,y-15),(x+R(-12,12),y)],c,4)
     ellipse(x,0,59,R(35,91),c)
   if title:
    for x in [20,132,219,1318,1421]:pine(x,711,R(310,550),c)
  if index==4:
   hill(765,44,'080e20',True)
   if title:
    poly([(664,H),(793,660),(813,590),(887,565),(895,549),(1120,562),(1100,599),(1028,635),(1010,710),(1112,H)],'080e20')
    for x in range(880,1110,6):
     y=550+(x-880)*.055
     poly([(x,y+5),(x+R(-10,10),y-R(3,15)),(x+6,y+4)],'080e20')
  layers.append(layer)
 if title:
  result=layers[0]
  for l in layers[1:]:result=Image.alpha_composite(result,l)
  mask=Image.new('RGBA',(W,H),'#090e25')
  mask.putalpha(Image.fromarray(np.tile(np.interp(np.arange(W),[0,470,870,1280,1440],[230,162,0,0,100]),(H,1)).astype('uint8')))
  result=Image.alpha_composite(result,mask)
  result.convert('RGB').save('art/title.webp',quality=96)
 else:
  atlas=Image.new('RGBA',(W*2,H*3))
  for i,l in enumerate(layers):atlas.paste(l,((i%2)*W,(i//2)*H))
  atlas.save('art/area%d.webp'%(a+1),quality=91)
paint(0,True)
for i in range(7):paint(i)
layer=Image.new('RGBA',(512,512),'#101b37');d=ImageDraw.Draw(layer)
glow(256,256,255,'e46a3e',140)
for r in [182,196]:d.ellipse((256-r,256-r,256+r,256+r),outline='#edb055',width=5)
poly([(253,421),(146,313),(164,188),(201,231),(267,65),(293,188),(328,158),(375,293)],'ff7138')
poly([(253,418),(180,300),(216,243),(233,286),(284,170),(337,306)],'ffd24a')
poly([(253,401),(224,321),(260,247),(290,323)],'fff4c5')
layer.save('art/icon.png')
layer.save('art/icon.ico',sizes=[(16,16),(24,24),(32,32),(48,48),(64,64),(128,128),(256,256)])
layer=Image.new('RGBA',(128,128));d=ImageDraw.Draw(layer);glow(64,64,64,'ffffff',255);layer.save('art/glow.png')
