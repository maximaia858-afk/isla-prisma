-- Isla Prisma. Las únicas entradas son interacciones físicas verificadas aquí.
local Players=game:GetService("Players")
local Rep=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local R=require(Rep:WaitForChild("Reglas"))
local Z=require(Rep:WaitForChild("Islas"))
local P=require(script.Parent:WaitForChild("Perfiles"))
local mapa=workspace:WaitForChild("IslaPrisma")
local fx=Rep:WaitForChild("Prisma")
local version=Rep:WaitForChild("Version").Value
local E=if version>=5 then require(script.Parent:WaitForChild("Expediciones")) else {}
local B=if version>=6 then require(script.Parent:WaitForChild("Eclipse")) else {}
local sesiones,entrando,zonas,centros={},{},{},{}
local inicio=os.clock()
local evento,multi="",1
local function actual(s)
    local c=s.p.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    local root=c and c:FindFirstChild("HumanoidRootPart")
    if h and h.Health>0 and root and c.Parent then return root,h end
    return nil
end
local function cerca(s,pos,r)
    local root=actual(s)
    return root and not s.viaje and (root.Position-pos).Magnitude<=r
end
local function espera(s,key,t)
    local now=os.clock()
    if (s.limite[key] or 0)>now then return false end
    s.limite[key]=now+t
    return true
end
local function texto(p,msg,h,distance,w)
    local a=Instance.new("BillboardGui")
    a.Name="Rótulo"
    a.Size=UDim2.fromOffset(w or 165,39)
    a.StudsOffsetWorldSpace=Vector3.new(0,h,0)
    a.MaxDistance=distance or 49
    a.AlwaysOnTop=true
    a.Parent=p
    local t=Instance.new("TextLabel")
    t.Text=msg
    t.TextWrapped=true
    t.Font=Enum.Font.GothamBold
    t.TextColor3=Color3.fromRGB(255,248,223)
    t.TextSize=14
    t.TextStrokeTransparency=.3
    t.Size=UDim2.fromScale(1,1)
    t.BackgroundTransparency=1
    t.Parent=a
    return t
end
local function aviso(s,msg,estilo)
    if s.p.Parent then fx:FireClient(s.p,estilo or "Aviso",msg) end
end
local function prompt(p,label,accion,r,callback)
    local a=Instance.new("ProximityPrompt")
    a.ObjectText=label
    a.ActionText=accion
    a.MaxActivationDistance=r
    a.RequiresLineOfSight=false
    a.HoldDuration=.12
    a.Parent=p
    a.Triggered:Connect(function(player)
        local s=sesiones[player]
        if s and not s.salida and a.Enabled and p:IsDescendantOf(mapa) and cerca(s,p.Position,r+1)
            and espera(s,"interactuar",.4) then callback(s) end
    end)
    return a
end
local function hud(s)
    local p,d=s.p,s.d
    local root,h=actual(s)
    local ritmo=R.ritmo(d,s.carga)
    if root then
        h.WalkSpeed=ritmo
        h.UseJumpPower=true
        h.JumpPower=if d.objetos.Botas then 61 else 50
        local head=root.Parent:FindFirstChild("Head")
        if head and version>=5 then
            local tag=head:FindFirstChild("Rótulo")
            local t=if tag then tag:FindFirstChildOfClass("TextLabel") else texto(head,"",2.1,38)
            if t then t.Text=if #s.carga>0 then "" else "✧ "..R.rango(d) end
        end
    end
    local v=0
    for _,g in s.carga do v+=g.valor end
    s.stats.Monedas.Value=d.monedas
    s.stats.Entregas.Value=d.entregas
    s.stats.Velocidad.Value=d.nivelVelocidad
    local a={Carga=#s.carga,Capacidad=d.capacidad,Valor=v,Ritmo=math.floor(ritmo*10)/10,
        Precio=R.coste(d,"Velocidad"),Bolsa=R.coste(d,"Mochila"),Altar=R.ingreso(d),Zona=s.zona,
        Rango=R.rango(d),Guardado=s.puede,Progreso=math.min(1,d.entregas/300),Escudo=d.objetos.Escudo==true}
    for k,vv in a do p:SetAttribute(k,vv) end
    for i=1,10 do p:SetAttribute("Luz"..i,d.zonas[tostring(i)] or 0) end
    local m=d.mision
    p:SetAttribute("Diaria",if m.reclamada then "Diaria cobrada" else
        string.format("Entregas %d/5 · Circuito %d/1 · Pesca %d/2 · Cofres %d/1",
        math.min(m.entregas,5),math.min(m.anillos,1),math.min(m.pesca,2),math.min(m.cofres,1)))
    if E.hud then E.hud(s) end
    if B.hud then B.hud(s) end
end
local function premio(s,n,motivo)
    if n>0 then s.d.monedas+=n end
    aviso(s,motivo..(if n>0 then "  +"..n else ""))
    hud(s)
end
local function borrar(s)
    table.clear(s.carga)
    local c=s.p.Character
    if c then
        for _,obj in c:GetChildren() do if obj.Name=="CargaPrisma" then obj:Destroy() end end
    end
    hud(s)
end
local function cargar(s,i,r,model)
    local root=actual(s)
    if not root or s.viaje or s.enlace or #s.carga>=s.d.capacidad or s.d.entregas<Z[i].meta then return false end
    local valor=Z[i].valor*R.mult[r]
    local col=Color3.fromHex(R.colores[r])
    local clone=model:Clone()
    clone.Name="CargaPrisma"
    clone:ScaleTo(.51)
    clone:PivotTo(root.CFrame*CFrame.new((#s.carga-1)*1.42,5.25+#s.carga*.48,0))
    for _,p in clone:GetDescendants() do
        if p:IsA("BasePart") then
            p.Color=col
            p.Massless=true
            p.Anchored=false
            local weld=Instance.new("WeldConstraint")
            weld.Part0=root
            weld.Part1=p
            weld.Parent=p
        elseif p:IsA("BillboardGui") or p:IsA("PointLight") then p:Destroy() end
    end
    clone.Parent=root.Parent
    table.insert(s.carga,{isla=i,r=r,valor=valor,peso=R.peso(i)})
    if #s.carga==1 then s.immune=os.clock()+2.4 end
    aviso(s,R.tipos[r].."  ·  +"..valor.." al entregar","Recoger")
    hud(s)
    return true
end
local function viajar(s,dest,modo,seg)
    local root=actual(s)
    if not root or s.viaje or s.enlace then return end
    s.viaje=true
    s.p:SetAttribute("Vehiculo",modo)
    s.carrera=nil
    s.pez=nil
    s.p:SetAttribute("Carrera",nil)
    local function mover()
        root.Anchored=true
        local a=root.Position
        local dir=if (a-dest).Magnitude>1 then (dest-a).Unit else Vector3.zAxis
        if seg then
            local now=os.clock()
            while root.Parent and os.clock()-now<seg do
                local u=math.clamp((os.clock()-now)/seg,0,1)
                local y=math.sin(u*math.pi)*(if modo=="Cañón" then 48 elseif modo=="Globo" then 105 elseif modo=="Bote" then 1 else 5)
                local v=a:Lerp(dest,u)+Vector3.yAxis*y
                root.CFrame=CFrame.lookAt(v,v+dir)
                Run.Heartbeat:Wait()
            end
        else
            pcall(function() s.p:RequestStreamAroundAsync(dest,4) end)
        end
        if root.Parent then
            root.CFrame=CFrame.new(dest)
            root.AssemblyLinearVelocity=Vector3.zero
        end
    end
    local ok=pcall(mover)
    if root.Parent then root.Anchored=false end
    s.immune=os.clock()+2.5
    s.viaje=false
    s.p:SetAttribute("Vehiculo",nil)
    if not ok then aviso(s,"Vuelve a intentar el viaje") end
end
local function comprar(s,n)
    local price=R.coste(s.d,n)
    if price==0 then aviso(s,"Ya lo tienes") return end
    if R.comprar(s.d,n) then
        premio(s,0,n.." · comprado por "..price)
    else aviso(s,"Faltan "..(price-s.d.monedas).." monedas") end
end
local api={Z=Z,R=R,zonas=zonas,centros=centros,mapa=mapa,fx=fx,sesiones=sesiones,
    actual=actual,cerca=cerca,espera=espera,hud=hud,premio=premio,aviso=aviso,
    viajar=viajar,prompt=prompt,texto=texto,cargar=cargar,borrar=borrar}
local function prepararGema(g,r)
    local part=g.modelo:FindFirstChild("Corazón")
    g.r=r
    for _,p in g.modelo:GetDescendants() do
        if p:IsA("BasePart") or p:IsA("PointLight") then p.Color=Color3.fromHex(R.colores[r]) end
    end
    g.modelo:SetAttribute("Rareza",r)
    g.etiqueta=g.etiqueta or texto(part,"",3.7,34,135)
    g.etiqueta.Text=R.tipos[r].."  ·  "..Z[g.i].valor*R.mult[r]
end
local function recoger(s,g)
    if g.oculta or #s.carga>=s.d.capacidad then return end
    if g.secreto and s.d.tesoros["s"..g.i] then return end
    if not espera(s,"recoger",.45) or not cargar(s,g.i,g.r,g.modelo) then return end
    if g.secreto then s.d.tesoros["s"..g.i]=true end
    g.oculta=true
    g.modelo.Parent=nil
    task.delay(if g.tutorial then 2 elseif g.secreto then 60 else 9,function()
        prepararGema(g,if g.tutorial then 1 elseif g.secreto then 4 else R.rareza(math.random(1000)))
        g.modelo.Parent=g.z.folder
        g.oculta=false
    end)
end
local function pesca(s,p)
    local now=os.clock()
    if not s.pez then
        local f={lugar=p,inicio=now+math.random(20,42)/10}
        s.pez=f
        aviso(s,"Espera a que pique…")
        task.delay(f.inicio-now,function()
            if s.pez==f and cerca(s,p.Position,12) then aviso(s,"¡Ahora! Vuelve a pescar","Recoger") end
        end)
        task.delay(f.inicio-now+1.85,function()
            if s.pez==f then s.pez=nil aviso(s,"Se escapó. Intenta otra vez") end
        end)
    else
        local f=s.pez
        s.pez=nil
        if f.lugar~=p or now<f.inicio or now>f.inicio+1.85 then aviso(s,"¡Fuera de tiempo!") return end
        local r=R.rareza(math.random(1000))
        s.d.mision.pesca+=1
        premio(s,({12,32,72,185})[r],"Pesca · "..R.tipos[r])
    end
end
local function portal(s,dest)
    local isla=Z[dest]
    if s.d.entregas<isla.meta then aviso(s,"Necesitas "..isla.meta.." entregas") return end
    if dest~=0 and #s.carga>0 then aviso(s,"Entrega tu carga primero") return end
    if not espera(s,"viajar",2) then return end
    viajar(s,centros[dest]+Vector3.new(0,5,if dest==0 then (s.d.objetos.Atajo and 25 or 49) else 82))
end
local aros={}
local function carrera(s,now)
    local c=s.carrera
    if not c then return end
    if now-c.inicio>80 then
        s.carrera=nil s.p:SetAttribute("Carrera",nil) aviso(s,"Se acabó el tiempo") return
    end
    if c.n==9 then return end
    if s.zona~=c.isla then
        s.carrera=nil
        s.p:SetAttribute("Carrera",nil)
        return
    end
    local p=if c.isla==0 then aros[c.n] else zonas[c.isla].folder:FindFirstChild("Circuito"..c.n)
    if not p then return end
    if not cerca(s,p.Position,7) or now-c.anterior<1.6 then return end
    c.anterior=now
    c.n+=1
    if c.n<=8 then s.p:SetAttribute("Carrera",c.n) return end
    s.carrera=nil
    s.p:SetAttribute("Carrera",nil)
    local ms=math.floor((now-c.inicio)*1000)
    if ms<14500 then return end
    if s.d.record==0 or ms<s.d.record then s.d.record=ms end
    s.d.mision.anillos+=1
    premio(s,85+10*c.isla,string.format("Circuito · %.2f s",ms/1000))
end
local function interaccion(z,p)
    local n=p.Name
    local id=tonumber(n:match("%d+$"))
    if n:match("^Portal") then
        local t=Z[id]
        local titulo=if id==0 then "Volver al altar" else id.." · "..t.nombre
        texto(p,titulo.."\n"..(if id==0 then "Templo" else t.meta.." entregas"),8,44,205)
        prompt(p,titulo,"Viajar",10,function(s) portal(s,id) end)
    elseif n:match("^Cofre") then
        prompt(p,"Tesoro","Abrir",7,function(s)
            local v=R.cofre(s.d,z.i.."-"..id)
            premio(s,v,if v>0 then "¡Tesoro!" else "Vuelve mañana")
        end)
    elseif n=="Pesca" then
        texto(p,"Pesca · pulsa dos veces",4,55)
        prompt(p,"Muelle","Pescar",12,function(s) pesca(s,p) end)
    elseif n:match("^Aro%d") or n:match("^Circuito%d") then
        if z.i==0 then aros[id]=p end
        texto(p,"Aro "..id,8,59)
        if id==1 then
            prompt(p,"8 aros · 80 s","Correr",7,function(s)
                if s.enlace or s.d.entregas<Z[z.i].meta or not espera(s,"carrera",20) then return end
                s.carrera={isla=z.i,inicio=os.clock(),anterior=os.clock(),n=2}
                s.p:SetAttribute("Carrera",2)
                aviso(s,"Pasa por el aro 2")
            end)
        end
    elseif n:match("^Diana") then
        local cd=Instance.new("ClickDetector")
        cd.MaxActivationDistance=42
        cd.Parent=p
        z.dianas[p]=p.CFrame
        cd.MouseClick:Connect(function(pl)
            local s=sesiones[pl]
            if s and s.zona==z.i and cerca(s,p.Position,42) and espera(s,"tiro",4) then
                premio(s,5,"¡Diana!")
            end
        end)
    elseif n=="Misiones" then
        texto(p,"MISIONES · 150",7,58)
        prompt(p,"Diaria · 150","Reclamar",12,function(s)
            local a=R.diaria(s.d)
            premio(s,a,if a>0 then "Misión cumplida" else s.p:GetAttribute("Diaria"))
        end)
    elseif n=="Salida" or n=="Regreso" then
        local transporte=({"Bote","Tirolina","Cañón","Tirolina","Cañón","Globo","Bote","Tirolina","Globo","Cañón"})[z.i]
        prompt(p,"Islote secreto",transporte,11,function(s)
            if s.d.entregas<Z[z.i].meta then return end
            viajar(s,z.o+Vector3.new(if n=="Salida" then 310 else 173,5,0),transporte,3.1)
        end)
    elseif n=="Globo" and p.Material==Enum.Material.WoodPlanks then
        prompt(p,"Vuelo panorámico","Subir",9,function(s) viajar(s,Vector3.new(96,11,38),"Globo",8) end)
    elseif n=="Bote" then
        prompt(p,"Mar Prisma","Navegar",12,function(s)
            local dest=if z.i==0 then 1 else 0
            viajar(s,centros[dest]+Vector3.new(if dest==0 then -199 else -225,-7,0),"Bote",if z.i<=1 then 7 else 18)
        end)
    elseif n=="Foto" then
        prompt(p,"Mirador del Alba","Posar",9,function(s)
            local _,h=actual(s)
            if h then h.Jump=true end
            fx:FireClient(s.p,"Foto","¡Sonríe!")
        end)
    elseif n=="Velocidad" or n=="Mochila" or R.precio[n] then
        local label=if R.precio[n] then n.." · "..R.precio[n] else n
        texto(p,label,6.9,52)
        prompt(p,label,"Comprar",10,function(s) comprar(s,n) end)
    elseif n=="Lava" or n=="Géiser" or n=="Hundible" or n=="Trampolín" or n=="Tobogán" then
        z.peligros[p]=p.CFrame
    end
end
for i=0,10 do
    local t=Z[i]
    local folder=mapa:WaitForChild("Z"..i)
    local o=Vector3.new(t.x,t.y,t.z)
    local z={i=i,folder=folder,o=o,gemas={},peligros={},dianas={}}
    zonas[i],centros[i]=z,o
    for _,obj in folder:GetChildren() do
        if obj:IsA("BasePart") then interaccion(z,obj)
        elseif obj.Name:match("^Gema") or obj.Name=="Secreto" then
            local g={z=z,i=math.max(i,1),modelo=obj,pos=obj:FindFirstChild("Corazón").Position,
                tutorial=i==0,secreto=obj.Name=="Secreto"}
            prepararGema(g,if g.secreto then 4 elseif obj.Name=="Gema7" then 2 else 1)
            table.insert(z.gemas,g)
        end
    end
    if i>0 then
        z.guard=folder:WaitForChild("Vigía")
        z.base=z.guard:GetPivot()
        z.pos=z.base.Position
        texto(z.guard:FindFirstChild("Máscara"),t.guardian,9,59)
    end
end
texto(mapa.Z0.Altar,"ENTREGA AQUÍ",5.4,62)
if E.iniciar then E.iniciar(api) end
if B.iniciar then B.iniciar(api) end
local function zona(pos)
    for i=0,10 do
        local v=pos-centros[i]
        if v.X>=-253 and v.X<=365 and math.abs(v.Z)<263 and math.abs(v.Y)<112 then return i end
    end
    return -1
end
local function entregar(s)
    if #s.carga==0 or not cerca(s,mapa.Z0.Altar.Position,10.6) or not espera(s,"altar",1) then return end
    local antes=R.siguiente(s.d,Z)
    local primera=s.d.entregas==0
    local pago=R.entregar(s.d,s.carga,multi)
    if pago<=0 then return end
    borrar(s)
    local prox=R.siguiente(s.d,Z)
    local extra=if prox>antes then " · ¡Abres "..Z[antes].nombre.."!" elseif primera then " · ¡Primer rescate!" else ""
    aviso(s,"+"..pago.." monedas"..extra,"Entrega")
    fx:FireAllClients("Pulso",centros[0])
end
local function efectos(s,z,pos,now)
    local root,h=actual(s)
    if not root then return end
    for p,cf in z.peligros do
        local a=cf:PointToObjectSpace(pos)
        local n=p.Name
        if n=="Hundible" and math.abs(a.X)<5 and math.abs(a.Y)<5 and math.abs(a.Z)<5 and not p:GetAttribute("Cae") then
            p:SetAttribute("Cae",true)
            task.delay(.45,function()
                p.CFrame=cf-Vector3.yAxis*4
                task.wait(2.4)
                p.CFrame=cf
                p:SetAttribute("Cae",false)
            end)
        elseif n=="Trampolín" and (pos-p.Position).Magnitude<5.9 and espera(s,n,1.5) then
            root.AssemblyLinearVelocity=Vector3.new(0,94,17)
        elseif n=="Lava" and math.abs(a.X)<3 and math.abs(a.Z)<9.5 and math.abs(a.Y)<4 then
            h.Health=0 return
        elseif n=="Géiser" and workspace:GetServerTimeNow()%6<1.2 and (pos-p.Position).Magnitude<6 then
            root.AssemblyLinearVelocity=Vector3.new(0,76,0)
        elseif n=="Tobogán" and math.abs(a.X)<3.4 and math.abs(a.Z)<3.4 and math.abs(a.Y)<3.9 then
            root.AssemblyLinearVelocity=Vector3.new(0,-19,39)
        end
    end
end
local function jugar(s,now)
    local root=actual(s)
    if not root or s.viaje or s.salida then return end
    local pos=root.Position
    if s.refugio and s.p:GetAttribute("EnCasa") and pos.Y<254 then
        s.p:SetAttribute("EnCasa",false)
        task.spawn(viajar,s,Vector3.new(0,12,38),"Rescate")
        return
    end
    -- Al salir por el portal ya no estamos sobre el Cielo aunque s.zona aún valga 9.
    if pos.Y< -19 or math.abs(pos.X)>2790 or math.abs(pos.Z)>2790 or (pos.Y<116 and pos.Y>5 and math.abs(pos.X-centros[9].X)<380 and math.abs(pos.Z-centros[9].Z)<300 and s.zona==9) then
        borrar(s)
        task.spawn(viajar,s,Vector3.new(0,12,38),"Rescate")
        return
    end
    local i=zona(pos)
    if i~=s.zona then
        s.zona=i
        if i>0 and s.d.entregas>=Z[i].meta then s.d.semanal.islas[tostring(i)]=true end
        hud(s)
    end
    if i<0 then
        if pos.Y<0 and #s.carga>0 then borrar(s) end
        if pos.Y<0 and not s.mar then s.mar=now end
        if s.mar and now-s.mar>10 then
            s.mar=nil
            task.spawn(viajar,s,Vector3.new(0,12,38),"Rescate")
        end
        return
    end
    s.mar=nil
    local z=zonas[i]
    z.activa=true
    if i==0 then entregar(s) end
    if s.carrera then carrera(s,now) end
    if s.d.entregas<Z[i].meta then return end
    efectos(s,z,pos,now)
    if not s.enlace then
        for _,g in z.gemas do
            if (g.pos-pos).Magnitude<=(s.d.objetos["Imán"] and 10 or 4.6) and
                (not g.tutorial or s.d.entregas==0) then recoger(s,g) end
        end
    end
    if E.paso then E.paso(s,z,pos,now) end
end
local function vigilar(z,dt,now)
    local meta,objetivo,dist=z.base.Position,nil,100
    for _,s in sesiones do
        if s.zona~=z.i or s.viaje or #s.carga==0 then continue end
        local root=actual(s)
        if not root then continue end
        local p=root.Position
        local localPos=p-z.o
        local d=(Vector3.new(p.X,z.pos.Y,p.Z)-z.pos).Magnitude
        local ok=false
        for _,g in s.carga do if g.isla==z.i then ok=true break end end
        if ok and localPos.Z<74 and d<dist and localPos.Magnitude<136 then
            meta=Vector3.new(p.X,z.base.Position.Y,p.Z)
            dist,objetivo=d,s
        end
    end
    if objetivo~=z.objetivo then
        local old=z.objetivo
        if old and sesiones[old.p] then
            old.p:SetAttribute("Peligro",false)
            if #old.carga>0 and old.zona==z.i and cerca(old,z.o+Vector3.new(0,3,92),23) and espera(old,"escapar",20) then
                old.d.semanal.escapes+=1
                hud(old)
            end
        end
        z.objetivo=objetivo
        if objetivo then
            objetivo.p:SetAttribute("Peligro",true)
            fx:FireAllClients("Rugido",z.pos)
        end
    end
    if objetivo and dist<5 and now>objetivo.immune then
        local root=actual(objetivo)
        if root and math.abs(root.Position.Y-z.o.Y)<8 then
            if objetivo.d.objetos.Escudo then
                objetivo.d.objetos.Escudo=nil
                objetivo.immune=now+5
                premio(objetivo,0,"El escudo absorbió el golpe")
            else
                borrar(objetivo)
                aviso(objetivo,"¡Te atrapó! Prueba otra ruta","Perder")
            end
        end
    end
    local delta=meta-z.pos
    if delta.Magnitude>.04 then
        local speed=if objetivo then R.guardian(z.i,evento=="Invasión de Sombras") else 17
        z.pos+=delta.Unit*math.min(delta.Magnitude,speed*dt)
        local face=CFrame.lookAt(z.pos,z.pos+delta.Unit)*CFrame.Angles(0,math.pi,0)
        z.guard:PivotTo(face*CFrame.new(0,.46*math.sin(now*5),0)*CFrame.Angles(0,0,.08*math.sin(now*6)))
    end
end
local function reaparecer(s,c)
    local h=c:WaitForChild("Humanoid",10)
    if not h or sesiones[s.p]~=s or s.p.Character~=c then return end
    s.immune=os.clock()+4
    h.Died:Connect(function()
        borrar(s)
        s.carrera=nil s.pez=nil s.p:SetAttribute("Carrera",nil)
        if B.salir then B.salir(s) end
    end)
    hud(s)
end
local function entrar(pl)
    if entrando[pl] or sesiones[pl] then return end
    entrando[pl]=true
    local s=P.abrir(pl)
    entrando[pl]=nil
    if pl.Parent~=Players then return end
    local n=R.fecha(s.d,os.time(),version>=5)
    local f=Instance.new("Folder")
    f.Name="leaderstats"
    for _,k in {"Monedas","Entregas","Velocidad"} do
        local v=Instance.new("IntValue") v.Name=k v.Parent=f
    end
    f.Parent=pl
    s.stats=f
    sesiones[pl]=s
    pl.CharacterAdded:Connect(function(c) reaparecer(s,c) end)
    if pl.Character then task.spawn(reaparecer,s,pl.Character) end
    hud(s)
    if n>0 then task.delay(2,function() aviso(s,"Racha "..s.d.racha.." · +"..n) end) end
end
local function salir(pl)
    local s=sesiones[pl]
    if not s then return end
    if s.salida then while sesiones[pl] do task.wait(.1) end return end
    s.salida=true
    if B.salir then B.salir(s) end
    P.guardar(s,true)
    sesiones[pl]=nil
end
Players.PlayerAdded:Connect(entrar)
Players.PlayerRemoving:Connect(salir)
for _,p in Players:GetPlayers() do task.spawn(entrar,p) end
game:BindToClose(function()
    for p in sesiones do task.spawn(salir,p) end
    local fin=os.clock()+27
    while next(sesiones) and os.clock()<fin do task.wait(.1) end
end)
task.spawn(function()
    local last=os.clock()
    while task.wait(.105) do
        local now=os.clock()
        local dt=math.min(.3,now-last)
        last=now
        for _,s in sesiones do jugar(s,now) end
        for i,z in zonas do
            if i>0 and (z.activa or z.objetivo or (z.pos-z.base.Position).Magnitude>.05) then vigilar(z,dt,now) end
            if z.activa then
                for obj,cf in z.dianas do obj.CFrame=cf+Vector3.yAxis*(3.5*math.sin(now*2+cf.X)) end
            end
            z.activa=false
        end
        if B.paso then B.paso(now,dt) end
    end
end)
local function tabla()
    local lines={}
    for _,s in sesiones do table.insert(lines,s) end
    table.sort(lines,function(a,b) return a.d.entregas>b.d.entregas end)
    local l={"RESCATES  ·  SERVIDOR"}
    for i=1,math.min(#lines,5) do table.insert(l,i.."   "..lines[i].p.DisplayName.."   "..lines[i].d.entregas) end
    local tiempos={}
    for _,s in lines do
        if s.d.record>0 then table.insert(tiempos,{t=s.d.record,n=s.p.DisplayName}) end
    end
    table.sort(tiempos,function(a,b) return a.t<b.t end)
    local lista={"CIRCUITOS · MEJORES VUELTAS"}
    for i=1,math.min(5,#tiempos) do
        table.insert(lista,string.format("%d    %s    %.2f s",i,tiempos[i].n,tiempos[i].t/1000))
    end
    Rep:SetAttribute("Tiempos",table.concat(lista,"\n"))
    local best=math.huge
    for _,s in lines do if s.d.record>0 then best=math.min(best,s.d.record) end end
    if best<math.huge then table.insert(l,string.format("Circuito · %.2f s",best/1000)) end
    Rep:SetAttribute("Ranking",table.concat(l,"\n"))
end
local segundo=0
while task.wait(1) do
    segundo+=1
    local t=math.floor(os.clock()-inicio)
    local hora=(16.7+t/40)%24
    Lighting.ClockTime=hora
    local u=(t-90)%345
    local restante=45-u
    evento,multi="",1
    if t>=90 and u<45 then evento,multi="Lluvia de cristales",2
    elseif B.evento then evento,multi,restante=B.evento(t,hora) end
    Rep:SetAttribute("Evento",if evento=="" then "" else evento.." ×"..multi.." · "..restante.." s")
    if segundo%4==1 then tabla() end
    for _,s in sesiones do
        if s.salida then continue end
        local n=R.fecha(s.d,os.time(),version>=5)
        if n>0 then aviso(s,"Racha +"..n) end
        s.ultima+=1
        if s.ultima%60==0 then
            local v=R.ingreso(s.d)
            s.d.monedas+=v
            s.d.ingresoTotal+=v
        end
        if s.ultima%120==0 then task.spawn(P.guardar,s,false) end
        if s.ultima%10==0 or n>0 then hud(s) end
    end
end
