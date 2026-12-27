# Mineward 1.26.1 — fondo en movimiento
Fuente: el vídeo privado del usuario, guardado como backgroud.webp aunque su
contenedor real es MP4, H.264, 2560×1440, 30 FPS, 103,53 s con audio AAC.
Se incorpora únicamente el material aportado por el usuario: un segmento de
16,5 segundos en bucle, con una breve mezcla al empalmar, sin pista de audio,
sin metadatos ni pistas innecesarias. El archivo original no se modifica.
- 720p (1280×720) 24 FPS: 3.456.026 bytes; preferido para Galaxy A02s.
- 480p (854×480) 24 FPS: 1.611.747 bytes; alternativa en equipos débiles.
- 1080p (1920×1080) 24 FPS: 6.042.292 bytes; pantallas grandes y RAM/decoder apropiados.
- Total aproximado: 11,1 MB, frente a los 40,9 MB originales.
Los vídeos son H.264 yuv420p silenciosos. Android MediaPlayer reproduce sobre
TextureView con su decoder de vídeo. La capa no carga un mundo; cuando se
muestra, se omite renderizar el menú SDL detrás. Los controles son ImageButton
nativos y envían las cuatro acciones existentes al código Lua mediante JNI.
Se prueba 720p en SM-A025, y se reduce automáticamente ante errores o rendimiento
bajo persistente. La calidad inicial varía con la resolución, memoria y capacidad
del decoder. Se detiene el reproductor al entrar en otras pantallas o pausar
la app; un fotograma fijo queda como alternativa si falla la reproducción.
El motor mantiene poster en escritorio y otras plataformas.
La vista previa se generó con el vídeo y las coordenadas de la propia UI, no
es una grabación de una sesión en el Galaxy. El archivo de fuente pertenece al
usuario y no se relicencia con el resto del código.
Para recrear el bucle: `./tools/encode_menu_video.sh /ruta/backgroud.webp`.
Validaciones: `python3 tests/menu_video.py`, `texluac -p engine/builtin/mainmenu/unreal.lua`,
`python3 tools/video_menu_preview.py prueba.mp4`. Se comprobó movimiento y empalme
de los tres vídeos; también rutas nativas, pausa y fallback por estructura de
código. Falta comprobar el rendimiento en el teléfono.
