# IvJe Music — correcciones de privacidad y desbordamientos

## Incluido en esta entrega

- Se retiró del asistente de configuración inicial el aviso que indicaba que el nombre y el avatar se enviaban a `softwarescobedo.com.mx`.
- Se desactivó el servicio de telemetría de uso/reproducción: no inicia temporizadores ni realiza solicitudes de telemetría. El nombre y el avatar permanecen en el almacenamiento local del perfil.
- El reporte automático de errores dejó de incluir `nombre_usuario` y `perfil_activo` en su carga útil.
- Se ajustó la tarjeta de Mix global para reducir el ancho ocupado y permitir que la acción principal se adapte en pantallas estrechas.
- Se aumentó el espacio inferior desplazable del selector de artistas para que la última fila no quede debajo del botón fijo «Listo» y se ajustó ligeramente la proporción de las celdas.

## Pendiente

- Exportación MP4 vertical real para compartir estados (15, 30 y 45 segundos), con carátula, título, artista, animación y audio. No se agregó un botón falso que comparta una imagen como si fuera vídeo.
- Búsqueda/selección manual de portadas para descargas y validación de letras para todas las canciones descargadas o locales.
- Optimización medida de carga inicial, consultas de red, decodificación de imágenes y reconstrucciones.
- Validación en ejecución de todas las animaciones y transiciones solicitadas.

## Validación

El entorno no dispone del SDK de Flutter/Dart; no se ejecutó `flutter analyze`, pruebas ni compilación APK. Las correcciones visuales deben confirmarse en el dispositivo mediante una compilación de GitHub Actions.
