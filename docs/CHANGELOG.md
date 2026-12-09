# Registro de cambios

## 0.7.0
- **Modo Copas** terminado, sobre el diseño original: Champions League, Mundial y Otros torneos (Torneo Campodónico, America Cup, Europa Cup y Torneos personalizados). Cuadro de 8 equipos con cuartos, semifinales y final, partidos animados, penaltis, recompensas por ronda, dificultad (Fácil, Normal, Difícil y Leyenda), títulos y trofeo dorado del campeón.
- 30 selecciones nacionales con su bandera para el Mundial, la America Cup y la Europa Cup.
- Creador de **torneos personalizados**: nombre, 8 equipos (clubes o selecciones) y equipo propio.
- **Ligas de 10 equipos**: el número de divisiones depende del número de clubes (60 equipos = 6 ligas) y los equipos que sobran se reparten de uno en uno desde la liga más baja. Ligas impares con jornada de descanso. Las partidas antiguas se reorganizan solas.
- Calendario corregido: casa y fuera alternan cada jornada.
- **Barra de titularidad** en el modo jugador: suplente, rotación y titular, con subida visible tras cada partido y entrenamiento. Progresión de media más rápida.
- **Modo DT**: textos colocados y revisados (flecha de volver, último partido, clasificación con tilde y diferencia de goles, cifras con coma, noticias sin cortes y con «Ver todas», calendario con casa y fuera, resultado con victoria, empate o derrota, selector de edad y ficha del club). Fichajes en tres franjas de precio, siempre con opciones asequibles.
- Nuevas misiones del Modo Copas.

## 0.6.0
- **Modo carrera jugador:** nueva progresión más rápida (la experiencia depende de los minutos, la nota, los goles, las asistencias y el MVP; se crece más rápido con media baja y se frena cerca del potencial). El entrenamiento rinde más y una gran temporada sube el potencial.
- **Titulares y suplentes:** el míster decide cada jornada según su confianza, tu media y tu energía. Como suplente puedes entrar desde el banquillo o quedarte sin jugar; entrenando puedes ganarte el puesto. El hub muestra la confianza, la probabilidad de ser titular y una barra de progreso hacia la siguiente media.
- **Ruleta flashback:** 9 premios con probabilidades exactas (tokens amarillo, rojo y azul 15 %, token flashback 15 %, gemas 10 %, XP del pase 10 %, sobre 80+ 15 %, jugador especial 4,5 % y pase premium 0,5 %), tabla de probabilidades visible y ventana de premio.
- **Pase Flashback:** 30 niveles con recompensas gratis y premium, XP desde la Rueda, el Arcade y la Ruleta, reclamar todo y premium con gemas.
- **Inventario:** tokens de color y gemas guardados en la partida; los tokens se usan en los cofres de la tienda.
- **Arcade** rehecho en pixel art: fuente pixelada propia, campo a baja resolución, guantes pixelados en lugar de portero, grada animada, efecto CRT y sin ningún jugador real.
- **Rueda por el mundo:** imagen con las 8 banderas exactas de la gira en orden (antes incluía Brasil, que no es parada) y banderas siempre con su color real. Corregida la franja amarilla que salía en algunas banderas en Windows: era un fallo del driver D3D12 de Godot al subir texturas; el juego usa ahora Vulkan en Windows.
- Nuevas misiones del pase. Créditos con las tecnologías usadas (Godot, GDScript, HyperEZ, Canva, CapCut y más).

## 0.5.0
- 10 clubes nuevos con escudo sin fondo y mejorado: ALVZ FC, Gallos F.C., F.F.C., Ciudad Roja FC, Diablos Rojos FC, Arjax, EHV, Galats, Fénix Real y Fenerbachko (32 clubes).
- Modo carrera (jugador y DT) con ligas por divisiones ordenadas por media, ida y vuelta, ascensos y descensos. Las partidas antiguas se adaptan solas.
- Nuevo apartado **Eventos** (fondo morado y azul oscuro): Rueda por el mundo, Arcade (tanda de penaltis) y Ruleta flashback, todos jugables.
- Desafíos pasa a llamarse **Misiones**, con misiones nuevas de los eventos.
- Diálogos del tutorial terminados: Cherki presenta los tres eventos.
- Optimización: carga de pantallas en segundo plano durante la transición, compresión de GPU en imágenes fotográficas, mipmaps en cartas y escudos, y escritura de ajustes agrupada.

## 0.4.1
- Tutorial: nuevo sistema de elección minimalista (solo texto, selección animada y botón Confirmar). Al terminar la explicación el tutorial se desvanece y te lleva al modo. Solo aparece una vez (se puede repetir desde Ajustes > Juego).
- Bandera de Francia más grande y visible en la placa de Cherki.
- Desafíos convertido en centro de **misiones**: diarias, semanales y logros con progreso real, recompensas en fichas, reclamar todo y aviso al completar.
- Eventos bloqueado hasta una futura actualización.
- Contador de recompensas pendientes en la tarjeta de Desafíos.

## 0.4.0
- Nuevo apartado de **Ajustes**: sonido, reproductor de música con selección de canción, gráficos (calidad, animaciones, FPS, contador), juego (tutorial, intro, borrar datos), reglas, créditos, licencias, términos, privacidad y acerca de.
- **Modo carrera DT** reconstruido al píxel sobre el diseño original: pronóstico del próximo partido, presupuesto animado, confianza de la directiva, fichajes, entrenamiento, calendario y noticias.
- **Tutorial**: Raphinha y Cherki hablan con su estilo (portugués y francés), cada uno con su tono de voz y su bandera. Palabras clave resaltadas, pausas naturales, indicador de progreso y rayos de luz.
- **Música**: 8 temas nuevos (14 en total) con humanización, motivos melódicos, fills, compresión y limitador.
- **Transiciones**: cortina en tres capas con paralaje, zoom de profundidad y destello del logo.
- **Móviles**: lienzos centrados y adaptados a cualquier proporción y notch, cambio automático a OpenGL, soporte de 32 bits, fuente MSDF y calidad automática según el dispositivo.
- Documentación completa en `docs/`.
- Godot solo muestra el proyecto actual en la lista de proyectos.

## 0.3.0
- Intro de Zero Studios en vídeo, pantalla de carga real, tutorial de bienvenida, Desafíos y Eventos, modo DT inicial, música original, efectos de sonido, volumen por pantalla y optimización de imágenes.
