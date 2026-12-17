# Herramientas de construcción

No se añaden extensiones de Studio, paquetes de Roblox ni skills de terceros. El contenido se genera con Python estándar. Se revisaron en lectura los usos y permisos de las utilidades de prueba.

|Estado|Utilidad|Decisión|
|---|---|---|
|Verde|Luau 0.750 de luau-lang, MIT|Compilador oficial y ejecución de nuestras pruebas locales. ZIP de Linux verificado por SHA-256.|
|Amarillo|Lune 0.11.2 de lune-org, MPL-2.0|Ejecutable externo temporal, verificado por SHA-256. Solo procesa nuestro propio script de lectura de XML con rbx-dom. No forma parte del juego.|
|Rojo|Plugins y modelos con código no revisado|No se importan.|

La automatización tiene acceso de lectura al contenido. Los archivos de Studio se generan en cada ejecución y no requieren estos ejecutables para abrirse.
