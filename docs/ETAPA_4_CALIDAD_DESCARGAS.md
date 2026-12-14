# IvJe Music — etapa 4: calidad de descargas offline

## Incluido
- Nueva preferencia persistente `downloadQuality` en `PlaybackSettings`.
- Selector en Ajustes > Reproducción: Alta, Normal y Ahorro de datos.
- La preferencia se aplica al resolver el stream antes de descargar una canción.
- Alta prioriza AAC de hasta 256 kbps cuando la fuente lo ofrece; Normal prioriza aproximadamente 128 kbps; Ahorro puede elegir formatos de menor bitrate para reducir tamaño.
- La preferencia se guarda en el archivo de ajustes existente y se incluye en su JSON/backup.
- La calidad de streaming por Wi-Fi/datos móviles permanece independiente.

## Importante
- Solo afecta a descargas nuevas. Las canciones ya descargadas no se convierten ni mejoran automáticamente. Para tenerlas en otra calidad hay que eliminarlas de Descargas y volverlas a descargar.
- La calidad máxima depende de la pista y de los formatos disponibles en la fuente; no se inventa resolución ni se realiza upscaling de audio.
- El modo Ahorro puede guardar Opus/WebM cuando ese formato es la opción de menor bitrate disponible; el modo Alta normalmente prioriza AAC/M4A.
- Las pistas HLS que no permitan descarga directa siguen mostrando el error existente; no se fuerza una descarga incompleta.

## Prueba recomendada
1. Instalar el APK generado por GitHub Actions.
2. Abrir Ajustes > Reproducción.
3. Cambiar Calidad de descargas offline a Alta y descargar una canción.
4. Eliminar esa descarga, elegir Normal y volver a descargarla.
5. Repetir con Ahorro y comparar el tamaño de los archivos en Descargas.
6. Cerrar y abrir la app para confirmar que la opción seleccionada persiste.

Versión de proyecto: 1.0.8+12.
