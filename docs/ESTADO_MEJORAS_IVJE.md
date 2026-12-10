# Estado de mejoras IvJe Music

## Incluido en esta entrega

- **Inicio / Canciones locales:** se agregó una tarjeta visible en Inicio que abre el explorador de música local existente. Muestra el número de canciones detectadas y el estado de escaneo. La pantalla permite agregar una carpeta o analizar el almacenamiento del teléfono, ordenar, buscar y reproducir archivos locales.
- **Ecualizador / Super Bass:** se agregó un interruptor Super Bass. Refuerza las bandas bajas con una curva adicional de hasta +6 dB, sumada a la curva del preset o ajuste personalizado y limitada por el rango admitido por el efecto Android. El estado se conserva junto con la configuración del ecualizador.
- **GitHub Actions:** el artefacto APK de depuración ahora se publica como `ivje-music-debug-apk`.

## Pendiente / no afirmar como terminado

- **Compartir video para Estados de WhatsApp/Facebook:** todavía no se implementó la codificación de un MP4 vertical con carátula, título, artista y audio. Las duraciones solicitadas para esa función son 15, 30 y 45 segundos. No se añadió un botón falso que comparta una imagen como si fuera un video.
- **Validación:** este entorno no tiene Flutter/Dart instalado; por eso no se ejecutó `flutter pub get`, `flutter analyze`, `flutter test` ni `flutter build apk`. GitHub Actions debe realizar la primera compilación y revelar cualquier error de integración.

## Prueba en GitHub

1. Sube el contenido de este ZIP al repositorio, conservando las carpetas y archivos ocultos (incluido `.github`).
2. Ejecuta la acción `CI (tests)` desde Actions o haz push a `main`.
3. Cuando termine `build-debug-apk`, descarga el artefacto `ivje-music-debug-apk`.
4. Instala el APK de depuración y prueba Inicio > Canciones locales y Reproduciendo > Ecualizador > Super Bass.
