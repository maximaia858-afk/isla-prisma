-- Objetos puramente visuales y cercanos. No añade lógica de recompensa al cliente.
local V={}
local Players=game:GetService("Players")
local me=Players.LocalPlayer
local Rep=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local function parte(parent,n,color,size,shape)
    local p=Instance.new("Part")
    p.Anchored=true
    p.Material=Enum.Material.Neon
    p.CanCollide=false
    p.CanQuery=false
    p.CanTouch=false
    p.CastShadow=false
    p.Name=n
    p.Color=color
    p.Size=size
    p.Shape=shape or Enum.PartType.Ball
    p.Parent=parent
    return p
end
local function mini(c)
    local model=Instance.new("Model")
    model.Name="Polilla de nácar"
    local halo=parte(model,"Nácar",c,Vector3.new(1,1.25,1))
    model.PrimaryPart=halo
    halo.Material=Enum.Material.Glass
    local wings={}
    for i=-1,1,2 do
        local eye=parte(model,"Ojo",Color3.fromHex("142344"),Vector3.one*.23)
        eye.CFrame=CFrame.new(i*.23,.1,-.43)
        local destello=parte(model,"Luz",Color3.new(1,1,1),Vector3.one*.085)
        destello.CFrame=CFrame.new(i*.23,.16,-.53)
        local w=parte(model,"Ala",c,Vector3.new(1.3,.16,.83))
        w.Transparency=.14
        wings[i]=w
    end
    model.Parent=workspace
    return {m=model,w=wings,c=c}
end
local function flutter(p,cf,t)
    p.m:PivotTo(cf)
    for side,w in p.w do
        w.CFrame=cf*CFrame.new(.39*side,0,0)*CFrame.Angles(0,0,side*math.sin(t*9)*.72)*CFrame.new(.62*side,0,0)
    end
end
local function vehiculo(modo)
    local m=Instance.new("Model")
    m.Name=modo
    local function pieza(pos,size,col,mat,shape)
        local p=parte(m,modo,Color3.fromHex(col),size,shape or Enum.PartType.Block)
        p.CFrame=CFrame.new(pos)
        p.Material=mat
        return p
    end
    local v=Vector3.new
    local madera=Enum.Material.WoodPlanks
    local metal=Enum.Material.Metal
    local tela=Enum.Material.Fabric
    if modo=="Bote" then
        m.PrimaryPart=pieza(v(0,0,0),v(7,1.3,13),"9e583c",madera)
        for _,x in {-3.4,3.4} do pieza(v(x,1,0),v(.4,1.8,13),"773937",madera) end
        pieza(v(0,5,4),v(.45,11,.45),"e4bd77",madera)
        pieza(v(-2,7,4),v(4,5,.2),"ffe692",tela)
    elseif modo=="Globo" then
        m.PrimaryPart=pieza(v(0,0,0),v(6,.63,6),"a96f35",madera)
        for _,x in {-2.7,2.7} do
            for _,z in {-2.7,2.7} do pieza(v(x,7,z),v(.19,14,.19),"b37331",madera) end
        end
        pieza(v(0,18,0),v(15,19,15),"f27086",tela,Enum.PartType.Ball)
        pieza(v(0,18,0),v(15.3,5,15.3),"ffc675",tela,Enum.PartType.Ball)
    elseif modo=="Tirolina" then
        m.PrimaryPart=pieza(v(0,0,0),v(4,.3,.3),"bd8035",metal)
        pieza(v(0,1,0),v(.25,2,.25),"50627c",metal)
    else
        local p=pieza(v(0,0,0),v(4,4,4),"ffbf4e",Enum.Material.Neon,Enum.PartType.Ball)
        p.Transparency=.65
        m.PrimaryPart=p
    end
    m.Parent=workspace
    return m
end
function V.iniciar()
    local pets,life,rain,rides={},{},{},{}
    local nextCheck=0
    for j=1,16 do
        local p=parte(workspace,"Lluvia",Color3.fromHSV(j/16,.63,1),Vector3.new(.24,.64,.24),Enum.PartType.Block)
        p.Transparency=1
        table.insert(rain,p)
    end
    Run.Heartbeat:Connect(function()
        local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local now=os.clock()
        local zone=me:GetAttribute("Zona") or 0
        for pl,m in rides do
            local h=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
            if not h or not pl.Parent or pl:GetAttribute("Vehiculo")~=m.Name then
                m:Destroy()
                rides[pl]=nil
            else
                local y=if m.Name=="Tirolina" then 2.5 elseif m.Name=="Cañón" then 0 else -3
                m:PivotTo(h.CFrame*CFrame.new(0,y,0))
            end
        end
        if now>=nextCheck then
            nextCheck=now+.42
            for pl,p in pets do
                if not pl.Parent or not pl.Character or not pl.Character:FindFirstChild("HumanoidRootPart")
                    or p.c~=pl:GetAttribute("Mascota") or (pl.Character.HumanoidRootPart.Position-root.Position).Magnitude>90 then
                    p.m:Destroy()
                    pets[pl]=nil
                end
            end
            for _,pl in Players:GetPlayers() do
                local r=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
                local modo=pl:GetAttribute("Vehiculo")
                if modo and modo~="Rescate" and not rides[pl] and r then rides[pl]=vehiculo(modo) end
                local c=pl:GetAttribute("Mascota")
                if c and r and not pets[pl] and (r.Position-root.Position).Magnitude<87 then pets[pl]=mini(c) end
            end
            local target=math.min(4,math.floor((me:GetAttribute("Luz"..zone) or 0)/4))
            while #life>target do table.remove(life).m:Destroy() end
            while #life<target do table.insert(life,mini(Color3.fromHSV((#life*.19+.08)%1,.64,1))) end
        end
        for pl,p in pets do
            local h=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
            if h then flutter(p,h.CFrame*CFrame.new(2.5,1.4+.42*math.sin(now*3),2),now) end
        end
        for j,p in life do
            local a=j*2.3+now*.5
            flutter(p,CFrame.new(root.Position+Vector3.new(13*math.cos(a),math.sin(a*4),10*math.sin(a)))*CFrame.Angles(0,a,0),now+.3*j)
        end
        local e=Rep:GetAttribute("Evento") or ""
        local visible=e:find("Lluvia") or e:find("Festival")
        for j,p in rain do
            if visible then
                p.Transparency=.18
                p.CFrame=CFrame.new(root.Position+Vector3.new(19*math.sin(j*11),27-(now*12+j*13)%30,17*math.cos(j*9)))*CFrame.Angles(now,j,now*.7)
            elseif p.Transparency<1 then p.Transparency=1 end
        end
    end)
end
return V
