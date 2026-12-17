# Isla Prisma · Rescate de Cristales

Versión 0.5, Expediciones. Lugar para probar en Roblox Studio, en rama independiente. Diez islas principales, templo inicial, rutas a islotes, rescate de gemas, carga visible, centinelas, portal de vuelta, progresión y minijuegos.

## Cómo abrir

1. Descarga el lugar XML de la entrega o el artefacto Isla-Prisma-Studio de Actions y extrae el archivo de la versión deseada.
2. En Studio elige Archivo → Abrir desde archivo y selecciona el archivo con extensión rbxlx. Pulsa Play. No hace falta pegar scripts ni conectar complementos.
3. Avanza hacia la gema azul y sube al altar. Vuelve por el centro de la plaza y usa el portal 1. Acércate a otras gemas y vuelve por el aro del sur. Usa E, el botón de mando o toca el indicador de acción.
4. Para la primera mejora de velocidad, llega a 50 monedas y visita el puesto rosa. El bosque se abre con 6 entregas. El botón Diario muestra el progreso.
5. Sigue la lista de docs/errores.md. No publiques ni fusiones antes de una prueba limpia.

## Reproducir

Con Python 3.10 o posterior, ejecuta `python3 tools/mundo.py 5`. Para compilar y probar las versiones disponibles usa `bash tools/probar.sh` con Luau 0.750 en PATH. La lectura adicional funciona con Lune 0.11.2. La salida contiene el mapa completo y respaldos Lua por servicio. La geometría está en el lugar, no dentro de un único script. Cambia las ubicaciones en ZONES de tools/mundo.py y vuelve a generar.

El archivo local se juega sin persistencia cuando el lugar no está publicado. El guardado real exige una copia de prueba de la experiencia con acceso a DataStore. La síntesis de sonido en Studio local es experimental y depende de AudioStreamWriter. Para una experiencia publicada se necesitan los identificadores de audio autorizados de la cuenta.

## 0.5 · Expediciones

Las tiendas al norte del templo venden imán, escudo de un impacto, botas, linterna y atajo al altar. Cada isla tiene ocho plataformas al este que otorgan una gema épica si queda espacio. La esfera verde cerca del portal protege a otro rescatista con carga. En la ciudad hay un ascensor, un cable entre azoteas y un premio diario por encontrar el mirador.
