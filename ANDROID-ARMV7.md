# Mineward 1.26.2 — Android ARMv7
Versión basada en el archivo de fuentes de Unreal 0.1 suministrado por el usuario (Luanti 5.15.2 / Mineclonia 0.125.0).
La compilación nativa usa NDK r29, CMake 3.22.1, Android API 21, Gradle 8.13, AGP 8.12.3 y SDK 34, con Build Tools 35.0.0. La APK contiene exclusivamente bibliotecas armeabi-v7a. El manifiesto de ambas actividades conserva sensorLandscape. Se conserva la simulación y los mods; se cambia el nombre visual y el arranque. La nueva APK usa org.mineward.game, con firma propia, y se instala junto a Unreal sin eliminar mundos de la app antigua.
Para reconstruir en Linux x86_64 con los requisitos anteriores, JDK 17 o compatible, gettext (msgfmt), curl y unzip:
```sh
export ANDROID_HOME=/ruta/al/sdk
./tools/android-armv7.sh
```
El resultado de Gradle se firma con una clave de distribución propia (no se incluye ninguna clave privada). Para instalar la compilación entregada directamente, abre la APK en Android y permite la instalación desde la aplicación que abrió el archivo. Si habías instalado otra aplicación con el mismo ID y otra firma, respalda los mundos antes de desinstalarla.
Dependencias nativas: https://github.com/luanti-org/luanti_android_deps ; SHA-256 del archivo deps-lite.zip usado: 381f2c9c6d5ff458c30f0c66faa36cd88922205317a182670aaef8931a1f1b6b. El script valida este hash; si el upstream cambia su archivo, se requiere la versión anterior o reconstruir dependencias desde su fuente correspondiente.
No se ha verificado en un dispositivo físico Samsung Galaxy A02s. Véanse LICENCIAS.md y las licencias incluidas en el motor y en el juego.
