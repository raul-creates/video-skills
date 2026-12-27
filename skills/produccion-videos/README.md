# produccion-videos: guía para el equipo

Cada uno trabaja los videos en curso en su disco. Al terminar uno, se archiva en Google Drive (una cuenta compartida por el equipo) y se libera el disco. Drive aparece como la unidad `G:` y lo que está ahí no ocupa espacio local.

## Instalar en cada computadora (una sola vez)

1. **Google Drive para escritorio.** Descargalo de google.com/drive/download, entrá con la cuenta compartida y, en Preferencias → Google Drive, elegí **"Transmitir archivos"** (no "Duplicar"). Va a aparecer `G:\Mi unidad`.
   - Opcional: en Preferencias → ⚙ → "Ubicación de la caché de archivos local", elegí el disco con más espacio libre.
2. **La skill.** La copia maestra está en `G:\Mi unidad\06 Herramientas\produccion-videos\`. En cada máquina, clic derecho sobre esa carpeta → "Disponible sin conexión", y en PowerShell:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "G:\Mi unidad\06 Herramientas\produccion-videos\scripts\instalar.ps1"
   ```
   Copia la skill a las carpetas de Claude, Codex/ChatGPT, Antigravity y a la carpeta estándar `~\.agents\skills`. **Cuando se actualice la copia maestra, repetí este paso.**
3. **Configurar la máquina.** Pedile a tu IA "configurá produccion-videos", o corré:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "G:\Mi unidad\06 Herramientas\produccion-videos\scripts\produccion.ps1" configurar -LocalRoot "C:\Produccion" -Autor RA
   ```
   Cada uno pone su carpeta (en el disco con más lugar) y sus iniciales.

## Uso diario (hablándole a la IA)

- "Nuevo video para ABRAZO: Tu mente te engaña"
- "Voy a subir este video a YouTube: ¿hay videos nuestros relacionados?"
- "¿Qué tengo en curso?" / "¿Qué hay en todas las máquinas?"
- "Archivá el de Jung": muestra qué sube y qué no, pregunta por los archivos pesados y sube verificando cada archivo.
- "Liberame espacio": borra las carpetas locales ya archivadas, siempre preguntando antes.
- "Recuperá el de Jung, quiero reeditarlo"
- "Traé lo que dejaron para ABRAZO"

Sin IA funciona igual: `produccion.ps1 estado`, `analizar`, `archivar`, etc. Arriba de todo en `scripts\produccion.ps1` está la lista de comandos.

## Qué se archiva

| Se sube | No se sube |
|---|---|
| El final (`06_final`) y la miniatura | Renders intermedios (`05_renders`, `out`, `renders`) |
| Guion, audio, proyecto editable, código | `node_modules`, venvs de Python, cachés, proxies, temporales |
| | Crudos copiados de `04 Crudos de cámara`: quedan referenciados, no duplicados |
| Assets livianos (menos de 500 MB cada uno) | Assets pesados, salvo que digas que sí |

Cada archivo se verifica con SHA-256. Archivar **no borra nada**: liberar es otro paso, con confirmación, y por defecto espera 6 horas para dar tiempo a que Drive termine de subir. Si después de archivar se agregó o cambió algo, no borra: muestra qué es y pide volver a archivar.

## Dónde queda cada cosa en Drive

- Al archivar, al ver lo que está en curso y al crear un proyecto, la skill recuerda qué copias locales faltan borrar. Nunca borra sin un sí.
- Videos archivados: `02 ABRAZO\Videos`, `02 ABRAZO\NNHC Podcast\Videos`, `01 Archivo Gerardo\Videos`, `08 Letra chica\Videos`, `09 Frecuencia 2\Videos` (por año).
- Catálogo de todos los videos: `00 Media Team\Catalogo` (y `Catalogo.csv` para Sheets).

## Para quien solo entrega material

- Footage de cámara: como siempre, en `04 Crudos de cámara\<aaaa-mm>\`.
- Otro material para un video: en `00 Media Team\Entrada\<CANAL>\`.
- Videos listos para publicar: en `00 Media Team\Para subir\`.
