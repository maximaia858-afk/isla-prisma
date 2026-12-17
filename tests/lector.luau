-- Verificación con el lector independiente rbx-dom. Ejecutar desde el raíz.
local r = require("@lune/roblox")
local fs = require("@lune/fs")
local version = require("@lune/process").args[1] or "4"
local path = "build/v0." .. version .. "/"
local data = r.deserializePlace(fs.readFile(path.."Isla-Prisma-v0."..version..".rbxlx"))
local w = data:GetService("Workspace")
local hub = w.IslaPrisma.Z0
assert(w.StreamingEnabled and w.StreamingTargetRadius == 360 and w.StreamingMinRadius == 64)
assert(w.CurrentCamera.Name=="Camera")
assert(hub.Plaza.Shape.Name=="Cylinder" and hub.Plaza.Size.Z==103)
assert(hub.Palma.Shape.Name=="Ball" and hub.Mostrador.Shape.Name=="Block")
assert(hub.Tierra.Material.Name=="Grass")
assert(hub.Inicio:IsA("SpawnLocation"))
assert(hub.Madre:FindFirstChild("Faceta"):IsA("WedgePart"))
assert(data:GetService("ReplicatedStorage").Version.Value==tonumber(version))
for _,obj in data:GetDescendants() do
    if obj:IsA("LuaSourceContainer") then
        assert(obj.Source==fs.readFile(path..obj.Name..".lua"))
    end
end
print("rbx-dom OK",version,#data:GetDescendants(),hub.Tierra.Color,hub.Plaza.CFrame)
