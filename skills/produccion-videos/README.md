# produccion-videos: guía para el equipo

Cada uno trabaja los videos en curso en su disco. Al terminar uno, se archiva en Google Drive (una cuenta compartida por el equipo) y se libera el disco. Drive aparece como la unidad `G:` y lo que está ahí no ocupa espacio local.

## Instalar en cada computadora (una sola vez)

1. **Google Drive para escritorio.** Descargalo de google.com/drive/download, entrá con la cuenta compartida y, en Preferencias → Google Drive, elegí **"Transmitir archivos"** (no "Duplicar"). Va a aparecer `G:\Mi unidad`.
   - Opcional: en Preferencias → ⚙ → "Ubicación de la caché de archivos local", elegí el disco con más espacio libre.
2. **La skill.** La copia maestra está en `G:\Mi unidad\90 Equipo\Herramientas\produccion-videos\`. En cada máquina, clic derecho sobre esa carpeta → "Disponible sin conexión", y en PowerShell:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "G:\Mi unidad\90 Equipo\Herramientas\produccion-videos\scripts\instalar.ps1"
   ```
   Copia la skill a las carpetas de Claude, Codex/ChatGPT, Antigravity y a la carpeta estándar `~\.agents\skills`. **Cuando se actualice la copia maestra, repetí este paso.**
3. **Configurar la máquina.** Pedile a tu IA "configurá produccion-videos", o corré:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "G:\Mi unidad\90 Equipo\Herramientas\produccion-videos\scripts\produccion.ps1" configurar -LocalRoot "C:\Produccion" -Autor RA
   ```
   Cada uno pone su carpeta (en el disco con más lugar) y sus iniciales.

## Uso diario (hablándole a la IA)

- "Nuevo video para ABRAZO: Tu mente te engaña"
- "Voy a subir este video a YouTube: ¿hay videos nuestros relacionados?"
- "¿Qué tengo en curso?" / "¿Qué hay en todas las máquinas?"
- "Archivá el de Jung": muestra qué sube y qué no, pregunta por los archivos pesados y sube verificando cada archivo.
- "Liberame espacio": borra las carpetas locales ya archivadas, siempre preguntando antes.
- "Ya subí el de Jung, este es el enlace: ..." (lo pasa a Publicados)
- "El de Jung ya está terminado": propone shorts e imágenes para las redes, y no hace nada sin tu sí. Si decís "después", lo sigue recordando.
- "¿Qué shorts o imágenes me faltan?"
- "Haceme un inventario": qué tiene en curso cada uno, qué está publicado y si ya tiene shorts e imágenes. Queda en la planilla `90 Equipo\Inventario de videos.xlsx`.
- "Actualizá el panel": pone al día la página compartida con el log de videos. Claude también lo hace solo cuando cambia algo; las otras IAs no pueden.
- "Ese video es de <persona>" / "Ya posteé las imágenes del de Jung"
- "Recuperá el de Jung, quiero reeditarlo"
- "Traé lo que dejaron para ABRAZO"

Sin IA funciona igual: `produccion.ps1 estado`, `analizar`, `archivar`, etc. Arriba de todo en `scripts\produccion.ps1` está la lista de comandos.

## Qué se archiva

| Se sube | No se sube |
|---|---|
| El final (`06_final`) y la miniatura | Renders intermedios (`05_renders`, `out`, `renders`) |
| Guion, audio, proyecto editable, código | `node_modules`, venvs de Python, cachés, proxies, temporales |
| | Crudos copiados de `5 Crudos`: quedan referenciados, no duplicados |
| Assets livianos (menos de 500 MB cada uno) | Assets pesados, salvo que digas que sí |

Cada archivo se verifica con SHA-256. Archivar **no borra nada**: liberar es otro paso, con confirmación, y por defecto espera 6 horas para dar tiempo a que Drive termine de subir. Si después de archivar se agregó o cambió algo, no borra: muestra qué es y pide volver a archivar.

Al archivar, al ver lo que está en curso y al crear un proyecto, la skill recuerda qué copias locales faltan borrar. Nunca borra sin un sí.

## Dónde está cada cosa en Drive

Cada canal (`01 Archivo Gerardo`, `02 ABRAZO`, `03 Letra chica`, `04 Frecuencia 2`, y `7 Podcast NNHC` dentro de ABRAZO) tiene las mismas carpetas:

| Busco | Está en |
|---|---|
| Un video listo para subir | `1 Para publicar` |
| Un video o short ya subido o programado | `2 Publicados\Largos` o `2 Publicados\Shorts` |
| Un logo, una intro, un outro, animaciones, miniaturas, el kit de marca | `3 Marca` |
| Guiones, informes, textos | `4 Guiones y textos` |
| Material de cámara, audios originales, fotos | `5 Crudos` |
| El proyecto para reeditar un video | `6 Proyectos editables\<año>` |

Lo común a todos está en `90 Equipo` (tablero de temas, catálogo, libros, herramientas).

## Para quien solo entrega material

- Material de cámara: en el canal que corresponde, `5 Crudos\Cámara\<aaaa-mm>\`.
- Cualquier otra cosa para pasar (una muestra, un audio, un archivo suelto): `99 Temp`. Es de paso: lo que haya que conservar va a su canal.
- Videos listos para publicar: `1 Para publicar` del canal.

## Si ya tenías la skill instalada

Las carpetas de Drive cambiaron el 27/12/2026. Hasta correr de nuevo el paso 2, **no uses la skill en esa computadora**: la versión vieja vuelve a crear las carpetas viejas.
