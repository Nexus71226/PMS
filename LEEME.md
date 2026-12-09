# PMS — Profesional Master Soccer (v0.7.0)

Juego de gestión y simulación de fútbol para Android, hecho con Godot 4.7 por **Zero Studios**.

## Documentación
| Documento | Para quién | Contenido |
|---|---|---|
| [docs/DOCUMENTACION_TECNICA.md](docs/DOCUMENTACION_TECNICA.md) | Equipo | Arquitectura, autoloads, datos, escenas, adaptación a móviles y cómo añadir contenido |
| [docs/COMPILAR_Y_PUBLICAR.md](docs/COMPILAR_Y_PUBLICAR.md) | Equipo | Abrir el proyecto, exportar el APK, firmar y lista de comprobación antes de publicar |
| [docs/CHANGELOG.md](docs/CHANGELOG.md) | Equipo | Cambios de cada versión |
| [docs/REGLAS_DEL_JUEGO.md](docs/REGLAS_DEL_JUEGO.md) | Jugadores | Cómo funciona cada modo (también en Ajustes > Reglas) |
| [docs/TERMINOS_DE_SERVICIO.md](docs/TERMINOS_DE_SERVICIO.md) | Jugadores | Términos de servicio (también en Ajustes > Términos) |
| [docs/POLITICA_DE_PRIVACIDAD.md](docs/POLITICA_DE_PRIVACIDAD.md) | Jugadores | Política de privacidad (también en Ajustes > Privacidad) |
| [docs/CREDITOS.md](docs/CREDITOS.md) | Jugadores | Créditos (también en Ajustes > Créditos) |

## Flujo al abrir el juego
1. **Intro de Zero Studios** (vídeo). A partir de la segunda vez se puede saltar con un toque.
2. **Pantalla de carga** con carga real por fases.
3. **Menú principal**. La primera vez, Raphinha y Cherki presentan el juego (se puede repetir en Ajustes > Juego). El botón **⚙** abre los Ajustes.

## Carpetas
```
docs/               Documentación (los textos legales y las reglas se leen dentro del juego)
escenas/            Una carpeta por pantalla (intro, menu, ajustes, carrera, carrera_dt, copas, partido_rapido, online, tienda, plantilla, misiones, eventos)
scripts/autoload/   Config, Transicion, Musica, Sonidos
scripts/datos/      Partida, Carrera, CarreraDT, Liga, Misiones, EventosDatos, Equipos, EstiloPMS, Ajustes
shaders/            Fondos, pinturas, brillos, desenfoque y recorte
recursos/           Imágenes, música, efectos, vídeo y fuente
backups/            Copias de seguridad (Godot las ignora)
zips_version/       Versiones comprimidas (Godot las ignora)
```

## Lo más habitual
- **Textos del tutorial:** `GUION` en `escenas/menu/bienvenida.gd`.
- **Música:** añade `.mp3` u `.ogg` en `recursos/audio/musica/`.
- **Volumen de la música por pantalla:** `PERFILES` en `scripts/autoload/musica.gd`.
- **Probabilidades de la ruleta:** `PREMIOS` en `escenas/eventos/ruleta.gd` (pesos sobre 1000: 150 = 15 %, 45 = 4,5 %).
- **Recompensas del Pase Flashback:** `scripts/datos/pase_evento.gd`.
- **Reglas, términos o créditos:** edita los `.md` de `docs/`.
- **Ver otra vez la intro o el tutorial:** Ajustes > Juego.
