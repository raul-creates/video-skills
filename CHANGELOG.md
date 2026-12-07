# Cambios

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
