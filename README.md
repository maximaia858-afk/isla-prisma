# Isla Prisma · Rescate de Cristales

Versión 0.6, Eclipse. Lugar para probar en Roblox Studio, en rama independiente. Diez islas principales, templo inicial, rutas a islotes, rescate de gemas, carga visible, centinelas, portal de vuelta, progresión y minijuegos.

## Cómo abrir

1. Descarga el lugar XML de la entrega o el artefacto Isla-Prisma-Studio de Actions y extrae el archivo de la versión deseada.
2. En Studio elige Archivo → Abrir desde archivo y selecciona el archivo con extensión rbxlx. Pulsa Play. No hace falta pegar scripts ni conectar complementos.
3. Avanza hacia la gema azul y sube al altar. Vuelve por el centro de la plaza y usa el portal 1. Acércate a otras gemas y vuelve por el aro del sur. Usa E, el botón de mando o toca el indicador de acción.
4. Para la primera mejora de velocidad, llega a 50 monedas y visita el puesto rosa. El bosque se abre con 6 entregas. El botón Diario muestra el progreso.
5. Sigue la lista de docs/errores.md. No publiques ni fusiones antes de una prueba limpia.

## Reproducir

Con Python 3.10 o posterior, ejecuta `python3 tools/mundo.py 6`. Para compilar y probar las versiones disponibles usa `bash tools/probar.sh` con Luau 0.750 en PATH. La lectura adicional funciona con Lune 0.11.2. La salida contiene el mapa completo y respaldos Lua por servicio. La geometría está en el lugar, no dentro de un único script. Cambia las ubicaciones en ZONES de tools/mundo.py y vuelve a generar.

El archivo local se juega sin persistencia cuando el lugar no está publicado. El guardado real exige una copia de prueba de la experiencia con acceso a DataStore. La síntesis de sonido en Studio local es experimental y depende de AudioStreamWriter. Para una experiencia publicada se necesitan los identificadores de audio autorizados de la cuenta.

## 0.5 · Expediciones

Las tiendas al norte del templo venden imán, escudo de un impacto, botas, linterna y atajo al altar. Cada isla tiene ocho plataformas al este que otorgan una gema épica si queda espacio. La esfera verde cerca del portal protege a otro rescatista con carga. En la ciudad hay un ascensor, un cable entre azoteas y un premio diario por encontrar el mirador.

## 0.6 · Eclipse

- Circula por el primer aro del este, activa el cronómetro y sigue la brújula. Cada isla y el templo disponen de ocho aros. El diario incluye las mejores vueltas y el álbum de cuarenta combinaciones de gema.
- Tras 258 entregas se abre el Núcleo. Dos jugadores sin carga se colocan en los círculos rosas ante el cristal oscuro. Avanzan juntos hacia el sello dorado con la gema gigante. Hay que mantener menos de 21 studs de separación, avanzar por cuatro controles y saltar al ver los pulsos. Cada participante puede cobrar 8 000 una vez por semana UTC. Se puede volver a ayudar sin duplicar ese premio.
- Al sur de la plaza se consigue la mascota que añade un 3 % a las entregas. Hay estelas, auras y trueque de color con aceptación y confirmación de los participantes. El trueque solo intercambia tintes. Los cosméticos de pago con moneda del juego se quedan con su propietario.
- Después de comprar el hogar, busca la llave dorada junto al puesto. Entra, personaliza la alfombra y la lámpara y vuelve por la puerta luminosa. El diseño se guarda y la ubicación se asigna al entrar. El refugio es individual.
- La clasificación global requiere persistencia. La de amigos muestra amigos presentes en el mismo servidor. Las rutas en globo, bote y tirolina son guiadas. El mar utiliza una superficie estilizada con rescate automático. No hay navegación libre ni transacciones de Robux.
- En cada entrega se registra la isla de origen. Cada zona alcanza todo su color con 20 rescates propios y el Cristal Madre con 300. Las flores, polillas y cambios de color son visibles según el progreso individual. La carga y la celebración se comparten con los jugadores cercanos.

## Estado y versiones

Consulta [el plan](PLAN.md), [las pruebas de Studio](docs/errores.md), [los resultados locales](docs/pruebas.txt) y [el audio](assets/README.md). Las ramas contienen los fuentes y el generador. Actions construye los lugares XML y los respaldos Lua sin copiar código en Studio. El artefacto Isla-Prisma-Studio de la rama v0.6 contiene las tres variantes más los WAV. No se han publicado versiones de producción.

|Rama|Entrega|Prueba manual pendiente|
|---|---|---|
|sistema-v04-archipielago|Mapa y rescates|#1|
|sistema-v05-expediciones|Actividades y herramientas|#2|
|sistema-v06-eclipse|Cooperación y colección|#3|

La incidencia #4 sigue abierta para volver a comprobar en Studio el retorno desde el Cielo. No se ha modificado main.
