# Skills de video para ChatGPT y Codex

Copia adaptada de las skills de `skills/` (escritas para Claude). Se generan con `python3 tools/export-gpt/build.py`; no se editan a mano.

Qué cambia respecto del original:
- Cada SKILL.md trae al principio una nota que traduce las herramientas de Claude (preguntas, entrega de archivos, artefactos, MCP, plugins) a ChatGPT y Codex.
- Los dos routers son más livianos: `video-studio-cloud` deja la sección 3 y los kits externos en `references/`, y `video-studio` hace lo mismo con la sección 4 y los kits. Se abren solo cuando la ruta los pide.
- `video-studio-cloud` suma una sección 0 que prueba qué se puede ejecutar en el sandbox (el de ChatGPT casi nunca tiene npm ni GitHub).
- `video-studio` suma una sección 0 para Codex en Windows (Git Bash o PowerShell).
- La regla de render que venía de una skill propietaria de Anthropic (`video-making`) quedó escrita con nuestras palabras.

## ChatGPT con Skills (si tu plan muestra Plugins → Skills)
Descargá `descargas/gpt/<skill>.zip` y subilo en Skills → Crear → Subir desde tu computadora. Si pide solo el SKILL.md, subí ese archivo; los routers pierden `references/`, así que conviene la opción Proyecto.

## ChatGPT con un Proyecto (cualquier plan)
1. Creá un proyecto "Video Studio".
2. Pegá `proyecto-chatgpt/INSTRUCCIONES.md` en las instrucciones del proyecto.
3. Subí como archivos del proyecto `video-studio-cloud/SKILL.md`, sus `references/*.md` y las skills específicas que uses.

## Codex (CLI o app, en la laptop)
Pedile a Codex: "Cloná github.com/raul-creates/video-skills e instalá las carpetas de `gpt/` como skills de usuario". Van a `~/.agents/skills/<skill>/` (Windows: `%USERPROFILE%\.agents\skills\`). Para actualizar: "hacé git pull del repo y volvé a copiar `gpt/`".

## Codex en la nube
Poné el repo en el entorno con acceso a internet activado, y copiá `gpt/` a `.agents/skills/` en el script de setup.
