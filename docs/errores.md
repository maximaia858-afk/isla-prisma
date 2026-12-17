# Pruebas y correcciones · 0.4

- El generador anterior intercambiaba las formas del bloque y la esfera. Se usa el nombre serializado shape, con 0 para esfera, 1 para bloque y 2 para cilindro. Se validan las tres al volver a abrir el XML con rbx-dom.
- El primer render de geometría mostró que las cuñas de las gemas llenaban un prisma rectangular. Se desplazaron las caras desde el centro y se afinaron los extremos. Se retiraron los caminos que se superponían al salir de la plaza.
- El prototipo podía vender mejoras al pisar una zona. Los puestos ahora piden una acción explícita y validan saldo y distancia. La gema de tutorial se oculta para quien ya entregó.
- El historial de datos se conserva en IslaPrismaV1 con la clave jugador_ más UserId. No se escribe tras un fallo de carga. La prueba simula una escritura repetida y otra en conflicto. Una prueba real requiere publicar una copia de desarrollo separada.
- La estimación conservadora usa una gema común por viaje y margen para elegir portales. Se espera una primera compra alrededor de 119 s y un bosque accesible a los 146 s. No son tiempos de usuarios reales.
- El lector externo comprueba el formato, no reproduce el motor de Studio. Faltan pruebas de dispositivos, cámara, audio, físicas, red y persistencia real.

## Lista de validación en Studio

- [ ] Abrir el lugar, comprobar templo, material del piso y portales. Play y F9 de cliente y servidor sin errores rojos.
- [ ] Caminar al cristal en menos de 10 s, ver el peso y la gema desde otra cuenta, subir al altar antes de 30 s y comprobar una sola entrega.
- [ ] Verificar compra sin dinero, compra válida por 50, mochila de 250 y 600 y tres gemas simultáneas. Tras 5 rescates esperar un minuto y verificar el ingreso.
- [ ] Probar la lluvia entre los segundos 90 y 135 y comprobar el doble. Verificar el cambio de hora y el clima local.
- [ ] Completar una entrega por isla, incluida la de sombra. Revisar el bloqueo al intentar saltarse el progreso, los retornos, la recuperación de color, el puente y el rescate al caer.
- [ ] Dejarse atrapar, esquivar, morir con carga, saltar sobre lava y usar los transportes. Intentar cobrar un cofre dos veces.
- [ ] Empezar por el aro este y seguir los ocho. Completar y fallar una pesca en el muelle oeste, acertar una diana y reclamar la diaria.
- [ ] Probar dos clientes y después cuatro. Medir memoria, FPS y tiempo de carga al teletransportarse con calidad gráfica baja, teléfono real y PC de 8 GB. Comprobar menú y controles en vertical y horizontal.
- [ ] En una copia de desarrollo aislada con API habilitada, guardar, cerrar, entrar de nuevo y verificar monedas, progreso y consumibles. No usar datos de producción para la prueba.

## 0.5 · Pruebas adicionales

- [ ] Saltar los ocho discos seguidos con una ranura libre. Probar el último directamente y confirmar que no paga. Verificar la recompensa por isla y día.
- [ ] Enfriamiento de ayuda, efecto del escudo, iluminación, salto, imán y punto de llegada del atajo. Verificar la racha al cambiar de día UTC y las metas tras el lunes UTC.
- [ ] Titular del rango, crédito por huida con carga, barro al hundirse una plataforma y control sobre hielo. Subir por las grúas, cruzar la tirolina y reclamar el mirador solo una vez.

### Regresión en el portal del Cielo

La prueba de integración reprodujo una pérdida de carga al volver de Cielo Fragmentado. Se seguía usando la zona anterior durante un ciclo. El rescate por altura ahora comprueba además las coordenadas horizontales. Se ejecutaron los scripts del servidor en un entorno simulado con los mapas reales, dos avatares de inicio y un perfil avanzado. Se recorren las diez rutas con carga, puentes comprobados por geometría, compras, rechazos por distancia y recompensas únicas. No hay motor de físicas, red, entrada táctil ni DataStore real en esta prueba.

## 0.6 · Eclipse

Se probó el arranque del servidor y se montó el cliente con servicios simulados. Se validaron compras, refugio, dos avatares enlazados, ruptura del vínculo, reintento, victoria, carrera y tabla de tiempos. El lector de XML no reproduce el giro visual, los contactos físicos, las oleadas de red, el motor de audio ni la sincronización real entre instancias. Los ejercicios de integración usan posiciones controladas y un perfil de prueba que solo existe en tests/partida.luau. No se han incluido atajos administrativos en el lugar.

- [ ] Usar Server & Clients con dos cuentas que hayan abierto el Núcleo. Probar la distancia límite del vínculo, el salto, la desconexión, una derrota y dos victorias en la misma semana. El segundo premio debe ser cero.
- [ ] Revisar las 40 entradas del álbum, las cuatro rarezas y el color legendario. Comprobar la restauración de vegetación tras 20 entregas de la misma isla.
- [ ] Comprobar los once circuitos de anillos, en especial en la costa y el pantano. Verificar la tabla de marcas en el diario y la clasificación de rescates del templo.
- [ ] Revisar que la mascota aparezca para otro jugador y que solo añada el 3 %. Comprobar intercambio de tonos, cancelación y separación de participantes. Entrar en el refugio, decorarlo, salir y volver.
- [ ] Comprobar el audio en Studio individual. En la copia de desarrollo asignar los IDs de las pistas propias después de su autorización. Verificar música por zona, pasos, gema, latido y entrega.
- [ ] Pasar una noche, una invasión, un festival y una lluvia. La lluvia tiene prioridad y los multiplicadores no se acumulan. Confirmar cobro real, anuncio y final de cada evento.
- [ ] Validar nombres y récords globales en un lugar de pruebas independiente con API, y las listas de amigos conectados. Medir tiempos de fotograma y memoria antes de fijar los radios definitivos.
