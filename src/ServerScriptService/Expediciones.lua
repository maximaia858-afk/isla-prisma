-- Actividades de la segunda fase. Progreso por jugador y marcas de tiempo del servidor.
local E={}
local A
local function total(t)
    local n=0
    for _,v in t do if v then n+=1 end end
    return n
end
function E.reclamar(w)
    if w.reclamada or w.escapes<3 or w.ayudas<1 or total(w.islas)<3 then return 0 end
    w.reclamada=true
    return 900
end
function E.hud(s)
    local d,w=s.d,s.d.semanal
    local txt=if w.reclamada then "Semanal cobrada" else
        string.format("Semanal · Islas %d/3 · Escapes %d/3 · Ayudas %d/1",math.min(3,total(w.islas)),math.min(3,w.escapes),math.min(1,w.ayudas))
    s.p:SetAttribute("Semanal",txt.."\nRacha "..d.racha.." días")
    local root=A.actual(s)
    if root and d.objetos.Linterna and not root:FindFirstChild("Linterna") then
        local l=Instance.new("PointLight")
        l.Name="Linterna"
        l.Range=27
        l.Color=Color3.fromRGB(255,228,182)
        l.Brightness=1.9
        l.Parent=root
    end
end
function E.salto(estado,id,t)
    if id==1 then return {n=1,t=t,t0=t} end
    if not estado or t-estado.t>10 or t-estado.t<.18 or id~=estado.n+1 then return estado end
    estado.t=t
    estado.n=id
    return estado
end
function E.paso(s,z,pos,t)
    if z.i==0 then return end
    local key="salto"..z.i
    if not s.d.tesoros[key] and not s.enlace then
        local actual=s.salto
        if actual and (actual.i~=z.i or t-actual.t>10) then s.salto=nil end
        for j,pad in z.saltos do
            local delta=pos-pad.Position
            if math.abs(delta.X)>3.8 or math.abs(delta.Z)>3.8 or delta.Y<1.2 or delta.Y>5.7 then continue end
            if j==1 and (not s.salto or s.salto.n~=1) then
                s.salto=E.salto(nil,1,t)
                s.salto.i=z.i
                A.aviso(s,"Salta en orden · 1 de 8")
            elseif s.salto and j==s.salto.n+1 then
                E.salto(s.salto,j,t)
                if s.salto.n==j then A.aviso(s,"Salto "..j.." de 8") end
            end
            if s.salto and s.salto.n==8 and j==8 and t-s.salto.t0>=1.6 and A.cargar(s,z.i,3,z.folder.Premio) then
                s.d.tesoros[key]=true
                s.salto=nil
            end
        end
    end
    if z.i==7 and math.abs(pos.X-z.o.X-55)<41 and math.abs(pos.Z-z.o.Z+54)<21 and pos.Y-z.o.Y<3.3 then
        if A.espera(s,"lodo",2) then
            A.aviso(s,"¡Barro! Cruza las hojas sin detenerte")
            local root=A.actual(s)
            if root then root.CFrame=CFrame.new(z.o+Vector3.new(14,5,-53)) end
        end
    end
    if z.i==6 and (pos-z.o-Vector3.new(0,0,20)).Magnitude<30 then
        local root,h=A.actual(s)
        if root and h.FloorMaterial==Enum.Material.Ice and h.MoveDirection.Magnitude>.4 then
            root.AssemblyLinearVelocity+=h.MoveDirection*2.7
        end
    end
end
function E.iniciar(api)
    A=api
    for i,z in A.zonas do
        if i==0 then continue end
        z.saltos={}
        for j=1,8 do z.saltos[j]=z.folder:WaitForChild("Salto"..j) end
        A.texto(z.saltos[1],"Saltos · épico al final",4,46)
        local pad=z.folder.Portal0
        local p=Instance.new("Part")
        p.Name="Refugio"
        p.Material=Enum.Material.Neon
        p.Shape=Enum.PartType.Ball
        p.Size=Vector3.new(3,3,3)
        p.Position=pad.Position+Vector3.new(15,0,-12)
        p.Color=Color3.fromRGB(127,255,162)
        p.Anchored=true
        p.CanCollide=false
        p.Parent=z.folder
        A.texto(p,"Protege a un compañero",3,35)
        A.prompt(p,"Aliado con carga a menos de 65","Proteger",8,function(s)
            if s.d.entregas<A.Z[i].meta then return end
            for _,o in A.sesiones do
                if s~=o and o.zona==i and #o.carga>0 and A.cerca(o,p.Position,65)
                    and os.clock()>o.immune and A.espera(s,"proteger",40) then
                    o.immune=os.clock()+6
                    s.d.semanal.ayudas+=1
                    A.aviso(o,"¡Un compañero te protege 6 segundos!")
                    A.premio(s,10,"Ayuda prestada")
                    return
                end
            end
            A.aviso(s,"Espera a un compañero en peligro")
        end)
    end
    local t=A.mapa.Z0.Misiones
    local lever=t:Clone()
    lever:ClearAllChildren()
    lever.Name="Semanal"
    lever.Position=t.Position+Vector3.new(-14,-4,0)
    lever.Size=Vector3.new(3,4,3)
    lever.Material=Enum.Material.Neon
    lever.Color=Color3.fromRGB(168,99,255)
    lever.Parent=t.Parent
    A.prompt(lever,"Semanal · 900","Reclamar",9,function(s)
        local n=E.reclamar(s.d.semanal)
        A.premio(s,n,if n>0 then "¡Semana completada!" else s.p:GetAttribute("Semanal"))
    end)
    A.texto(lever,"Semanal",4,38)
    local city=A.mapa.Z8
    local towers={}
    for _,p in city:GetChildren() do if p.Name=="Torre" then table.insert(towers,p) end end
    table.sort(towers,function(a,b) return a.Position.X<b.Position.X end)
    local function techo(p) return p.Position+Vector3.yAxis*(p.Size.Y/2+4) end
    local a,b=techo(towers[2]),techo(towers[6])
    local function punto(pos,dest,label,tiempo)
        local p=Instance.new("Part")
        p.Name="Estación"
        p.Anchored=true
        p.Shape=Enum.PartType.Ball
        p.Color=Color3.fromHex("ffbf4e")
        p.Material=Enum.Material.Neon
        p.Size=Vector3.one*3
        p.CanCollide=false
        p.Position=pos
        p.Parent=city
        A.prompt(p,"Grúas del este",label,10,function(s)
            if s.d.entregas>=A.Z[8].meta then A.viajar(s,dest,"Tirolina",tiempo) end
        end)
    end
    punto(A.centros[8]+Vector3.new(-80,3,-82),a,"Ascensor",2)
    punto(a,b,"Tirolina",3)
    punto(b,A.centros[8]+Vector3.new(80,4,-80),"Bajar",2)
    local cable=Instance.new("Part")
    cable.Size=Vector3.new(.22,.22,(b-a).Magnitude)
    cable.CFrame=CFrame.lookAt((a+b)/2,b)+Vector3.yAxis*3
    cable.Anchored=true
    cable.CanCollide=false
    cable.Color=Color3.fromHex("233357")
    cable.Material=Enum.Material.Metal
    cable.Parent=city
    local mira=Instance.new("Part")
    mira.Anchored=true
    mira.CanCollide=false
    mira.Material=Enum.Material.Neon
    mira.Color=Color3.fromHex("abf22f")
    mira.Size=Vector3.new(4,1,4)
    mira.Position=b+Vector3.new(-8,-2,-9)
    mira.Parent=city
    A.prompt(mira,"Mirador · una vez al día","Admirar",7,function(s)
        if s.d.entregas>=A.Z[8].meta and not s.d.tesoros.mirador then
            s.d.tesoros.mirador=true
            A.premio(s,220,"¡En lo más alto!")
        end
    end)
end
return E
