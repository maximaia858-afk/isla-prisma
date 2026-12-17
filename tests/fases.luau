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
