"""Se comprueban los archivos producidos, sin depender del estado del generador."""
from pathlib import Path
import xml.etree.ElementTree as ET
import math,sys,collections
r=Path(__file__).resolve().parents[1]
v=int(sys.argv[1])
b=r/'build'/f'v0.{v}'
t=ET.parse(b/f'Isla-Prisma-v0.{v}.rbxlx')
items=list(t.iter('Item'))
refs={e.get('referent') for e in items}
assert len(refs)==len(items) and None not in refs
assert all(a.text in refs for a in t.iter('Ref'))
def prop(o,key):
    return o.find('Properties/*[@name="'+key+'"]')
def name(o):return prop(o,'Name').text
def vec(o,n='CFrame'):return tuple(float(a.text) for a in list(prop(o,n))[:3])
def kids(o,n):return [e for e in o.findall('Item') if name(e)==n]
def one(o,n):
    e=kids(o,n)
    assert len(e)==1,(n,len(e))
    return e[0]
w=t.find('Item[@class="Workspace"]')
assert prop(w,'StreamingEnabled').text=='true'
assert prop(w,'StreamingTargetRadius').text=='360'
atlas=one(w,'IslaPrisma')
zones=[one(atlas,'Z'+str(i)) for i in range(11)]
hub=zones[0]
scripts={f.name.split('.')[0]:f for f in (r/'src').glob('*/*.lua') if v>={'Expediciones':5,'Eclipse':6,'Vida':6}.get(f.name.split('.')[0],4)}
saved=[e for e in items if prop(e,'Source') is not None]
assert sorted(name(e) for e in saved)==sorted(scripts)
for obj in saved:
    key=name(obj)
    assert prop(obj,'Source').text.encode()==scripts[key].read_bytes()==(b/(key+'.lua')).read_bytes()
partes=[e for e in items if prop(e,'size') is not None]
for obj in partes:
    assert prop(obj,'Anchored').text=='true'
    assert all(.05<=x<=2048 for x in vec(obj,'size'))
    a=[float(e.text) for e in prop(obj,'CFrame')][3:]
    assert all(abs(math.hypot(*a[i:i+3])-1)<.00001 for i in (0,3,6))
    assert prop(obj,'Material').text not in ['256','272']
assert sum(1 for o in partes if o.get('class')=='SpawnLocation')==1
assert math.dist(vec(one(hub,'Inicio')),vec(one(one(hub,'Gema1'),'Corazón')))<11
stairs=sorted(vec(e)[1]+vec(e,'size')[0]/2 for e in kids(hub,'Peldaño'))
assert max(b-a for a,b in zip(stairs,stairs[1:]))<1
route=sorted((vec(e)[2],vec(e,'size')[2],vec(e)[1]) for e in kids(hub,'Tabla'))
for (a,wa,ha),(b2,wb,hb) in zip(route,route[1:]):
    assert a+wa/2>=b2-wb/2 and abs(ha-hb)<=1
assert route[0][0]-route[0][1]/2<176 and route[-1][0]+route[-1][1]/2>585-202
points=[]
for i,z in enumerate(zones[1:],1):
    for n in ['Tierra','Portal0','Vigía','Secreto','Salida','Regreso','Cofre1','Cofre2']:one(z,n)
    one(hub,'Portal'+str(i))
    for j in range(1,10):
        x,y,z0=vec(one(one(z,'Gema'+str(j)),'Corazón'))
        cx,cy,cz=vec(one(z,'Tierra'))
        assert math.hypot(cx-x,cz-z0)<202 and abs(y-cy-5.17)<.01
        points.append((x,z0))
    if v>=5:
        prev=None
        for j in range(1,9):
            p=vec(one(z,'Salto'+str(j)))
            if prev:assert math.dist(p,prev)<10.6 and abs(p[1]-prev[1])<1.6
            prev=p
        one(z,'Premio')
if v>=6:assert len(kids(zones[10],'Vínculo'))==2 and one(zones[10],'SelloFinal') is not None
extent=[max(x)-min(x) for x in zip(*points)]
assert min(extent)>=4000
print(f'v0.{v} · {len(items)} instancias, {len(partes)} piezas, {len(saved)} scripts idénticos, {len(route)} tramos continuos')
print('Extensión entre cristales',extent,'· materiales',len({prop(o,'Material').text for o in partes}))
print('Piezas por zona', [sum(prop(o,'size') is not None for o in z.iter("Item")) for z in zones])
