# Corrección del menú e inicio — Mineward 1.26.1
Informe del usuario: en su Galaxy A02s, el vídeo animado iba fluido, pero los
elementos del menú aparecían gigantes y recortados. La captura de 1600×720
mostró el título y botones medidos como MATCH_PARENT. En la implementación
anterior, se cambiaban LayoutParams en onSizeChanged, después de medir
hijos; Android reutilizaba la medida vieja en la primera pasada.
La nueva implementación calcula y mide todos los hijos antes de colocarlos.
Solo vídeo, gradiente y poster ocupan el viewport; cada control se mide con
MeasureSpec.EXACTLY y se coloca con los mismos límites. En 1600×720 se espera
título 598×89 px y botones 367×70 px. Al redimensionar vuelve a medir y posicionar
sin solicitar layout dentro de una pasada de layout.
Se conserva el vídeo de chimenea, 720p por defecto y las rutas de navegación.
Se aplica modo inmersivo en ambas actividades y se mantiene en el puente SDL
durante la carga y cuando vuelve el foco. Android sigue permitiendo mostrar las
barras temporalmente al deslizar desde el borde.
La compilación de prueba separada usa org.mineward.game.fixed, para que no sea
necesario desinstalar la anterior ni tocar sus mundos. La fuente mantiene el
ID org.mineward.game por defecto. VersionCode 1260102, versionName 1.26.1.
Prueba geométrica independiente: compilar MenuGeometry.java y tests/MenuGeometryTest.java
con javac y ejecutar MenuGeometryTest. También existe una prueba Robolectric API 32
sobre onMeasure/onLayout y clics de MenuVideoView. La prueba física final sigue
siendo necesaria.
El motor nativo no cambia; se pueden reutilizar sus dos bibliotecas ARMv7
verificadas de la APK anterior.

## Resultados comprobados
- Java: 7 tamaños de pantalla, incluidos 1600×720 y 1560×720.
- Robolectric Android API 32: 2 pruebas, 0 fallos. Primera mide y coloca las vistas reales en 5 tamaños y ejecuta los cuatro botones; segunda confirma los indicadores de ocultación de ambas barras.
- APK: compilación y lint correctos; firma v1/v2/v3; ARMv7, horizontal. Bibliotecas nativas idénticas byte a byte a la versión animada anterior.
- SHA-256 4414a7017c59fd9eba5b11991f2a308fd2f919e5e2a840ab93c93334dccd9527
- Falta la prueba física del usuario.
