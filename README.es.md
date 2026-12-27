# Mineward 1.26.2

Distribución Android: Mineward, basado en la versión original Unreal 0.1. Véase ANDROID-ARMV7.md.

Juego de bloques basado en Mineclonia 0.125.0 y Luanti 5.15.2. El paquete de escritorio trae su propio motor, cliente, servidor integrado y los 226 módulos del juego. No requiere una cuenta ni una instalación previa de Luanti para jugar en local.

## Jugar en Linux x86-64

Extrae todo el archivo en un directorio con permisos de escritura. Desde esa carpeta ejecuta `./Unreal`. En la distribución portátil, los mundos quedan en `worlds/`, las opciones en `minetest.conf` y las capturas en `screenshots/`. Conserva esos directorios al actualizar. No ejecutes como administrador.

Entra en **Un jugador → Crear mi primer mundo**. Elige un nombre y, si quieres, una semilla. El generador predeterminado es v7. Elige `singlenode` para la generación propia de Mineclonia, que requiere más tiempo al iniciar. Después de crear el mundo, activa el modo creativo o conserva supervivencia. La opción de daño es independiente. **Entrar al mundo** inicia la partida. El menú filtra los mundos por el identificador `unreal`.

| Acción | Control inicial |
| --- | --- |
| Caminar, mirar, saltar | WASD, ratón, espacio |
| Agacharse | Mayús |
| Minar o golpear, colocar o usar | Botón izquierdo, botón derecho |
| Inventario y recetas | I, después el icono del libro |
| Escoger ranura | 1 a 9 o rueda |
| Pausa y salida, captura | Esc, F12 |

**Ajustes** permite detener el panorama, silenciar el sonido o elegir un perfil. El perfil Ligero limita la distancia a 56 bloques y el objetivo a 40 FPS. Equilibrado usa 96 y 60. Horizonte usa 160 y 60 y solicita sombras dinámicas y posprocesado. Son objetivos del limitador, no frecuencias garantizadas. Los ajustes avanzados siguen disponibles. El menú propio tiene textos en español e inglés y conserva las traducciones del motor y del juego. Para español en GNU/Linux debe estar instalada al menos una configuración regional UTF-8 distinta de C.

**Multijugador** muestra el directorio de Luanti y los favoritos. Los botones Unreal y Mineclonia filtran la lista pública por ID de juego. Borra el filtro con X. También puedes escribir directamente un host y su puerto. Cada servidor proporciona sus propios mods, interfaces y reglas. Para alojar, marca **Hospedar servidor** en el mundo local. El servidor dedicado puede arrancar sin abrir la interfaz.

```sh
./Unreal --server --gameid unreal --world "$PWD/worlds/Valle" --port 30000
```

Para usar una copia de un mundo de Mineclonia compatible, cierra la partida, respalda la carpeta completa y trabaja sobre una copia dentro de `worlds/`. En el archivo `world.mt` de la copia sustituye únicamente `gameid = mineclonia` por `gameid = unreal`. Conserva semillas, parámetros de mapa, bases SQLite y mods adicionales. No se migran mundos de forma automática.

## Fuentes y compilación

El archivo de fuentes contiene `engine/` con el motor completo y `engine/games/unreal/` con la adaptación del ZIP. Los README heredados describen sus proyectos de origen. Los archivos de pruebas de `tests/` no se cargan en partidas normales. La documentación de licencias está en [LICENCIAS.md](LICENCIAS.md).

**Linux.** Se compiló en Debian 13 amd64 con GCC 14.2, CMake 3.31.10, Ninja 1.13.2 y LuaJIT 2.1.1737090214. Las bibliotecas compartidas de Debian siguen siendo necesarias. El paquete incluye LuaJIT. Para un equipo Debian 13 sin entorno de desarrollo, las dependencias directas incluyen `libc6 libstdc++6 libgcc-s1 zlib1g libzstd1 libopenal1 libvorbisfile3 libsqlite3-0 libgmp10 libjsoncpp26 libfreetype6 libcurl4t64 libssl3t64 libjpeg62-turbo libpng16-16t64 libsdl2-2.0-0 libopengl0`, controlador OpenGL y configuración regional. Para compilar en Debian 13 se pueden instalar las dependencias de desarrollo y ejecutar el script desde la raíz de las fuentes.

```sh
sudo apt install build-essential cmake ninja-build python3 gettext libpng-dev libjpeg-dev libgl1-mesa-dev libsqlite3-dev libogg-dev libvorbis-dev libopenal-dev libcurl4-openssl-dev libfreetype-dev zlib1g-dev libgmp-dev libjsoncpp-dev libzstd-dev libluajit-5.1-dev libsdl2-dev libssl-dev
CMAKE_GENERATOR=Ninja JOBS=2 ./tools/linux.sh
./Unreal-linux-x86_64/Unreal
```

Se usa MinSizeRel, LTO cuando está soportado, cabeceras precompiladas y SQLite. Se omiten Redis, PostgreSQL, LevelDB, SpatialIndex y el segundo binario de servidor. El cliente mantiene `--server`. La selección de la versión del motor supera tanto el requisito 5.10 de game.conf como el umbral 5.14 de la generación de estructuras. El cliente sigue usando los nombres de rutas internos de Luanti para conservar compatibilidad.

**macOS Intel.** Objetivo 10.15, sin validación en Catalina. En un Mac con SDK, CMake, Python 3 y dependencias x86_64 compatibles con 10.15, ejecuta `CMAKE_PREFIX_PATH=/ruta/al/prefijo ./tools/catalina.sh`. Usa las bibliotecas anteriores para macOS, especialmente SDL2, libintl/gettext, OpenAL, Ogg/Vorbis, FreeType, LuaJIT, SQLite, JSONCPP, GMP, PNG/JPEG, zlib, zstd y cURL. No presupongas compatibilidad de bibliotecas modernas de Homebrew. El script usa CMake, fija arquitectura y destino, instala el juego dentro de la aplicación y audita el Mach-O con lipo y otool. El chequeo de ejecución exige Intel y macOS 10.15. El informe se escribe en un directorio nuevo `qa-catalina`. Antes de distribuir comprueba en ese sistema el menú, la rotación, el audio, el guardado y la reapertura. El script no firma ni notariza. Los datos de usuario irían en `~/Library/Application Support/Unreal`.

**Android.** Se conserva el cliente nativo de Luanti. ID de aplicación `org.unrealvoxel.game`. Se empaquetan el juego y las seis vistas del menú. El perfil táctil usa joystick fijo, salto automático según detección, toque y pulsación prolongada de 320 ms, acceso directo al inventario y controles reposicionables en Ajustes → Todos los ajustes y controles → Pantalla táctil. Se fija el límite en 40 FPS y 64 bloques. Con JDK 17 o compatible, SDK Android 34, Build Tools 35.0.0, NDK 29.0.14206865, CMake 3.22.1, gettext y ANDROID_HOME configurado, ejecuta `./tools/android.sh`. El script compila el motor nativo ARMv7 y genera una APK de Release sin firmar. Consulta [ANDROID-ARMV7.md](ANDROID-ARMV7.md) para el hash de las dependencias, firma, instalación y alcance de verificación.

## Pruebas y arte

En un entorno gráfico de pruebas, usa una copia desechable del ejecutable. Cada directorio de resultados debe ser nuevo. Para añadir captura automática del inventario en Linux, usa `--screen` solo en una pantalla X11 aislada con xdotool, xwininfo e ImageMagick. El guion de aparición deja un mundo de prueba y crea jugadores nuevos.

```sh
bin="$PWD/Unreal-linux-x86_64/Unreal"
python3 tests/verify.py "$bin" qa-v7
python3 tests/verify.py "$bin" qa-flat --creative --mg flat
python3 tests/verify.py "$bin" qa-mcl --mg singlenode
./tests/dimensions.sh "$bin"
./tests/spawn.sh "$bin" qa-spawn PruebaUnreal
```

El generador opcional `python3 tools/pixels.py` requiere Pillow solo para volver a crear el arte de la interfaz. El panorama procede del mundo v7, semilla 41721, posición del jugador (-166, 33, -101), hora 0.274, con HUD y chat ocultos. Se capturaron imágenes de 832 × 832 con FOV configurado a 90/√1.6 para compensar el ajuste del motor en pantallas cuadradas. Las seis vistas, en orden, miran a +Z, +X, −Z, −X, arriba y abajo. El menú dibuja las caras en perspectiva mediante Irrlicht y las libera al entrar al mundo. La velocidad inicial es 1.65 grados por segundo. Los archivos de la cámara son auxiliares y están en `tools/capture/`. No se instala la cámara de captura en el juego.
