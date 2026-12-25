# video-skills

https://github.com/raul-creates/video-skills

Las skills de video de Raul (NNHC) para Claude. Son 9 y trabajan juntas: conviene tenerlas todas.

| Skill | Para qué |
|---|---|
| video-studio-cloud | Router de video para sesiones en la nube (sin GPU) |
| video-studio | Router de video para la laptop con GPU (escrito para la máquina de Raul) |
| narrated-explainer | Videos ensayo narrados estilo NNHC |
| style-clone | Aprender un estilo de edición, gráficos e intros como inspiración |
| webgl-film | Tomas cinematográficas 3D hechas en código |
| crt-vector-video | Look de pantalla CRT de fósforo |
| ink-cel-cartoon | Cortos verticales en estilo de dibujo animado antiguo entintado |
| blender-forge | Todo lo que se hace en Blender |
| produccion-videos | Carpetas de los videos en curso y archivo en Google Drive al terminarlos (Windows, PowerShell) |

`video-studio-cloud` y `video-studio` consultan la skill vigente `cinemaos-produccion` para decidir qué debe hacer la imagen en cada bloque del guion. Instalá CinemaOS por separado en el mismo entorno. Los cambios de dirección se aplican a los siguientes encargos cuando esa instalación se actualiza. Cada ZIP de Studio lleva el [contrato de llamada](skills/video-studio-cloud/references/cinemaos.md), y la versión local suma las [rutas de la laptop](skills/video-studio/references/cinemaos-laptop.md).

## Instalar o actualizar en Claude (claude.ai o la app)

1. Entrá a la carpeta **`descargas/`** de este repo. Siempre tiene la última versión.
2. Abrí el ZIP individual de cada skill y tocá el botón de descarga ("Download raw file"). El archivo `video-skills-todas.zip` reúne las carpetas de las nueve skills para trabajar con los archivos extraídos.
3. En Claude: **Settings → Capabilities**. Activá "Code execution and file creation" si no está.
4. En **Skills**, subí cada zip. Si ya tenías una con el mismo nombre, borrala antes de subir la nueva (o reemplazala si Claude te lo ofrece).

## Actualizar pidiéndoselo a Claude

En una tarea de Claude con GitHub conectado y acceso a este repo, decile:

> Actualizá mis skills de video desde github.com/raul-creates/video-skills: compará cada carpeta de `skills/` con mis skills instaladas y proponeme los cambios para guardar. Si me falta alguna, proponela como nueva.

Claude lee el repo y te muestra una tarjeta con cada skill actualizada; tocás guardar y listo. Se puede dejar como tarea programada semanal con el mismo pedido.

## En Claude Code o Codex

Cloná el repo y copiá las carpetas de `skills/` a tu carpeta de skills (`~/.claude/skills/` en Claude Code, `~/.agents/skills/` en Codex). Para actualizar: `git pull` y volvé a copiar.

Para ChatGPT, Codex, Antigravity o Gemini hay una copia adaptada en `gpt/` (instrucciones en [`gpt/README.md`](gpt/README.md)).

## produccion-videos

Sirve igual en Claude, Codex y Antigravity, así que no tiene copia en `gpt/`. Los canales están en `canales.json` y las carpetas de Drive en `estructura.json`: cambialos por los tuyos. La instalación está en su [README](skills/produccion-videos/README.md).

## Notas

- `video-studio` está escrita para la laptop de Raul (rutas `C:/Users/hp`, RTX 3050 de 4 GB). La primera vez, pedile a tu Claude que adapte rutas y hardware a tu máquina.
- Las skills hablan de NNHC y de su estilo. Si las usás para otro canal, pedile a Claude que cambie esa parte por la tuya.
- Mapa visual de todo lo que hacen: https://claude.ai/artifact/71pKodJ1s26MFuGZEdCwvC
- Los cambios de cada versión están en `CHANGELOG.md`.
