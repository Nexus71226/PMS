# Documentación técnica de PMS

Versión 0.7.0 · Godot 4.7 · Renderizador Mobile, con cambio automático a Compatibilidad (OpenGL) en dispositivos sin Vulkan.

## 1. Arranque
| Paso | Escena | Qué hace |
|---|---|---|
| 1 | `escenas/intro/intro_estudio.tscn` | Reproduce `recursos/video/intro_zero_studios.ogv` a pantalla completa. Se puede saltar con un toque a partir de la segunda vez. |
| 2 | `escenas/intro/pantalla_carga.tscn` | Carga real por fases: datos del club, cartas, menú (en segundo plano) y la primera canción. |
| 3 | `escenas/menu/menu.tscn` | Menú principal. La primera vez abre el tutorial (`bienvenida.gd`). |

## 2. Autoloads (orden de carga)
| Nombre | Archivo | Función |
|---|---|---|
| `Config` | `scripts/autoload/config.gd` | Preferencias: calidad (0 baja, 1 media, 2 alta), animaciones, límite de FPS, vibración y contador de FPS. Emite `cambiado`. |
| `Transicion` | `scripts/autoload/transicion.gd` | Cambio de escena con cortina en tres capas, zoom de profundidad y logo. Efecto de pulsación en todos los botones. `Transicion.ir(ruta)` e `ir_escena(packed)`. |
| `Musica` | `scripts/autoload/musica.gd` | Banda sonora: aleatorio sin repetir, modo repetir, elegir canción, anterior/siguiente, volumen por pantalla (`PERFILES`) y filtro de amortiguado (`amortiguar(true/false)`). |
| `Sonidos` | `scripts/autoload/sonidos.gd` | Efectos de interfaz. Suena solo al pulsar cualquier botón. `Sonidos.tocar(nombre, variar, volumen_db, tono)`. Meta `sonido` para elegir otro sonido y `sin_sonido` para silenciar un botón. |

## 3. Datos (`scripts/datos`)
| Clase | Guarda en | Contenido |
|---|---|---|
| `Partida` | `user://partida.json` | Cartas, fichas, copias, herramientas, temporizadores e `inventario` (tokens de color y gemas: `objeto`, `dar_objeto`, `gastar_objeto`). |
| `Carrera` | `user://carrera.json` | Modo carrera de jugador: progresión por minutos y nota, confianza del míster, `prob_titular()`, `rol()` (titular o suplente) y `progreso_media()`. |
| `CarreraDT` | `user://carrera_dt.json` | Modo director técnico: club, presupuesto, confianza, fichajes, entreno y noticias. |
| `Liga` | — | Ligas de `EQUIPOS_POR_LIGA` (10): `num_divisiones()`, `tamanos_para(total)` (los que sobran van de uno en uno desde la más baja), `divisiones_iniciales()` por media, `estructura_valida()`, calendario de ida y vuelta con descansos en ligas impares, tabla, clasificación, simulación y ascensos/descensos (`cerrar_temporada`). La usan `Carrera` y `CarreraDT`. |
| `Copas` | `user://copas.json` | Modo Copas: `TORNEOS`, `SELECCIONES` (30 con bandera), `empezar`, `simular_mi_partido`, `registrar_resultado`, dificultad, títulos y premios por ronda. |
| `Misiones` | `user://misiones.json` | Misiones diarias, semanales y logros. `Misiones.registrar(evento, cantidad)`. |
| `EventosDatos` | `user://eventos.json` | Progreso de Rueda por el mundo, récord del Arcade, giro gratis de la ruleta y Pase Flashback. |
| `Premios` | — | Catálogo único de premios (icono, nombre, color) y `dar(tipo, cantidad)`. Lo usan la ruleta y el pase. |
| `PaseEvento` | `user://eventos.json` | Pase Flashback: 30 niveles, XP, recompensas gratis y premium, `reclamar`, `pendientes`, `comprar_premium`. |
| `Equipos` | — | Los 32 clubes: nombre, media y colores. |
| `Ajustes` | `user://ajustes.cfg` | Valores sueltos: volúmenes, preferencias, tutorial e intro vistos. |
| `EstiloPMS` | — | Colores de la marca, fondo animado según la calidad, `zona_segura()` y `encajar()` para pantallas con lienzo fijo. |
| `SimuladorPartido` | — | Motor del partido (en `escenas/partido_rapido`). Predicción con Poisson y simulación minuto a minuto. |

## 4. Escenas
| Carpeta | Descripción |
|---|---|
| `menu/` | Menú y tutorial. El menú se construye sobre un lienzo de 1152×648 que se centra y escala en cualquier proporción. |
| `eventos/` | Hub de Eventos, `rueda_mundo`, `arcade`, `ruleta` y `pase`. Estilo común en `estilo_eventos.gd`; el Arcade usa `estilo_arcade.gd` (fuente `recursos/fuentes/pms_pixel.png` importada como fuente de imagen y campo dibujado en un `SubViewport` a 1/4 de resolución). |
| `misiones/` | Pantalla de misiones. |
| `copas/` | Modo Copas: `copas` (Champions, Mundial, Otros), `otros_torneos` y `torneo` (cuadro sobre `torneo_fondo.jpg`, lienzo 1671×941). Piezas en `recursos/imagenes/copas`. Estilo en `estilo_copas.gd`. |
| `ajustes/` | `PanelAjustes`: ventana global con Sonido, Música, Gráficos, Juego, Reglas, Créditos, Licencias, Términos, Privacidad y Acerca de. Se abre con `PanelAjustes.abrir(pestaña)`. |
| `carrera_dt/` | Modo DT. Lienzo de 1721×914 que reproduce el diseño original al píxel con las piezas de `recursos/imagenes/carrera_dt`. |
| `carrera/` | Selección de rol y modo jugador. |
| `partido_rapido/` | Interfaz, simulador y campo animado. |
| `online/`, `tienda/`, `plantilla/`, `desafios/`, `eventos/` | Resto de pantallas. |

## 5. Adaptación a móviles
- **Proporciones:** `stretch_mode = canvas_items` y `aspect = expand`. Las pantallas de diseño fijo (menú y DT) usan `EstiloPMS.encajar()`, que escala y centra respetando la zona segura (notch).
- **Rendimiento:** FPS limitados (60 por defecto), física a 30 ticks y calidad automática según los núcleos del procesador. En calidad baja los fondos son estáticos y no hay desenfoques.
- **Compatibilidad:** `rendering_device/fallback_to_opengl3=true`. Exportación para arm64 y armeabi-v7a.
- **Windows:** el driver es Vulkan (`rendering_device/driver.windows="vulkan"`, con D3D12 y OpenGL de respaldo). Con D3D12, Godot 4.7 corrompe bloques de filas de algunas texturas al subirlas a la GPU (por ejemplo, franjas amarillas en las banderas de la Rueda). Android usa Vulkan u OpenGL y no se ve afectado.
- **Imágenes:** cartas ≤ 720 px, banderas ≤ 160 px, escudos ≤ 512 px. Las fotos (cartas, jugadores, fondos, personajes, portadas) usan compresión de GPU (`compress/mode=2`) y mipmaps; escudos e iconos, sin pérdida.
- **Transiciones:** `Transicion.ir()` carga la escena siguiente en segundo plano mientras la cortina está cerrada.
- **Texto:** la fuente usa MSDF, así que se ve nítida a cualquier escala.

## 6. Música y sonido
- 14 temas originales en `recursos/audio/musica` (MP3 a 160 kbps). Se pueden añadir más `.mp3` u `.ogg` y entran solos en la lista.
- Efectos en `recursos/audio/efectos` (WAV mono): click, atras, transicion, aparecer, foco, texto, gol, victoria, silbato y error.
- Volumen por pantalla: `PERFILES` en `musica.gd` (en dB respecto al menú).

## 7. Tutorial (`escenas/menu/bienvenida.gd`)
- `GUION`: líneas por rama (`inicio`, `online`, `carrera`, `eventos`). Cada línea admite `quien`, `texto` (con BBCode de color), `gesto` (`salto`, `inclina`, `pulso`), `foco` (tarjeta del menú que se ilumina), `sub` (submodo iluminado; `-1` todos, `"todos"` en secuencia), `opciones` y `final`.
- `PERSONAJES`: nombre, imagen, color, rol, bandera y tono de voz.
- `SUBMODOS`: tarjetas de cada rama con imagen real.

## 8. Eventos
- **Ruleta:** `PREMIOS` en `escenas/eventos/ruleta.gd`. Los pesos están sobre 1000 (150 = 15 %, 45 = 4,5 %, 5 = 0,5 %). La tabla de probabilidades se genera sola.
- **Pase:** `PaseEvento.recompensa(nivel, premium)` define las recompensas; `XP_*` la experiencia de cada evento.
- **Rueda:** `PARADAS` en `rueda_mundo.gd` (país, bandera, club y premio). Si cambian las paradas hay que regenerar `recursos/imagenes/eventos/rueda_mundo.png`.

## 9. Añadir contenido
- **Club:** escudo en `recursos/equipos/<id>.png` (512 px, fondo transparente) y una línea en `Equipos.LISTA`. Las ligas se rehacen solas: 10 equipos por liga y los sobrantes en las más bajas.
- **Selección:** una línea en `Copas.SELECCIONES` con su código de bandera y añadirla a `AMERICA`, `EUROPA` o `RESTO_MUNDO`.
- **Torneo:** una entrada en `Copas.TORNEOS` (nombre, tipo, descripción y premios por ronda).
- **Carta:** `recursos/cartas/Nombre_MEDIA_POS.webp` (máx. 720 px).
- **Canción:** archivo en `recursos/audio/musica/`.
- **Texto legal o reglas:** editar los `.md` de `docs/`. El juego los muestra en Ajustes y se exportan con el filtro `docs/*.md`.

## 10. Pruebas
Durante el desarrollo se usan pruebas automáticas sin interfaz que abren cada pantalla, pulsan todos sus botones, juegan temporadas completas de ambos modos carrera, abren todos los cofres y recorren el tutorial y los ajustes.
