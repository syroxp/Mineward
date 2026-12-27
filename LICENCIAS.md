# Mineward · procedencia y licencias

Esta distribución independiente se preparó el 26 de diciembre de 2026. Las modificaciones se distribuyen con los permisos de cada componente. Los derechos de terceros y sus avisos se conservan. El proyecto no es una versión oficial de Mineclonia, Luanti ni de Mojang.

* **Juego**. El contenido de `engine/games/unreal/` deriva del ZIP aportado de [Mineclonia](https://codeberg.org/mineclonia/mineclonia) 0.125.0, revisión indicada por el ZIP `ff2ef21321429b28956e95b252447f090abd0a97`. Se modificaron identidad, interfaz, barra rápida, cielo, comprobación de aparición y comando de versión. El código del juego y las pruebas de juego se entregan bajo GPL-3.0-or-later. Ver `LICENSE.txt`, `LEGAL.md`, `CREDITS.md` y las condiciones particulares de los mods, incluidos los de origen VoxeLibre y MineClone2.
* **Motor**. [Luanti](https://github.com/luanti-org/luanti) 5.15.2, revisión `044ab8a35be38593aefd8fdde9601cc44754f3cc`. Los cambios en el motor y sus scripts de menú se publican bajo LGPL-2.1-or-later. Ver `engine/COPYING.LESSER`, `engine/LICENSE.txt`, la documentación de `engine/irr`, los encabezados de los archivos y las licencias de las bibliotecas integradas. El README y los créditos originales del motor se conservan. Los archivos nuevos de automatización no adscritos al juego usan LGPL-2.1-or-later.
* **Arte del mundo y sonido**. Se mantienen las licencias de cada mod. Entre las texturas predominan Pixel Perfection de XSSheep y Pixel Perfection Legacy de Nova Wostra, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). Hay materiales CC BY-SA 3.0, CC BY 4.0, CC0 y otras excepciones documentadas en el juego. Véanse [Pixel Perfection](https://www.planetminecraft.com/texture_pack/131pixel-perfection/), [Legacy](https://www.curseforge.com/minecraft/texture-packs/pixel-perfection-legacy) y el inventario de créditos de cada carpeta. El paquete no añade música.
* **Panorama y capturas**. Las seis texturas `unreal_0.png` a `unreal_5.png` son vistas obtenidas en Mineclonia, convertidas en un entorno tridimensional giratorio en el menú. Se ofrecen bajo CC BY-SA 4.0 con los créditos anteriores, en la medida de los derechos sobre las capturas y sin alterar licencias de sus componentes. Las vistas y vídeo de demostración de Unreal comparten esa atribución. La [descripción de Panorama](https://minecraft.wiki/w/Panorama) se consultó para entender la técnica. No se incorpora material del cliente de Minecraft.
* **Interfaz original**. Se dedican a [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) el generador `tools/pixels.py` y los sprites creados desde cero por él. Incluyen el rótulo, cubo, iconos de aplicación, botones, fondos de casillas, marco del inventario, pestañas y barra rápida. Los demás gráficos conservan sus licencias originales.
* **Bibliotecas y fuentes**. El paquete de Linux incluye LuaJIT 2.1.1737090214 de Debian, licencia MIT/X y avisos en `doc/licencias/LuaJIT.txt`. Las restantes dependencias dinámicas pertenecen al sistema. Se incluyen las licencias Arimo, Cousine y Droid Sans Fallback. Los avisos de las dependencias compiladas se encuentran también en `doc/licencias/componentes` del paquete.

En el ejecutable, los recursos del juego están en `games/unreal` y los avisos del motor en `doc/licencias`. El archivo de fuentes acompañante contiene los archivos fuente correspondientes, medios, modificaciones y procedimientos de construcción. Al redistribuir el binario, incluye también sus fuentes correspondientes y estos avisos. El identificador histórico unreal se conserva para la compatibilidad de mundos; el nombre público del proyecto es Mineward.

### Interfaz 1.26.6
La fuente proporcional incluida en `engine/fonts/MinewardUI-Regular.otf` y
`MinewardUI-Bold.otf` es la versión original sin modificación de
Idrees Hassan, distribuida bajo SIL Open Font License 1.1. El texto de
la licencia se incluye como `MinewardUI-OFL.txt`.
Proyecto: https://github.com/IdreesInc/Minecraft-Font (commit
`261ac77fbf28796ca09c22eb83ecdfe386c4b838`). Los nuevos elementos visuales de
Mineward son originales; las licencias y atribuciones existentes de Luanti,
Mineclonia y sus recursos se mantienen.
