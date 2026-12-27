# Mineward 1.26.1 — Android con menú animado
Build de prueba: org.mineward.game.preview (versión 1260101). Se instala en
paralelo a org.mineward.game para proteger sus mundos; las fuentes mantienen
org.mineward.game por defecto. No elimina ni actualiza la aplicación previa.
APK: 58,819,233 bytes; SHA256 414f4522146f6a5b42736edeaa532eb27bffdcb57a1a792c8894b054d5c9d8d8.
Motor Luanti 5.15.2/Mineclonia 0.125.0, 370/370 tareas C++ ARMv7 y compilación
Java, empaquetado y lintVitalRelease completados. SDK 34, target35, min21,
NDK29.0.14206865, CMake3.22.1, AGP8.12.3, Gradle8.13, JDK17.0.21.1+2.
Firma v1/v2/v3 verificada. Ambas actividades sensorLandscape.
Los tres vídeos empaquetados coinciden byte a byte con los vídeos comprobados:
480p, 720p y 1080p H264 a 24 FPS, 16,5 segundos, sin audio. Se verificó
el movimiento y el empalme al repetir. La reproducción usa MediaPlayer,
detecta la familia SM-A025 y solicita 720p con reducción en caso de error o
fotogramas insuficientes. Al salir se libera el reproductor.
Pruebas pasadas: tests/menu_video.py, tests/menu_layout.lua,
tests/verify_android_release.py (package, ARM ELF, DEX, JNI, assets, CRC, firma).
No se incluye clave privada de firma. No se ha probado físicamente en A02s.
Para reconstruir el APK de prueba con herramientas instaladas, ejecutar la
compilación nativa indicada en ANDROID-ARMV7.md y
`./gradlew -PminewardPreview=true :app:assembleRelease` en engine/android.
