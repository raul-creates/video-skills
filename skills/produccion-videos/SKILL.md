---
name: produccion-videos
description: Organiza los videos en curso de Raisen (canales ABRAZO, ARCHIVO_GERARDO, LETRA_CHICA y FRECUENCIA_2, más el podcast No Nos Hacemos Cargo, NNHC, dentro de ABRAZO) en el disco local y los archiva en Google Drive al terminarlos para liberar espacio. Usar cuando alguien pide crear un proyecto de video nuevo, ver qué hay en curso o pendiente, archivar o subir un video terminado a Drive, liberar espacio en disco, recuperar un video archivado para reeditarlo, publicar o subir un video a YouTube (busca videos propios relacionados para enlazar), o traer material que dejó alguien del equipo en Drive.
---

# Producción de videos: carpetas locales + archivo en Drive

Es para un equipo chico, con varias computadoras y **una sola cuenta de Google compartida**. Cada uno edita en su disco local; Drive para escritorio (modo **Transmitir**) monta Drive como unidad `G:` y guarda ahí el archivo definitivo, que no ocupa espacio en los discos.

Toda la lógica está en `scripts/produccion.ps1`, en esta misma carpeta. **Usá siempre el script; nunca muevas, copies ni borres carpetas de proyectos a mano.** El script verifica cada copia con SHA-256 antes de dar algo por archivado.

## Cómo correr el script

En Windows, desde cualquier shell:

```
powershell -NoProfile -ExecutionPolicy Bypass -File "<carpeta de esta skill>/scripts/produccion.ps1" <comando> [opciones]
```

Sale con código 0 si salió bien, 1 si hubo un error y 2 si falta una decisión del usuario. Leé siempre lo que imprime y contáselo al usuario en pocas palabras.

## Primera vez en una máquina

Si el script dice "Esta máquina no está configurada", preguntale al usuario dos cosas: en qué carpeta quiere los proyectos en curso (por ejemplo `C:\Produccion`) y sus iniciales. Después corré:

```
produccion.ps1 configurar -LocalRoot "C:\Produccion" -Autor RA
```

El script busca solo `G:\Mi unidad` (o `My Drive`) y crea solo las carpetas que faltan; no toca las que ya existen. Si no encuentra Drive, el usuario tiene que instalar Google Drive para escritorio, entrar con la cuenta compartida del equipo y elegir "Transmitir archivos".

## Estructura

Local, en cada máquina:
```
<LocalRoot>\<CANAL>\<COD>-<aaaammdd>-<slug>\
  01_guion  02_assets  03_audio  04_proyecto  05_renders  06_final  07_publicacion
  video.json        ficha del video (estado, autor, máquina, URL de YouTube...)
```
Canales y códigos:
- **ABRAZO (ABR):** el canal nuevo, con todo el contenido propio.
- **NNHC (NNHC):** "No Nos Hacemos Cargo - Podcast". Ya no es un canal: es un programa (playlist) dentro de ABRAZO.
- **ARCHIVO_GERARDO (AG):** el canal de YouTube que se llamaba No Nos Hacemos Cargo, con el nombre nuevo. Ahí va solo lo relacionado con Gerardo Schmedling.
- **LETRA_CHICA (LC):** "Letra chica", nombre tentativo.
- **FRECUENCIA_2 (F2):** canal en planes.

Si alguien pide un video "para NNHC", aclará si es del podcast (NNHC) o para el canal que ahora es Archivo Gerardo. Un explainer o ensayo propio va en ABRAZO.

Los canales y su carpeta en Drive están en `canales.json`; las demás rutas de Drive, en `estructura.json`.

En Drive (`G:\Mi unidad\`) se usa la estructura numerada del equipo:
```
00 Media Team\Briefs ...           briefs (ya existían)
00 Media Team\Entrada\<CANAL>\     material que deja cualquiera para un video
00 Media Team\Para subir\          finales listos para publicar
00 Media Team\Catalogo\<id>.json   una ficha por video (el catálogo de todos)
01 Archivo Gerardo\Videos\<año>\<id>\        archivados de ARCHIVO_GERARDO
02 ABRAZO\Videos\<año>\<id>\                 archivados de ABRAZO
02 ABRAZO\NNHC Podcast\Videos\<año>\<id>\   archivados de NNHC
08 Letra chica\Videos\<año>\<id>\           archivados de LETRA_CHICA
09 Frecuencia 2\Videos\<año>\<id>\          archivados de FRECUENCIA_2
03 Branding\  05 Biblioteca\       recursos compartidos
04 Crudos de cámara\<aaaa-mm>\     footage de cámara; se usa desde acá
06 Herramientas\produccion-videos\ esta skill, la copia maestra
99 Para revisar\                   lo que todavía no tiene lugar
```
Cada video archivado lleva `_archivo.json`, un manifiesto con los hashes. El resto de las carpetas que ya estaban (Guiones, Miniaturas, Shorts, etc.) no se tocan.

Dónde va cada cosa dentro de un proyecto (para video-studio y cualquier otra herramienta):
- Guion, notas y SRT: `01_guion`. Footage, imágenes y material del equipo: `02_assets`. Los crudos que se copian de `04 Crudos de cámara` no se vuelven a subir al archivar: el script los reconoce por nombre y tamaño y anota dónde está el original. Voz, música y stems: `03_audio`.
- El proyecto editable (Remotion, Manim, Blender, `.prproj`, `.drp`, etc.): `04_proyecto`.
- Renders por escena y pruebas: `05_renders`. No se archivan, porque se regeneran.
- **El render final y la miniatura: `06_final`.** Es lo que el archivado toma como final.

## Comandos y cuándo usarlos

| El usuario dice | Hacé |
|---|---|
| "Nuevo video para ABRAZO: <título>" | `nuevo -Canal ABRAZO -Titulo "<título>"` |
| "¿Qué tengo en curso?", "¿qué puedo archivar?" | `estado`. Para ver los de todas las máquinas: `estado -Todos` |
| "Archivá este video", "subilo a Drive" | Seguí el **flujo de archivado** de abajo |
| "Liberame espacio" | `estado`. Proponé `liberar` para los que figuran "falta borrar lo local", volver a archivar los que figuran con "cambio(s) sin archivar", y `limpiar` para proyectos en curso con mucha caché |
| "Voy a subir este video a YouTube", "publicalo" | Seguí el **flujo de publicación** de abajo |
| "Recuperá <video>" | `estado -Todos` para encontrar el id, después `recuperar -Id <id>` |
| "Traé lo que subió <persona>" | Listá `G:\Mi unidad\00 Media Team\Entrada\<CANAL>\` (y, si es footage, `04 Crudos de cámara\<mes>`), preguntá qué va a qué proyecto y copialo a `02_assets` del proyecto. Borrar de `Entrada` solo si el usuario lo pide |
| Un proyecto viejo fuera de la estructura (ej. `Videos\studio\algo`) | `adoptar -Ruta <carpeta> -Canal <canal> -Titulo "<título>"`. Queda donde está y ya se puede archivar |
| "Pasame el catálogo a una planilla" | `catalogo` (genera `00 Media Team\Catalogo.csv`, que se abre con Google Sheets) |

## Flujo de archivado (seguilo siempre así)

1. `analizar -Ruta <proyecto>`. Muestra el final, lo que se sube, lo que ya está en Drive (crudos), los archivos pesados (≥ 500 MB) y lo que no se sube (renders intermedios, caché, `node_modules`, venvs).
2. **Si no hay final** (no hay nada en `06_final`), mostrá los candidatos que lista y preguntá cuál es. Se pasa con `-Final <ruta>`.
3. **Si hay pesados**, mostrale la lista numerada al usuario y preguntá cuáles subir. Regla del equipo: los assets livianos se suben siempre; los pesados, solo si el usuario dice que sí.
4. Contale el resumen (qué se sube, cuánto pesa, qué queda afuera) y corré:
   `archivar -Ruta <proyecto> -Pesados <todos|ninguno|1,3> [-Final ...] [-ParaSubir]`
   Usá `-ParaSubir` si el video todavía no está publicado; deja una copia del final en `00 Media Team\Para subir`.
5. El archivado **no borra nada local**. Avisale al usuario que espere a que el ícono de Drive diga "Todo sincronizado".
6. Liberar es otro paso. Pedí confirmación explícita al usuario ("¿borro la carpeta local de X, N GB? No va a la papelera") y solo con un sí corré `liberar -Ruta <proyecto> -Confirmar`. Si el script dice que pasaron menos de 6 horas, preguntale si Drive ya terminó de subir; solo si dice que sí, agregá `-Forzar`.
   - Antes de borrar, `liberar` compara cada archivo local con lo archivado. Si hay archivos nuevos o cambiados, los lista y no borra nada; `-Forzar` no saltea ese control. Mostráselos al usuario y proponé volver a archivar (con el mismo `-Final`, si se usó). No borres la carpeta a mano para esquivarlo.
   - Los "render nuevo" están en carpetas de intermedios, que no se suben. Si alguno sirve, movelo a `06_final` antes de volver a archivar.
   - Los enlaces a otras carpetas (por ejemplo un `node_modules` compartido) se quitan sin tocar la carpeta de destino.
7. **Recordá siempre el borrado local.** Un video archivado no está terminado hasta que se libera el disco. Cerrá el archivado diciendo cuánto se recupera y desde qué hora se puede borrar, y preguntá si querés que se lo recuerdes: si tu herramienta puede programar un aviso, ofrecelo para esa hora.
8. `archivar`, `estado` y `nuevo` muestran un bloque `RECORDATORIO` con lo archivado que sigue ocupando disco en esta máquina. Si aparece, pasáselo al usuario y preguntá si lo borrás. Es solo un recordatorio: nunca borra ni autoriza a borrar.

## Flujo de publicación en YouTube (videos relacionados)

Antes de subir un video, o apenas se sube, buscá con qué otros videos propios se conecta. Hay dos reglas, según cómo aparezca el otro video:

- **Regla 1, mención directa.** En el video se nombra o se remite a otro video nuestro ("como vimos en el video de X"). Va **tarjeta** en el minuto de la mención **y** enlace en la **descripción**.
- **Regla 2, tema relacionado sin mención.** Algo de lo que se dice tiene que ver con otro video nuestro, publicado o por publicar, pero no se lo menciona. **No lleva tarjeta.** Se puede poner en la **descripción** un texto alusivo ("Si te interesó <tema>, mirá «<título>»" y el enlace), sugerirlo en la **pantalla final**, o las dos cosas.

Pasos:

1. Leé el SRT o el guion con tiempos (`01_guion`). Si no hay, transcribí el final. Anotá por separado las menciones directas, con su minuto y la frase textual, y los temas que podrían conectar con otro video.
2. Juntá los videos candidatos: el catálogo (`00 Media Team\Catalogo`), con los publicados (`youtube_url`) y los que están en curso, y la lista pública de videos del canal, que es la completa porque el catálogo no tiene los anteriores a esta skill. Si una herramienta cobra créditos, avisá antes de usarla. Mirá primero el mismo canal; los otros canales del equipo, solo si el tema coincide de verdad.
3. Abrí cada candidato publicado y confirmá que sea público, que el enlace funcione y que trate ese tema. No alcanza con que el título se parezca. No inventes títulos ni enlaces. Si está por publicar, confirmá el tema con su guion o con quien lo hace, y dejalo anotado como pendiente en `07_publicacion`: el enlace se agrega recién cuando sea público.
4. Mostrale al usuario una tabla: video relacionado con su enlace, regla que aplica (1 o 2), minuto y frase textual, y dónde va. No presentes como mención algo que es solo un tema en común.
   - **Tarjeta**, solo por la regla 1 (YouTube permite hasta 5 por video). Que no caiga en los últimos 20 segundos, donde va la pantalla final.
   - **Descripción**: por la regla 1, siempre; por la regla 2, con el texto alusivo.
   - **Pantalla final** (últimos 5 a 20 segundos): el más relacionado, o la playlist.
5. Si no hay ninguno que encaje, decilo; no fuerces uno. Si no pudiste ver la lista del canal, decí qué quedó sin revisar.
6. Con el sí del usuario, cargalos. Las tarjetas y la pantalla final se ponen en YouTube Studio. No publiques ni cambies nada sin ese sí.
7. Fijate también al revés: si un video ya publicado gana con un enlace al nuevo, proponelo.
8. Guardá la URL del video nuevo como dice la última regla de abajo, así el próximo lo encuentra.

## Reglas

- Nunca pases `-Confirmar` ni `-Forzar` sin un sí del usuario en esta conversación.
- Nunca borres ni muevas nada dentro de las carpetas `Videos` de Drive, de `00 Media Team\Catalogo` ni de `04 Crudos de cámara`: los archivados apuntan a esos crudos.
- Si Drive no está disponible (G: no aparece), no archives. Decile que abra Google Drive para escritorio.
- Si el usuario pega la URL de YouTube de un video, agregala en el `youtube_url` de su `video.json` (local y en su carpeta `Videos\...` de Drive) y en `00 Media Team\Catalogo\<id>.json`.
