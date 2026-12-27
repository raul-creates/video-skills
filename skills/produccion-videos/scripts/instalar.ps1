<#
  instalar.ps1 — copia la skill produccion-videos a las carpetas de skills de cada herramienta de IA.
  Correrlo desde G:\Mi unidad\90 Equipo\Herramientas\produccion-videos\scripts\ la primera vez y cada vez que se actualice.
#>
$ErrorActionPreference = 'Stop'
$origen = Split-Path -Parent $PSScriptRoot
$nombre = 'produccion-videos'
$h = $env:USERPROFILE

# [carpeta de skills, carpeta que indica que la herramienta está instalada]
$destinos = @(
  @("$h\.agents\skills", $null),                         # estándar abierto Agent Skills (Codex y otros lo leen)
  @("$h\.claude\skills", "$h\.claude"),                  # Claude Code / Claude desktop
  @("$h\.codex\skills", "$h\.codex"),                    # Codex (ChatGPT), ubicación anterior
  @("$h\.gemini\config\skills", "$h\.gemini")           # Antigravity / Gemini
)

foreach ($d in $destinos) {
  $skills, $marca = $d
  if ($marca -and -not (Test-Path $marca)) { continue }
  $dst = Join-Path $skills $nombre
  if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
  New-Item -ItemType Directory -Force -Path $dst | Out-Null
  Copy-Item -Path (Join-Path $origen '*') -Destination $dst -Recurse -Force
  Write-Host "Instalada en $dst"
}
Write-Host ""
Write-Host "Listo. Si es la primera vez en esta máquina, pedile a tu IA: 'configurá produccion-videos'."
