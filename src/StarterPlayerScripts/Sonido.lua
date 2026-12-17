-- Sintetizador mono original para Studio local. En línea usa únicamente IDs propios.
local Run=game:GetService("RunService")
local Sound=game:GetService("SoundService")
local Debris=game:GetService("Debris")
local player=game:GetService("Players").LocalPlayer
local ids=require(game:GetService("ReplicatedStorage"):WaitForChild("AudioIds"))
local pistas={}
local motor=nil
local function nota(f,d,v)
    if motor and #pistas<8 then table.insert(pistas,{f=f,d=d,v=v,t=0}) end
end
local function iniciar()
    if not Run:IsStudio() then return end
    local w=Instance.new("AudioStreamWriter")
    w.Layout=Enum.AudioChannelLayout.Mono
    w.Parent=Sound
    local out=Instance.new("AudioDeviceOutput")
    out.Player=player
    out.Parent=Sound
    local wire=Instance.new("Wire")
    wire.SourceInstance=w
    wire.TargetInstance=out
    wire.Parent=w
    local sr=w.SampleRate
    assert(sr>0)
    local fp=w.SampleFormat==Enum.AudioSampleFormat.Float32
    motor=w
    local function generar()
        local size=math.min(w:Space(),math.floor(sr*.065))
        if size<=0 or #pistas==0 then return end
        local b=buffer.create(size*(fp and 4 or 2))
        for i=0,size-1 do
            local a=0
            for _,p in pistas do
                if p.t<p.d then
                    local phase=p.t*math.pi*2*p.f
                    a+=(math.sin(phase)+.18*math.sin(phase*2.01))*p.v*math.min(1,p.t*90)*(1-p.t/p.d)^2
                    p.t+=1/sr
                end
            end
            a=math.clamp(a,-.85,.85)
            if fp then buffer.writef32(b,i*4,a) else buffer.writei16(b,i*2,math.floor(a*32767)) end
        end
        for k=#pistas,1,-1 do if pistas[k].t>=pistas[k].d then table.remove(pistas,k) end end
        w:Write({b})
    end
    local link
    link=Run.Heartbeat:Connect(function()
        if not pcall(generar) then motor=nil link:Disconnect() end
    end)
end
pcall(iniciar)
local function clip(id,loop)
    if not ids[id] or ids[id]<=0 then return nil end
    local s=Instance.new("Sound")
    s.SoundId="rbxassetid://"..ids[id]
    s.Looped=loop or false
    s.Volume=if loop then .18 else .45
    s.Parent=Sound
    s:Play()
    if not loop then Debris:AddItem(s,4) end
    return s
end
local function tocar(nombre)
    if clip(nombre) then return end
    local notas=({Recoger={659,988},Entrega={523,659,784,1046,1318},Perder={196,130},Latido={69,62},
        Arena={144},Piedra={236},Madera={180},Hielo={440}})[nombre]
    if not notas then return end
    for i,n in notas do
        task.delay((i-1)*.105,nota,n,if #notas==1 then .062 else .36,if #notas==1 then .018 else .095)
    end
end
task.spawn(function()
    local i,zone,music=0,-3,nil
    local escala={1,1.125,1.25,1.5,1.875,2,1.5,1.25}
    while task.wait(.37) do
        local z=player:GetAttribute("Zona") or 0
        if z~=zone then
            if music then music:Destroy() end
            zone=z
            music=clip("Isla"..z,true)
        end
        i+=1
        if player:GetAttribute("Peligro") then
            if i%2==0 then tocar("Latido") end
        elseif not music and z>=0 then
            local vida=player:GetAttribute("Luz"..z) or 0
            local base=({220,247,196,174,110,164,294,146,207,330,123})[z+1]
            if i%2==0 or vida>=12 then nota(base*escala[(i+z)%8+1],.63,.024) end
            if i%8==0 then nota(base/2,1.58,.032) end
        end
        local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if h and h.MoveDirection.Magnitude>.1 and h.FloorMaterial~=Enum.Material.Air then
            local m=h.FloorMaterial
            tocar(if m==Enum.Material.Sand or m==Enum.Material.Grass then "Arena" elseif m==Enum.Material.Ice then "Hielo"
                elseif m==Enum.Material.WoodPlanks then "Madera" else "Piedra")
        end
    end
end)
return tocar
