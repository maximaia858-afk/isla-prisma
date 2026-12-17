-- Servicios sociales y final cooperativo. Nunca se acepta un precio o importe del cliente.
local B={}
local A,pair,trade,topStore
local parcelas={}
local perfiles={}
local estilos={"60ffe4","ff739b","ffcb68","b89aff","7acaff"}
local function color(s) return Color3.fromHex(estilos[s.d.tinte or 1] or estilos[1]) end
function B.evento(t,h)
    local rato=t%720
    if h>=21 or h<3 then
        return "Luna Prisma",2,math.ceil(((3-h)%24)*40)
    elseif rato>=342 and rato<410 then return "Invasión de Sombras",1.5,410-rato
    elseif rato>=510 and rato<590 then return "Festival del Templo",2,590-rato end
    return "",1,0
end
function B.avanzar(q,dz,sep,t)
    if sep>21 or t-q.inicio>55 then return "perdido" end
    if dz>=-36+q.n*20 and t-q.ultimo>=.78 then
        q.n+=1
        q.ultimo=t
    end
    return if q.n==5 and t-q.inicio>=3.75 then "victoria" else "seguir"
end
function B.premiar(w)
    if w.jefe then return 0 end
    w.jefe=true
    return 8000
end
local function pieza(parent,n,cf,size,c,material,solid)
    local p=Instance.new("Part")
    p.Name=n
    p.CFrame=cf
    p.Size=size
    p.Color=c
    p.Material=material or Enum.Material.Neon
    p.Anchored=true
    p.CanCollide=solid or false
    p.CanTouch=false
    p.CanQuery=false
    p.Parent=parent
    return p
end
local function fin(ok)
    if not pair then return end
    local old=pair
    pair=nil
    old.g:Destroy()
    for _,s in old.team do
        s.enlace=false
        s.p:SetAttribute("Enlace",false)
        s.limite.jefe=os.clock()+4
        if ok then
            local n=B.premiar(s.d.semanal)
            s.d.semanal.ayudas+=1
            A.premio(s,n,if n>0 then "¡Centinela Mayor vencido!" else "¡Ayudaste al equipo!")
            A.fx:FireClient(s.p,"Entrega","Eclipse disipado · +"..n)
        else
            A.aviso(s,"Vínculo roto · volved a los dos círculos")
            A.hud(s)
        end
    end
end
local function empezar(s,t,now)
    if pair or s==t then return end
    if s.d.semanal.jefe and t.d.semanal.jefe then return end
    local g=A.mapa.Z10.Eclipse:Clone()
    g.Name="PrismaCompartido"
    g:ScaleTo(.4)
    g:PivotTo(CFrame.new(A.centros[10]+Vector3.new(0,12,-36)))
    g.Parent=A.mapa.Z10
    pair={team={s,t},inicio=now,ultimo=now,n=1,g=g,golpe=now+3}
    for _,o in pair.team do
        o.enlace=true
        o.p:SetAttribute("Enlace",true)
        A.aviso(o,"¡Enlace! Avanzad juntos. Saltad al ver el pulso.")
        A.hud(o)
    end
end
local function islaPrivada(s,base)
    local model=Instance.new("Model")
    model.Name="Refugio_"..s.p.UserId
    model.Parent=A.mapa
    local function box(x,y,z,w,h,d,c,mat,solid)
        return pieza(model,"Hogar",CFrame.new(base+Vector3.new(x,y,z)),Vector3.new(w,h,d),Color3.fromHex(c),mat,solid)
    end
    local platform=box(0,-3,0,6,74,74,"64bd83",Enum.Material.Grass,true)
    platform.Shape=Enum.PartType.Cylinder
    platform.CFrame*=CFrame.Angles(0,0,math.pi/2)
    box(0,.3,-7,28,.6,22,"d7ac7c",Enum.Material.WoodPlanks,true)
    for _,x in {-12,12} do
        for _,z in {-16,2} do box(x,6,z,1.4,12,1.4,"825030",Enum.Material.Wood,true) end
        box(x*.58,14,-7,17,1.8,26,"1e607d",Enum.Material.Slate,true).CFrame*=CFrame.Angles(0,0,-math.sign(x)*.34)
        box(x*1.94,5,0,2.2,10,2.2,"904827",Enum.Material.Wood)
        box(x*1.94,12,0,12,11,12,"42b281",Enum.Material.Grass).Shape=Enum.PartType.Ball
    end
    local salida=box(0,3,25,7,6,1,"7bffef")
    A.prompt(salida,"Refugio","Regresar",10,function(o)
        if s==o then
            s.p:SetAttribute("EnCasa",false)
            A.viajar(s,Vector3.new(0,11,49))
        end
    end)
    local rug=box(0,.76,-6,15,.18,11,"bb6aff",Enum.Material.Fabric)
    local orb=box(0,5,-16,4,4,4,"de4879")
    orb.CFrame*=CFrame.Angles(0,0,.78)
    local function paint()
        local c=Color3.fromHex(estilos[s.d.casa or 1] or estilos[1])
        rug.Color=c
        orb.Color=c
    end
    paint()
    A.prompt(rug,"Alfombra y lámpara","Decorar",10,function(o)
        if o==s then s.d.casa=(s.d.casa or 1)%#estilos+1 paint() end
    end)
    s.refugio={modelo=model,base=base}
end
local function visitar(s)
    if not s.d.objetos.Hogar then return end
    if #s.carga>0 then A.aviso(s,"Primero entrega tu carga") return end
    if not s.refugio then
        local num=1
        while parcelas[num] do num+=1 end
        parcelas[num]=s
        s.parcela=num
        islaPrivada(s,Vector3.new(-2000+(num%24)*156,310,-1850+math.floor(num/24)*165))
    end
    s.p:SetAttribute("EnCasa",true)
    A.viajar(s,s.refugio.base+Vector3.new(0,5,10))
end
local function estilo(s)
    if not s.d.objetos.Estela and not s.d.objetos.Aura then
        A.aviso(s,"Primero consigue una estela o un aura") return
    end
    local now=os.clock()
    if not trade or now>trade.hasta or not A.cerca(trade.a,trade.p.Position,11) then
        trade={a=s,hasta=now+18,p=A.mapa.Z0.Trueque}
        A.aviso(s,"Ofreces tu color. Otro jugador debe aceptar en 18 s")
    elseif trade.a==s then
        if not trade.b or not A.cerca(trade.b,trade.p.Position,11) then
            trade=nil
            A.aviso(s,"Oferta cancelada")
            return
        end
        local b=trade.b
        s.d.tinte,b.d.tinte=b.d.tinte,s.d.tinte
        trade=nil
        for _,o in {s,b} do A.premio(o,0,"¡Colores intercambiados!") end
    elseif not trade.b then
        trade.b=s
        A.aviso(trade.a,s.p.DisplayName.." aceptó. Vuelve a pulsar para confirmar")
        A.aviso(s,"Aceptaste intercambiar el color. Espera la confirmación")
    elseif s==trade.b then trade=nil A.aviso(s,"Cancelado")
    else A.aviso(s,"Puesto ocupado") end
end
local function ranking()
    local Players=game:GetService("Players")
    local Rep=game:GetService("ReplicatedStorage")
    local ds=game:GetService("DataStoreService")
    if game.PlaceId~=0 then
        pcall(function() topStore=ds:GetOrderedDataStore("PrismaRescates1") end)
    end
    while task.wait(4) do
        local amigos={}
        for p,s in A.sesiones do
            amigos[p]={}
            for q,t in A.sesiones do
                if q~=p and q.UserId>0 and p.UserId>0 then
                    local ok,friend=pcall(function() return p:IsFriendsWithAsync(q.UserId) end)
                    if ok and friend then table.insert(amigos[p],{q.DisplayName,t.d.entregas}) end
                end
            end
            table.sort(amigos[p],function(a,b) return a[2]>b[2] end)
            local msg="Amigos aquí"
            for j=1,math.min(3,#amigos[p]) do
                msg..=" · "..amigos[p][j][1].." "..amigos[p][j][2]
            end
            p:SetAttribute("Amigos",msg)
            if topStore and s.puede and s.d.entregas>0 and s.ultimoTop~=s.d.entregas then
                local rescates=s.d.entregas
                local ok=pcall(function()
                    topStore:UpdateAsync(tostring(p.UserId),function(v) return math.max(v or 0,rescates) end)
                end)
                if ok then s.ultimoTop=rescates end
            end
        end
        if topStore then
            pcall(function()
                local msg="GLOBAL"
                for _,e in topStore:GetSortedAsync(false,3):GetCurrentPage() do
                    local id=tonumber(e.key)
                    perfiles[id]=perfiles[id] or Players:GetNameFromUserIdAsync(id)
                    msg..="\n"..perfiles[id].." · "..e.value
                end
                Rep:SetAttribute("Global",msg)
            end)
        end
        task.wait(86)
    end
end
function B.hud(s)
    local keys={}
    for k,v in s.d.album do if v then table.insert(keys,k) end end
    table.sort(keys)
    s.p:SetAttribute("Coleccion","|"..table.concat(keys,"|").."|")
    if not s.d.tinte then s.d.tinte=math.random(#estilos) end
    local root,h=A.actual(s)
    if not root then return end
    if s.enlace then h.WalkSpeed=12 end
    local obj=s.d.objetos
    local c=color(s)
    if obj.Estela and not root:FindFirstChild("Estela") then
        local a,b=Instance.new("Attachment"),Instance.new("Attachment")
        a.Position=Vector3.new(0,.1,.54)
        b.Position=Vector3.new(0,-1.8,.54)
        a.Parent=root
        b.Parent=root
        local t=Instance.new("Trail")
        t.Name="Estela"
        t.Attachment0=a
        t.Attachment1=b
        t.Lifetime=.55
        t.LightEmission=.75
        t.Transparency=NumberSequence.new(.15,1)
        t.Parent=root
    end
    if root:FindFirstChild("Estela") then root.Estela.Color=ColorSequence.new(c) end
    if obj.Aura and not root:FindFirstChild("Aura") then
        local a=Instance.new("ParticleEmitter")
        a.Texture="rbxasset://textures/particles/sparkles_main.dds"
        a.Name="Aura"
        a.Rate=10
        a.LightEmission=.95
        a.Lifetime=NumberRange.new(.7,1.3)
        a.Speed=NumberRange.new(1.4,3.3)
        a.Parent=root
    end
    if root:FindFirstChild("Aura") then
        root.Aura.Enabled=#s.carga>0
        root.Aura.Color=ColorSequence.new(c)
    end
    s.p:SetAttribute("Mascota",obj.Mascota and c or nil)
end
function B.salir(s)
    if s.enlace then fin(false) end
    if trade and (trade.a==s or trade.b==s) then trade=nil end
    if s.refugio then
        s.refugio.modelo:Destroy()
        s.refugio=nil
        parcelas[s.parcela]=nil
    end
    s.p:SetAttribute("EnCasa",false)
end
function B.iniciar(api)
    A=api
    local hub=A.mapa.Z0
    local llave=pieza(hub,"Llave",CFrame.new(31,9,123),Vector3.new(3,3,3),Color3.fromHex("ffbf49"))
    A.prompt(llave,"Casa personal","Entrar",8,visitar)
    A.texto(llave,"Tu refugio",4,32)
    A.prompt(hub.Trueque,"Color de estela y aura","Intercambiar",10,estilo)
    A.texto(hub.Trueque,"Trueque de colores",7,39)
    for _,z in A.mapa.Z10:GetChildren() do
        if z.Name=="Vínculo" then A.texto(z,"2 jugadores · sin carga",4.5,65) end
    end
    A.texto(A.mapa.Z10.Eclipse:FindFirstChild("Corazón"),"CENTINELA MAYOR · 8 000 por semana",23,170,338)
    local poses=pieza(hub,"Pose",CFrame.new(11,8,-48),Vector3.new(2,2,2),Color3.fromHex("ffe8bb"))
    A.prompt(poses,"Fotografía","Bailar",7,function(s)
        local _,h=A.actual(s)
        if h then
            local ok,res=pcall(function() return h:PlayEmoteAsync("dance") end)
            if not ok or not res then h.Jump=true end
        end
    end)
    task.spawn(ranking)
end
function B.paso(t)
    local center=A.centros[10]
    if not pair then
        local left,right
        for _,s in A.sesiones do
            if s.zona==10 and not s.salida and #s.carga==0 and s.d.entregas>=A.Z[10].meta and (s.limite.jefe or 0)<=t then
                if A.cerca(s,center+Vector3.new(-6,4,-36),5) then left=s end
                if A.cerca(s,center+Vector3.new(6,4,-36),5) then right=s end
            end
        end
        if left and right then empezar(left,right,t) end
        return
    end
    local s,o=pair.team[1],pair.team[2]
    local a,b=A.actual(s),A.actual(o)
    if not a or not b then fin(false) return end
    local mid=(a.Position+b.Position)*.5
    local localPos=mid-center
    if math.abs(localPos.X)>23 or math.abs(localPos.Y)>18 or math.abs(localPos.Z)>57 then fin(false) return end
    local resultado=B.avanzar(pair,localPos.Z,(a.Position-b.Position).Magnitude,t)
    if resultado~="seguir" then fin(resultado=="victoria" and (localPos-Vector3.new(0,4,44)).Magnitude<11) return end
    pair.g:PivotTo(CFrame.new(mid+Vector3.yAxis*(8+math.sin(t)*.5))*CFrame.Angles(0,t,0))
    if t>=pair.golpe then
        A.fx:FireAllClients("Rugido",mid-Vector3.yAxis*4)
        pair.golpe=t+3.45
        local identity=pair
        task.delay(.63,function()
            if pair~=identity then return end
            for _,root in {a,b} do
                if root.Parent and root.Position.Y-center.Y<5.1 then
                    root.AssemblyLinearVelocity=Vector3.new(0,15,-29)
                end
            end
        end)
    end
end
return B
