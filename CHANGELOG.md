# Cambios

## 2027-01-01

- video-studio y video-studio-cloud: ThreeBlood (MIT) anotado como revisado, sin ejecutar; se vuelve a mirar con Bloodshot.
- video-studio y video-studio-cloud: Ajian Motion (MIT) para movimiento humano procedural; su personaje es no comercial y no se usa.
- video-studio y video-studio-cloud: ffmpeg-skill (MIT) para cortes, subtítulos y Shorts desde una charla.

## 2026-12-30

- video-studio-cloud: tiempos de palabra desde el audio con tinyasr (GPL-3.0, compilado desde el código).
- video-studio: recordatorio de Shorts o Reels al terminar un video 16:9.

## 2026-12-30

- produccion-videos: las horas se guardan en UTC, para equipos con computadoras en zonas horarias distintas. Antes se guardaba la hora local sin zona, y una actualización del panel podía parecer más vieja de lo que era. Las fichas viejas se siguen leyendo. **Hay que volver a correr `instalar.ps1` en cada computadora.**

## 2026-12-29
- produccion-videos: lo que el equipo elimina en el panel tampoco cuenta en el inventario, la planilla ni los avisos de difusión (`inventario -Eliminados <json>`). No borra archivos ni fichas, y se puede recuperar. **Hay que volver a correr `instalar.ps1` en cada computadora.**
- produccion-videos: panel compartido. `inventario` deja también los datos para una página de Claude (`panel-datos.json`) y, si hay un `panel.json` en la copia maestra, el script avisa cuándo actualizarla. Los pasos están en `SKILL.md`, "Panel compartido". **Hay que volver a correr `instalar.ps1` en cada computadora.**
- produccion-videos: comando nuevo `inventario`: qué está en curso y quién es el responsable, qué está listo o publicado, y si ya tiene shorts e imágenes subidos. Genera la planilla `90 Equipo\Inventario de videos.xlsx`. `asignar` y `nuevo -Responsable` ponen el video a nombre de otra persona (nombres en `equipo.json`), y `difusion` distingue entre hecho y subido.
- produccion-videos: al terminar, archivar o publicar un video, recuerda hacer shorts **e imágenes para las redes** (Instagram, Facebook, TikTok, X, publicaciones de YouTube y Spotify donde corresponda), con los formatos en `references/redes.md`. Comando nuevo `difusion`: anota si se hicieron, si no van o si quedan pendientes, y `estado` sigue recordando lo pendiente. Las redes de cada canal están en `canales.json`. Arreglado: un short hecho después de publicar el largo ya no se guarda como publicado; va a `1 Para publicar`. **Hay que volver a correr `instalar.ps1` en cada computadora.**

## 2026-12-27
- video-studio y video-studio-cloud: antes de renderizar preguntan por intro, outro y CTAs (cantidad según duración).
- Control de que el outro admita las tarjetas de la pantalla final de YouTube sin superponerse.
- Después de cada video 16:9, recordatorio de hacer Shorts o Reels.
- Todo Short, Reel o TikTok abre con un primer cuadro que sirve de portada.
- produccion-videos: estructura nueva de Drive, igual para todos los canales (Para publicar, Publicados, Marca, Guiones y textos, Crudos, Proyectos editables). El final sale de la carpeta del proyecto con un nombre claro y hay una sola copia; si alguien lo mueve o le cambia el nombre, el script lo encuentra por su contenido. Comando nuevo `publicado` (lo pasa a Publicados y anota el enlace) y opciones `-Nombre`, `-Publicado` y `-Marca` al archivar. `estado` avisa si hay temporales de más de 30 días, si la skill instalada no es igual a la copia maestra y si reaparece una carpeta vieja. Arreglado: `-Final` con varios archivos, y el enlace de YouTube que se perdía al volver a archivar. **Hay que volver a correr `instalar.ps1` en cada computadora.**
- produccion-videos: `liberar` ya no borra una carpeta con archivos nuevos o cambiados después de archivar; los lista y pide volver a archivar. `estado` y el recordatorio también lo avisan. Los enlaces a otras carpetas se quitan sin tocar el destino y no se cuentan en el tamaño. El proyecto se marca como liberado recién cuando el borrado termina.
- produccion-videos: dos reglas para enlazar videos propios al publicar. Si el video menciona a otro, va tarjeta en ese minuto y enlace en la descripción. Si solo comparten tema, no lleva tarjeta: texto alusivo en la descripción y/o pantalla final, también para videos por publicar, cuyo enlace se agrega cuando sean públicos.
- Reglas de cámara, luz y sonido y chequeos de render largo, a partir de Motion Design Factory; Threejs-Awesome, three-geospatial, gl-transitions y RAFT anotados, sin probar (video-studio, video-studio-cloud y webgl-film).
- Chequeo de determinismo, gráficos sobre alguien a cámara, valores de corte de voz y pasada triple para audio en loop.
- Sección de repos revisados y en observación (Bloodshot, ashen-engineX, Overtone).
- produccion-videos: recuerda borrar la copia local de lo ya archivado (al archivar, en `estado` y al crear un proyecto), sin borrar nunca sin confirmación. Paso nuevo antes de subir a YouTube: buscar videos propios relacionados con lo que se dice en cada minuto, para tarjetas, pantalla final y descripción.

## 2026-12-25
- Skill nueva, produccion-videos: crea los proyectos de video con una estructura fija, muestra qué hay en curso, archiva los terminados en Google Drive verificando cada archivo con SHA-256 y libera el disco solo con confirmación. Es la que ya usaban video-studio y narrated-explainer. Se probó con PowerShell 5.1.

## 2026-12-24

- Formato de brief para encargar una pieza grande hecha en código, y método para cuando la arma un equipo de agentes (video-studio y video-studio-cloud).
- Color al exportar: convertir y etiquetar en BT.709 (video-studio, video-studio-cloud y webgl-film).
- Medir la costura de los loops y pulir de a un defecto, comparando a ciegas.

## 2026-12-22

- blender-forge: Bob (MIT) como alternativa a probar para modelado por código; text-to-cad (MIT) para piezas; PartCrafter y SHARP (este último solo investigación); y el método de equipo de agentes del Relay Station de NVIDIA.
- video-studio y video-studio-cloud: ai-film-production (MIT) como versión completa para películas generadas.
- video-studio: Video2X (AGPL) para subir resolución y fps; notas sobre After Effects y librerías de animación web.
- video-studio-cloud: seis alternativas gratis revisadas (sound-skill, motion-graphics, open-edits y otras), películas largas de C++ 3D Styles, y lo que se miró y no se usa (Prisma Engine, GPT-SoVITS sin español).
- Pasada de sonido para películas armadas con planos generados o animados (video-studio y video-studio-cloud).

## 2026-12-20
- video-studio y narrated-explainer: los proyectos nuevos van a `C:\Produccion\<CANAL>\<id>` con la estructura de la skill `produccion-videos` (guion, assets, audio, proyecto, renders, final), que los archiva en Drive al terminar. `Videos\studio` queda solo para las herramientas clonadas, `ENVIRONMENT.md` y `_styles`. El render final va en `06_final`.
- La copia de `gpt/` ahora también sirve para Antigravity y la app de Gemini: carpetas, MCP, pasos de instalación y link al repo en cada skill. Como Antigravity corta las skills largas, la nota inicial pide leer el archivo completo. Todavía no se probó en la laptop.
- Adobe Firefly (video-studio 4u): ruta de video generado con los créditos de Adobe, manejada desde el navegador. Guía de modelos con costos: Veo 3.1 Lite para borradores, Kling 3.0 para B-roll y Seedance 2.5 para el plano estrella. El conector de Adobe no genera video. Se revisaron menú y precios; todavía no se generó ningún clip.
- Adobe Stock gratis (video-studio 4u3): tomas filmadas reales de la colección gratuita, buscadas desde el chat, con las reglas de licencia. La búsqueda está probada; la descarga todavía no.
- After Effects (video-studio 4u2): solo a mano, para tracking y rotoscopía. Los MCP de la comunidad repiten lo que ya hacemos por código. Se revisa cuando salga el MCP oficial de Adobe.
- Cinetic Studio v3 (MIT): la skill nueva de Cinetic, con herramientas propias en Python, para tipografía animada, títulos, idents y loops. Se probó en la nube sin GPU: un loop de 4 s y un salto de tinta de 5 s, los dos en 1080p60 en menos de un minuto. Sale de la lista de descartados.
- Modelos de video abiertos (video-studio-cloud 3f22): tabla con la licencia de los pesos de Wan 2.2, LTX-2, HunyuanVideo 1.5 (no vale en la UE, el Reino Unido ni Corea del Sur), FramePack, Open-Sora, CogVideoX, AnimateDiff y SVD. Wan2GP para la laptop, con modelos desde 4 GB.
- Edición de material filmado: video-edit-skill (Apache) para reels a cámara en español y MakeMyClip (MIT) para sacar pausas y tomas repetidas. Concat (AGPL), un editor local con MCP para dejar una línea de tiempo que se pueda retocar a mano.
- Voz: Fish Speech Drama 3, gratis para uso comercial con facturación menor a 500 mil dólares al año. Los pesos S2-Pro quedan fuera.
- ink-cel-cartoon: bocas sincronizadas con Rhubarb Lip Sync (MIT, modo fonético para español). Herramientas de animación de dibujos en 3f23 (ToonCrafter en Colab, AnimatedDrawings).
- webgl-film: océano y bajo el agua (ideas de AnyWater, sin licencia), receta del loop de mar perfecto (zerolang), formato antología de cuatro planos por shader (ideas de Silverscreen) y Ultra Water (MIT) como océano listo para usar.
- blender-forge: Humanoit, anotado para más adelante. Las licencias de MetaHuman y SAFE-Hair lo limitan.
- Notas del método de Cinematic Video Master para escribir prompts de clips generados, y last30days para investigar temas.

## 2026-12-15
- C++ 3D Styles (MIT, crédito a Peter Gostev): 630 estilos de cine en 3D, cada uno con su video, su receta y su código C++, más 15 cortos. Renderiza sin GPU: el estilo #503 sacó 6 s a 1024x576 en 1 min 51 s acá en la nube. Está en video-studio-cloud 3f21 y en la tabla de rutas de la laptop.
- FormFrame (AGPL; lo usamos como programa local y lo que genera es nuestro), experimental: modelado, rig, captura de movimiento, efectos, motion graphics y render fotorrealista en RTX. Probado en la nube con su ejemplo de motion graphics y uno de efectos.
- Shader Skills y GLSL Studies (MIT): mil shaders animados con una librería probada, un empaquetador y un verificador, para tomas de apoyo y momentos simbólicos hechos en código: una flor, luz entre árboles, agua, materiales. Probado de punta a punta: tres shaders validados sin errores y renderizados a 1080p en una T4 de Colab.
- webgl-film suma, de First Song, ideas para hacer animales y cuerpos orgánicos sin modelos 3D (cortes transversales a lo largo de una columna) y para la luz bajo el agua. No tiene licencia, así que no se copió código.
- blender-forge: ruta charbaby (experimental), que arma un humano digital realista y con rig a partir de fotos de una persona que dio su consentimiento.

## 2026-12-13
- Colab por la API oficial (video-studio-cloud 3f18b y video-studio 4x): el entorno con GPU queda listo en segundos, el código se ejecuta y uno puede reengancharse si pasa de 10 minutos, y los archivos van y vienen por HTTP. Con esto se renderizó el outro de ABRAZO en una T4: 270 cuadros a 1080p en 23 s.
- Scarlet: en la laptop se maneja por su servidor MCP y en Colab corre su motor sin interfaz. Ahí se compiló, pasó su prueba completa y exportó un archivo real.
- Revisión de los 104 repos citados (3f20, con una receta para repetirla):
  - Forma pasó a GPL-3.0 y ahora se llama Sculta.
  - simcraft tiene licencia MIT.
  - CLIdeo ya no está en GitHub; para reels a cámara quedan video-editor-architect y Scarlet.
  - El repo de OpenFilm es privado, pero el paquete npm sigue publicado.
- HyperFrames 0.10.40 vuelto a probar: ya no necesita el arreglo de GSAP.
- webgl-film suma las skills de Meng To (MIT): oficio de cine y piezas de escena en three.js.
- Forma se llama ahora Sculta (comandos `sculta`, npm `sculta-3d`): los dos video-studio quedan alineados con blender-forge, que manda para modelar.
- webgl-film suma dos fuentes de ideas sin licencia, de las que no se copió código:
  - de Watershed, el método de producción: plan de tomas con tandas que se retoman, cortes sobre el pulso, piloto antes del master y verificación al entregar;
  - de Cloud Lab, cómo construir nubes volumétricas con la forma separada de la luz.

## 2026-12-08
- givemotion (MIT): motor de video en HTML pensado para agentes. Revisa la página antes de renderizar, ubica las escenas sobre las palabras de la narración, mezcla el audio en la página, saca capas transparentes y en las correcciones re-renderiza solo las partes que cambiaron. Probado en la nube: 1080p a unos 28 cuadros por segundo, unas diez veces más rápido que Remotion acá.
- Captura en la GPU de Colab, render completo probado: hay que fijar la resolución adaptativa y proteger cada pasada contra NaN, porque la GPU NVIDIA los produce y el modo por software los esconde. webgl-film suma la regla de probar en una GPU real antes de entregar.
- Recetario de edición de Naomi Metzger (video-studio y la versión nube): 11 efectos sobrios, uno por momento, para reels con alguien hablando a cámara. Tiene licencia propia: libre para editar videos propios, monetizados incluidos, pero sin redistribución. Por eso acá solo queda el enlace; cada uno lo instala desde el repo de ella.
- Cortos animados con Flow, empezando por el personaje (sección 4t de video-studio): primero una hoja del personaje con un detalle fijo, después el paquete con títulos, guion, tabla de tomas y un prompt por toma, más tres formatos de partida. Son ideas del kit de @linusscales, que no tiene licencia, así que no se copió nada de su texto.
- Google Colab desde la nube (video-studio-cloud 3f19): la línea de comandos de Colab maneja la GPU de la cuenta Somos Ryzen. Hay comandos, tiempos medidos y una receta para usar la GPU NVIDIA en Chrome.
- El 3D pesado se captura en una L4 de Colab: 0,10 s por cuadro contra 2,35 s por software, unas 23 veces más rápido. Un tráiler de 64 s se renderizó en unos 3 minutos. Hay que fijar la resolución y proteger los shaders contra NaN, que la GPU NVIDIA produce y el modo por software esconde.
- webgl-film: método de escenas cinematográficas desde una imagen de referencia (threejs-cinematic-scenes, MIT): valores de color, luz, cámara y desenfoque de movimiento ya calibrados, un catálogo de errores y un circuito de revisión con Nano Banana.

## 2026-12-07
- VHS Productions: 69 filtros analógicos para cualquier material (probado: 4 s de clip en 99 s).
- PySceneDetect para encontrar los cortes de un video; seguimiento de varias personas con YOLO y voces con Chatterbox como opciones en la laptop.
- Pasaje de CinemaOS a Video Studio, y notas para elegir herramientas en la laptop.

## 2026-12-06
- Las descripciones de video-studio y video-studio-cloud vuelven a decir cuál usar en la laptop y cuál en la nube.
- Video Studio Cloud y Video Studio local consultan la skill instalada `cinemaos-produccion` para elegir soporte visual por bloque. El router activo ejecuta el encargo según las capacidades comprobadas de la sesión.
- Los ZIP individuales de Video Studio y Video Studio Cloud usan descripciones compatibles con el límite de Claude.
- Google Colab con las GPUs del plan AI Plus (receta 4x): Wan 2.2 5B probado en una L4, unos 21 minutos por clip de 5 s a 720p, gratis; conviene usarlo para animar una imagen ya aprobada. Reglas del notebook para no perder trabajo por falta de memoria.
- Plan B para Flow (gflow-cli) y el método de collage de papel de gbro corrido sobre Flow.
- Revisados y descartados: Editkin, SeeCut, vibe-motion/skills, pyJianYingDraft.

## 2026-12-05
- music-fit (tools/music-fit): acomoda una canción con stems (Flow Music, Suno o propia) a los cortes del video, con la música medida 20 dB bajo la voz; probado y aprobado de oído.
- ReelCue: música original compuesta para el corte desde samples y síntesis, en el estilo de un video de referencia.
- Google Flow Music (flow-mcp) en la laptop: canciones y fondos con el plan AI Plus, para borradores y música temporal.

## 2026-12-04
- Flow: precios en vivo con `flow_models`, diagnóstico con `flow_doctor`, qué hacer según `charged` y `next_action`, modelos que se retiran el 7 de diciembre.
- Nube: el tamaño de la máquina se mide al empezar cada sesión en vez de asumir 2 CPUs y 7 GB.
- Google Flow (flow-mcp) en la laptop: imágenes gratis y clips fotorrealistas con los créditos de AI Plus, costos medidos, flujo y prompts con el look de NNHC. En la nube se escriben la lista de tomas y los prompts.
- Descartado: waoowaoo (generación paga por OpenRouter).
- unslop anotado como skill de diseño web, no de video.

## 2026-12-03
- ContentSkills: reels verticales armados desde un storyboard con piezas de temas (el tema "historical" encaja con NNHC), aprobación y revisión con notas por momento; en la laptop también edita tomas a cámara.

## 2026-12-02
- Forma: piezas 3D exactas (instrumentos, engranajes, placas) escritas en pocas líneas, a GLB o STL; también en blender-forge.
- Inworld Voice Isolator: limpia el ruido de grabaciones de voz (laptop; en la nube si se adjunta el modelo).
- Versión para ChatGPT y Codex en `gpt/` (zips en `descargas/gpt/`). Ver `gpt/README.md`.
- Wan 2.2 TI2V-5B en la laptop: GGUF en ComfyUI, ajustes para 4 GB; los modelos A14B no entran.
- Cómo trabajar cualquier película hecha en código (sección 1c, basada en make-the-film): qué pasa y por qué, probar primero la duda más grande, copia de trabajo temprana, revisar uniones y el archivo final.
- Papercraft: dioramas pop-up de cartulina en 3D, y papercraft-scrollytelling para ilustraciones reales.
- foto-3d: profundidad a partir de una foto para darle movimiento cuando no hay footage (`tools/foto-3d`).
- blender-forge: image-to-sculpt, una imagen a escultura medida contra esa imagen.
- narrated-explainer: storyboard por plano y planos generados con control de costo.

## 2026-11-29
Primera versión en el repo. Incluye, entre lo último sumado: menú de estilos por familias cuando no se pide un estilo, Earshot y Lumina SFX para efectos de sonido, world-taste para mundos 3D, Papermorph para documentales con imágenes de época, Tegaki para títulos manuscritos, diagramas que se dibujan solos, colour para gradación con LUT, v2 para versiones y revisión.
