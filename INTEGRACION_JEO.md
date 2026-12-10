# Integración inicial JeoMusicPlayer → IvJe Music

Esta entrega toma **IvJe Music como proyecto base** y adapta a Flutter una primera capa de experiencia inspirada en las funciones visuales de JeoMusicPlayer. No sustituye el motor de audio de IvJe Music ni incorpora el proyecto Android nativo como una segunda aplicación.

## Incluido en esta entrega

- **CristalSkin:** nueva vista del reproductor con estética glass/neón, panel central, metadatos de la pista, controles de reproducción, shuffle y repetición.
- **Wave:** forma de onda dibujada en Flutter con progreso y búsqueda táctil (tap/arrastre). La posición se envía a `PlayerController.seek`, por lo que utiliza el motor de IvJe Music.
- **Fx:** acceso directo al ecualizador existente de IvJe Music. Se reutiliza `EqualizerController` y `EqualizerSheet`; no se crea un segundo motor de efectos.
- **Toolbox:** menú de herramientas con accesos a letras, ecualizador/efectos, temporizador y cola.
- **NowPlaying:** botón de destellos en la barra inferior del reproductor para alternar entre la vista original y CristalSkin.

## Decisiones de integración

- Se conserva `IvJe MusicAudioHandler`, `PlayerController`, la cola, los streams, descargas, letras, perfiles, notificaciones y el servicio de reproducción de IvJe Music.
- La implementación está escrita en Dart/Flutter y no copia las clases Kotlin/Jetpack Compose de Jeo: sus pantallas y componentes se adaptan al patrón MVC y a los controladores que ya existen en IvJe Music.
- El panel CristalSkin usa una ilustración musical generada con widgets; todavía no reutiliza la extracción de waveform desde el archivo ni el análisis FFT en tiempo real del reproductor Jeo.
- No se ha migrado todavía el editor de etiquetas, backup/restauración, búsqueda/descarga de letras externas, portadas, fuentes, video, widgets Android, notificaciones personalizadas ni efectos de audio nativos de Jeo.

## Archivos principales modificados

- `lib/view/cristal_skin.dart` (nuevo): interfaz CristalSkin y waveform interactiva.
- `lib/view/now_playing_sheet.dart`: nueva modalidad del reproductor, acceso al toolbox y acceso a CristalSkin.

## Cómo probar

1. Descomprime el ZIP y abre la carpeta `IvJe Music-Music-main` en Android Studio o VS Code.
2. Ejecuta `flutter pub get`.
3. Ejecuta `flutter analyze` y `flutter test` (el workflow de GitHub ejecuta las pruebas y compila un APK debug).
4. Conecta un dispositivo Android o inicia un emulador y ejecuta `flutter run`.
5. Reproduce una canción y abre el reproductor a pantalla completa. En la barra inferior toca el icono de destellos para abrir CristalSkin.
6. Prueba la forma de onda tocando o arrastrando; comprueba shuffle, anterior/siguiente, play/pause, repetir, letras, efectos y toolbox.

## Estado y limitaciones

Esta es una **primera entrega funcional de interfaz**, no una migración completa de Jeo. En el entorno de preparación no está instalado Flutter/Dart, así que no fue posible ejecutar `flutter analyze`, pruebas ni compilar un APK. Es importante validar esos pasos en GitHub Actions o en tu equipo antes de instalarla. No se debe considerar verificada la compilación hasta que pase ese chequeo. El workflow de GitHub Actions conserva las pruebas existentes y ahora también intenta generar un APK debug descargable como artefacto `apolo-jeo-debug-apk`; el primer resultado de CI será la validación real del entorno Flutter.

## Próximas adaptaciones recomendadas

1. Validar compilación y corregir cualquier incompatibilidad del SDK.
2. Conectar portada real de la canción a CristalSkin y adaptar los estilos/temas guardables.
3. Mejorar waveform con datos reales y animación de reproducción.
4. Definir qué módulos Jeo deben migrarse como funciones reales: editor de metadatos, backup, fuentes, letras/portadas y widgets Android.
5. Evaluar efectos nativos Android (virtualizer/loudness/visualizer) mediante un canal de plataforma, sin interferir con la sesión de audio de IvJe Music.
