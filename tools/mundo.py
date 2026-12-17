"""Isla Prisma. Escenografía de autor en studs, coordenadas locales por isla."""
import math as M
from random import Random
from xml.etree import ElementTree as ET
from pathlib import Path
import json, sys, itertools

ROOT = Path(__file__).resolve().parents[1]
V = int(sys.argv[1]) if len(sys.argv)>1 else 4
assert 4 <= V <= 6
OUT = ROOT / 'build' / f'v0.{V}'
OUT.mkdir(exist_ok=True, parents=True)
rng=Random(417)
U=rng.uniform
sin,cos,pi=M.sin,M.cos,M.pi
mat=dict(Neon=288,Wood=512,WoodPlanks=528,Marble=784,Basalt=788,Slate=800,
         CrackedLava=804,Concrete=816,Limestone=820,Granite=832,Pavement=836,
         Brick=848,Pebble=864,Cobblestone=880,Rock=896,Sandstone=912,
         Metal=1088,Grass=1280,LeafyGrass=1284,Sand=1296,Fabric=1312,
         Snow=1328,Mud=1344,Ground=1360,Salt=1392,Ice=1536,Glacier=1552,Glass=1568)
# nombre, x, altitud, z, valor, entregas, acento, suelo, material, centinela
ZONES=[
('Templo del Alba',0,6,0,0,0,'4cead9','73c583','Grass',''),
('Playa Prisma',0,6,585,10,0,'30dfef','f7d692','Sand','Caracola'),
('Bosque Durmiente',-870,6,920,30,6,'89fba7','519557','Grass','Raíz'),
('Desierto de Sal',-2090,6,450,50,17,'ffc46e','edbc79','Sand','Esfinge'),
('Volcán Dormido',-1640,6,-1230,80,33,'ff784d','524760','Basalt','Ascua'),
('Cueva de Eco',-770,6,-2140,120,55,'a07bff','514f7b','Slate','Sonar'),
('Tundra de Aurora',760,6,-1560,180,83,'74efff','dbefff','Snow','Ventisca'),
('Pantano de Luciérnagas',2060,6,-915,260,117,'dcfa60','5e7963','Mud','Sauce'),
('Ciudad en Ruinas',1720,6,475,380,157,'ffa974','888897','Pavement','Óxido'),
('Cielo Fragmentado',1230,173,2100,550,204,'ffd8fb','b7eade','Grass','Céfiro'),
('Núcleo de Sombra',-590,6,2120,800,258,'ff5396','38284d','Slate','Eclipse')]
ivory,ink,gold,teal,cyan,pink,wood='fff1cc','203252','ffba4c','087988','68faff','ff738e','965342'
green=['21836a','49ad68','71c957','a1d64b']
root=ET.Element('roblox',version='4')
for s in ('null','nil'): ET.SubElement(root,'External').text=s
ET.SubElement(root,'Meta',name='ExplicitAutoJoints').text='true'
refs=itertools.count(1)
def item(p,cls,name):
    e=ET.SubElement(p,'Item',{'class':cls,'referent':'RBX%08X'%next(refs)})
    ET.SubElement(e,'Properties')
    prop(e,'string','Name',name)
    return e
def prop(e,t,n,v):
    a=ET.SubElement(e[0],t,name=n)
    if t=='Color3':v=[int(v[k:k+2],16)/255 for k in (0,2,4)]
    if isinstance(v,(tuple,list)):
        for key,val in zip(['R','G','B'] if t=='Color3' else ['X','Y','Z']+['R%d%d'%(i,j) for i in range(3) for j in range(3)],v):
            ET.SubElement(a,key).text='%g'%val if t=='Color3' else str(round(val,6))
    else: a.text=str(v).lower() if t=='bool' else str(v)
def rot(rx=0,ry=0,rz=0):
    x,y,z=map(M.radians,(rx,ry,rz))
    a,b,c,d,e,f=cos(x),sin(x),cos(y),sin(y),cos(z),sin(z)
    return [c*e+d*b*f,-c*f+d*b*e,d*a,a*f,a*e,-b,-d*e+c*b*f,d*f+c*b*e,c*a]
def basis(a,b):
    # La dirección del segmento es el eje Y local.
    x,y,z=[v-u for u,v in zip(a,b)]
    l=M.hypot(x,y,z)
    return l,rot(M.degrees(M.acos(y/l)),M.degrees(M.atan2(x,z)),0)
world=item(root,'Workspace','Workspace')
for t,k,v in [('bool','StreamingEnabled',True),('int','StreamingMinRadius',64),('int','StreamingTargetRadius',360),('token','StreamingIntegrityMode',3),('float','Gravity',196.2)]:
    prop(world,t,k,v)
cam=item(world,'Camera','Camera')
prop(world,'Ref','CurrentCamera',cam.get('referent'))
prop(cam,'CoordinateFrame','CFrame',[0,25,79]+rot(-9))
prop(cam,'CoordinateFrame','Focus',[0,15,0]+rot())
prop(cam,'token','CameraType',5)
prop(cam,'float','FieldOfView',66)
atlas=item(world,'Folder','IslaPrisma')
light=item(root,'Lighting','Lighting')
for obj,cls,n,props in [(light,None,None,dict(Brightness=2.55,Ambient='786999',OutdoorAmbient='adacbc',EnvironmentDiffuseScale=.55,EnvironmentSpecularScale=.75,ShadowSoftness=.42)),
 (None,'Atmosphere','Bruma',dict(Density=.288,Offset=.23,Color='d9efff',Decay='9484b2',Glare=.22,Haze=1.3)),
 (None,'BloomEffect','Destello',dict(Intensity=.35,Size=26,Threshold=1.12)),
 (None,'SunRaysEffect','Alba',dict(Intensity=.12,Spread=.82)),
 (None,'ColorCorrectionEffect','Tinte',dict(Contrast=.06,Saturation=.15,TintColor='fff5ec'))]:
    if obj is None:obj=item(light,cls,n)
    for k,v in props.items():prop(obj,'Color3' if isinstance(v,str) else 'float',k,v)
prop(light,'bool','GlobalShadows',True)
prop(light,'string','TimeOfDay','16:42:00')
prop(item(light,'Sky','Firmamento'),'int','StarCount',3200)
def part(n,x,y,z,w,h,d,c,m='Marble',shape=1,r=(0,0,0),solid=False,tr=0,shine=0,parent=None,cls='Part'):
    assert min(w,h,d)>=.05 and max(w,h,d)<=2048,(n,w,h,d)
    e=item(zone if parent is None else parent,cls,n)
    for k,v in [('Anchored',True),('CanCollide',solid),('CanTouch',False),('CanQuery',solid or n.startswith('Diana')),('CastShadow',tr<.45 and m!='Neon' and max(w,h,d)>1.8)]:
        prop(e,'bool',k,v)
    if cls=='SpawnLocation':
        prop(e,'bool','Neutral',True)
        prop(e,'int','Duration',0)
    prop(e,'CoordinateFrame','CFrame',[X+x,Y+y,Z+z]+(rot(*r) if len(r)==3 else r))
    prop(e,'Vector3','size',[w,h,d])
    prop(e,'Color3uint8','Color3uint8',int(c,16))
    prop(e,'token','Material',mat[m])
    if cls=='Part':prop(e,'token','shape',shape)
    if tr:prop(e,'float','Transparency',tr)
    if shine:
        lamp=item(e,'PointLight','Luz')
        prop(lamp,'float','Brightness',1.65)
        prop(lamp,'float','Range',shine)
        prop(lamp,'Color3','Color',c)
    return e
def ball(n,x,y,z,w,h,d,c,m='Rock',**kw):return part(n,x,y,z,w,h,d,c,m,0,**kw)
def disc(n,x,y,z,w,h,c,m='Marble',**kw):return part(n,x,y,z,h,w,w,c,m,2,(0,0,90),**kw)
def line(n,a,b,t,c,m='Wood',**kw):
    l,R=basis(a,b)
    return part(n,*[(v+u)/2 for u,v in zip(a,b)],t,l,t,c,m,1,R,**kw)
def ring(n,x,y,z,r,t,c,m='Neon',count=20,start=0,end=2*pi,parent=None):
    def p(i):
        a=start+(end-start)*i/count
        return (x+r*cos(a),y+r*sin(a),z)
    for i in range(count):line(n,p(i),p(i+1),t,c,m,parent=parent)
def gem(n,x,y,z,s,c,parent=None):
    # Cuatro sectores triangulares dobles, con un núcleo y filos de distinta luz.
    g=item(zone if parent is None else parent,'Model',n)
    if n=='Madre':
        for j in range(4):
            a=j*pi/2
            for k in (1,-1):
                line('Engarce',(x,y+k*1.48*s,z),(x+.91*s*cos(a),y,z+.91*s*sin(a)),.22,gold,'Metal',parent=g)
    for i in range(4):
        for k in (1,-1):
            a=i*pi/2
            part('Faceta',x-s*.455*sin(a),y+k*.74*s,z-s*.455*cos(a),.24*s,1.48*s,.91*s,c,'Glass' if i%2 else 'Neon',
                 r=(0,i*90,0 if k==1 else 180),tr=.12 if i%2 else .04,parent=g,cls='WedgePart')
    part('Corazón',x,y,z,s*.93,s*.93,s*.93,c,'Neon',r=(0,45,45),shine=min(28,s*4.8),parent=g)
    return g
def roc(x,y,z,s,c='6a7089',m='Rock'):
    ball('Risco',x,y,z,s,1.1*s,.78*s,c,m,r=(U(-18,18),U(0,360),U(-25,25)))
def plant(x,z,s,kind=0,y=0):
    dx=U(-2,2)*s
    h=s*U(8,12)
    if kind==3:
        for j in range(3):
            part('Pino',x,y+(.37+.21*j)*h,z,(6-j)*s,7*s,(6-j)*s,'e6faff' if j==2 else '2e7980','Snow' if j==2 else 'Grass',r=(0,30*j,0),cls='CornerWedgePart')
        disc('Abeto',x,y+2*s,z,s,5*s,wood,'Wood')
        return
    p=(x,y-.3,z)
    for i in range(1,4):
        q=(x+dx*(i/3)**1.7,y+h*i/3,z+sin(i)*s*.55)
        line('Tronco',p,q,(1.36-i*.16)*s,wood if kind!=2 else '493849')
        p=q
    a,b,d=p
    if kind==1:
        for j in range(8):
            f=j*pi/4
            ball('Palma',a+cos(f)*2.95*s,b+U(-.6,1)*s,d-sin(f)*2.95*s,8*s,.67*s,2*s,green[j%4],'LeafyGrass',r=(0,j*45,U(-22,3)))
        for u in (-.65,.65):ball('Coco',a+u*s,b-s,d,1.3*s,1.6*s,1.3*s,'743e31','Wood')
    else:
        for j in range(4):
            f=j*pi/2
            b2=(a+cos(f)*3*s,b+U(-1.8,1)*s,d+sin(f)*3*s)
            line('Rama',(a,b-3*s,d),b2,.72*s,wood)
            ball('Vivo',*b2,7*s,5*s,7*s,(green if kind!=2 else ['35595c','497453','517657','789341'])[j],'LeafyGrass')
            if kind==2:line('Liana',b2,(b2[0]+s,b-6*s,b2[2]),s*.32,'73a65a','Grass')
        ball('Vivo',a,b+2*s,d,7*s,5*s,7*s,'84c754','LeafyGrass')
def lantern(x,z,h=0):
    disc('Pie',x,h+.5,z,2,1,ink,'Slate')
    disc('Fuste',x,h+3,z,.48,6,wood,'Wood')
    disc('Farol',x,h+6,z,1.38,2,'ffd78c','Neon',shine=12)
    disc('Sombrero',x,h+7.2,z,2.2,.45,teal,'Metal')
def path(a,b,k,w=6):
    for i in range(k):
        u=(i+.5)/k
        x,z=[v*(1-u)+q*u for v,q in zip(a,b)]
        disc('Huella',x+U(-.4,.4),.04+i%3*.025+U(-.009,.009),z,w*U(.8,1.1),.18,rng.choice([ivory,'ecbd99','f7d69f']),'Cobblestone')
def gate(x,z,i):
    c=ZONES[i][6] if i else cyan
    disc('Umbral',x,.18,z,12,.44,ink,'Slate',solid=True)
    disc('Halo',x,.46,z,10,.18,c,'Neon')
    ring('Dovela',x,4.5,z,5,.94,gold,'Metal',14)
    ring('Luz',x,4.5,z,4.35,.48,c,'Neon',14)
    part('Portal%d'%i,x,4.5,z,.34,8.5,8.5,c,'Glass',2,(0,90,0),tr=.55)
    part('Sello',x,10,z,1.65,1.65,1.65,c,'Neon',r=(0,45,45))
def chest(x,z,i,y=0):
    part('Cofre%d'%i,x,y+1,z,3.2,2,2.2,wood,'WoodPlanks')
    ball('Tapa',x,y+1.88,z,3.4,1.8,2.35,'cc7540','Wood')
    for j in (-1,1):part('Lámina',x+j,y+1.35,z,.28,2.6,2.36,gold,'Metal')
    part('Cierre',x,y+1.4,z+1.19,.6,.8,.2,'fff084','Neon')
def earth(i):
    r=202 if i else 176
    stone='484160' if i in (4,5,10) else '748195'
    disc('Estrato',0,-16,0,2*r+8,21,stone,'Rock',solid=True)
    disc('Estrato',0,-6,0,2*r+2,8,'bc906e' if i!=6 else '78c9ee','Sandstone' if i!=6 else 'Glacier',solid=True)
    disc('Tierra',0,-1.4,0,2*r,2.8,ground,material,solid=True)
    for j in range(32):
        a=2*pi*j/32
        k=r+U(-16,0)
        x,z=k*cos(a),k*sin(a)
        if abs(x)<23 or abs(z)<24:continue
        t=U(28,61)
        disc('Costa',x,-7.5,z,t,14.6,ground,material,solid=True)
        ball('Bahía',x,-14,z,t+6,24,t+7,stone,'Rock')
        if j%3==0:roc(x,1,z,t*.37,stone)
    for j in range(13):
        x,z=U(-162,162),U(-166,-120)
        h=U(20,58)
        ball('Cresta',x,1,z,68,h*1.6,57,stone,'Rock',r=(U(-14,14),32,13))
        ball('Vivo',x-4,h*.56,z,54,h*.58,49,ground,material)
    for j in range(43):
        a=U(0,2*pi)
        h=U(75,167)
        x,z=cos(a)*h,sin(a)*h
        if abs(x)<25 or abs(z)<20 or (x>60 and z>12) or (i==0 and z>47):continue
        if i in (0,1,2,7,9) or (i==3 and x<0) or i==6:
            plant(x,z,U(.85,2.4)*(1.35 if i==2 else 1),{0:0,1:1,3:1,7:2,6:3}.get(i,0))
        else:roc(x,1,z,U(3,17),stone)
    for j in range(56):
        a=U(0,2*pi)
        k=U(22,155)
        x,z=k*cos(a),k*sin(a)
        if abs(x)<13 or abs(z)<12 or (i==0 and abs(x)<65 and z<98):continue
        if i in (4,5,6,10):
            part('Vivo',x,1,z,1,U(3,8),1,accent,'Neon',r=(8,U(0,60),U(-30,30)))
        else:
            ball('Vivo',x,.6,z,4.4,2.4,4.2,green[j%4],'LeafyGrass')
            for s in (-1,1):ball('Brote',x+s,1.7,z,.83,.8,.83,[ivory,gold,pink][j%3],'Fabric')
def bridge(z1,z2):
    n=M.ceil((z2-z1)/8)
    step=(z2-z1)/n
    for j in range(n):
        z=z1+j*step
        def y(l):return -.55-4*sin(l*pi/n)
        part('Tabla',0,y(j),z,15,1.2,step+.22,wood if j%2 else 'bc7149','WoodPlanks',solid=True)
        for side in (-7.1,7.1):
            line('Cuerda',(side,y(j)+3.8,z),(side,y(j+1)+3.8,z+step),.44,'ecbd80','Wood',solid=True)
            if j%2==0:disc('Baranda',side,y(j)+1.7,z,1,5.9,wood,'Wood')
            if j%6==0:ball('Guía',side,y(j)+5,z,1.2,1.4,1.2,gold,'Neon')
def stall(x,z,c,n):
    part('Mostrador',x,1.6,z,13,3.2,5,wood,'WoodPlanks',solid=True)
    for s in (-5.7,5.7):disc('Poste',x+s,4.2,z,1,8.4,'713637','Wood')
    for j in range(-4,5):
        col=c if j%2==0 else ivory
        part('Lona',x+j*1.6,8,z,1.61,.42,10,col,'Fabric',r=(14,0,0))
        ball('Fleco',x+j*1.6,6.5,z+4.7,1.65,2,1,col,'Fabric')
    part(n,x,3.66,z+2.65,6,.65,.64,c,'Neon')
    for j in [-4.5,4.5]:part('Caja',x+j,4.2,z,1.95,2,2.5,gold,'Wood')
def hub():
    for x in (-77,77):
        for k in range(5):
            part('Cascada',x+4*k,16,-104,4,34,4,['6cdfea','45c0e9','b2ffff'][k%3],'Glass',tr=.35)
            ball('Espuma',x+4*k,2,-103,10,5,10,ivory,'Glass')
            roc(x+4*k,9,-124,38)

    # Atrio con incrustaciones de lapislázuli, aguja central y anillos orbitales.
    disc('Plaza',0,.05,0,103,.24,'d0a182','Cobblestone',solid=True)
    for j,(r,c) in enumerate([(83,teal),(81,ivory),(69,gold),(67,'ecc494'),(58,ink),(57,ivory)]):
        disc('Roseta',0,.19+.021*j,0,r,.1,c,'Marble')
    for j in range(6):
        disc('Peldaño',0,.52+j*.59,0,47-2*j,.62,ivory if j%2 else 'ebb170','Limestone',solid=True)
    for j in range(12):
        a=j*pi/6
        if sin(a)>.38 or (abs(cos(a))<.3):continue
        x,z=18*cos(a),18*sin(a)
        for h,r,t,c in [(4.3,5,1.35,ink),(5,4.3,.5,gold),(12,2.7,14,ivory),(18.8,3.3,.8,gold),(19.6,4.1,1,ivory),(20.4,4.8,.7,teal)]:
            disc('Columnata',x,h,z,r,t,c,'Marble' if c!=gold else 'Metal')
        part('Fanal',x,22,z,1.95,3,1.95,cyan,'Neon',r=(0,45,0))
        line('Estola',(x,18,z),(x,9,z),.43,teal,'Fabric')
    for s in (-1,1):
        for j in range(3):
            x,z=s*(24+j*6),-13-j*3
            h=29-j*4
            part('Contrafuerte',x,h/2,z,4,h,5,teal,'Marble',r=(0,0,-s*7))
            part('Aguja',x+s*1.7,h+1,z,3,6,3,gold,'Metal',r=(0,45,30*s),cls='WedgePart')
        for j in range(5):
            x=s*(10+j*2.6)
            part('Jardinera',x,1,29+j*3,3,2.3,4,teal,'Marble')
            ball('Vivo',x,2.3,29+j*3,4,3.8,4.95,green[j%4],'Grass')
            for f in [-1,0,1]:ball('Brote',x+f,4,29+j*3+f*.6,1.3,1.2,1.3,[pink,gold,ivory][f+1],'Fabric')
        for j in (0,1,2):plant(s*(32+j*10),14+j*6,1.45+.38*j,1)
        for z in (23,41,63,89):lantern(s*9,z)
    for r,c,t in [(23,ink,2.4),(21.6,gold,.8),(20.5,ivory,.65),(19.4,cyan,.3)]:
        ring('Ábside',0,13,-13,r,t,c,'Neon' if c==cyan else 'Marble',32,-.5,pi+.5)
    for j in range(-5,6):
        a=pi/2+j*.25
        line('Rayo',(23*cos(a),13+23*sin(a),-13),((28+3*(j%2))*cos(a),13+(28+3*(j%2))*sin(a),-13),1.1,gold,'Metal')
    for j,(r,c,h) in enumerate([(22,ink,3.9),(19,gold,4.3),(17,teal,4.6),(15,cyan,4.85)]):
        disc('Altar' if j==3 else 'Sagrario',0,h,0,r,.5,c,'Neon' if j==3 else 'Marble',solid=True)
    gem('Madre',0,16,0,6.65,cyan)
    for s in (-1,1):
        for j in range(3):gem('Astilla',s*(7+j*1.25),12+j*3,-2,1.2+j*.25,[gold,pink,cyan][j])
    for x,t,c in [(-34,'Velocidad',pink),(34,'Mochila','2bbdce')]:stall(x,38,c,t)
    part('Inicio',0,.34,38,6,.52,5,ivory,'Marble',solid=True,tr=1,cls='SpawnLocation')
    gem('Gema1',0,3.35,28,1.75,cyan)
    for j in range(1,11):
        x=((-1 if j%2==1 else 1)*(16+(j-1)//2*17))
        gate(x,63+(j-1)//2*5,j)
        path((x,49),(x,59+(j-1)//2*5),2+(j-1)//2,4)
    path((0,50),(0,173),24)
    bridge(166,402)
    for x,n in [(-56,'Misiones'),(56,'Ranking')]:
        for s in [-10,10]:disc('Pilar',x+s,6,6,1.4,12,wood,'Wood')
        part(n,x,8,6,21,10,1,ink,'Slate')
        part('Marquesina',x,13.4,6,23,1,2,gold,'Metal')
    for j in range(8):
        a=2*pi*j/8
        x,z=118*cos(a),118*sin(a)
        ring('Aro',x,5,z,5.1,.58,gold,'Neon',12)
        part('Aro%d'%(j+1),x,3,z,2,2,2,cyan,tr=1)
    for j in range(3):
        part('Diana%d'%j,91+j*9,6,-29,.8,6,6,pink,'Neon',2,(0,90,0))
    disc('Trampolín',-42,.56,-25,9,1,cyan,'Neon',solid=True)
    disc('Foto',0,.4,-47,17,.8,gold,'Marble',solid=True)
    ring('Corona',0,6,-54,10,.7,pink,'Neon')
    for x in (-1,1):
        line('Pasarela',(x*69,0,-89),(x*69,19,-51),6,teal,'Metal',solid=True)
        line('Tobogán',(x*69,19,-51),(x*69,-1,-11),6,'7fcdf5','Ice',solid=True)
    if V>=5:
        for j,n in enumerate(['Imán','Escudo','Botas','Linterna','Atajo']):
            stall(-42+j*21,-85,['e673b9','69dfed','7780ff','f5b765','ba76eb'][j],n)
    if V>=6:
        for j,n in enumerate(['Mascota','Estela','Aura','Hogar','Trueque']):
            stall(-42+j*21,134,['47d4ab','7381ff','d3599c','d78748','9365e7'][j],n)
def island(i):
    gate(0,99,0)
    path((0,95),(0,-76),30)
    path((-154,0),(162,0),54)
    for x in (-9,9):
        for z in (82,16,-40):lantern(x,z)
    for j,(x,z) in enumerate([(0,37),(31,17),(-37,8),(24,-35),(-49,-47),(75,1),(-94,4),(45,72),(-63,72)]):
        disc('Engaste',x,.31,z,5.6,.66,ink,'Slate',solid=True)
        disc('Luz',x,.67,z,4.9,.13,accent,'Neon')
        gem('Gema%d'%(j+1),x,3.77,z,1.86,cyan if j!=6 else gold)
    chest(-73,-66,1)
    chest(92,104,2)
    # Vigía con máscara de mineral y astas que cambian de silueta.
    g=item(zone,'Model','Vigía')
    def guard(n,x,y,z,w,h,d,c,m='Basalt',a=0):
        return part(n,x,y,z-11,w,h,d,c,m,r=(0,0,a),parent=g)
    guard('Máscara',0,10,0,7,5,5,'322945','Slate',45)
    ball('Manto',0,6,-11,9,9,6,'292239','Basalt',parent=g)
    guard('Visor',0,10,2.64,6.6,2,.6,ink)
    for s in (-1,1):
        guard('Ojo',s*1.45,10,3.1,1.9,.63,.35,accent,'Neon',s*18)
        guard('Guante',s*5,5,0,3.7,6,4,'463b63','Slate',s*19)
        guard('Brazal',s*5.5,4.3,0,4,.69,4.3,accent,'Neon',s*19)
        for k in range(i%3+1):
            guard('Asta',s*(2.5+k),13,0,.8,3+i*.36,.94,accent,'Neon',-s*(i*6+k*15))
    guard('Ojo',0,6,3,1.97,1.97,.46,accent,'Neon',45)
    for j in range(12):
        a=j*pi/6
        line('Órbita',(6*cos(a),1.55,6*sin(a)-11),(6*cos(a+pi/6),1.55,6*sin(a+pi/6)-11),.43,'af6fe4','Neon',parent=g)
    # Atajo al islote separado. Muelle, velero decorativo, muelle de pesca y ruta de vuelta.
    disc('Roca menor',322,-9,0,62,16,'574c69','Rock',solid=True)
    disc('Islote',322,-.6,0,56,1.2,ground,material,solid=True)
    gem('Secreto',324,4,0,2.6,'fb77fd')
    plant(334,-14,1.24,1)
    for x,n in [(180,'Salida'),(304,'Regreso')]:
        part(n,x,1,0,12,2,10,wood,'WoodPlanks',solid=True)
        disc('Mástil',x,7,-4,1.25,16,wood,'Wood')
        if V>=6 and i in (3,5,10):
            q=1 if x<200 else -1
            for k in (-1,1):
                part('Rueda',x,3,3+2*k,1,4.5,4.5,wood,'Wood',2,(0,90,0))
            part('Cañón',x,5,3,9,3.8,3.8,ink,'Metal',2,(0,0,39*q))
            part('Boca',x+q*3.5,7.84,3,1.2,4.4,4.4,gold,'Metal',2,(0,0,39*q))
        if V>=6 and i in (1,7):
            part('Barquilla',x,1.4,9,13,2.2,6,wood,'WoodPlanks')
            disc('Palo mayor',x,7.5,9,.56,13,wood,'Wood')
            part('Vela',x+2.7,9,9,.35,8,5,ivory,'Fabric',r=(0,90,0),cls='WedgePart')
        if V>=6 and i in (6,9):
            ball('Aeróstato',x,22,6,12,17,12,pink,'Fabric')
            for k in (-1,1):line('Cuerda',(x+k*2,1,6),(x+k*4,17,6),.3,gold)
    line('Cable',(180,14,-4),(304,14,-4),.24,ink,'Metal')
    if i in (1,2,3,5,7):
        ball('Laguna',-110,.07,45,64,.61,47,'2bbfc4' if i!=7 else '276264','Glass',tr=.18)
        part('Pesca',-99,.61,45,29,1.13,8,wood,'WoodPlanks',solid=True)
    if V>=5:
        for j in range(8):
            x,z=62+j*9,40+3*sin(j)
            disc('Salto%d'%(j+1),x,1.48*j+.65,z,6.55,1.4,accent if j%2==0 else ivory,'Neon' if j%2==0 else 'Marble',solid=True)
        gem('Premio',125,14.82,40+3*sin(7),1.65,'b987ff')
    if i==1:
        path((0,95),(0,200),17)
        for j,(h,d,c) in enumerate([(10,23,ivory),(9,20,pink),(9,17,ivory),(8,15,pink),(3,21,ink),(7,13,'fff09c'),(2,17,teal),(3,11,ink)]):
            y=sum([10,9,9,8,3,7,2,3][:j])
            disc('Faro',-46,y+h/2,-89,d,h,c,'Neon' if j==5 else 'Brick',shine=36 if j==5 else 0)
        for j in range(9):
            x,z=U(18,89),U(19,85)
            ball('Cangrejo',x,.88,z,2.9,1.65,2,pink,'Fabric')
            for s in (-1,1):
                ball('Pinza',x+s*1.77,1.3,z+1,1.17,1,1,'fb5145','Fabric')
                ball('Ojo',x+s*.69,1.76,z+.45,.38,.55,.39,ink,'Glass')
    if i==2:
        for x in (-1,1):
            a=x*(54 if not i else 24)
            for j in range(3):
                ball('Cantil',a+16*(j-1),18,-111,40,73,44,'58688b','Rock')
                part('Cascada',a+(j-1)*7,21,-86,7,46,3,['6cdfea','45c0e9','b2ffff'][j],'Glass',tr=.28)
                ball('Espuma',a+(j-1)*7,2,-85,12,5,10,ivory,'Glass')
        if i==2:
            chest(23,-94,3)
            for j in range(8):
                ball('Río',-24+3*j,.13,-80+j*9,16,.67,22,'5acfd9','Glass',tr=.23)
            for j in range(12):
                x,z=U(40,145),U(-95,-23)
                disc('Seta',x,4,z,2.5,8,ivory,'Limestone')
                ball('Sombrilla',x,8,z,12,6,12,[pink,cyan,'b771ff'][j%3],'Neon')
            for x in (-75,73):plant(x,-84,5.35)
    if i==3:
        for j in range(17):
            x,z=U(-154,154),U(-155,-94)
            ball('Duna',x,1,z,63,U(22,51),46,'f7c27d','Sand')
        for j in (-1,1):
            for k in range(4):
                disc('Salina',j*(28+12*k),10,-77,8,22+(k%2)*10,ivory,'Salt')
            part('Friso',j*44,24,-77,46,5,9,gold,'Sandstone',r=(0,0,8*j))
    if i==4:
        for j in range(8):
            disc('Caldera',0,4.3+j*8,-122,139-12*j,10,['46394e','5c455b'][j%2],'Basalt')
        disc('Magma',0,66,-122,46,2,'ff742d','Neon',shine=37)
        for x in (-1,1):
            line('Colada',(x*12,67,-94),(x*32,1,-46),6,'ff622d','Neon')
            for j in range(3):
                part('Lava',x*(46+j*9),.16,-30+j*12,6,.63,19,'ff582f','Neon',r=(0,34,0))
            part('Obsidiana',x*64,.89,-6,18,1.5,7,ink,'Basalt',solid=True)
            disc('Géiser',x*50,.38,43,9,.8,'ff8144','Neon')
    if i==5:
        for j in range(16):
            a=pi*j/15
            roc(78*cos(a),60*sin(a),-71,U(24,38),'393858','Slate')
        ball('Bóveda',0,68,-38,228,36,180,'322945','Basalt')
        for j in range(30):
            part('Aguja',U(-81,81),48,U(-82,10),9,U(12,44),10,'794eae','Slate',r=(180,35,0),cls='CornerWedgePart')
    if i==6:
        for j in range(3):
            x=-83+76*j
            ball('Iglú',x,0,-77,38,35,38,ivory,'Snow')
            ring('Acceso',x,.3,-58,7,3,'a6e7ff','Glacier',10,0,pi)
            for k in range(9):
                line('Aurora',(-142+k*34,63+sin(k)*14+j*7,-119),(-108+k*34,63+sin(k+1)*14+j*7,-119),4,['77ffb4','6befff','be83ff'][j],'Neon',tr=.46)
        disc('Hielo',0,.24,20,61,.52,'98d9fa','Ice',solid=True)
    if i==7:
        ball('Ciénaga',55,.1,-59,92,1,62,'1a5255','Glass')
        for j in range(7):
            disc('Hundible',25+10*j,1,-52+5*sin(j),9,2,'a0d84c','LeafyGrass',solid=True)
        chest(99,-50,3)
    if i==8:
        for k in range(7):
            x=-120+40*k
            h=rng.randint(3,8)
            part('Torre',x,5*h,-106,31,10*h,32,'5a526b','Concrete',solid=True)
            for j in range(h):
                part('Planta',x,10*j+8,-106,34,1.2,34,'9c9aa9','Concrete')
                for f in (-9,0,9):part('Ventana',x+f,10*j+4,-89.7,5,5,.5,gold if j%3 else cyan,'Glass')
            if k in (1,5):
                part('Grúa',x,46,-78,3,92,3,gold,'Metal')
                part('Pluma',x,90,-78,65,3,3,gold,'Metal')
                line('Tensor',(x,105,-78),(x+29,91,-78),.4,ink,'Metal')
        for j in range(3):part('Diana%d'%j,57+j*9,6,-29,.8,6,6,pink,'Neon',2,(0,90,0))
        for j in (-1,1):
            part('Robot',j*41,4,44,9,8,6,ink,'Metal',r=(0,0,j*11))
            part('Visor',j*41,5,47.3,6,.86,.3,cyan,'Neon')
    if i==9:
        for j,col in enumerate([pink,gold,'fffcac','75faad',cyan,'bba3ff']):
            ring('Arcoíris',0,3,-84,60+j*3,3,col,'Neon',24,0,pi)
        for j in (-1,1):
            disc('Molino',j*78,16,-63,17,32,ivory,'Brick')
            for k in range(4):
                a=k*pi/2+.53
                line('Aspa',(j*78,28,-52),(j*78+21*cos(a),28+21*sin(a),-52),3,wood,'WoodPlanks')
        for j in range(27):
            a=j*pi*2/27
            ball('Nube',236*cos(a),-4,236*sin(a),83,11,72,'fffaff','Snow',solid=True)
    if V>=6:
        for j in range(8):
            a=j*pi/4
            x,z=112*cos(a),112*sin(a)
            ring('Anillo de ruta',x,4,z,4.2,.46,accent,'Neon',10)
            part('Circuito%d'%(j+1),x,3,z,1,1,1,accent,tr=1)
        for x in (-40,40):
            for k in range(8):
                a=pi*k/4
                ball('Brote',x+cos(a)*2,.92,56+sin(a)*2,1.35,1.72,1.4,accent,'Grass')
        if i==3:
            for k in range(6):
                ball('Espejismo',47+11*k,2+k*.44,64,29,1.45,16,'65e8ff','Glass',tr=.55)
        if i==8:
            for k in (-1,1):
                for j in range(3):
                    part('Chatarra',k*(51+4*j),3,62,4,8,5,ink,'Metal',r=(0,25*j,k*32))
    if i==10:
        for j in range(12):
            a=j*pi/11
            part('Espina',117*cos(a),16,-102*sin(a)-35,19,U(48,125),23,ink,'Basalt',r=(0,-j*16,14),cls='CornerWedgePart')
        gem('Eclipse',0,22,-61,12,'ff3692')
        ring('Anomalía',0,22,-66,24,.91,'ba62ff','Neon',32)
        if V>=6:
            for q in (-1,1):
                ball('Guardia del eclipse',q*27,16,-61,16,22,17,ink,'Slate')
                for k in range(3):
                    part('Garra',q*(21+k*5),11,-52,3.8,18,6,'a961e3','Basalt',r=(0,0,q*13),cls='WedgePart')
                part('Ojo del eclipse',q*5,24,-49,7,1.3,1,'fff9b0','Neon',r=(0,0,q*15))
            for j in (-1,1):disc('Vínculo',j*6,.64,-36,9,1.36,accent,'Neon',solid=True)
            disc('SelloFinal',0,.36,44,17,.76,gold,'Neon',solid=True)
def marine():
    global zone,X,Y,Z
    X=Y=Z=0
    zone=item(atlas,'Folder','Océano')
    for a in range(-2,3):
        for b in range(-2,3):
            part('Mar',a*1120,-9,b*1120,1120,2,1120,'148caf','Glass',solid=True,tr=.12)
    for j in range(180):
        x,z=U(-2500,2500),U(-2500,2500)
        if min(M.hypot(x-a,z-b) for _,a,_,b,*_ in ZONES)<390:continue
        roc(x,-13,z,U(24,101),'677695')
        ball('Espuma',x,-7.9,z,92,1.1,78,'73edec','Glass',tr=.63)
for i,(_,X,Y,Z,_,_,accent,ground,material,_) in enumerate(ZONES):
    zone=item(atlas,'Folder',f'Z{i}')
    earth(i)
    if not i:
        hub()
        for j in range(7):
            x,z,h=-42+j*11,-59+(j%3)*6,36+sin(j)*5
            for q in (-1,1):
                line('Gaviota',(x,h,z),(x+q*2.7,h+1,z),.31,ivory,'Fabric')
                line('Gaviota',(x+q*2.7,h+1,z),(x+q*4,h+.1,z+.9),.24,ink,'Fabric')
        for j in (-1,1):
            for k in range(4):
                x=j*(36+10*k)
                for y in [0,1,2]:
                    ball('Brote',x+y*2,1+j*.25,51+k*4,2.4,2.6,2.4,[pink,gold,teal][y],'Grass')
        part('Pesca',-181,.46,0,33,1,12,wood,'WoodPlanks',solid=True)
        path((-178,0),(-50,0),22)
        chest(-150,26,1)
        ball('Globo',-98,32,38,19,26,19,pink,'Fabric')
        part('Globo',-98,2,38,7,4,7,wood,'WoodPlanks')
        for k in [-1,1]:line('Cuerda',(-98+k*3,4,38),(-98+k*6,24,38),.33,gold)
    else:island(i)
    for j in range(10):
        # Escalera a la playa, por el oeste
        if i!=9:part('Muelle',-(202 if i else 176)-j*2.6,-.53-j*1.42,0,3.2,1.14,13,wood,'WoodPlanks',solid=True)
    if i==0:
        for j in range(9):
            ball('Pez',-191,-12,7+j*2,2,1,.65,gold if j%2 else cyan,'Neon')
    # La costa admite barcos en el mar abierto.
    if i!=9:part('Bote',-(225 if i else 199),-12.4,0,12,3.2,8,wood,'WoodPlanks',solid=True)
marine()
rep=item(root,'ReplicatedStorage','ReplicatedStorage')
server=item(root,'ServerScriptService','ServerScriptService')
starter=item(item(root,'StarterPlayer','StarterPlayer'),'StarterPlayerScripts','StarterPlayerScripts')
def module(parent,cls,n,source):
    e=item(parent,cls,n)
    prop(e,'ProtectedString','Source',source)
    (OUT/(n+'.lua')).write_text(source,encoding='utf-8')
config='-- Generado por tools/mundo.py. Cambia ZONES en el generador.\nreturn {\n'
for i,(name,x,y,z,val,unlock,c,_,_,guard) in enumerate(ZONES):
    config+=f' [{i}]={{nombre="{name}",x={x},y={y},z={z},valor={val},meta={unlock},color="{c}",guardian="{guard}"}},\n'
config+='}\n'
(ROOT/'src/ReplicatedStorage/Islas.lua').write_text(config,encoding='utf8')
prop(item(rep,'IntValue','Version'),'int','Value',V)
item(rep,'RemoteEvent','Prisma')
for svc,p in [('ReplicatedStorage',rep),('ServerScriptService',server),('StarterPlayerScripts',starter)]:
    for src in sorted((ROOT/'src'/svc).glob('*.lua')):
        n=src.name.split('.')[0]
        if V<{'Expediciones':5,'Eclipse':6,'Vida':6}.get(n,4):continue
        module(p,'Script' if '.server.' in src.name else 'LocalScript' if '.client.' in src.name else 'ModuleScript',n,src.read_text(encoding='utf8'))
out=OUT/f'Isla-Prisma-v0.{V}.rbxlx'
ET.ElementTree(root).write(out,encoding='utf-8',xml_declaration=False)
print(out.name, out.stat().st_size, 'bytes,',len(list(root.iter('Item'))),'instancias')
