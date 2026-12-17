-- Integración con los scripts reales sobre el árbol deserializado. Servicios, tiempo y avatar simulados.
-- No simula físicas, streaming, dispositivos ni acceso a Internet.
local r=require("@lune/roblox")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local V,C,I=r.Vector3,r.CFrame,r.Instance
local ver=require("@lune/process").args[1] or "6"
local place=r.deserializePlace(fs.readFile("build/v0."..ver.."/Isla-Prisma-v0."..ver..".rbxlx"))
place.PlaceId=0
local ws=place.Workspace
local map=ws.IslaPrisma
local signals={}
local function signal(inst,k)
    local id=inst:GetDebugId()..k
    if not signals[id] then
        local f={}
        signals[id]={Connect=function(_,fn) table.insert(f,fn) end,
            Fire=function(_,...)
                for _,fn in f do fn(...) end
            end}
    end
    return signals[id]
end
for class,keys in {ProximityPrompt={"Triggered"},ClickDetector={"MouseClick"},Players={"PlayerAdded","PlayerRemoving"},
    Player={"CharacterAdded"},Humanoid={"Died"}} do
    for _,k in keys do r.implementProperty(class,k,function(i) return signal(i,k) end) end
end
for _,p in ws:GetDescendants() do
    if p:IsA("BasePart") then p.Position=p.CFrame.Position end
end
r.implementMethod("Instance","WaitForChild",function(i,n) return assert(i:FindFirstChild(n),"Falta "..i.Name.."."..n) end)
r.implementMethod("Model","GetPivot",function(i)
    return (i:FindFirstChild("Corazón") or i:FindFirstChild("Máscara") or i:FindFirstChildOfClass("Part")).CFrame
end)
r.implementMethod("Model","ScaleTo",function() end)
r.implementMethod("Model","PivotTo",function() end)
r.implementMethod("RemoteEvent","FireAllClients",function() end)
r.implementMethod("RemoteEvent","FireClient",function() end)
r.implementMethod("Players","GetPlayers",function(i) return i:GetChildren() end)
r.implementMethod("Player","RequestStreamAroundAsync",function() end)
r.implementMethod("DataModel","BindToClose",function() end)
local clock=100
local jobs={}
r.implementMethod("Workspace","GetServerTimeNow",function() return clock end)
local function step(co,...)
    local ok,delay=coroutine.resume(co,...)
    if not ok then error(debug.traceback(co,tostring(delay))) end
    if coroutine.status(co)~="dead" then table.insert(jobs,{co,clock+(delay or .1)}) end
end
local function avanzar(dt)
    local endAt=clock+dt
    while clock<endAt do
        clock+=.04
        local curr=jobs
        jobs={}
        for _,j in curr do
            if j[2]<=clock then step(j[1],.1) else table.insert(jobs,j) end
        end
    end
end
local task={wait=coroutine.yield,spawn=function(f,...) step(coroutine.create(f),...) end,
    delay=function(d,f,...) local a={...} table.insert(jobs,{coroutine.create(function() f(table.unpack(a)) end),clock+d}) end}
local cache={}
local function ejecutar(script)
    local env={game=place,workspace=ws,script=script,task=task,os={clock=function() return clock end,time=os.time,date=os.date},
        UDim=r.UDim,Instance=I,Enum=r.Enum,Color3=r.Color3,Vector3=V,UDim2=r.UDim2,Vector2=r.Vector2,CFrame=C,NumberRange=r.NumberRange,
        NumberSequence=r.NumberSequence,ColorSequence=r.ColorSequence,require=function(mod)
            if not cache[mod.Name] then cache[mod.Name]=ejecutar(mod) end
            return cache[mod.Name]
        end}
    return luau.load(script.Source,{environment=env,debugName=script.Name})()
end
local service=place:GetService("Players")
local function nuevo(id)
    local p=I.new("Player")
    p.Name="Prueba"..id
    p.UserId=-id
    p.DisplayName=p.Name
    p.Parent=service
    local model=I.new("Model")
    model.Name=p.Name
    model.Parent=ws
    local h=I.new("Humanoid")
    h.Health=100
    h.MoveDirection=V.zero
    h.FloorMaterial=r.Enum.Material.Grass
    h.Parent=model
    local root=I.new("Part")
    root.Name="HumanoidRootPart"
    root.Parent=model
    root.Position=V.new(0,10,38)
    root.CFrame=C.new(root.Position)
    local head=I.new("Part")
    head.Name="Head"
    head.Parent=model
    p.Character=model
    return p,root
end
local p,root=nuevo(1)
local q,otro=nuevo(2)
task.spawn(ejecutar,place.ServerScriptService.IslaPrismaServidor)
avanzar(.7)
local function mover(pos)
    root.Position=pos
    root.CFrame=C.new(pos)
    avanzar(.6)
end
local function pulsar(obj,jugador)
    obj:FindFirstChildOfClass("ProximityPrompt").Triggered:Fire(jugador or p)
end
assert(p:GetAttribute("Carga")==0)
mover(V.new(0,9,28))
assert(p:GetAttribute("Carga")==1 and q:GetAttribute("Carga")==0)
assert(root.Parent:FindFirstChild("CargaPrisma"))
assert(root.Parent.Humanoid.WalkSpeed<16)
mover(V.new(0,14,3))
assert(p.leaderstats.Monedas.Value==(if tonumber(ver)>=5 then 15 else 10))
assert(p.leaderstats.Entregas.Value==1)
avanzar(1.5)
assert(p.leaderstats.Entregas.Value==1)
local inicial=p.leaderstats.Monedas.Value
pulsar(map.Z0.Cofre1)
assert(p.leaderstats.Monedas.Value==inicial,"Cofre remoto")
mover(map.Z0.Cofre1.Position)
pulsar(map.Z0.Cofre1)
avanzar(.6)
pulsar(map.Z0.Cofre1)
assert(p.leaderstats.Monedas.Value==inicial+25)
mover(map.Z0.Portal10.Position)
pulsar(map.Z0.Portal10)
assert(root.CFrame.Position.X==map.Z0.Portal10.Position.X)
mover(map.Z0.Portal1.Position)
pulsar(map.Z0.Portal1)
assert(root.CFrame.Position.Z==667,"viaje a la playa")
mover(V.new(0,9,622))
assert(p:GetAttribute("Carga")==1)
mover(map.Z1.Portal0.Position)
avanzar(1.3)
pulsar(map.Z1.Portal0)
assert(root.CFrame.Position.Z==49)
mover(V.new(0,14,4))
assert(p.leaderstats.Entregas.Value==2)
mover(map.Z0.Pesca.Position)
pulsar(map.Z0.Pesca)
avanzar(.51)
pulsar(map.Z0.Pesca)
assert(p.leaderstats.Monedas.Value==inicial+35)
assert(q.leaderstats.Entregas.Value==0 and otro.Parent.Humanoid.WalkSpeed==16)
service.PlayerRemoving:Fire(q)
print("Partida 0."..ver.." · dos avatares, carga, dos entregas, cofre, accesos, pesca temprana y desconexión OK")
-- Perfil de prueba inyectado solo en este proceso. Sin comandos de administrador en el lugar.
local abrir=cache.Perfiles.abrir
cache.Perfiles.abrir=function(j)
    local s=abrir(j)
    s.d.entregas=300
    s.d.monedas=50000
    return s
end
local veterano,raiz=nuevo(3)
service.PlayerAdded:Fire(veterano)
local function ir(pos)
    raiz.Position=pos
    raiz.CFrame=C.new(pos)
    avanzar(.55)
end
for i=1,10 do
    local island=map["Z"..i]
    local meta=map.Z0["Portal"..i]
    ir(meta.Position)
    pulsar(meta,veterano)
    ir(raiz.CFrame.Position)
    assert(veterano:GetAttribute("Zona")==i,"ida "..i)
    ir(island.Gema2["Corazón"].Position)
    assert(veterano:GetAttribute("Carga")==1,"carga "..i)
    ir(island.Portal0.Position)
    avanzar(.75)
    pulsar(island.Portal0,veterano)
    ir(raiz.CFrame.Position)
    assert(veterano:GetAttribute("Zona")==0 and veterano:GetAttribute("Carga")==1,"regreso "..i)
    ir(V.new(0,14,3))
    assert(veterano.leaderstats.Entregas.Value==300+i,"entrega "..i)
    avanzar(.6)
end
print("Diez rutas de ida, carga, portal de vuelta y entrega OK")
local function comprar(n)
    local obj=map.Z0[n]
    ir(obj.Position)
    pulsar(obj,veterano)
    avanzar(.55)
end
comprar("Velocidad")
comprar("Mochila")
comprar("Mochila")
assert(veterano:GetAttribute("Capacidad")==3)
assert(veterano:GetAttribute("Ritmo")==18)
if tonumber(ver)>=5 then
    for _,k in {"Escudo","Linterna","Botas","Atajo","Imán"} do comprar(k) end
    assert(veterano:GetAttribute("Escudo")==true and raiz:FindFirstChild("Linterna"))
    ir(map.Z1.Salto8.Position+V.new(0,3,0))
    assert(veterano:GetAttribute("Carga")==0)
    for j=1,8 do ir(map.Z1["Salto"..j].Position+V.new(0,3,0)) end
    assert(veterano:GetAttribute("Valor")==150,"premio de saltos")
    ir(V.new(0,14,4))
    print("Compras, herramientas, último salto sin ruta y ruta válida OK")
end
if tonumber(ver)>=6 then
    for _,k in {"Hogar","Estela","Aura","Mascota"} do comprar(k) end
    assert(veterano:GetAttribute("Mascota") and raiz:FindFirstChild("Aura") and raiz:FindFirstChild("Estela"))
    map.Z0.Llave.Position=map.Z0.Llave.CFrame.Position
    ir(map.Z0.Llave.Position)
    pulsar(map.Z0.Llave,veterano)
    ir(raiz.CFrame.Position)
    assert(veterano:GetAttribute("EnCasa"))
    local casa=map:FindFirstChild("Refugio_-3")
    assert(casa)
    for _,obj in casa:GetChildren() do
        local prompt=obj:FindFirstChildOfClass("ProximityPrompt")
        if prompt then
            obj.Position=obj.CFrame.Position
            ir(obj.Position)
            pulsar(obj,veterano)
        end
    end
    assert(veterano:GetAttribute("EnCasa")==false)
    local ally,ar=nuevo(4)
    service.PlayerAdded:Fire(ally)
    local function moverPar(z)
        ar.Position=V.new(-584,10,2120+z)
        ir(V.new(-596,10,2120+z))
        avanzar(.57)
    end
    moverPar(-36)
    assert(ally:GetAttribute("Enlace") and veterano:GetAttribute("Enlace"))
    ar.Position=V.new(-558,10,2084)
    avanzar(.5)
    assert(not ally:GetAttribute("Enlace"))
    avanzar(4.1)
    local dinero=ally.leaderstats.Monedas.Value
    moverPar(-36)
    assert(ally:GetAttribute("Enlace"))
    for j=1,4 do moverPar(-36+20*j) end
    assert(ally.leaderstats.Monedas.Value==dinero+8000,"recompensa cooperativa")
    assert(not veterano:GetAttribute("Enlace"))
    print("Adornos, casa, vínculo roto, reintento y victoria conjunta OK")
end
-- Montaje de interfaz en un cliente simulado.
service.LocalPlayer=p
local pg=I.new("PlayerGui")
pg.Name="PlayerGui"
pg.Parent=p
r.implementProperty("GuiButton","Activated",function(i) return signal(i,"Activated") end)
r.implementProperty("Instance","DescendantAdded",function(i) return signal(i,"DescendantAdded") end)
r.implementProperty("RemoteEvent","OnClientEvent",function(i) return signal(i,"OnClientEvent") end)
r.implementProperty("RunService","RenderStepped",function(i) return signal(i,"RenderStepped") end)
r.implementProperty("RunService","Heartbeat",function(i) return signal(i,"Heartbeat") end)
r.implementMethod("RunService","IsStudio",function() return false end)
r.implementMethod("Instance","GetPropertyChangedSignal",function(i,k) return signal(i,k) end)
local oldI=I
I={new=function(n)
    local a=oldI.new(n)
    if n=="ScreenGui" then a.AbsoluteSize=r.Vector2.new(800,600) end
    return a
end}
local client=place.StarterPlayer.StarterPlayerScripts.HudCliente
task.spawn(ejecutar,client)
for _,zone in {0,1,9,10,-1} do
    p:SetAttribute("Zona",zone)
    clock+=1
    place:GetService("RunService").RenderStepped:Fire(.1)
    place:GetService("RunService").Heartbeat:Fire(.1)
end
print("Montaje del HUD simulado y cambios de zona OK")
if tonumber(ver)>=6 then
    local isla=map.Z2
    ir(isla.Circuito1.Position)
    pulsar(isla.Circuito1,veterano)
    assert(veterano:GetAttribute("Carrera")==2)
    for i=2,8 do
        avanzar(1.9)
        ir(isla["Circuito"..i].Position)
    end
    assert(not veterano:GetAttribute("Carrera"))
    avanzar(4)
    assert(string.find(place.ReplicatedStorage:GetAttribute("Tiempos"),veterano.DisplayName,1,true))
    print("Carrera de isla, control de orden y tabla de tiempos OK")
end
