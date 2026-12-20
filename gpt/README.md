# Skills de video para ChatGPT, Codex, Antigravity y Gemini

Repo: https://github.com/raul-creates/video-skills (siempre tiene la última versión)

Copia adaptada de las skills de `skills/` (escritas para Claude). Se generan con `python3 tools/export-gpt/build.py`; no se editan a mano.

Qué cambia respecto del original:
- Cada SKILL.md trae al principio una nota que traduce las herramientas de Claude (preguntas, entrega de archivos, artefactos, MCP, plugins) a cada plataforma, y que pide leer el archivo completo si llegó cortado.
- Los dos routers son más livianos: `video-studio-cloud` deja la sección 3 y los kits externos en `references/`, y `video-studio` hace lo mismo con la sección 4 y los kits. Se abren solo cuando la ruta los pide.
- `video-studio-cloud` suma una sección 0 que prueba qué se puede ejecutar en el sandbox (el de ChatGPT casi nunca tiene npm ni GitHub).
- `video-studio` suma una sección 0 para Codex o Antigravity en Windows (Git Bash o PowerShell).
- La regla de render que venía de una skill propietaria de Anthropic (`video-making`) quedó escrita con nuestras palabras.

## ChatGPT con Skills (si tu plan muestra Plugins → Skills)
Descargá `descargas/gpt/<skill>.zip` y subilo en Skills → Crear → Subir desde tu computadora. Si pide solo el SKILL.md, subí ese archivo; los routers pierden `references/`, así que conviene la opción Proyecto.

## ChatGPT con un Proyecto (cualquier plan)
1. Creá un proyecto "Video Studio".
2. Pegá `proyecto-chatgpt/INSTRUCCIONES.md` en las instrucciones del proyecto.
3. Subí como archivos del proyecto `video-studio-cloud/SKILL.md`, sus `references/*.md` y las skills específicas que uses.

## Codex (CLI o app, en la laptop)
Pedile a Codex: "Cloná github.com/raul-creates/video-skills e instalá las carpetas de `gpt/` como skills de usuario". Van a `~/.agents/skills/<skill>/` (Windows: `%USERPROFILE%\.agents\skills\`). Para actualizar: "hacé git pull del repo y volvé a copiar `gpt/`".

## Antigravity (en la laptop)
Es donde más rinden dentro de Google: usa la terminal, la GPU, Blender y FFmpeg de la máquina.

Lo más fácil es pedírselo: "Cloná https://github.com/raul-creates/video-skills e instalá las carpetas de `gpt/` que tienen SKILL.md como skills globales en ~/.gemini/config/skills". A mano, en PowerShell:

```powershell
git clone https://github.com/raul-creates/video-skills "$env:USERPROFILE\video-skills"
$dst = "$env:USERPROFILE\.gemini\config\skills"
New-Item -ItemType Directory -Force $dst | Out-Null
Get-ChildItem "$env:USERPROFILE\video-skills\gpt" -Directory | Where-Object { Test-Path "$($_.FullName)\SKILL.md" } | ForEach-Object {
  $t = Join-Path $dst $_.Name
  if (Test-Path $t) { Remove-Item $t -Recurse -Force }
  Copy-Item $_.FullName $t -Recurse
}
```

- Para actualizar: `git -C "$env:USERPROFILE\video-skills" pull` y repetí desde la línea de `$dst`.
- Para un solo proyecto, copiá las carpetas a `.agents\skills\` dentro del proyecto.
- Abrí una conversación nueva después de instalar.
- Antigravity precarga solo los primeros 24.000 bytes de cada skill, y la mayoría pesa más. La nota del principio le pide leer el archivo completo. Si elige una herramienta rara, decile: "leé el SKILL.md entero antes de elegir".
- Los MCP (Flow, Blender) se configuran aparte, en `~/.gemini/config/mcp_config.json` o desde Settings → Customizations.

Instalación según la documentación de Antigravity; todavía no se probó en la laptop.

## App de Gemini
En la web, Settings → Skills → Upload: subí el ZIP de cada skill desde `descargas/gpt/`. Si lo rechaza, descomprimilo y subí la carpeta que tiene el SKILL.md. Sirve para guion, dirección y prompts; el render queda para Antigravity o Codex en la laptop.

## Codex en la nube
Poné el repo en el entorno con acceso a internet activado, y copiá `gpt/` a `.agents/skills/` en el script de setup.
