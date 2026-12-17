-- Reglas deterministas. No dependen de servicios ni conceden premios por sí solas.
local R = {}
R.precio = {["Imán"]=400, Escudo=110, Botas=550, Linterna=220, Atajo=950, Mascota=1800, Estela=1350, Aura=1600, Hogar=900}
local function entero(n,lo,hi)
    n=tonumber(n)
    return if n and n==n then math.clamp(math.floor(n),lo,hi) else lo
end
function R.perfil(raw)
    local a=if type(raw)=="table" then table.clone(raw) else {}
    for _,k in {"monedas","entregas","ingresoTotal","revision","racha","dia","record"} do
        a[k]=entero(a[k],0,1e12)
    end
    a.nivelVelocidad=entero(a.nivelVelocidad,0,10)
    a.capacidad=entero(a.capacidad,1,3)
    for _,k in {"mision","semanal","zonas","album","objetos","tesoros","visitas"} do
        if type(a[k])~="table" then a[k]={} end
    end
    return a
end
function R.fecha(d,t,bonos)
    local day=math.floor(t/86400)
    local week=math.floor((day+3)/7)
    local date=os.date("!%Y-%m-%d",t)
    if d.mision.fecha~=date then
        d.mision={fecha=date,entregas=0,anillos=0,pesca=0,cofres=0,reclamada=false}
        d.tesoros={}
    end
    if d.semanal.id~=week then
        d.semanal={id=week,escapes=0,ayudas=0,islas={},reclamada=false}
    end
    if bonos and d.dia<day then
        d.racha=if d.dia==day-1 then math.min(7,d.racha+1) else 1
        d.dia=day
        local n=5*d.racha
        d.monedas+=n
        return n
    end
    return 0
end
function R.ingreso(d) return math.min(30,math.floor(d.entregas/5)) end
function R.rango(d)
    return if d.entregas>=258 then "Leyenda Prisma" elseif d.entregas>=80 then "Guardián"
        elseif d.entregas>=17 then "Explorador" else "Novato"
end
function R.rareza(r)
    return if r<=3 then 4 elseif r<=30 then 3 elseif r<=150 then 2 else 1
end
R.mult={1,5,15,50}
R.tipos={"Común","Dorado","Épico","Legendario"}
R.colores={"58efff","ffbe35","b889ff","ff65ac"}
function R.peso(i) return 1.5+0.34*(math.max(i,1)-1) end
function R.ritmo(d,carga)
    local w=0
    for _,g in carga do w+=g.peso end
    return math.max(9+1.1*d.nivelVelocidad,16+2*d.nivelVelocidad-w)
end
function R.guardian(i,invasion) return (7.75+.51*i)*(invasion and 1.14 or 1) end
function R.coste(d,n)
    if n=="Velocidad" then return if d.nivelVelocidad<10 then 50*(d.nivelVelocidad+1) else 0 end
    if n=="Mochila" then return ({250,600,0})[d.capacidad] end
    if d.objetos[n] then return 0 end
    return R.precio[n] or 0
end
function R.comprar(d,n)
    local coste=R.coste(d,n)
    if coste<=0 or d.monedas<coste then return false end
    d.monedas-=coste
    if n=="Velocidad" then d.nivelVelocidad+=1
    elseif n=="Mochila" then d.capacidad+=1
    else d.objetos[n]=true end
    return true
end
function R.siguiente(d,z)
    for i=1,10 do if d.entregas<z[i].meta then return i end end
    return 11
end
function R.entregar(d,carga,mult)
    if #carga==0 or #carga>d.capacidad then return 0 end
    local pago=0
    for _,g in carga do
        local k=tostring(g.isla)
        d.zonas[k]=(d.zonas[k] or 0)+1
        d.album[k.."-"..g.r]=true
        pago+=g.valor
    end
    d.entregas+=#carga
    d.mision.entregas+=#carga
    pago=math.floor(pago*mult*(if d.objetos.Mascota then 1.03 else 1))
    d.monedas+=pago
    table.clear(carga)
    return pago
end
function R.diaria(d)
    local m=d.mision
    if m.reclamada or m.entregas<5 or m.anillos<1 or m.pesca<2 or m.cofres<1 then return 0 end
    m.reclamada=true
    return 150
end
function R.cofre(d,id)
    if d.tesoros[id] then return 0 end
    d.tesoros[id]=true
    d.mision.cofres+=1
    return 25
end
function R.guardar(old,snapshot,token)
    if old~=nil and type(old)~="table" then return nil end
    if old and old.escritura==token then return old end
    if ((old and old.revision) or 0)~=snapshot.revision then return nil end
    local nextData=table.clone(snapshot)
    nextData.revision+=1
    nextData.escritura=token
    return nextData
end
return R
