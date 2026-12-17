local R=require("../src/ReplicatedStorage/Reglas")
local Z=require("../src/ReplicatedStorage/Islas")
local n=0
local function eq(a,b)
    n+=1
    assert(a==b,tostring(n).." · "..tostring(a).." ≠ "..tostring(b))
end
local t=1800000000
local d=R.perfil({monedas=48,nivelVelocidad=0,capacidad=1,otro="conservar"})
eq(d.ingresoTotal,0)
eq(R.fecha(d,t,false),0)
eq(R.comprar(d,"Velocidad"),false)
eq(R.comprar(d,"malicioso"),false)
eq(R.comprar(d,"Mochila"),false)
eq(d.monedas,48)
eq(R.entregar(d,{},1),0)
local c={{isla=1,r=1,valor=10,peso=1.5}}
eq(R.entregar(d,c,2),20)
eq(R.entregar(d,c,2),0)
eq(d.entregas,1)
eq(d.monedas,68)
eq(R.comprar(d,"Velocidad"),true)
eq(d.monedas,18)
eq(R.fecha(d,t,true),5)
eq(R.fecha(d,t,true),0)
eq(R.cofre(d,"uno"),25)
eq(R.cofre(d,"uno"),0)
eq(R.diaria(d),0)
d.mision.anillos=1
d.mision.pesca=2
d.mision.entregas=5
eq(R.diaria(d),150)
eq(R.diaria(d),0)
eq(R.fecha(d,t+86400,true),10)
eq(R.cofre(d,"uno"),25)
eq(R.fecha(d,t+4*86400,true),5)
local datos=R.guardar(nil,d,"a")
eq(datos.revision,1)
eq(R.guardar(datos,d,"a"),datos)
eq(R.guardar(datos,d,"b"),nil)
local rest=R.perfil(datos)
eq(rest.otro,"conservar")
eq(rest.monedas,d.monedas)
eq(rest.entregas,d.entregas)
eq(rest.nivelVelocidad,1)
eq(R.guardar(datos,rest,"c").revision,2)
eq(R.perfil({capacidad=1e30,nivelVelocidad=-3}).capacidad,3)
eq(R.perfil({monedas=0/0}).monedas,0)
eq(R.ingreso({entregas=100000}),30)
local rar={0,0,0,0}
for j=1,1000 do rar[R.rareza(j)]+=1 end
eq(table.concat(rar,","),"850,120,27,3")
local p=R.perfil()
R.fecha(p,t,false)
local secs=0
for i=1,10 do
    eq(Z[i].valor,({10,30,50,80,120,180,260,380,550,800})[i])
    eq(R.guardian(i,true)<16,true)
    eq(R.ritmo(p,{{peso=R.peso(i)}})<16,true)
    eq(R.ritmo(p,{{peso=R.peso(i)},{peso=R.peso(i)},{peso=R.peso(i)}})>=9,true)
end
for j=1,6 do
    -- 10 studs de tutorial. Otras vueltas a pie con margen para dos portales.
    local coste=if j==1 then 10/16+28/14.5+8 else (75+45)/16+(62+49)/14.5+12
    secs+=coste
    eq(R.entregar(p,{{isla=1,r=1,valor=10}},1),10)
    if j==5 then
        eq(R.comprar(p,"Velocidad"),true)
        eq(secs<180,true)
        print(string.format("Estimación velocidad 1 · %.1f s",secs))
    end
end
eq(secs<900,true)
eq(R.siguiente(p,Z),3)
print(string.format("Estimación Bosque · %.1f s",secs))
p.monedas=10000
eq(R.comprar(p,"Mochila"),true)
eq(R.comprar(p,"Mochila"),true)
eq(R.comprar(p,"Mochila"),false)
eq(R.comprar(p,"Escudo"),true)
eq(R.comprar(p,"Escudo"),false)
eq(R.comprar(p,"Ninguna"),false)
eq(R.entregar(p,{{isla=1,r=1,valor=10},{isla=2,r=2,valor=150},{isla=3,r=3,valor=750}},1.5),1365)
eq(p.zonas["3"],1)
eq(p.album["2-2"],true)
print(n,"comprobaciones de reglas correctas")
