local E=require("../src/ServerScriptService/Expediciones")
local w={islas={a=true,b=true,c=true},escapes=3,ayudas=0}
assert(E.reclamar(w)==0)
w.ayudas=1
assert(E.reclamar(w)==900)
assert(E.reclamar(w)==0)
local s=E.salto(nil,1,0)
assert(E.salto(s,8,.5).n==1)
assert(E.salto(s,2,.1).n==1)
for j=2,8 do s=E.salto(s,j,j*.65) end
assert(s.n==8)
print("Semanal, orden de saltos y tiempo mínimo correctos")
local B=require("../src/ServerScriptService/Eclipse")
local function pareja() return {n=1,inicio=0,ultimo=0} end
assert(B.avanzar(pareja(),44,25,8)=="perdido")
assert(B.avanzar(pareja(),-25,6,56)=="perdido")
assert(B.avanzar(pareja(),44,6,.1)=="seguir")
local par=pareja()
for i=1,3 do assert(B.avanzar(par,i*20-36,8,i)=="seguir") end
assert(B.avanzar(par,44,8,4)=="victoria")
assert(B.premiar(w)==8000 and B.premiar(w)==0)
assert(B.evento(90,23)=="Luna Prisma")
assert(B.evento(370,13)=="Invasión de Sombras")
assert(B.evento(550,11)=="Festival del Templo")
print("Vínculo, recorrido, pago semanal y eventos correctos")
