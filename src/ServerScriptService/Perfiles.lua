local S=game:GetService("DataStoreService")
local H=game:GetService("HttpService")
local R=require(game:GetService("ReplicatedStorage"):WaitForChild("Reglas"))
local P={}
local db
if game.PlaceId~=0 then
    local ok,store=pcall(function() return S:GetDataStore("IslaPrismaV1") end)
    if ok then db=store end
end
local function intento(f)
    for i=1,3 do
        local ok,value=pcall(f)
        if ok then return true,value end
        if i<3 then task.wait(2^(i-1)) end
    end
    warn("Prisma · No se pudo acceder al progreso. Sesión temporal.")
    return false,nil
end
function P.abrir(player)
    local k="jugador_"..player.UserId
    local ok,raw=false,nil
    if db and player.UserId>0 then
        ok,raw=intento(function() return db:GetAsync(k) end)
    end
    return {key=k,puede=ok and (raw==nil or type(raw)=="table"),d=R.perfil(raw),carga={},p=player,
        zona=0,immune=0,limite={},aviso=0,ultima=0,viaje=false}
end
local function copia(t)
    local dst={}
    for k,v in t do dst[k]=if type(v)=="table" then copia(v) else v end
    return dst
end
function P.guardar(s,final)
    if final then
        while s.escribiendo do task.wait(.08) end
    end
    if not s.puede or s.escribiendo or s.cerrado then return end
    s.escribiendo=true
    local token=H:GenerateGUID(false)
    local snapshot=copia(s.d)
    local ok,value=intento(function()
        return db:UpdateAsync(s.key,function(prev) return R.guardar(prev,snapshot,token) end)
    end)
    if ok and value and value.escritura==token then
        s.d.revision=value.revision
        s.d.escritura=token
    elseif ok then
        s.puede=false
        warn("Prisma · Otra sesión guardó primero. No se escribe encima.")
    end
    s.escribiendo=false
    if final then s.cerrado=true end
end
return P
