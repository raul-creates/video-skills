# music-fit: acomodar una canción al video desde sus stems

Toma una canción que ya tenés (Flow Music, Suno o tuya) separada en stems y pone sus compases sobre el video: un cambio de sección en un corte, la batería que entra en una revelación, un break bajo una frase tranquila, la duración exacta del video. No compone: para música original está ReelCue (github.com/bmz404/ReelCue).

Funciona solo. Si ReelCue está instalado en una carpeta `_reelcue` al lado de esta (o en `REELCUE_DIR`), usa su `video_analyzer.py` y su `cue.py finish` sin modificarlos.

## Requisitos

Python 3.10+ y FFmpeg con el filtro `rubberband` (`ffmpeg -filters | grep rubberband`; el build "full" de Gyan lo trae).

```sh
python -m pip install -r requirements.txt
```

## Pasos

1. **Stems.** Descomprimí la descarga en su propia carpeta. Flow Music da 4 stems tipo Demucs en m4a a 48 kHz: `vocals`, `drums`, `bass`, `other` (en un instrumental, `vocals` viene en silencio). Suno da hasta 12. El rol de cada stem sale del nombre del archivo; los stems en silencio se saltean. Si solo tenés la mezcla, separala antes con Demucs.
2. **Canción.**
   `python analyze_song.py <carpeta_stems> song.json`
   Ajusta una grilla de beats fija a la batería y la extiende a toda la canción (las intros sin batería también tienen compases), encuentra los downbeats, mide cada stem por compás y corta secciones donde cambia el arreglo (un stem entra, sale o se mueve 6 dB) o la armonía. Imprime una tabla con etiqueta, compás, tiempo, energía y nivel de cada stem. Las etiquetas son A/B/C por parecido, no estrofa o estribillo.
3. **Video.**
   `python video_cues.py <video.mp4> cues.json [--timeline timeline.json] [--srt subs.srt]`
   Con un `timeline.json` de Remotion (planos con `from`/`to` en frames y `fps`, líneas de texto) los cortes y la voz son exactos al frame. Sin él usa el analizador de ReelCue si está, o la detección de escenas de FFmpeg; las transiciones suaves no aparecen como cortes, así que mirá los frames. La voz sale del timeline o de un SRT; sin ninguno, `speech` queda vacío y eso significa "desconocido", no "silencio".
4. **Arreglo.** Escribí `arrangement.json` a mano mirando las dos tablas (formato completo al principio de `render.py`; ejemplo en `example-arrangement.json`). Cada segmento tiene `at` (el segundo del video donde cae su downbeat), `src_bar`, `stems` con dB por stem (los que no se nombran quedan muteados; `"*"` los pone todos) y `fit`. Reglas que funcionaron:
   - Downbeats en los cortes y en los golpes de la imagen (una revelación, un destello, el pico de un swell), no en el primer frame de un fundido.
   - El primer segmento arranca en `at = corte - k * bar_s` para que sus compases lleguen justo al primer corte.
   - Entre dos cortes, `"fit": "stretch"` mete un número entero de beats con rubberband. Hasta 3 % con batería; hasta 6 % sin batería. Si hace falta más, cambiá la cantidad de beats o los compases de origen, o aceptá medio compás (un break lo disimula).
   - Compases de origen seguidos entre segmentos evitan uniones audibles; los saltos, solo en un downbeat.
   - Bajo narración densa, menos instrumentos (pads solos o pads y bajo suave); secciones plenas en los huecos y en las revelaciones.
5. **Render.**
   `python render.py arrangement.json v1`
   Escribe `v1/music.wav` (48 kHz, exactamente `round(duración_del_video * 48000)` frames estéreo, el formato de bus de ReelCue), cada stem ubicado en `v1/stems/` y `v1/render_report.json` con los estiramientos y los beats por tramo.
6. **Mezcla y entrega.**
   `python finish.py <video.mp4> v1 v1/mix --cues cues.json --voice voz.wav --voice-raw --fx sfx.wav --ceiling -2.0`
   Arma una carpeta de buses en formato ReelCue (music, voice, fx y `mix.json`), pone la música a nivel por medición (por defecto 20 dB bajo la voz mientras habla, con ducking de -9 dB, o sea unos 11-13 dB bajo la voz en los huecos) y termina con `cue.py finish` de ReelCue si está, o con su equivalente propio (`--engine own`). Sale `v1/mix/final/full.mp4`, `music.mp4`, los dos WAV y `levels.json`. Con el techo por defecto de ReelCue (-1.35) el `music.mp4` quedó en -0,69 dBTP después del AAC; por eso `--ceiling -2.0`.
   Opciones: `--voice-offset` y `--fx-offset` si esos archivos no empiezan en el segundo 0 del video, `--under-voice` y `--duck` para otra relación de niveles, `--lufs` para otro objetivo.

## Probado

2026-12-05, en Windows con Python 3.12 y FFmpeg 9: una canción de Flow Music de 92 BPM y 154 s acomodada a 32,3 s de un video narrado (4 segmentos, estiramientos de 0,3 % y 3,1 %), con la voz y los efectos del proyecto. Con los dos motores: -14,0 LUFS, -1,8 a -2,0 dBTP, música a -20,0 dB bajo la voz. Aprobado de oído.

Las canciones y los stems tienen sus propias condiciones: revisá los derechos comerciales de tu plan de Flow Music o Suno antes de publicar.
