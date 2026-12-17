# Isla Prisma · Plan de construcción del archipiélago

17 de diciembre de 2026. Base revisada en orden histórico, main, sistema-detalle-v02, sistema-v03 y sistema-visual-v04 (7c20e23). Esta última rama ya tenía un primer rediseño. Se conserva su historial y se sustituye la generación lineal por un mapa de expediciones. [Plan anterior](https://github.com/mariadalilasosabone-alt/isla-prisma-rescate/blob/7c20e231fc5cfc8cc4f04d1687faef696acfb872/PLAN.md).

## Meta y patrón

En los primeros diez segundos, descubrir la gema ante el templo y cargarla. En la primera vuelta, ver cómo se recupera el color. El siguiente rescate debe llevar a una elección entre ampliar la mochila, explorar un rincón o abrir el siguiente portal. Adoptamos ciclos cortos de riesgo y retorno, colección y ayuda entre jugadores. Prohibido importar escenas, personajes o scripts de otros juegos. La retención real se medirá después de validar la experiencia.

## Orden y versiones

1. v0.4 Archipiélago. Generar un lugar editable con diez destinos más el templo. Cubrir más de cuatro mil studs en ambos ejes, mar navegable, accesos cortos por portal y rutas físicas a los puntos de interés. Diseñar la vista de apertura, materiales, luces, gemas facetadas, centinelas, señales, clima y restauración. Conservar altar, mejoras, lluvia, ingreso pasivo, actividades y datos históricos. Validar referencias, recorridos y economía.
2. v0.5 Expediciones. Ampliar actividades, pista de saltos por isla, herramientas, objetivos diarios y semanales, racha, rangos, carrera y resultados. Validar requisitos, tiempos, compras y recompensas con pruebas fuera de Studio.
3. v0.6 Eclipse. Añadir eventos, final cooperativo, colección y funciones sociales. Probar los cambios de fecha, la cooperación, las reconexiones simuladas y la compatibilidad. Entregar archivos de lugar con código y respaldos reproducibles por versión.
4. Mantener cada versión en su propia rama. Probar en Studio antes de fusionar, cerrar incidencias o publicar. Sin Robux en estas versiones.

## Criterios técnicos y riesgos

- Generador determinista de Python, servicios y módulos Luau independientes. Una sola fuente de posiciones y parámetros. Los respaldos serán copias exactas de los scripts del lugar. La geometría se conserva en el lugar y se reconstruye con el generador.
- Revisar los identificadores XML de formas y materiales. En el generador anterior los valores de esfera y bloque estaban invertidos respecto a PartType. Verificar la deserialización con un lector adicional si es posible.
- Streaming de Workspace, radio mínimo de 64, efectos y animaciones según distancia. Sustituir el antiguo límite global de 1500 piezas por un recuento de densidad alrededor de cada zona. Medir FPS y memoria reales en móvil y PC de 8 GB en Studio.
- Servidor responsable de tiempos, requisitos, posiciones, recogidas, entregas, persecuciones, rarezas y premios. Evitar compras por contacto involuntario. Datos IslaPrismaV1 compatibles desde v0.2, control de versión y concurrencia, reintentos, sesión temporal ante fallo y pruebas sin afectar datos reales.
- Sonido sintetizado propio. Guardar los originales y describir cómo autorizar su uso si se necesitan identificadores de Roblox. Ningún audio de procedencia incierta.
- Estimar el primer nivel de velocidad en menos de tres minutos y Bosque en menos de quince minutos con rutas y costes reproducibles, sin contar suerte ni eventos. Distinguir las simulaciones de las mediciones reales.

## Investigación aplicada

- [Retención](https://create.roblox.com/docs/production/analytics/retention). Acción inicial inmediata, primer retorno corto, nueva meta visible. La investigación previa de géneros está en [el estudio histórico](https://github.com/mariadalilasosabone-alt/isla-prisma-rescate/blob/7c20e231fc5cfc8cc4f04d1687faef696acfb872/docs/investigacion.md). Sus cifras históricas no se usan como predicción.
- [Streaming](https://create.roblox.com/docs/workspace/streaming). Configurar en el lugar, preparar el destino antes de mover el avatar y tolerar piezas ausentes en cliente.
- [Interacción con el servidor](https://create.roblox.com/docs/scripting/security/client-server-boundary). Verificar también distancias y tiempos de prompts y clics.
- [Persistencia](https://create.roblox.com/docs/cloud-services/data-stores/best-practices). Actualizaciones condicionales y precauciones ante escrituras concurrentes.

## Evidencia exigida

XML, referents, coincidencia byte a byte, compilador Luau, pruebas de lógica, geometría y rutas, bitácora de fallos y lista manual de Studio. Las pruebas locales no sustituyen F9, dos clientes reales, controles táctiles ni guardado publicado. Entregar también las ramas en un paquete Git si el remoto no tiene una sesión autorizada.

## Resultado de construcción y decisiones

El destino de las ramas de prueba es el repositorio privado maximaia858-afk/isla-prisma. Su rama principal conserva el commit inicial. El código fuente de la entrega está en las ramas de trabajo. La versión 0.6 reúne las fases anteriores. El registro de comprobaciones está en docs/pruebas.txt.

El mapa usa una extensión de 4 319 por 4 379 studs entre los cristales más alejados, además del mar. Los portales evitan viajes de varios minutos por cada entrega. Se desbloquean al alcanzar 0, 6, 17, 33, 55, 83, 117, 157, 204 y 258 entregas. Cada punto de restauración pertenece al jugador, de modo que puede recuperar el mundo en sesiones distintas. La ruta de vuelta de cada isla termina en el templo. Las plazas, los aros y las zonas de riesgo tienen iluminación y ambientación propias.

Se eligieron recorridos guiados, un refugio por jugador, intercambio confirmado de tintes y un jefe para parejas. El ranking de amigos está limitado a quienes coinciden en servidor. Los rangos son distintivos sobre el avatar. La versión publicada requiere recursos propios de audio autorizados. No se implementan compras en Robux en este ciclo.

El criterio de promoción sigue pendiente. Registrar capturas, tiempos y errores de Studio en las incidencias, volver a probar y solo entonces considerar la integración.
