# IvJe Music — Integraciones etapa 2

- Búsqueda manual de portadas para canciones locales mediante iTunes Search API pública (sin API key).
- La portada elegida se guarda en la caché de música local y se actualiza en la cola/reproductor y metadatos de Android cuando la canción está sonando.
- Las búsquedas transmiten únicamente título/artista; no se comparte la ruta del archivo.
- Las letras encontradas para música local ahora se guardan en la caché offline, igual que las canciones descargadas. El DAO de letras ya consulta LRCLib por título/artista y evita enviar el ID local/ruta.
- Versión de app: 1.0.6+10.

## Pendiente
- Exportación real de vídeo MP4 de 15/30/45 segundos: requiere pipeline de codificación de vídeo y audio; no se sustituye por compartir una imagen.
- Validación de compilación y pruebas de dispositivo: ejecutar GitHub Actions.
