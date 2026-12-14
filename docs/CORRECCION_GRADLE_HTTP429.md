# Corrección de compilación Gradle — HTTP 429

## Diagnóstico
El log recibido falla al resolver dependencias transitivas Kotlin desde Maven Central:
`HTTP 429 Too Many Requests`.

Esto indica limitación temporal de solicitudes del repositorio, no un error de sintaxis Dart/Flutter ni una incompatibilidad demostrada del proyecto. Los avisos de paquetes con versiones nuevas no provocaron el fallo.

## Cambios de esta entrega
- Se agrega el espejo público de Maven Central alojado por Google antes de `mavenCentral()` en `pluginManagement` y repositorios de proyectos.
- Se habilita caché de dependencias Gradle en GitHub Actions.
- La compilación APK debug reintenta hasta tres veces con pausas de 30 y 60 segundos.
- El artefacto debug ahora se publica como `ivje-music-debug-apk`.

## Aplicación
Descomprimir este ZIP en la raíz del repositorio y reemplazar los tres archivos indicados. No reemplaza ni modifica `pubspec.yaml`, el código de la aplicación, la versión ni los recursos de icono.

## Validación
Ejecutar manualmente el workflow `CI (tests)` en GitHub Actions. Si vuelve a fallar, revisar si el error sigue siendo HTTP 429 o si aparece una causa distinta. No actualizar versiones de Gradle/Kotlin solo por el error 429.
