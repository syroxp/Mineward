# Mineward — Menú nocturno
Diseño original inspirado en la referencia del usuario. El fondo es un mundo
voxel diseñado para el lobby (lago, terreno escalonado, bosques y luna),
con los recursos gráficos incluidos en el juego y una renderización offline
en Blender. No incluye el logo ni controles: estos son elementos nativos de
Luanti, sensibles a los toques y clics, con tipografía pixel propia y estados
de foco/pulsación.

- Play/Jugar abre los mundos y mantiene acceso a Servidores desde esa pantalla.
- Settings/Ajustes conserva los perfiles gráficos y los ajustes avanzados.
- Marketplace/Contenido abre el catálogo de contenido compatible de Luanti,
  no el Marketplace oficial de Minecraft. No hay compatibilidad nueva con mcpack.
- Save & Quit/Salir utiliza el flujo de salida existente.
- No se muestra botón de créditos en el hub. Licencias y atribución se mantienen
  en los archivos y accesibles desde Ajustes.
- Pantalla de carga Aegis conservada. El fondo de menú usa una sola textura,
  sin simulación de mundo ni carga de seis imágenes de panorama.
- Se conserva Mineward 1.26.1 como versión de trabajo y org.mineward.game como ID.
  Esta escena anterior se conserva en el generador de bloques; el fondo activo se reemplazó con el vídeo aportado por el usuario. Véase MENU-VIDEO.md y BUILD-ANDROID-MENU-ANIMADO.md.

Recrear arte (Blender 4.x, Python con Pillow y NumPy):
```sh
MINEWARD_RENDER_OUTPUT="$PWD/lobby-render.png" MINEWARD_SCALE=85 MINEWARD_SAMPLES=112 blender -b -t 8 -P tools/menu_scene.py
python3 tools/finalize_menu.py lobby-render.png
python3 tools/menu_labels.py
```
El archivo `tools/menu_scene_map.json` guarda el mapa de alturas y los árboles
deterministas, junto a la posición de cámara. El render final es una textura
estática para no penalizar los FPS del teléfono. Texturas: licencias originales
del juego (Pixel Perfection). Los nuevos glifos y scripts de escena son recursos
originales del proyecto.

Prueba de sintaxis y rutas nativas en Lua, más una composición que usa el propio
formspec del juego:
```sh
texluac -p engine/builtin/mainmenu/unreal.lua
texluac -p engine/builtin/mainmenu/game_theme.lua
python3 tools/menu_preview.py 1560 720 en menu-preview.png
```
La composición es una vista previa de los recursos y coordenadas reales,
no una captura de un A02s. Los tests verifican navegación, cuatro zonas táctiles,
sin superposición, y fondo nativo a tres resoluciones.
