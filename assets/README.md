# Sonido de Isla Prisma

Las melodías y efectos proceden de osciladores sinusoidales propios, con envolventes y secuencias escritas para el proyecto. No contienen muestras externas. No se necesitan plugins de audio. Las partículas usan las texturas incorporadas de Roblox.

En Studio individual, Sonido.lua intenta sintetizar por medio de AudioStreamWriter. Si el motor no lo admite se omite ese audio y los avisos visuales siguen activos. [Limitaciones documentadas por Roblox](https://create.roblox.com/docs/reference/engine/classes/AudioStreamWriter).

Para la versión publicada o Team Create se incluyen 19 WAV. Genera otra copia con `python3 tools/audio.py`. Sube los WAV desde la cuenta propietaria, autoriza su uso en la experiencia y completa los números de AudioIds en ReplicatedStorage. El nombre sin extensión de cada archivo corresponde a la clave. Los identificadores a cero evitan la reproducción de activos ajenos. No se ha subido ningún audio a Roblox.

Isla0 es el templo. Isla1 a Isla10 siguen el orden de los portales. Recoger, Entrega, Perder y Latido corresponden a eventos. Arena, Piedra, Madera e Hielo corresponden a pisadas.
