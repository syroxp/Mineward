# Mineward 1.26.2 — click de interfaz
- Audio aportado por el usuario: dragon-studio-spacebar-tap-376870.mp3.
  El archivo original dura 0,888 s y tiene silencio antes y después de los dos
  transitorios. Se conservaron ambos golpes del tap original, desde 0,215 hasta
  0,450 s. Se convirtió a OGG Vorbis mono de 44,1 kHz, con leve reducción de
  ganancia y bordes suaves, sin añadir ni recrear sonido.
- Recurso local de 6.740 bytes: sounds/mineward_click.ogg. No se descarga nada
  en tiempo de ejecución. El material aportado no se relicencia.
- El audio se reproduce por el mismo gestor OpenAL y control de volumen/silencio
  de Mineward: botones y casillas, selector de listas, pestañas, selección de
  tablas, inventario y crafting, y los cuatro botones del menú Android animado.
  No se dispara al mover la cámara, al arrastrar el inventario continuamente
  ni al desplazar un slider. Los sonidos explícitos de un mod se conservan.
- El mismo package org.mineward.game.fixed y la misma clave de firma de la
  APK corregida permiten instalar esta versión encima sin desinstalarla.

Prueba: `python3 tests/click_sound.py`; en Android la reproducción dependerá
del volumen configurado y se deberá comprobar en el A02s físico.
