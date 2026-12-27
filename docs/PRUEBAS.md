# Unreal 0.1 · Pruebas de la entrega

Nota: se conserva el resumen histórico; los registros y capturas locales brutos no se incluyen en la publicación.

**Linux x86-64, Debian 13.** La prueba con el archivo extraído arrancó el motor incluido, detectó únicamente el juego `unreal` y usó la biblioteca LuaJIT del paquete. El cliente y el servidor local funcionaron en esta máquina. La compilación de Linux requiere las bibliotecas de sistema indicadas en [README.md](../README.md). No se ejecutó en macOS ni Android.

## Panorama de 360°

El [panorama del menú](https://minecraft.wiki/w/Panorama) usa una cámara en el interior de un cubo. En Unreal la escena procede de un bosque con acantilados generado por Mineclonia. Las seis caras de 832 × 832 cubren 90° cada una, con el mismo punto de vista y la misma hora. El motor proyecta y gira el cubo en cada fotograma mientras mantiene los botones fijos. La cámara de captura solo está en las herramientas. Para usar el menú no hace falta simular un mundo ni reproducir un archivo de vídeo.

* Grabé el menú en X11 a 1152 × 720 durante 12 s con el giro inicial de 1,65°/s. En otra ejecución usé 8°/s durante 48 s para revisar la vuelta completa. El archivo distribuido conserva la velocidad inicial.
* Al pausar el giro desde Ajustes, dos capturas separadas por un segundo dieron 0 píxeles distintos con ImageMagick. Tras reanudarlo cambiaron 467 347 píxeles respecto de la última captura en pausa.
* Probé las rutas del menú, perfiles, creación con semilla, lista de mundos, contenido, créditos y servidores. El directorio público respondió y el filtro Mineclonia mostró resultados. Las conexiones de juego se limitaron al servidor local.

## Base y partidas

Se usó el ZIP aportado de Mineclonia 0.125.0, SHA-256 `86f852a241256bef2811f1c2934aaf5115246a5f1328f11f29c6a7c40ceb3159`. Se cotejó su game.conf con Codeberg. Las revisiones de ambas fuentes figuran en [LICENCIAS.md](../LICENCIAS.md). La compilación original completó 440 pasos. Antes de modificar la base, arranqué un mundo sin modificaciones, abrí el inventario y salí. La medición adicional de la base usa una copia con un mod temporal de pruebas. Se mantienen los 226 archivos mod.conf. El [registro de cambios](CAMBIOS.txt) enumera los archivos afectados.

Cada caso generó un mundo con semilla 41721. El cliente se cerró y un proceso nuevo reabrió la partida. El mod temporal comprobó la forma del inventario, las 36 ranuras, la cuadrícula de fabricación y la mano secundaria. El sistema de recetas devolvió cuatro unidades de `mcl_core:coarse_dirt` a partir de dos de tierra y dos de grava. La prueba guardó ese resultado en la ranura 35 y colocó un bloque de ladrillos de piedra. Ambos persistieron al reabrir. El script comprobó la semilla, el generador y la integridad SQLite de mapa, jugadores, autenticación y almacenamiento de mods.

| Caso y registro | Modo | Regiones de 16³ nodos guardadas | Pico del proceso en MiB, creación / reapertura | Mediana / p95 del paso de servidor al reabrir |
| --- | --- | ---: | ---: | ---: |
| Mineclonia v7 | Supervivencia | 5503 | 1068 / 978 | 17,43 / 20,88 ms |
| Unreal v7 | Supervivencia | 3413 | 933 / 862 | 17,30 / 17,74 ms |
| Unreal plano | Creativo | 4188 | 971 / 870 | 17,29 / 18,29 ms |
| Unreal singlenode | Supervivencia | 9826 | 1308 / 1378 | 20,00 / 54,35 ms |

Cada fila corresponde a un mundo distinto. La posición de aparición y la extensión generada varían. La mediana y el percentil 95 corresponden a unos diez segundos de simulación. El campo `join_seconds` mide el tiempo hasta el evento de conexión. En singlenode transcurrieron otros 39 s hasta salir de la zona temporal al crear el mundo. En las primeras pruebas de este generador el guion se adelantó a la aparición real. Se corrigió la espera y se repitió el ciclo completo en un mundo nuevo. El motor registró un pico de retraso y avisos de búsqueda de rutas. Para máquinas modestas conviene empezar por v7.

## Rendimiento con la misma partida

La máquina dispuso de una cuota de dos CPU y 8 GiB de RAM. Xvfb, Mesa llvmpipe LLVM 19.1.7, dos hilos de renderizado por software, ventana de 1100 × 700 y cámara quieta. Se ejecutó una vez cada perfil en una copia independiente de los mismos datos v7 con el ejecutable extraído. Se descartó el primer intervalo de cinco segundos y se promediaron los cuatro siguientes ponderando por fotogramas. El pico de memoria es VmHWM del proceso con cliente y servidor local. Son mediciones breves de esta escena, sin una GPU física.

| Perfil | Distancia | Límite | Tiempo medio por fotograma | FPS calculados | Pico |
| --- | ---: | ---: | ---: | ---: | ---: |
| Ligero | 56 | 40 FPS | 25,685 ms | 38,9 | 832 MiB |
| Equilibrado | 96 | 60 FPS | 39,122 ms | 25,6 | 855 MiB |

Medición por intervalos. Al final de la segunda sesión se registró un aviso de cuota de búsqueda de rutas. El perfil inicial en escritorio es Equilibrado. Para repetir tras la prueba v7 del README, usa `python3 tests/perfiles.py "$bin" qa-v7 qa-perfiles` en Linux con pantalla X11 de pruebas.

## Servidor, mundo y controles

* Dos clientes, Mar y Valle, coincidieron en un servidor local en 127.0.0.1. Se reprodujo una aparición obstruida en (-27, 10.5, -27). Antes el jugador se asfixiaba. Después el juego encontró espacio libre a 17,5 de altura. Ambos jugadores de la repetición terminaron con 20 de vida. La corrección se limita a la primera aparición en generadores del motor.
* El servidor generó 112 nodos de roca del Nether y 3114 de piedra del End en las regiones sondeadas. Se comprobaron las coordenadas de tres dimensiones y el registro de cerdo y aldeano. Quedan sin probar la progresión completa, los viajes por portales, las aldeas en partida y el comportamiento de cada criatura.
* Interfaz táctil activada en Linux a 960 × 540. El inventario quedó arriba a la derecha, fuera del chat. El motor omitió el botón opcional de alcance por falta de tecla asignada, según el registro. Falta probar gestos y rendimiento en Android. OpenAL se inicializó con salida nula. No hubo escucha física.
* Las comprobaciones estáticas incluyeron sintaxis Lua 5.1, Python, scripts de shell, XML de Android y plist de macOS. El entorno Linux carece del SDK de Apple y del de Android. Los scripts de compilación de ambas plataformas detectaron esa ausencia y salieron. El destino Intel 10.15 y su verificador están preparados. La compatibilidad real con Catalina sigue pendiente. No se produjo una aplicación macOS ni un APK. No se ejecutó la batería unitaria completa de Luanti.
