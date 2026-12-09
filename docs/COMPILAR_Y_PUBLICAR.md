# Compilar y publicar PMS

## Requisitos
- Godot 4.7.2 (en el escritorio: `Godot_v4.7.2-stable_win64.exe`).
- Plantillas de exportación 4.7.2 (`%APPDATA%/Godot/export_templates/4.7.2.stable`).
- Android SDK y JDK 17 configurados en Editor > Configuración del editor > Exportar > Android.

## Abrir el proyecto
1. Abre Godot. En la lista de proyectos solo aparece **PMS** (`Desktop/Zero Studios/PMS`).
2. Si aparecen versiones antiguas, quítalas de la lista con el botón "Quitar" (no borra archivos).
3. Las carpetas `backups/` y `zips_version/` tienen un archivo `.gdignore`: Godot no las importa ni las exporta.

## Exportar el APK
1. Proyecto > Exportar > preset **PMS** (Android).
2. Arquitecturas: arm64-v8a y armeabi-v7a (sirve para casi todos los móviles Android).
3. Identificador del paquete: `com.zerostudios.pms`. No lo cambies después de publicar, porque Google Play lo trata como otra app.
4. Versión: `version/code` debe subir en cada publicación (4, 5, 6…) y `version/name` es la versión visible (0.4.0).
5. Pulsa "Exportar proyecto" y elige "Exportar con depuración" para pruebas, o desactívalo para la versión final.

## Firma para Google Play
- Crea un keystore de publicación (`keytool -genkeypair -v -keystore pms.keystore -alias pms -keyalg RSA -keysize 2048 -validity 10000`).
- Configúralo en el preset (Keystore > Release) y **guárdalo en un lugar seguro**: sin él no podrás publicar actualizaciones.
- Para Google Play se recomienda exportar en formato AAB (Gradle build).

## Antes de publicar (lista de comprobación)
- [ ] `Partida.FICHAS_INFINITAS = false` en `scripts/datos/partida.gd`.
- [ ] `MODO_PRUEBAS = false` en `escenas/tienda/tienda.gd`.
- [ ] Rellenar el correo de contacto y la jurisdicción en `docs/TERMINOS_DE_SERVICIO.md` y `docs/POLITICA_DE_PRIVACIDAD.md`.
- [ ] Publicar la política de privacidad en una URL pública (Google Play la exige).
- [ ] Revisar los derechos de imagen de jugadores, escudos y marcas reales antes de una distribución comercial.
- [ ] Subir `version/code`.
- [ ] Probar en un móvil de gama baja (calidad automática MEDIA) y en uno de gama alta.
