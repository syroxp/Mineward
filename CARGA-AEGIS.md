# Pantalla de carga Aegis Community
El logo facilitado por el usuario se muestra como textura transparente sobre fondo #080808. La barra se dibuja con Canvas: no forma parte de una imagen ni de un vídeo. Se adapta al ancho y altura de la pantalla horizontal.

- Al preparar los recursos, el servicio publica el porcentaje de entradas completadas; se limita a un mensaje por cambio de porcentaje.
- Entre 0 % y 80 % se representa la instalación de recursos y se usa una animación de segmento cuando la duración es desconocida.
- Las fases reales de arranque del motor actualizan 90 % y 95 %; la primera imagen del menú renderizada completa la barra al 100 % y elimina la capa.
- Las pantallas de carga de mundos o conexiones conservan sus mensajes originales.
- Mineward 1.26.1 tiene un nuevo ID de aplicación (org.mineward.game). Se instala junto a la antigua APK Unreal, preservando los archivos de los mundos antiguos. El ID interno del juego sigue siendo unreal para preservar formatos y compatibilidad.

Prueba de composición e integración estática: `python3 tests/startup_screen.py ../preview`. La previsualización reproduce la geometría del código y simula el avance, no es una grabación real del dispositivo. APK 1.26.1 compilada, empaquetada y firmada. Validada estáticamente con tests/verify_android_release.py. Falta validación física en el A02s.

El logotipo Aegis Community fue aportado por el usuario; no se relicencia automáticamente con los recursos del motor.
