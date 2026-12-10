# IvJe Music — cambios de esta entrega

- Nombre visible de Android e icono de instalación actualizados a IvJe Music.
- Marca del modo Cristal Skin actualizada.
- Pantalla Información simplificada: acceso a Facebook, actualizaciones y respaldo. Se retiraron WhatsApp, recomendaciones/errores y la promoción del autor.
- Se desactivó la invitación de WhatsApp al primer inicio y la ventana promocional periódica del autor.
- La búsqueda de letras ya utiliza LRCLib por título/artista en archivos locales y evita enviar la ruta del archivo a servicios externos; las letras descargadas se guardan sin conexión.
- Se hizo scrollable el modo Cristal Skin para evitar desbordamientos verticales en pantallas pequeñas.

## Nota de compatibilidad Android
Se conserva el `applicationId` anterior para permitir que Android actualice la instalación existente sin conflicto de paquete. El nombre mostrado al usuario sí cambia a IvJe Music.

## Pendiente
La búsqueda automática de carátulas para archivos locales sin metadatos de imagen aún requiere un flujo de búsqueda/selección y guardado de portada; no se anuncia como terminada en esta entrega.
