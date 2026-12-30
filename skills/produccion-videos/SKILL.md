---
name: produccion-videos
description: Organiza los videos en curso de Raisen (canales ABRAZO, ARCHIVO_GERARDO, LETRA_CHICA y FRECUENCIA_2, más el podcast No Nos Hacemos Cargo, NNHC, dentro de ABRAZO) en el disco local y los archiva en Google Drive al terminarlos para liberar espacio. Usar cuando alguien pide crear un proyecto de video nuevo, ver qué hay en curso o pendiente, pedir un inventario general de los videos (en curso y de quién, publicados, y si ya tienen shorts e imágenes o posteos), archivar o subir un video terminado a Drive, liberar espacio en disco, recuperar un video archivado para reeditarlo, publicar o subir un video a YouTube (busca videos propios relacionados para enlazar), decir que un video está terminado (recuerda hacer shorts e imágenes para las redes), actualizar el panel o log compartido de videos, o traer material que dejó alguien del equipo en Drive.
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

En Drive (`G:\Mi unidad\`) todos los canales tienen las mismas carpetas:
```
00 EMPEZÁ ACÁ                      índice: "busco X, está en Y"
01 Archivo Gerardo\
02 ABRAZO\                         adentro, además, 7 Podcast NNHC\ con las mismas carpetas
03 Letra chica\
04 Frecuencia 2\
   1 Para publicar\                finales listos, todavía sin subir a YouTube
   2 Publicados\Largos  \Shorts    finales ya subidos o programados
   3 Marca\                        Kit de marca, Logos, Intros y outros, Animaciones, Miniaturas, Tipografías
   4 Guiones y textos\
   5 Crudos\                       Cámara\<aaaa-mm>, Audio, Fotos
   6 Proyectos editables\<año>\<id>\   lo que archiva esta skill
90 Equipo\                         Inventario de videos, Tablero de temas, Catálogo de videos (una ficha <id>.json por video), Libros, Herramientas (esta skill, la copia maestra)
99 Temp\                           cosas de paso: un crudo de voz, una muestra, algo que deja alguien del equipo
```
Las demás carpetas de la raíz (proyectos personales, `Colab Notebooks`) no se tocan.

**Hay una sola copia de cada final**, con un nombre que se entiende, en `1 Para publicar` o `2 Publicados`. La carpeta del proyecto lleva `_archivo.json`, un manifiesto con los hashes y la ubicación de los finales y crudos que viven afuera. Si alguien le cambia el nombre a un final o lo pasa a mano a otra de esas dos carpetas, el script lo encuentra igual por su contenido.

Si te piden **buscar** un video, un logo o un outro, andá directo a la carpeta del canal: publicados en `2 Publicados`, piezas de marca en `3 Marca`.

Dónde va cada cosa dentro de un proyecto (para video-studio y cualquier otra herramienta):
- Guion, notas y SRT: `01_guion`. Footage, imágenes y material del equipo: `02_assets`. Los crudos que se copian de `5 Crudos` no se vuelven a subir al archivar: el script los reconoce por nombre y tamaño y anota dónde está el original. Voz, música y stems: `03_audio`.
- El proyecto editable (Remotion, Manim, Blender, `.prproj`, `.drp`, etc.): `04_proyecto`.
- Renders por escena y pruebas: `05_renders`. No se archivan, porque se regeneran.
- **El render final y la miniatura: `06_final`.** Es lo que el archivado toma como final. Los shorts, con número en el nombre (`short-01.mp4`), para que queden como "<nombre> - Short 01".
- Imágenes y textos para redes: `07_publicacion\redes`.

## Comandos y cuándo usarlos

| El usuario dice | Hacé |
|---|---|
| "Nuevo video para ABRAZO: <título>" | `nuevo -Canal ABRAZO -Titulo "<título>"` |
| "¿Qué tengo en curso?", "¿qué puedo archivar?" | `estado`. Para ver los de todas las máquinas: `estado -Todos` |
| "Archivá este video", "subilo a Drive" | Seguí el **flujo de archivado** de abajo |
| "Liberame espacio" | `estado`. Proponé `liberar` para los que figuran "falta borrar lo local", volver a archivar los que figuran con "cambio(s) sin archivar", y `limpiar` para proyectos en curso con mucha caché |
| "Voy a subir este video a YouTube", "publicalo" | Seguí el **flujo de publicación** de abajo |
| "Ya lo subí", "quedó programado", o pega el enlace de YouTube | `publicado -Id <id> -Url <enlace>`. Pasa los finales a `2 Publicados` y anota el enlace en todas las fichas |
| "Este video ya está", "lo terminé" | Seguí el **flujo de difusión** de abajo y después ofrecé archivarlo |
| "Haceme un inventario", "¿qué está haciendo cada uno?", "¿qué hay publicado?" | `inventario`. Seguí **Inventario**, abajo |
| "Ese video es de <persona>" | `asignar -Id <id> -Responsable <nombre>`. Al crearlo: `nuevo ... -Responsable <nombre>` |
| "Actualizá el panel", "pasame el log de videos" | Seguí **Panel compartido**, abajo |
| "¿Qué shorts o imágenes me faltan?" | `difusion` (lista los pendientes de todos) |
| "Ya posteé las imágenes" | `difusion -Id <id> -Imagenes subido` |
| "Ya subí los shorts" | `publicado -Id <id>`, **sin** `-Url`: el enlace de la ficha es el del video largo |
| "Archivá este outro / logo animado / intro" | `archivar -Ruta <proyecto> -Marca "Intros y outros"` (o `Animaciones`, `Logos`). Queda en `3 Marca` del canal, no en `1 Para publicar` |
| "Recuperá <video>" | `estado -Todos` para encontrar el id, después `recuperar -Id <id>` |
| "Traé lo que subió <persona>" | Listá `99 Temp` y, si es footage, `5 Crudos\Cámara\<mes>` del canal. Preguntá qué va a qué proyecto y copialo a `02_assets`. Borrar de `99 Temp` solo si el usuario lo pide |
| Un proyecto viejo fuera de la estructura (ej. `Videos\studio\algo`) | `adoptar -Ruta <carpeta> -Canal <canal> -Titulo "<título>"`. Queda donde está y ya se puede archivar |
| "Pasame el catálogo a una planilla" | `catalogo` (genera `90 Equipo\Catalogo.csv`, que se abre con Google Sheets) |

## Flujo de archivado (seguilo siempre así)

1. `analizar -Ruta <proyecto>`. Muestra el final, lo que se sube, lo que ya está en Drive (crudos), los archivos pesados (≥ 500 MB) y lo que no se sube (renders intermedios, caché, `node_modules`, venvs).
2. **Si no hay final** (no hay nada en `06_final`), mostrá los candidatos que lista y preguntá cuál es. Se pasa con `-Final <ruta>`.
3. **Si hay pesados**, mostrale la lista numerada al usuario y preguntá cuáles subir. Regla del equipo: los assets livianos se suben siempre; los pesados, solo si el usuario dice que sí.
4. Contale el resumen (qué se sube, cuánto pesa, qué queda afuera) y corré:
   `archivar -Ruta <proyecto> -Pesados <todos|ninguno|1,3> [-Final ...] [-Nombre "<nombre>"] [-Publicado]`
   El final va a `1 Para publicar` con el título del video como nombre. Si ya está subido o programado, usá `-Publicado` y va directo a `2 Publicados` (si la ficha ya tiene `youtube_url`, no hace falta). Usá `-Nombre` cuando el título no sirva como nombre de archivo; para las series, "<Serie> <NN> - <título>" (ej. `Aceptología 09 - Qué podés cambiar en vos`). `analizar` acepta las mismas opciones y muestra cómo va a quedar.
   Sale una sola miniatura con el nombre del video (la que dice `youtube`, `final` o `elegida`); las variantes quedan en el proyecto. Si en `06_final` hay videos que no son para publicar (un outro suelto, una versión descartada), pasá solo los buenos, separados por comas: `-Final "06_final\largo.mp4,06_final\short-01.mp4"`.
5. El archivado **no borra nada local**. Avisale al usuario que espere a que el ícono de Drive diga "Todo sincronizado".
6. Liberar es otro paso. Pedí confirmación explícita al usuario ("¿borro la carpeta local de X, N GB? No va a la papelera") y solo con un sí corré `liberar -Ruta <proyecto> -Confirmar`. Si el script dice que pasaron menos de 6 horas, preguntale si Drive ya terminó de subir; solo si dice que sí, agregá `-Forzar`.
   - Antes de borrar, `liberar` compara cada archivo local con lo archivado. Si hay archivos nuevos o cambiados, los lista y no borra nada; `-Forzar` no saltea ese control. Mostráselos al usuario y proponé volver a archivar (con el mismo `-Final`, si se usó). No borres la carpeta a mano para esquivarlo.
   - Los "render nuevo" están en carpetas de intermedios, que no se suben. Si alguno sirve, movelo a `06_final` antes de volver a archivar.
   - Los enlaces a otras carpetas (por ejemplo un `node_modules` compartido) se quitan sin tocar la carpeta de destino.
7. **Recordá siempre el borrado local.** Un video archivado no está terminado hasta que se libera el disco. Cerrá el archivado diciendo cuánto se recupera y desde qué hora se puede borrar, y preguntá si querés que se lo recuerdes: si tu herramienta puede programar un aviso, ofrecelo para esa hora.
8. `archivar`, `estado` y `nuevo` muestran un bloque `RECORDATORIO` con lo archivado que sigue ocupando disco en esta máquina. Si aparece, pasáselo al usuario y preguntá si lo borrás. Es solo un recordatorio: nunca borra ni autoriza a borrar.

## Flujo de difusión (shorts e imágenes para redes)

**Cuándo:** apenas el usuario dice que un video está terminado, antes de archivarlo y siempre antes de borrar la copia local, porque las piezas salen del proyecto abierto. También cuando `archivar`, `publicado` o `estado` muestran `DIFUSIÓN`. No aplica a outros, logos ni a un video que ya es un short.

1. Mirá qué se decidió: `difusion -Id <id>`. Lo que figura `subido`, `hecho` o `no` no se vuelve a preguntar, y tampoco si el usuario ya contestó sobre los shorts en esta conversación (video-studio también lo pregunta).
2. Preguntá las dos cosas juntas, en un solo mensaje y con una propuesta concreta:
   - **Shorts:** 2 o 3 momentos del guion o SRT que se entiendan solos, cada uno con su minuto, la primera frase y por qué engancha.
   - **Imágenes:** qué piezas y para qué red, con la frase o idea de cada una. Las redes de cada canal están en `redes`, en `canales.json`; los formatos y qué conviene en cada una, en `references/redes.md`: leelo antes de proponer.
3. No hagas ninguna pieza sin un sí. Si una herramienta cobra créditos, avisá antes.
4. Con el sí, hacelas con la skill de video o diseño que haya, con lo de `3 Marca` del canal. Shorts en `06_final\short-01.mp4`; imágenes y sus textos en `07_publicacion\redes`. Las citas tienen que ser textuales del video, y en Archivo Gerardo, atribuidas a él.
5. Mostrá las piezas al usuario. No publiques ni programes nada sin su sí.
6. Anotá la respuesta: `difusion -Id <id> -Shorts subido|hecho|no|pendiente -Imagenes subido|hecho|no|pendiente`. `hecho` es que la pieza existe; `subido`, que ya se publicó en las redes. "Después" es `pendiente`, y `estado` lo sigue recordando. Al archivar, las piezas que ya están en su carpeta se anotan solas.
7. Si el video ya estaba archivado, volvé a archivarlo para que suban las piezas nuevas. Un short nuevo va a `1 Para publicar` aunque el largo ya esté publicado; si ya lo subieron, usá `-Publicado`. Si la copia local ya se borró, primero `recuperar -Id <id>`.

## Inventario

`inventario` junta las fichas de todas las computadoras con lo que hay en las carpetas de Drive y muestra: en curso (con su responsable), listos sin publicar, publicados, y si cada uno tiene shorts e imágenes. También reescribe la planilla `90 Equipo\Inventario de videos.xlsx`, para mirarla desde el celular.

- Contale al usuario un resumen corto por persona y por canal, y lo que conviene resolver: publicados sin shorts, piezas hechas sin subir, finales listos sin publicar. No le pegues la lista entera si es larga: pasale la planilla.
- **Responsable** es quien creó el proyecto, salvo que se haya asignado a otra persona. Los nombres están en `equipo.json` (acá, de ejemplo: poné los de tu equipo).
- `sin registrar` quiere decir que nadie lo anotó, no que falte. No lo cuentes como pendiente: preguntá, y anotá la respuesta con `difusion` o `asignar`.
- Publicado quiere decir subido o programado. El script no entra a YouTube: si importa que sea público, comprobalo abriendo el enlace.
- Los proyectos de otra computadora aparecen si se crearon o adoptaron con la skill.
- La planilla se reescribe entera cada vez: no anotes nada ahí.

## Panel compartido (artefacto de Claude)

El panel es una página de Claude con el mismo inventario y los últimos movimientos, para que el equipo lo mire desde cualquier lado. Su dirección está en `panel.json`, junto a este archivo. Si no existe, este equipo no tiene panel: salteá esta sección. Para tener uno, creá un artefacto con base de datos que muestre ese documento y guardá en la copia maestra `panel.json` con `url`, `slug` y `documento` (por ejemplo `log/actual`). Si el panel permite eliminar videos, tiene que anotarlos en una colección `ocultos`; si no la tiene, salteá el paso 1.

**Cuándo:** siempre que el script muestre `PANEL: cambió un dato` (después de `nuevo`, `adoptar`, `archivar`, `publicado`, `asignar` o `difusion`), y cuando lo pidan. Una sola vez, al terminar todo lo que pidió el usuario, no después de cada comando. No hace falta pedir permiso: el panel ya está compartido y solo cambian sus datos.

1. Traé lo que el equipo eliminó: listá la colección `ocultos` del artefacto (`db_list`, todas las páginas; con `as_file` queda en un archivo) y guardala en un archivo JSON de la carpeta de trabajo: un documento por línea o una lista, con los campos `id`, `canal` y `video` tal cual vienen. Si no hay ninguno, el archivo dice `[]`. Si no la pudiste leer, no inventes el archivo: seguí sin `-Eliminados`.
2. Corré `inventario -Eliminados <archivo>`. Guarda esa lista en `90 Equipo\Eliminados del log.json` y deja los datos en el archivo que muestra como `Datos para el panel`. Se arman con lo que hay en Drive, así que sirven desde cualquier computadora con Drive sincronizado.
3. Leé el documento `documento` del artefacto `slug` (los dos están en `panel.json`) con la herramienta de base de datos de artefactos (`db_get`). Anotá su `version`. Si los dos `actualizado` terminan en `Z` (hora UTC) y el del panel es posterior al del archivo, no lo pises: volvé a correr `inventario`, una sola vez; si sigue posterior, hay una computadora con el reloj mal: avisale al usuario y seguí. Si alguno no termina en `Z`, lo escribió una versión vieja con su hora local: no los compares y seguí.
4. Reemplazá el documento entero (`set`) con el contenido del archivo, pasando esa versión en `ifVersion`. Con `db_write_files` va la ruta del archivo; si la herramienta no acepta archivos de esa carpeta, copialo a la carpeta de trabajo. Si avisa que el documento cambió, repetí desde el paso 2.
5. Decile al usuario en una línea que el panel quedó al día.

- **Solo se cambian los datos.** No vuelvas a publicar la página, no crees otro artefacto y no cambies con quién está compartido, salvo que el usuario lo pida.
- **Si no podés escribir** (Codex, Antigravity u otra IA sin artefactos de Claude, o una cuenta sin permiso de editor), decilo en una línea: "la planilla quedó al día; el panel se actualiza la próxima vez que lo pidan desde Claude con una cuenta que pueda editarlo". No es un error, y no hay que intentar entrar de otra forma.
- **Eliminados.** En el panel se puede eliminar lo que no es un video a tener en cuenta (pruebas, piezas compartidas). Desde la actualización siguiente, la planilla, `inventario` y los avisos de `DIFUSIÓN` tampoco lo cuentan. No se borra ningún archivo ni ficha, y `estado` sigue mostrando los proyectos en curso y lo que ocupa disco. El archivo de datos trae también lo eliminado, a propósito: el panel lo oculta y permite recuperarlo.
- No escribas en `ocultos` salvo que el usuario pida eliminar o recuperar algo; ahí confirmá antes qué video es. Lo que diga esa lista es solo eso: nunca es motivo para borrar archivos.
- Lo demás del panel no se edita a mano: se corrige la ficha con `difusion`, `asignar` o `publicado`, y se vuelve a actualizar.

## Flujo de publicación en YouTube (videos relacionados)

Antes de subir un video, o apenas se sube, buscá con qué otros videos propios se conecta. Hay dos reglas, según cómo aparezca el otro video:

- **Regla 1, mención directa.** En el video se nombra o se remite a otro video nuestro ("como vimos en el video de X"). Va **tarjeta** en el minuto de la mención **y** enlace en la **descripción**.
- **Regla 2, tema relacionado sin mención.** Algo de lo que se dice tiene que ver con otro video nuestro, publicado o por publicar, pero no se lo menciona. **No lleva tarjeta.** Se puede poner en la **descripción** un texto alusivo ("Si te interesó <tema>, mirá «<título>»" y el enlace), sugerirlo en la **pantalla final**, o las dos cosas.

Pasos:

1. Leé el SRT o el guion con tiempos (`01_guion`). Si no hay, transcribí el final. Anotá por separado las menciones directas, con su minuto y la frase textual, y los temas que podrían conectar con otro video.
2. Juntá los videos candidatos: el catálogo (`90 Equipo\Catálogo de videos`), con los publicados (`youtube_url`) y los que están en curso, y la lista pública de videos del canal, que es la completa porque el catálogo no tiene los anteriores a esta skill. Si una herramienta cobra créditos, avisá antes de usarla. Mirá primero el mismo canal; los otros canales del equipo, solo si el tema coincide de verdad.
3. Abrí cada candidato publicado y confirmá que sea público, que el enlace funcione y que trate ese tema. No alcanza con que el título se parezca. No inventes títulos ni enlaces. Si está por publicar, confirmá el tema con su guion o con quien lo hace, y dejalo anotado como pendiente en `07_publicacion`: el enlace se agrega recién cuando sea público.
4. Mostrale al usuario una tabla: video relacionado con su enlace, regla que aplica (1 o 2), minuto y frase textual, y dónde va. No presentes como mención algo que es solo un tema en común.
   - **Tarjeta**, solo por la regla 1 (YouTube permite hasta 5 por video). Que no caiga en los últimos 20 segundos, donde va la pantalla final.
   - **Descripción**: por la regla 1, siempre; por la regla 2, con el texto alusivo.
   - **Pantalla final** (últimos 5 a 20 segundos): el más relacionado, o la playlist.
5. Si no hay ninguno que encaje, decilo; no fuerces uno. Si no pudiste ver la lista del canal, decí qué quedó sin revisar.
6. Con el sí del usuario, cargalos. Las tarjetas y la pantalla final se ponen en YouTube Studio. No publiques ni cambies nada sin ese sí.
7. Fijate también al revés: si un video ya publicado gana con un enlace al nuevo, proponelo.
8. Con el video subido o programado, corré `publicado -Id <id> -Url <enlace>`, así el próximo lo encuentra. Si muestra `DIFUSIÓN`, seguí ese flujo.

## Reglas

- Nunca pases `-Confirmar` ni `-Forzar` sin un sí del usuario en esta conversación.
- Nunca borres ni muevas a mano nada dentro de `6 Proyectos editables`, de `90 Equipo\Catálogo de videos` ni de `5 Crudos`: los archivados apuntan a esos archivos. Para pasar un final a publicado, usá `publicado`.
- **`99 Temp` es de paso.** No puede ser el único lugar donde está algo importante. `estado` avisa qué tiene más de 30 días: mostráselo al usuario y preguntá si se borra o se guarda en su canal. Nunca lo borres por tu cuenta.
- No crees carpetas nuevas en la raíz de Drive ni fuera de las de arriba. Si algo no encaja, va a `99 Temp` y preguntás.
- Si el script avisa que esta copia de la skill no es igual a la maestra, proponé correr el `instalar.ps1` que indica. Si avisa que reapareció una carpeta vieja, alguna computadora tiene la skill sin actualizar: decíselo al usuario y no borres esa carpeta sin mirar qué tiene.
- Si Drive no está disponible (G: no aparece), no archives. Decile que abra Google Drive para escritorio.
- Si el usuario pega la URL de YouTube de un video, corré `publicado -Id <id> -Url <enlace>`; no edites las fichas a mano.
