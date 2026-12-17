local Players=game:GetService("Players")
local Rep=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local light=game:GetService("Lighting")
local me=Players.LocalPlayer
local Z=require(Rep:WaitForChild("Islas"))
local R=require(Rep:WaitForChild("Reglas"))
local play=require(script.Parent:WaitForChild("Sonido"))
local version=Rep:WaitForChild("Version").Value
local fx=Rep:WaitForChild("Prisma")
if version>=6 then require(script.Parent:WaitForChild("Vida")).iniciar() end
local C=Color3.fromHex
local V=Vector3.new
local function get(k,x) local v=me:GetAttribute(k) if v==nil then return x end return v end
local function make(kind,parent,props)
    local obj=Instance.new(kind)
    for k,v in props do obj[k]=v end
    obj.Parent=parent
    return obj
end
local gui=make("ScreenGui",me:WaitForChild("PlayerGui"),{Name="IslaPrismaHUD",ResetOnSpawn=false,DisplayOrder=3})
local function round(p,r) make("UICorner",p,{CornerRadius=UDim.new(0,r)}) end
local function card(p,x,y,w,h,bg)
    local f=make("Frame",p,{BackgroundColor3=C(bg or "162846"),BorderSizePixel=0,
        Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=.08})
    round(f,13)
    make("UIStroke",f,{Thickness=1.2,Color=C("90fff5"),Transparency=.68})
    make("UIGradient",f,{Color=ColorSequence.new(C("ffffff"),C("abbadc")),Rotation=75})
    return f
end
local function label(parent,x,y,w,h,size,col,txt,btn)
    local l=make(if btn then "TextButton" else "TextLabel",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundTransparency=1,Text=txt or "",TextSize=size,TextColor3=C(col),TextWrapped=true,Font=Enum.Font.GothamBold})
    return l
end
local top=card(gui,0,8,484,71)
top.AnchorPoint=Vector2.new(.5,0)
top.Position=UDim2.new(.5,0,0,6)
local scale=make("UIScale",top,{Scale=1})
local money=label(top,8,5,142,27,20,"ffd274","")
local carga=label(top,156,6,167,24,17,"6fffee","")
local speed=label(top,325,6,148,24,15,"e0c1ff","")
local title=label(top,9,32,354,24,14,"ffffff","")
local menu=label(top,368,31,107,26,14,"95fff4","DIARIO  +",true)
local bar=card(top,17,59,450,5,"405072")
local fill=make("Frame",bar,{Size=UDim2.fromScale(.01,1),BorderSizePixel=0,BackgroundColor3=C("50fada")})
round(fill,4)
local event=label(top,0,76,484,25,16,"ffefb2","")
event.TextStrokeTransparency=.3
local objective=card(gui,0,0,412,49)
objective.AnchorPoint=Vector2.new(.5,1)
local scale2=make("UIScale",objective,{Scale=1})
local arrow=label(objective,8,4,42,41,30,"7bffeb","▲")
local goal=label(objective,52,2,351,45,16,"ffffff","Sigue la luz")
local toast=label(gui,0,0,440,55,24,"ffeb8c","")
toast.AnchorPoint=Vector2.new(.5,.5)
toast.Position=UDim2.fromScale(.5,.32)
toast.TextStrokeTransparency=.25
local scale3=make("UIScale",toast,{Scale=1})
local board=card(gui,0,0,418,338)
board.Position=UDim2.fromScale(.5,.5)
board.AnchorPoint=Vector2.new(.5,.5)
local scale4=make("UIScale",board,{Scale=1})
local tab=1
local page=label(board,15,52,388,269,15,"f5f8ff","")
local tabs={"Diario","Islas","Marcas"}
if version>=6 then table.insert(tabs,"Álbum") end
local function close() board.Visible=false end
for i,name in tabs do
    local bt=label(board,6+(i-1)*91,7,91,38,15,"78f6ea",name,true)
    bt.Activated:Connect(function() tab=i end)
end
label(board,370,5,42,40,22,"ffe3a1","×",true).Activated:Connect(close)
menu.Activated:Connect(function() board.Visible=not board.Visible end)
close()
local function sizing()
    local dim=gui.AbsoluteSize
    scale.Scale=math.min(1,(dim.X-16)/484,dim.Y/410)
    scale2.Scale=math.min(1,(dim.X-18)/412,dim.Y/410)
    scale3.Scale=math.min(1,(dim.X-16)/440)
    scale4.Scale=math.min(1,(dim.X-9)/418,(dim.Y-6)/338)
    objective.Position=UDim2.new(.5,0,1,-(if dim.Y<450 then 9 else 32))
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(sizing)
sizing()
local function punto(i) return V(Z[i].x,Z[i].y,Z[i].z) end
local function target(zone,deliveries,cant,coins)
    if get("Carrera",nil) then
        local n=get("Carrera",2)
        local a=(n-1)*math.pi/4
        local radio=if zone<=0 then 118 else 112
        return punto(math.max(zone,0))+V(radio*math.cos(a),4,radio*math.sin(a)),"Cruza el aro "..n.." de 8"
    end
    if get("Enlace",false) then return punto(10)+V(0,0,44),"Juntos hasta el sello dorado" end
    if get("EnCasa",false) then return punto(0),"Decora tu refugio · salida al sur" end
    if zone==10 and cant==0 then return punto(10)+V(0,3,-36),"Jefe semanal · un jugador en cada círculo" end
    if zone<0 then return punto(0),"Mar abierto · rescate automático" end
    if zone==0 then
        if cant>0 then return punto(0),"Sube las escaleras y entrega tu carga" end
        if deliveries==0 then return V(0,9,28),"Acércate al cristal celeste" end
        if get("Precio",50)==50 and coins>=50 then return V(-34,9,41),"Compra velocidad por 50 monedas" end
        local nextZone=R.siguiente({entregas=deliveries},Z)
        local i=nextZone-1
        local v=math.floor((i-1)/2)
        return V((if i%2==1 then -1 else 1)*(16+v*17),10,63+5*v),
            "Portal "..i.." · "..Z[i].nombre..(if i<10 then "  ·  "..deliveries.."/"..Z[i+1].meta else "")
    end
    if cant>0 then return punto(zone)+V(0,3,99),"¡Vuelve por el portal del templo!" end
    if deliveries<Z[zone].meta then return punto(zone)+V(0,3,99),"Necesitas "..Z[zone].meta.." entregas" end
    return punto(zone)+V(0,3,37),"Busca un cristal · "..Z[zone].valor.." monedas"
end
local function diario(entregas)
    local list={}
    if tab==1 then
        list={get("Rango","Novato").."  ·  "..entregas.." rescates  ·  +"..get("Altar",0).."/min",
            "Cristal Madre  ·  "..math.floor(get("Progreso",0)*100).." %",
            "Velocidad  "..get("Precio",50).."    /    Mochila  "..get("Bolsa",250),
            "DIARIA  ·  150 en el tablón oeste",get("Diaria",""),get("Semanal",""),
            "Pistas · Mira detrás del agua del bosque.\nEl primer aro está al este del templo.",
            if get("Guardado",false) then "Guardado conectado" else "Sesión temporal · sin guardado"}
    elseif tab==2 then
        for i=1,10 do
            local z=Z[i]
            table.insert(list,string.format("%d   %s   ·   %s",i,z.nombre,if entregas>=z.meta then
                z.valor.."  /  "..math.min(100,5*get("Luz"..i,0)).."% de vida" else z.meta.." entregas"))
        end
    elseif tab==3 then
        list={Rep:GetAttribute("Tiempos") or "",get("Amigos",""),Rep:GetAttribute("Global") or ""}
    else
        local datos=get("Coleccion","")
        table.insert(list,"COMÚN    ·    ORO    ·    ÉPICO    ·    LEYENDA")
        for i=1,10 do
            local txt=Z[i].nombre.."    "
            for r=1,4 do txt..=if datos:find("|"..i.."-"..r.."|",1,true) then " ◆ " else " ◇ " end
            table.insert(list,txt)
        end
    end
    page.Text=table.concat(list,"\n")
end
local function localPart(color,size)
    return make("Part",workspace,{Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,
        CastShadow=false,Color=C(color),Size=size,Material=Enum.Material.Neon,Name="EfectoLocal"})
end
local function flash(point,color)
    local p=localPart(color,V(1,1,1))
    p.Shape=Enum.PartType.Ball
    p.Position=point
    p.Transparency=.38
    Tween:Create(p,TweenInfo.new(.65),{Size=V(27,27,27),Transparency=1}):Play()
    Debris:AddItem(p,.8)
end
local timer,pulso=0,0
fx.OnClientEvent:Connect(function(kind,data)
    local cam=workspace.CurrentCamera
    if kind=="Rugido" or kind=="Pulso" then
        if cam and (cam.CFrame.Position-data).Magnitude<150 then
            flash(data+V(0,5,0),if kind=="Rugido" then "ff466c" else "66ffe0")
            if kind=="Pulso" then pulso=os.clock() end
        end
        return
    end
    if kind=="Foto" then
        gui.Enabled=false
        if cam then
            local cf=cam.CFrame
            cam.CameraType=Enum.CameraType.Scriptable
            cam.CFrame=CFrame.lookAt(V(0,13,-30),V(0,10,-47))
            task.delay(4,function() cam.CFrame=cf cam.CameraType=Enum.CameraType.Custom gui.Enabled=true end)
        else gui.Enabled=true end
        return
    end
    timer=os.clock()+3
    toast.Text=data
    play(kind)
    if kind=="Entrega" then
        for i=1,18 do
            local a=math.pi*i/9
            local coin=label(gui,0,0,36,36,26,"ffd23c","●")
            coin.Position=UDim2.fromScale(.48,.49)
            Tween:Create(coin,TweenInfo.new(.33),{Position=UDim2.fromScale(.48+math.cos(a)*.19,.49+math.sin(a)*.19)}):Play()
            task.delay(.34,function()
                Tween:Create(coin,TweenInfo.new(.55),{Position=UDim2.fromScale(.35,.03),TextTransparency=1}):Play()
            end)
            Debris:AddItem(coin,1)
        end
    end
end)
local flechas={}
for j=1,6 do
    local p=localPart("73fff4",V(.26,.12,1.16))
    table.insert(flechas,p)
end
local clima=localPart("ffffff",V(49,.1,49))
clima.Transparency=1
local weather=make("ParticleEmitter",clima,{Rate=0,Lifetime=NumberRange.new(1.4,2.1),
    EmissionDirection=Enum.NormalId.Bottom,Speed=NumberRange.new(14,19),LightEmission=.43,
    Size=NumberSequence.new(.34),Texture="rbxasset://textures/particles/sparkles_main.dds"})
local atmosphere=light:WaitForChild("Bruma")
local correction=light:WaitForChild("Tinte")
local function ambiente(i)
    local c=if i>=0 then C(Z[i].color) else C("ffffff")
    correction.TintColor=C("fff9fc"):Lerp(c,if i==5 or i==10 then .34 else .115)
    correction.Brightness=if i==5 then -.105 elseif i==10 then -.07 else .023
    atmosphere.Density=if i==2 or i==7 then .425 elseif i==3 then .355 else .28
    atmosphere.Color=C("deefff"):Lerp(c,.31)
    weather.Color=ColorSequence.new(if i==6 then C("ffffff") else c)
    weather.Rate=({[0]=4,5,26,40,32,8,58,21,12,10,25})[i] or 0
    weather.Acceleration=V((if i==3 or i==6 then 12 else 2),if i==2 then -14 else 0,0)
    weather.Size=NumberSequence.new(if i==6 then .72 else .37)
end
local atlas=workspace:WaitForChild("IslaPrisma")
local originals=setmetatable({},{__mode="k"})
local bases=setmetatable({},{__mode="k"})
local function restaurar(i,obj)
    if not obj:IsA("BasePart") then return end
    local n=obj.Name
    if n=="Tierra" or n=="Vivo" or n=="Costa" or n=="Brote" or n=="Palma" then
        local k=if i==0 then .7+.3*get("Progreso",0) else math.min(1,get("Luz"..i,0)/20)
        local col=originals[obj] or obj.Color
        originals[obj]=col
        local hue,s,v=col:ToHSV()
        obj.Color=Color3.fromHSV(hue,s*(.31+.69*k),v*(.68+.32*k))
        if n=="Brote" then obj.LocalTransparencyModifier=1-k end
    end
end
local function rotulo(p,txt)
    local b=p:FindFirstChild("Cartel")
    if not b then
        b=make("SurfaceGui",p,{Name="Cartel",Face=Enum.NormalId.Back,CanvasSize=Vector2.new(840,400)})
        label(b,18,10,804,380,40,"fff8ec","")
    end
    b.TextLabel.Text=txt
end
atlas.DescendantAdded:Connect(function(obj)
    local i=obj.Parent and tonumber(obj.Parent.Name:match("^Z(%d+)$"))
    if i then restaurar(i,obj) end
end)
local function brillos(p)
    if not p or p:FindFirstChild("Polvo") then return end
    make("ParticleEmitter",p,{Name="Polvo",Rate=9,LightEmission=.9,Speed=NumberRange.new(2,4),
        Lifetime=NumberRange.new(1,2),Size=NumberSequence.new(.49),SpreadAngle=Vector2.new(30,30),
        Texture="rbxasset://textures/particles/sparkles_main.dds",Color=ColorSequence.new(p.Color)})
end
local motas={}
for j=1,9 do
    local p=localPart("fff399",V(.23,.23,.23))
    p.Shape=Enum.PartType.Ball
    motas[j]=p
end
local stats=me:WaitForChild("leaderstats")
local wallet=stats:WaitForChild("Monedas")
local count=stats:WaitForChild("Entregas")
local last,old,luz,folder,nowUpdate=-2,nil,-1,nil,0
local gemas={}
Run.RenderStepped:Connect(function(dt)
    local c=me.Character
    local root=c and c:FindFirstChild("HumanoidRootPart")
    local cam=workspace.CurrentCamera
    if not root or not cam then return end
    local i=get("Zona",0)
    local now=os.clock()
    local pos=root.Position
    clima.Position=pos+V(0,24,0)
    local vida=get("Luz"..i,0)
    if now>=nowUpdate then
        nowUpdate=now+.16
        folder=atlas:FindFirstChild("Z"..i)
        if i~=last then ambiente(i) last=i end
        local valor=if i==0 then count.Value else vida
        if folder and (old~=folder or valor~=luz) then
            old,luz=folder,valor
            for _,p in folder:GetChildren() do restaurar(i,p) end
        end
        if now>timer then toast.Text="" end
        local cant=get("Carga",0)
        money.Text="●  "..wallet.Value
        carga.Text="◆  "..cant.."/"..get("Capacidad",1)..(if cant>0 then "   +"..get("Valor",0) else "   Mochila")
        speed.Text="Vel. "..get("Ritmo",16)..(if get("Escudo",false) then "  ◇" else "")
        title.Text=(if get("EnCasa",false) then "Refugio" elseif i==-1 then "Mar Prisma" else Z[i].nombre).."   ·   Madre "..math.floor(get("Progreso",0)*100).."%"
        fill.Size=UDim2.fromScale(math.max(.003,get("Progreso",0)),1)
        event.Text=if get("Peligro",false) then "¡CENTINELA!  ·  CORRE" else Rep:GetAttribute("Evento") or ""
        if board.Visible then diario(count.Value) end
        local t,msg=target(i,count.Value,cant,wallet.Value)
        local dir=V(t.X-pos.X,0,t.Z-pos.Z)
        goal.Text=msg
        local rel=cam.CFrame:VectorToObjectSpace(dir)
        arrow.Rotation=math.deg(math.atan2(rel.X,-rel.Z))
        for j,p in flechas do
            local k=math.ceil(j/2)*3
            if i==0 and count.Value==0 and dir.Magnitude>k then
                local a=pos+dir.Unit*k
                local dist=V(a.X,0,a.Z).Magnitude
                local y=6.52+math.clamp(math.ceil(23.5-dist),0,6)*.59
                local spot=V(a.X,y,a.Z)
                local sign=if j%2==1 then 1 else -1
                p.CFrame=CFrame.lookAt(spot,spot+dir.Unit)*CFrame.new(sign*.4,0,0)*CFrame.Angles(0,sign*.75,0)
                p.Transparency=.17
            else p.Transparency=1 end
        end
        table.clear(gemas)
        if folder then
            if i==0 then
                local rank=folder:FindFirstChild("Ranking")
                if rank then rotulo(rank,Rep:GetAttribute("Ranking") or "RESCATES") end
                local mis=folder:FindFirstChild("Misiones")
                if mis then rotulo(mis,"DIARIA   ·   150\n"..get("Diaria","").."\n"..get("Semanal","")) end
            end
            if i==4 then
                for _,node in folder:GetChildren() do
                    if node.Name=="Géiser" or node.Name=="Magma" then
                        local fire=node:FindFirstChildOfClass("Fire") or make("Fire",node,{Size=10,Heat=14})
                        fire.Enabled=node.Name=="Magma" or workspace:GetServerTimeNow()%6<1.65
                    end
                end
            end
            for j=0,11 do
                local name=if j==0 then "Madre" elseif j==10 then "Secreto" elseif j==11 then "Eclipse" else "Gema"..j
                local m=folder:FindFirstChild(name)
                if m and m:IsA("Model") and m:FindFirstChild("Corazón") then
                    local cor=m:FindFirstChild("Corazón")
                    if i==0 and j==1 and count.Value>0 then
                        for _,p in m:GetDescendants() do
                            if p:IsA("BasePart") then p.LocalTransparencyModifier=1
                            elseif p:IsA("BillboardGui") or p:IsA("PointLight") or p:IsA("ParticleEmitter") then p.Enabled=false end
                        end
                        continue
                    end
                    if (cor.Position-pos).Magnitude<140 and #m:GetChildren()>=9 then
                        if not bases[m] then bases[m]=m:GetPivot() end
                        brillos(cor)
                        table.insert(gemas,m)
                        if i==5 and j<=9 and (cor.Position-pos).Magnitude<12 and not m:GetAttribute("Cantó") then
                            play("Recoger")
                            m:SetAttribute("Cantó",true)
                        end
                        if m:GetAttribute("Rareza")==4 then
                            for _,p in m:GetChildren() do if p:IsA("BasePart") then p.Color=Color3.fromHSV((now*.2+p.Position.Y*.07)%1,.72,1) end end
                        end
                    end
                end
            end
        end
    end
    for _,m in gemas do
        if not m.Parent then continue end
        local madre=m.Name=="Madre"
        m:PivotTo(bases[m]*CFrame.new(0,math.sin(now*2)*.35,0)*CFrame.Angles(0,now*.7,0))
        if madre then
            local p=m:FindFirstChild("Corazón")
            local l=p and p:FindFirstChildOfClass("PointLight")
            if l then l.Brightness=1.8+get("Progreso",0)*2+6*math.max(0,1-(now-pulso)) end
        end
    end
    for j,p in motas do
        p.Position=pos+V(math.sin(now*.37+j)*13,math.sin(j+now)*2+1,math.cos(now*.35+j)*12)
        p.Transparency=if i==2 or i==7 or vida>=8 then .25 else 1
    end
end)
