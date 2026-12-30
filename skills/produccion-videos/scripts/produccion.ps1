<#
  produccion.ps1 — organización y archivo de videos en curso (Raisen)
  Funciona en Windows PowerShell 5.1 y PowerShell 7. Sin dependencias.

  Comandos:
    configurar  -LocalRoot <ruta> -Autor <iniciales> [-DriveRoot <ruta>]
    nuevo       -Canal <canal> -Titulo <titulo> [-Responsable <nombre>]
    adoptar     -Ruta <carpeta existente> -Canal <canal> [-Titulo <titulo>]
    estado      [-Todos]
    analizar    -Ruta <proyecto> [-Final <archivo>[,<archivo>]]
    archivar    -Ruta <proyecto> [-Final ...] [-Pesados preguntar|todos|ninguno|1,3] [-Nombre <nombre del final>]
                [-Publicado] [-Marca <subcarpeta de 3 Marca>]
    publicado   -Id <id> | -Ruta <proyecto>  [-Url <enlace de YouTube>]
    difusion    [-Id <id> | -Ruta <proyecto>]  [-Shorts subido|hecho|no|pendiente] [-Imagenes subido|hecho|no|pendiente]
    asignar     -Id <id> | -Ruta <proyecto>  -Responsable <nombre o iniciales>
    inventario  [-Eliminados <json con lo eliminado en el panel>]  (en curso, listos y publicados de todo el equipo; genera la planilla en 90 Equipo)
    liberar     -Ruta <proyecto> -Confirmar [-Forzar]
    recuperar   -Id <id>
    limpiar     -Ruta <proyecto> [-Confirmar]
    catalogo
#>
[CmdletBinding()]
param(
  [Parameter(Position = 0, Mandatory = $true)]
  [ValidateSet('configurar', 'nuevo', 'adoptar', 'estado', 'analizar', 'archivar', 'liberar', 'recuperar', 'limpiar', 'catalogo', 'publicado', 'difusion', 'asignar', 'inventario')]
  [string]$Comando,
  [string]$Ruta,
  [string]$Canal,
  [string]$Titulo,
  [string[]]$Final,
  [string]$Pesados = 'preguntar',
  [string]$Id,
  [string]$LocalRoot,
  [string]$DriveRoot,
  [string]$Autor,
  [string]$Nombre,
  [string]$Url,
  [string]$Marca,
  [ValidateSet('subido', 'hecho', 'no', 'pendiente')][string]$Shorts,
  [ValidateSet('subido', 'hecho', 'no', 'pendiente')][string]$Imagenes,
  [string]$Responsable,
  [string]$Eliminados,
  [switch]$Publicado,
  [switch]$ParaSubir,  # de la versión anterior; ya no hace falta (el final va siempre a '1 Para publicar')
  [switch]$Confirmar,
  [switch]$Forzar,
  [switch]$Todos
)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

$SkillDir = Split-Path -Parent $PSScriptRoot
$ConfigPath = if ($env:PRODUCCION_CONFIG) { $env:PRODUCCION_CONFIG } else { Join-Path $env:USERPROFILE '.produccion-videos\config.json' }

# ---------- reglas de clasificación ----------
# Carpetas que nunca se suben (se regeneran o son caché)
$BasuraDirs = @('node_modules', '.venv', 'venv', '__pycache__', '.cache', '.parcel-cache', '.next', '.turbo',
  '.pytest_cache', '.mypy_cache', '.ipynb_checkpoints', 'partial_movie_files', 'Media Cache Files', 'Media Cache',
  'Peak Files', 'CacheClip', 'ProxyMedia', 'Proxies', 'proxies', 'proxy', 'Adobe Premiere Pro Auto-Save',
  'Auto-Save', 'temp', 'tmp', '_tmp', '.tmp', '08_temporales', 'temporales')
$BasuraDirPatrones = @('remotion-webpack-bundle-*', '*.egg-info')
# Carpetas de renders intermedios (regenerables desde el proyecto). No se suben salvo que contengan el final.
$IntermedioDirs = @('05_renders', 'renders', 'render', 'out', 'output', 'frames', 'previews', 'drafts', 'borradores')
# Archivos basura
$BasuraArchivos = @('*.tmp', '*.tmp.*', '*.pyc', '*.pek', '*.cfa', '*.ims', '*.crdownload', '*.part', '~$*',
  'Thumbs.db', 'desktop.ini', '.DS_Store')
$VideoExt = @('.mp4', '.mov', '.mkv', '.webm', '.avi', '.mxf')
$Subcarpetas = @('01_guion', '02_assets', '03_audio', '04_proyecto', '05_renders', '06_final', '07_publicacion')

# ---------- utilidades ----------
function Write-Json($obj, [string]$path) {
  $dir = Split-Path -Parent $path
  if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  $json = $obj | ConvertTo-Json -Depth 10
  [IO.File]::WriteAllText($path, $json, (New-Object System.Text.UTF8Encoding $false))
}
function Read-Json([string]$path) {
  if (-not (Test-Path -LiteralPath $path)) { return $null }
  return [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) | ConvertFrom-Json
}
# Las horas se guardan en UTC (terminan en Z): el equipo trabaja en zonas horarias distintas.
function Get-Ahora { (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss') + 'Z' }
# Lee una hora guardada y la pasa a la de esta computadora. Las viejas, sin zona, se toman como locales.
function Get-Fecha($t) {
  if ($t -is [datetime]) { return $t.ToLocalTime() }
  $d = [datetime]::MinValue
  if ([datetime]::TryParse("$t", [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::AssumeLocal, [ref]$d)) { return $d }
  return [datetime]::MinValue
}
function Get-Dia($t) { $d = Get-Fecha $t; if ($d -eq [datetime]::MinValue) { return '' }; return $d.ToString('yyyy-MM-dd') }
function Format-Tam([double]$b) {
  if ($b -ge 1GB) { return '{0:N1} GB' -f ($b / 1GB) }
  if ($b -ge 1MB) { return '{0:N0} MB' -f ($b / 1MB) }
  if ($b -ge 1KB) { return '{0:N0} KB' -f ($b / 1KB) }
  return "$b B"
}
function Remove-Acentos([string]$t) {
  $n = $t.Normalize([Text.NormalizationForm]::FormD)
  $sb = New-Object Text.StringBuilder
  foreach ($c in $n.ToCharArray()) {
    if ([Globalization.CharUnicodeInfo]::GetUnicodeCategory($c) -ne [Globalization.UnicodeCategory]::NonSpacingMark) { [void]$sb.Append($c) }
  }
  return $sb.ToString().Normalize([Text.NormalizationForm]::FormC)
}
function Get-Slug([string]$t) {
  $s = (Remove-Acentos $t).ToLowerInvariant() -replace '[^a-z0-9]+', '-'
  $s = $s.Trim('-')
  if ($s.Length -gt 40) { $s = $s.Substring(0, 40).Trim('-') }
  if (-not $s) { $s = 'sin-titulo' }
  return $s
}
function Get-Rel([string]$root, [string]$full) {
  $r = $root.TrimEnd('\') + '\'
  if ($full.StartsWith($r, [StringComparison]::OrdinalIgnoreCase)) { return $full.Substring($r.Length) }
  return $full
}
# Enlace a otra carpeta (junction o symlink). Las carpetas de OneDrive también son ReparsePoint, pero no son enlaces.
function Test-Enlace($info) {
  if (-not ($info.Attributes -band [IO.FileAttributes]::ReparsePoint)) { return $false }
  return [bool](Get-Item -LiteralPath $info.FullName -Force).LinkType
}
# Archivos y enlaces de una carpeta, sin entrar nunca en los enlaces.
function Get-Contenido([string]$path, [switch]$IgnorarErrores) {
  $archivos = New-Object System.Collections.ArrayList
  $enlaces = New-Object System.Collections.ArrayList
  $stack = New-Object System.Collections.Stack
  $stack.Push((New-Object IO.DirectoryInfo $path))
  while ($stack.Count -gt 0) {
    $d = $stack.Pop()
    try {
      foreach ($x in $d.GetFileSystemInfos()) {
        if (Test-Enlace $x) { [void]$enlaces.Add($x) }
        elseif ($x -is [IO.DirectoryInfo]) { $stack.Push($x) }
        else { [void]$archivos.Add($x) }
      }
    } catch { if (-not $IgnorarErrores) { throw } }
  }
  return @{ Archivos = $archivos; Enlaces = $enlaces }
}
function Get-DirSize([string]$path) {
  $total = [int64]0
  foreach ($f in (Get-Contenido $path -IgnorarErrores).Archivos) { $total += $f.Length }
  return $total
}
# Borra una carpeta. Primero saca los enlaces (solo el enlace, nunca lo que hay del otro lado).
function Remove-Carpeta([string]$path) {
  if (Test-Enlace (New-Object IO.DirectoryInfo $path)) { throw "$path es un enlace a otra carpeta; no lo borro." }
  foreach ($e in (Get-Contenido $path).Enlaces) {
    if ($e -is [IO.DirectoryInfo]) { [IO.Directory]::Delete($e.FullName, $false) } else { [IO.File]::Delete($e.FullName) }
  }
  Remove-Item -LiteralPath $path -Recurse -Force
}
function Test-Patron([string]$name, [string[]]$patrones) {
  foreach ($p in $patrones) { if ($name -like $p) { return $true } }
  return $false
}
function Stop-Error([string]$msg) { Write-Host "ERROR: $msg" -ForegroundColor Red; exit 1 }

function Get-Canales {
  $c = Read-Json (Join-Path $SkillDir 'canales.json')
  if (-not $c) { Stop-Error "No encuentro canales.json en $SkillDir" }
  return @($c)
}
function Resolve-Canal([string]$nombre) {
  if (-not $nombre) { Stop-Error ('Falta -Canal. Opciones: ' + ((Get-Canales | ForEach-Object { $_.nombre }) -join ', ')) }
  $k = (Remove-Acentos $nombre).ToLowerInvariant().Trim()
  foreach ($c in Get-Canales) {
    $opciones = @($c.nombre, $c.codigo) + @($c.alias) | ForEach-Object { (Remove-Acentos $_).ToLowerInvariant() }
    if ($opciones -contains $k -or $opciones -contains ($k -replace ' ', '_')) { return $c }
  }
  Stop-Error ("Canal desconocido '$nombre'. Opciones: " + ((Get-Canales | ForEach-Object { $_.nombre }) -join ', ') + '. Para sumar uno, editá canales.json.')
}

function Get-Estructura {
  $e = Read-Json (Join-Path $SkillDir 'estructura.json')
  if (-not $e) { Stop-Error "No encuentro estructura.json en $SkillDir" }
  return $e
}
function Get-DrivePath($cfg, [string]$clave) { Join-Path $cfg.DriveRoot ((Get-Estructura).$clave) }
function Get-CanalPorNombre([string]$nombre) {
  $c = Get-Canales | Where-Object { $_.nombre -eq $nombre } | Select-Object -First 1
  if (-not $c) { Stop-Error "El canal '$nombre' no está en canales.json." }
  return $c
}
# Carpeta de un canal en Drive: para_publicar, publicados, marca, guiones, crudos o proyectos.
function Get-CanalDir($cfg, $canalObj, [string]$clave) {
  return (Join-Path (Join-Path $cfg.DriveRoot $canalObj.drive) ((Get-Estructura).canal.$clave))
}
# Índice de crudos que ya viven en Drive (nombre|tamaño -> ruta relativa). Solo lee metadatos, no baja nada.
function Get-IndiceCrudos($cfg) {
  $idx = @{}
  if (-not (Test-Drive $cfg)) { return $idx }
  foreach ($c in Get-Canales) {
    $base = Get-CanalDir $cfg $c 'crudos'
    if (-not (Test-Path -LiteralPath $base)) { continue }
    foreach ($f in [IO.Directory]::EnumerateFiles($base, '*', [IO.SearchOption]::AllDirectories)) {
      $fi = New-Object IO.FileInfo $f
      $idx[($fi.Name.ToLowerInvariant() + '|' + $fi.Length)] = (Get-Rel $cfg.DriveRoot $fi.FullName)
    }
  }
  return $idx
}

function Find-DriveRoot {
  foreach ($d in [IO.DriveInfo]::GetDrives()) {
    foreach ($n in @('Mi unidad', 'My Drive', 'Meine Ablage', 'Mon Drive', 'O meu disco', 'Meu Drive')) {
      $p = Join-Path $d.Name $n
      try { if (Test-Path -LiteralPath $p) { return $p } } catch {}
    }
  }
  return $null
}

function Get-Cfg {
  $c = Read-Json $ConfigPath
  if (-not $c) { Stop-Error "Esta máquina no está configurada. Corré: produccion.ps1 configurar -LocalRoot <carpeta> -Autor <iniciales>" }
  if (-not $c.PesadoMB) { $c | Add-Member -NotePropertyName PesadoMB -NotePropertyValue 500 -Force }
  if ($null -eq $c.HorasAntesDeLiberar) { $c | Add-Member -NotePropertyName HorasAntesDeLiberar -NotePropertyValue 6 -Force }
  return $c
}
function Test-Drive($cfg) { return ($cfg.DriveRoot -and (Test-Path -LiteralPath $cfg.DriveRoot)) }
function Get-CatalogoDir($cfg) { Get-DrivePath $cfg 'catalogo' }

function Save-Catalogo($cfg, $v) {
  if (-not (Test-Drive $cfg)) { Write-Host "AVISO: Drive no disponible ($($cfg.DriveRoot)); el catálogo no se actualizó." -ForegroundColor Yellow; return }
  Write-Json $v (Join-Path (Get-CatalogoDir $cfg) ($v.id + '.json'))
}
# Dónde está archivado. Manda el catálogo: la ficha local puede tener una ruta vieja si la carpeta se movió en Drive.
function Get-RutaDrive($cfg, $v) {
  $c = $null
  if (Test-Drive $cfg) { $c = Read-Json (Join-Path (Get-CatalogoDir $cfg) ($v.id + '.json')) }
  if ($c -and $c.ruta_drive) { return $c.ruta_drive }
  return $v.ruta_drive
}
# Completa la ficha local con lo que solo está en el catálogo (por ejemplo, el enlace que se anotó desde otra máquina).
function Sync-Ficha($cfg, $v) {
  if (-not (Test-Drive $cfg)) { return }
  $c = Read-Json (Join-Path (Get-CatalogoDir $cfg) ($v.id + '.json'))
  if (-not $c) { return }
  foreach ($k in @('youtube_url', 'publicado_en', 'nombre_final')) { if ($c.$k -and -not $v.$k) { Set-Prop $v $k $c.$k } }
  foreach ($k in @('difusion', 'responsable')) { if ($c.$k) { Set-Prop $v $k $c.$k } }
}
# Nombre de archivo claro a partir de un título.
function Get-NombreLimpio([string]$t) {
  $n = $t -replace '\s*[|:]\s*', ' - ' -replace '[¿?"*<>/\\]', '' -replace '\s+', ' '
  $n = $n.Trim(' ', '.', '-')
  if ($n.Length -gt 110) { $n = $n.Substring(0, 110).Trim(' ', '.', '-') }
  if (-not $n) { $n = 'Sin título' }
  return $n
}
# Ubicación actual de algo que no vive en la carpeta del proyecto (finales y crudos), o $null si no está.
# Si alguien lo movió o le cambió el nombre a mano, lo busca por tamaño y lo confirma con el hash (o el nombre, si no hay hash).
function Find-Origen($cfg, $a, [string]$canal) {
  $p = Join-Path $cfg.DriveRoot $a.origen
  if ((Test-Path -LiteralPath $p) -and (Get-Item -LiteralPath $p).Length -eq [int64]$a.bytes) { return $a.origen }
  $claves = if ($a.final) { @('publicados', 'para_publicar') } else { @('crudos') }
  $canales = @(Get-Canales | Where-Object { $_.nombre -eq $canal }) + @(Get-Canales | Where-Object { $_.nombre -ne $canal })
  foreach ($c in $canales) {
    foreach ($k in $claves) {
      $base = Get-CanalDir $cfg $c $k
      if (-not (Test-Path -LiteralPath $base)) { continue }
      foreach ($f in [IO.Directory]::EnumerateFiles($base, '*', [IO.SearchOption]::AllDirectories)) {
        $fi = New-Object IO.FileInfo $f
        if ($fi.Length -ne [int64]$a.bytes) { continue }
        $igual = if ($a.sha256) { (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash -eq $a.sha256 } else { $fi.Name -ieq (Split-Path -Leaf $a.origen) }
        if ($igual) { return (Get-Rel $cfg.DriveRoot $f) }
      }
    }
  }
  return $null
}
function Set-Prop($obj, [string]$name, $value) { $obj | Add-Member -NotePropertyName $name -NotePropertyValue $value -Force }

# Proyectos ya archivados en Drive cuya carpeta local sigue ocupando disco en esta máquina.
function New-Pendiente($cfg, $v, [string]$ruta) {
  $cambios = $null  # $null = no se pudo revisar
  try {
    $man = Read-Json (Join-Path (Join-Path $cfg.DriveRoot (Get-RutaDrive $cfg $v)) '_archivo.json')
    if ($man) { $cambios = @(Get-Cambios $cfg $ruta $man).Count }
  } catch {}
  return [pscustomobject]@{ Id = $v.id; Ruta = $ruta; Bytes = (Get-DirSize $ruta); Desde = (Get-Fecha $v.archivado_en).AddHours($cfg.HorasAntesDeLiberar); Cambios = $cambios }
}
# Cambia una ficha en todos los lugares donde está: catálogo, Drive y, si no se liberó, la carpeta local.
function Update-Fichas($cfg, $v, [scriptblock]$cambio) {
  $fichas = @(Join-Path (Get-CatalogoDir $cfg) "$($v.id).json")
  if ($v.ruta_drive) { $fichas += Join-Path (Join-Path $cfg.DriveRoot $v.ruta_drive) 'video.json' }
  foreach ($l in @((Join-Path (Join-Path $cfg.LocalRoot $v.canal) $v.id), $v.adoptado_de) | Where-Object { $_ }) { $fichas += Join-Path $l 'video.json' }
  foreach ($f in ($fichas | Select-Object -Unique)) {
    $x = Read-Json $f
    if (-not $x -or $x.id -ne $v.id) { continue }
    & $cambio $x
    Set-Prop $x 'actualizado' (Get-Ahora)
    Write-Json $x $f
  }
}

# ---------- difusión: shorts e imágenes para redes ----------
# Cada una queda en la ficha como pendiente, hecho o no. $archivos son los del manifiesto: si las piezas ya están, se anotan solas.
function Update-Difusion($v, $archivos) {
  $video = '(?i)\.(mp4|mov|mkv|webm|m4v)$'
  $finales = @($archivos | Where-Object { ($_.final -or $_.ruta -match '(?i)^06_final\\') -and $_.ruta -match $video } | ForEach-Object { $_.ruta })
  $cortos = @($finales | Where-Object { (Split-Path -Leaf $_) -match '(?i)short[-_ ]*\d+' })
  $imgs = @($archivos | Where-Object { $_.ruta -match '(?i)^07_publicacion\\redes\\.+\.(jpg|jpeg|png|webp)$' })
  $d = [pscustomobject][ordered]@{ shorts = $v.difusion.shorts; imagenes = $v.difusion.imagenes }
  if ($cortos.Count -gt 0) {
    $sinSubir = @($archivos | Where-Object { $cortos -contains $_.ruta -and $_.origen -notlike "*\$((Get-Estructura).canal.publicados)\*" })
    $d.shorts = if ($sinSubir.Count -eq 0) { 'subido' } else { 'hecho' }
  }
  if ($imgs.Count -gt 0 -and $d.imagenes -ne 'subido') { $d.imagenes = 'hecho' }
  if ($finales.Count -gt 0 -and $cortos.Count -eq $finales.Count) { if (-not $d.imagenes) { $d.imagenes = 'no' } }  # el video mismo es un short
  if (-not $d.shorts) { $d.shorts = 'pendiente' }
  if (-not $d.imagenes) { $d.imagenes = 'pendiente' }
  Set-Prop $v 'difusion' $d
}
function Get-Difusion($v) {
  if (-not $v.difusion) { return '' }
  $f = @()
  if ($v.difusion.shorts -eq 'pendiente') { $f += 'shorts' }
  if ($v.difusion.imagenes -eq 'pendiente') { $f += 'imágenes para redes' }
  return ($f -join ' e ')
}
function Show-Difusion($v) {
  $falta = Get-Difusion $v
  if (-not $falta) { return }
  $redes = (Get-CanalPorNombre $v.canal).redes
  Write-Host ""
  Write-Host "DIFUSIÓN: a este video le falta decidir $falta." -ForegroundColor Yellow
  if ($redes) { Write-Host "  Redes del canal: $($redes -join ', ')" }
  Write-Host "  Preguntarle al usuario qué quiere hacer y proponer momentos y piezas (SKILL.md, 'Flujo de difusión'). Conviene antes de borrar la copia local."
  Write-Host "  Anotar la respuesta: produccion.ps1 difusion -Id $($v.id) -Shorts subido|hecho|no|pendiente -Imagenes subido|hecho|no|pendiente"
}
# Lo que el equipo eliminó del panel: no es un video a tener en cuenta. No se borra nada, solo no se lista ni se recuerda.
function Get-RutaSacados($cfg) { Join-Path (Split-Path -Parent (Get-CatalogoDir $cfg)) 'Eliminados del log.json' }
function Get-Sacados($cfg) { $j = Read-Json (Get-RutaSacados $cfg); if ($j) { @($j.videos | Where-Object { $_ }) } else { @() } }
function Test-Sacado($sacados, [string]$id, [string]$canal, [string]$video) {
  foreach ($s in $sacados) { if (($id -and $s.id -eq $id) -or ($s.canal -eq $canal -and "$($s.video)".Trim() -eq $video.Trim())) { return $true } }
  return $false
}
# Acepta una lista JSON, la respuesta de db_list ({docs:[...]}) o un documento por línea. Si no entiende algo, no cambia nada.
function Import-Sacados($cfg, [string]$archivo) {
  if (-not (Test-Path -LiteralPath $archivo -PathType Leaf)) { Stop-Error "No existe '$archivo'." }
  $t = [IO.File]::ReadAllText($archivo).Trim([char]0xFEFF, ' ', "`r", "`n", "`t")
  if (-not $t) { Stop-Error "'$archivo' está vacío. Si no hay nada eliminado, tiene que decir []." }
  $docs = @()
  try { $j = ConvertFrom-Json $t; $docs = @(if ($j.PSObject.Properties['docs']) { $j.docs } else { $j }) }
  catch {
    try { $docs = @($t -split "`r?`n" | Where-Object { $_.Trim() } | ForEach-Object { ConvertFrom-Json $_ }) }
    catch { Stop-Error "'$archivo' no es un JSON válido. No se cambió la lista de eliminados." }
  }
  $l = @()
  foreach ($d in $docs) {
    if ($null -eq $d) { continue }
    $x = if ($d.PSObject.Properties['data']) { $d.data } else { $d }
    if (-not $x.video -or -not $x.canal) { Stop-Error "'$archivo' tiene un elemento sin 'video' o 'canal'. No se cambió la lista de eliminados." }
    $l += [pscustomobject][ordered]@{ id = "$($x.id)"; canal = "$($x.canal)"; video = "$($x.video)"; fecha = "$($x.fecha)" }
  }
  Write-Json ([pscustomobject][ordered]@{ actualizado = (Get-Ahora); videos = @($l) }) (Get-RutaSacados $cfg)
}
function Show-DifusionPendiente($cfg, [int]$max = 0) {
  $sac = @(Get-Sacados $cfg)
  $l = @(Get-ChildItem -LiteralPath (Get-CatalogoDir $cfg) -Filter '*.json' -File -ErrorAction SilentlyContinue | ForEach-Object { Read-Json $_.FullName } | Where-Object { (Get-Difusion $_) -and -not (Test-Sacado $sac $_.id $_.canal $(if ($_.nombre_final) { $_.nombre_final } else { $_.titulo })) })
  if ($l.Count -eq 0) { return $false }
  Write-Host ""
  Write-Host "DIFUSIÓN PENDIENTE: $($l.Count) video(s)" -ForegroundColor Yellow
  $ver = @($l | Sort-Object { Get-Fecha $(if ($_.publicado_en) { $_.publicado_en } else { $_.creado }) } -Descending)
  if ($max -gt 0 -and $ver.Count -gt $max) { $ver = $ver[0..($max - 1)] }
  foreach ($x in $ver) { Write-Host "  $($x.id)  falta: $(Get-Difusion $x)" }
  if ($ver.Count -lt $l.Count) { Write-Host "  ... y $($l.Count - $ver.Count) más. Ver todos: produccion.ps1 difusion" }
  return $true
}

# ---------- responsables e inventario ----------
# Panel compartido (un artefacto de Claude). panel.json está solo en la copia maestra de Drive; sin él, no se avisa nada.
function Get-Panel { Read-Json (Join-Path $SkillDir 'panel.json') }
function Show-Panel {
  $p = Get-Panel
  if ($p -and $p.url) { Write-Host ""; Write-Host "PANEL: cambió un dato. Al terminar, correr 'inventario' y actualizar el panel compartido (SKILL.md, 'Panel compartido')." }
}
# Lo que muestra el panel: solo lo necesario, sin rutas ni nombres de computadoras.
function Export-Panel($cfg, $inv) {
  $filas = @()
  foreach ($z in @(@('curso', $inv.EnCurso), @('listo', $inv.Listos), @('publicado', $inv.Publicados), @('suelto', $inv.Sueltos))) {
    foreach ($f in $z[1]) { $filas += [pscustomobject][ordered]@{ estado = $z[0]; video = $f.Video.Trim(); canal = $f.Canal; responsable = $f.Responsable; shorts = $f.Shorts; imagenes = $f.Imagenes; fecha = $f.Fecha; enlace = $f.Enlace; nota = $f.Nota; id = $f.Id } }
  }
  $mov = @()
  foreach ($cf in Get-ChildItem -LiteralPath (Get-CatalogoDir $cfg) -Filter '*.json' -File) {
    $v = Read-Json $cf.FullName
    if (-not $v -or -not $v.id) { continue }
    $n = if ($v.nombre_final) { $v.nombre_final } else { $v.titulo }
    foreach ($e in @(@('creado', 'Proyecto creado'), @('archivado_en', 'Archivado en Drive'), @('publicado_en', 'Anotado como publicado'))) {
      if ($v.($e[0])) { $mov += [pscustomobject][ordered]@{ fecha = "$($v.($e[0]))"; que = $e[1]; video = $n; canal = $v.canal; responsable = (Get-Responsable $v) } }
    }
  }
  $mov = @($mov | Sort-Object { Get-Fecha $_.fecha } -Descending | Select-Object -First 60)
  $dst = Join-Path (Split-Path -Parent $ConfigPath) 'panel-datos.json'
  Write-Json ([pscustomobject][ordered]@{ actualizado = (Get-Ahora); por = (Get-Responsable ([pscustomobject]@{ autor = $cfg.Autor })); videos = $filas; movimientos = $mov }) $dst
  return $dst
}
function Get-Equipo { $e = Read-Json (Join-Path $SkillDir 'equipo.json'); if ($e) { @($e) } else { @() } }
function Resolve-Persona([string]$t) {
  $k = (Remove-Acentos $t).Trim()
  foreach ($p in Get-Equipo) { if ($k -ieq $p.iniciales -or $k -ieq (Remove-Acentos $p.nombre)) { return $p.nombre } }
  Stop-Error "No conozco a '$t'. Están: $((Get-Equipo | ForEach-Object { $_.nombre }) -join ', '). Para sumar a alguien: equipo.json de la copia maestra."
}
function Get-Responsable($v) {
  if ($v.responsable) { return $v.responsable }
  foreach ($p in Get-Equipo) { if ($p.iniciales -and $v.autor -ieq $p.iniciales) { return $p.nombre } }
  if ($v.autor) { return $v.autor }
  return 'sin registrar'
}
# Clave para reconocer el mismo video entre fichas y archivos sueltos: sin versión, número de short ni marcas.
function Get-ClaveVideo([string]$t) {
  $n = $t -replace '(?i)^\s*NO PUBLICAR\s*-\s*', '' -replace '(?i)\s*-\s*Short\b.*$', '' -replace '(?i)(\s*\((v?\d+)\))+\s*$', ''
  return ((Remove-Acentos $n).ToLowerInvariant() -replace '[^a-z0-9]+', ' ').Trim()
}
function Get-TextoShorts($v, [int]$subidos, [int]$sinSubir) {
  if ($subidos -and $sinSubir) { return "$subidos subidos, $sinSubir sin subir" }
  if ($subidos) { return "subidos ($subidos)" }
  if ($sinSubir) { return $(if ($v.difusion.shorts -eq 'subido') { "subidos ($sinSubir)" } else { "hechos, sin subir ($sinSubir)" }) }
  switch ($v.difusion.shorts) { 'subido' { return 'subidos' } 'hecho' { return 'hechos, sin subir' } 'no' { return 'no lleva' } 'pendiente' { return 'pendientes' } }
  return 'sin registrar'
}
function Get-TextoImagenes($v) {
  switch ($v.difusion.imagenes) { 'subido' { return 'publicadas' } 'hecho' { return 'hechas, sin publicar' } 'no' { return 'no lleva' } 'pendiente' { return 'pendientes' } }
  return 'sin registrar'
}
function Get-Inventario($cfg) {
  $r = [pscustomobject]@{ EnCurso = @(); Listos = @(); Publicados = @(); Sueltos = @(); Marca = 0 }
  $k = (Get-Estructura).canal
  $esVideo = '(?i)\.(mp4|mov|mkv|webm|m4v)$'
  # Lo que hay en las carpetas de cada canal
  $arch = @()
  foreach ($c in Get-Canales) {
    foreach ($z in @(@('listo', $k.para_publicar), @('subido', $k.publicados))) {
      $base = Join-Path (Join-Path $cfg.DriveRoot $c.drive) $z[1]
      if (-not (Test-Path -LiteralPath $base)) { continue }
      foreach ($f in [IO.Directory]::EnumerateFiles($base, '*', [IO.SearchOption]::AllDirectories)) {
        if ($f -notmatch $esVideo) { continue }
        $rel = Get-Rel $cfg.DriveRoot $f; $n = [IO.Path]::GetFileNameWithoutExtension($f)
        $arch += [pscustomobject]@{ Rel = $rel; Nombre = $n; Canal = $c.nombre; Zona = $z[0]; Short = ($n -match '(?i)\bshort\b' -or $rel -like "*\$($k.publicados)\Shorts\*"); Clave = (Get-ClaveVideo $n); Visto = $false }
      }
    }
  }
  foreach ($cf in Get-ChildItem -LiteralPath (Get-CatalogoDir $cfg) -Filter '*.json' -File) {
    $v = Read-Json $cf.FullName
    if (-not $v -or -not $v.id) { continue }
    if ($v.ruta_drive -like "*\$($k.marca)\*") { $r.Marca++; continue }
    # Sus archivos: los del manifiesto y los que alguien dejó a mano con el mismo nombre
    $man = if ($v.ruta_drive) { Read-Json (Join-Path (Join-Path $cfg.DriveRoot $v.ruta_drive) '_archivo.json') }
    $suyos = @{}
    if ($man) { foreach ($a in $man.archivos) { if ($a.final -and $a.origen) { $suyos[$a.origen.ToLowerInvariant()] = $true } } }
    $claves = @((Get-ClaveVideo $v.titulo), (Get-ClaveVideo "$($v.nombre_final)")) | Where-Object { $_ }
    $m = @($arch | Where-Object { -not $_.Visto -and $_.Canal -eq $v.canal -and ($suyos.ContainsKey($_.Rel.ToLowerInvariant()) -or $claves -contains $_.Clave) })
    foreach ($x in $m) { $x.Visto = $true }
    $cs = @($m | Where-Object { $_.Short }); $largos = @($m | Where-Object { -not $_.Short })
    $nota = @()
    if (@($m | Where-Object { $_.Nombre -match '(?i)^NO PUBLICAR' }).Count) { $nota += 'marcado NO PUBLICAR' }
    $pub = [bool]($v.youtube_url -or $v.publicado_en)
    if ($pub -and $v.estado -eq 'en_curso') { $nota += 'se está reeditando' }
    if ($pub -and -not $v.youtube_url) { $nota += 'falta el enlace' }
    if (-not $pub -and $v.estado -eq 'en_curso' -and @($largos | Where-Object { $_.Zona -eq 'listo' }).Count) { $nota += "ya hay un final en $($k.para_publicar)" }
    if (-not $pub -and @($largos | Where-Object { $_.Zona -eq 'subido' }).Count) { $nota += "está en $($k.publicados) sin anotar" }
    $nom = if ($v.nombre_final) { $v.nombre_final } else { $v.titulo }
    $fila = [pscustomobject][ordered]@{
      Video = $nom; Canal = $v.canal; Responsable = (Get-Responsable $v)
      Shorts = (Get-TextoShorts $v @($cs | Where-Object { $_.Zona -eq 'subido' }).Count @($cs | Where-Object { $_.Zona -eq 'listo' }).Count)
      Imagenes = (Get-TextoImagenes $v); Fecha = (Get-Dia $(if ($pub -and $v.publicado_en) { $v.publicado_en } else { $v.actualizado }))
      Computadora = "$($v.maquina)"; Enlace = "$($v.youtube_url)"; Nota = ($nota -join '; '); Id = $v.id
    }
    if ($pub) { $r.Publicados += $fila } elseif ($v.estado -eq 'en_curso') { $r.EnCurso += $fila } else { $r.Listos += $fila }
  }
  # Lo que está en las carpetas y no tiene ficha
  foreach ($g in ($arch | Where-Object { -not $_.Visto } | Group-Object { $_.Canal + '|' + $_.Clave })) {
    $largo = $g.Group | Where-Object { -not $_.Short } | Select-Object -First 1
    $p = if ($largo) { $largo } else { $g.Group[0] }
    $cs = @($g.Group | Where-Object { $_.Short })
    $nota = 'sin ficha'
    if ($p.Rel -match '\\Sin confirmar\\') { $nota += '; sin confirmar' }
    if ($p.Nombre -match '(?i)^NO PUBLICAR') { $nota += '; marcado NO PUBLICAR' }
    $fila = [pscustomobject][ordered]@{
      Video = $p.Nombre; Canal = $p.Canal; Responsable = 'sin registrar'
      Shorts = (Get-TextoShorts $null @($cs | Where-Object { $_.Zona -eq 'subido' }).Count @($cs | Where-Object { $_.Zona -eq 'listo' }).Count)
      Imagenes = 'sin registrar'; Fecha = ''; Computadora = ''; Enlace = ''; Nota = $nota; Id = ''
    }
    if (-not $largo) { $r.Sueltos += $fila } elseif ($largo.Zona -eq 'subido') { $r.Publicados += $fila } else { $r.Listos += $fila }
  }
  foreach ($n in 'EnCurso', 'Listos', 'Publicados', 'Sueltos') { $r.$n = @($r.$n | Sort-Object Canal, Video) }
  return $r
}
# Planilla .xlsx sin dependencias. $hojas: lista de @{ Nombre; Titulos; Filas (arrays de texto) }.
function Write-Xlsx([string]$path, $hojas) {
  Add-Type -AssemblyName System.IO.Compression
  $esc = { param($t) [Security.SecurityElement]::Escape(("$t" -replace '[\x00-\x08\x0B\x0C\x0E-\x1F]', '')) }
  $main = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'; $relNs = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships'; $pk = 'http://schemas.openxmlformats.org/package/2006'
  $cab = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
  $partes = [ordered]@{}
  $tipos = ''; $lista = ''; $rels = ''; $i = 0
  foreach ($h in $hojas) {
    $i++
    $anchos = @(for ($c = 0; $c -lt $h.Titulos.Count; $c++) { $mx = (@($h.Titulos[$c]) + @($h.Filas | ForEach-Object { $_[$c] }) | ForEach-Object { "$_".Length } | Measure-Object -Maximum).Maximum; [Math]::Min(70, $mx + 3) })
    $sb = New-Object Text.StringBuilder
    [void]$sb.Append("$cab<worksheet xmlns=`"$main`"><sheetViews><sheetView workbookViewId=`"0`"><pane ySplit=`"1`" topLeftCell=`"A2`" activePane=`"bottomLeft`" state=`"frozen`"/></sheetView></sheetViews><cols>")
    for ($c = 0; $c -lt $anchos.Count; $c++) { [void]$sb.Append("<col min=`"$($c+1)`" max=`"$($c+1)`" width=`"$($anchos[$c])`" customWidth=`"1`"/>") }
    [void]$sb.Append('</cols><sheetData>')
    $n = 0
    foreach ($f in (, $h.Titulos + $h.Filas)) {
      $n++; [void]$sb.Append("<row r=`"$n`">")
      for ($c = 0; $c -lt $h.Titulos.Count; $c++) { [void]$sb.Append("<c r=`"$([char](65 + $c))$n`" t=`"inlineStr`" s=`"$(if ($n -eq 1) { 1 } else { 0 })`"><is><t xml:space=`"preserve`">$(& $esc $f[$c])</t></is></c>") }
      [void]$sb.Append('</row>')
    }
    [void]$sb.Append("</sheetData><autoFilter ref=`"A1:$([char](64 + $h.Titulos.Count))$n`"/></worksheet>")
    $partes["xl/worksheets/sheet$i.xml"] = $sb.ToString()
    $tipos += "<Override PartName=`"/xl/worksheets/sheet$i.xml`" ContentType=`"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml`"/>"
    $lista += "<sheet name=`"$(& $esc $h.Nombre)`" sheetId=`"$i`" r:id=`"rId$i`"/>"
    $rels += "<Relationship Id=`"rId$i`" Type=`"$relNs/worksheet`" Target=`"worksheets/sheet$i.xml`"/>"
  }
  $partes['[Content_Types].xml'] = "$cab<Types xmlns=`"$pk/content-types`"><Default Extension=`"rels`" ContentType=`"application/vnd.openxmlformats-package.relationships+xml`"/><Default Extension=`"xml`" ContentType=`"application/xml`"/><Override PartName=`"/xl/workbook.xml`" ContentType=`"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml`"/><Override PartName=`"/xl/styles.xml`" ContentType=`"application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml`"/>$tipos</Types>"
  $partes['_rels/.rels'] = "$cab<Relationships xmlns=`"$pk/relationships`"><Relationship Id=`"rId1`" Type=`"$relNs/officeDocument`" Target=`"xl/workbook.xml`"/></Relationships>"
  $partes['xl/workbook.xml'] = "$cab<workbook xmlns=`"$main`" xmlns:r=`"$relNs`"><sheets>$lista</sheets></workbook>"
  $partes['xl/_rels/workbook.xml.rels'] = "$cab<Relationships xmlns=`"$pk/relationships`">$rels<Relationship Id=`"rId$($i+1)`" Type=`"$relNs/styles`" Target=`"styles.xml`"/></Relationships>"
  $partes['xl/styles.xml'] = "$cab<styleSheet xmlns=`"$main`"><fonts count=`"2`"><font><sz val=`"11`"/><name val=`"Arial`"/></font><font><b/><sz val=`"11`"/><name val=`"Arial`"/></font></fonts><fills count=`"3`"><fill><patternFill patternType=`"none`"/></fill><fill><patternFill patternType=`"gray125`"/></fill><fill><patternFill patternType=`"solid`"><fgColor rgb=`"FFE7E6E6`"/></patternFill></fill></fills><borders count=`"1`"><border/></borders><cellStyleXfs count=`"1`"><xf/></cellStyleXfs><cellXfs count=`"2`"><xf fontId=`"0`" fillId=`"0`" applyFont=`"1`"/><xf fontId=`"1`" fillId=`"2`" applyFont=`"1`" applyFill=`"1`"/></cellXfs></styleSheet>"
  $ms = New-Object IO.MemoryStream
  $zip = New-Object IO.Compression.ZipArchive($ms, [IO.Compression.ZipArchiveMode]::Create, $true)
  foreach ($p in $partes.Keys) {
    $st = $zip.CreateEntry($p).Open(); $b = (New-Object Text.UTF8Encoding $false).GetBytes($partes[$p]); $st.Write($b, 0, $b.Length); $st.Dispose()
  }
  $zip.Dispose()
  [IO.File]::WriteAllBytes($path, $ms.ToArray())
}

function Get-NotaPendiente($p) {
  if ($null -eq $p.Cambios) { return 'archivado; no pude comparar con Drive' }
  if ($p.Cambios -gt 0) { return "$($p.Cambios) cambio(s) sin archivar" }
  return 'falta borrar lo local'
}
function Get-Pendientes($cfg) {
  $rutas = @()
  foreach ($c in Get-Canales) {
    $base = Join-Path $cfg.LocalRoot $c.nombre
    if (Test-Path -LiteralPath $base) { $rutas += @(Get-ChildItem -LiteralPath $base -Directory | ForEach-Object { $_.FullName }) }
  }
  if (Test-Drive $cfg) {
    foreach ($cf in Get-ChildItem -LiteralPath (Get-CatalogoDir $cfg) -Filter '*.json' -File -ErrorAction SilentlyContinue) {
      $a = (Read-Json $cf.FullName).adoptado_de
      if ($a -and (Test-Path -LiteralPath $a)) { $rutas += $a.TrimEnd('\') }
    }
  }
  foreach ($r in ($rutas | Sort-Object -Unique)) {
    $v = Read-Json (Join-Path $r 'video.json')
    if ($v -and $v.estado -eq 'archivado') { New-Pendiente $cfg $v $r }
  }
}
function Show-Recordatorio($pendientes) {
  $todos = @($pendientes | Where-Object { $_ })
  $frenados = @($todos | Where-Object { $_.Cambios -ne 0 })
  if ($frenados.Count -gt 0) {
    Write-Host ""
    Write-Host "NO BORRAR TODAVÍA: hay copias locales con cosas que no están en el archivo de Drive." -ForegroundColor Yellow
    foreach ($x in $frenados) { Write-Host ("  {0}  {1}  {2}" -f $x.Id, (Get-NotaPendiente $x), $x.Ruta) }
    Write-Host "  Ver cuáles son: produccion.ps1 liberar -Ruta <carpeta>  (sin -Confirmar). Para guardarlos: volver a archivar."
  }
  $p = @($todos | Where-Object { $_.Cambios -eq 0 })
  if ($p.Count -eq 0) { return }
  Write-Host ""
  Write-Host ("RECORDATORIO: falta borrar la copia local de {0} proyecto(s) ya archivado(s). Se recuperan {1}." -f $p.Count, (Format-Tam ($p | Measure-Object Bytes -Sum).Sum)) -ForegroundColor Yellow
  foreach ($x in $p) {
    $cuando = if ($x.Desde -le (Get-Date)) { 'ya se puede' } else { 'desde {0:HH:mm} del {0:dd/MM}' -f $x.Desde }
    Write-Host ("  {0}  {1}  ({2})  {3}" -f $x.Id, (Format-Tam $x.Bytes), $cuando, $x.Ruta)
  }
  Write-Host "  Con el sí del usuario: produccion.ps1 liberar -Ruta <carpeta> -Confirmar"
}

# Avisa si esta copia de la skill es distinta de la maestra, o si alguien sigue usando la estructura vieja de Drive.
function Show-Avisos($cfg) {
  if (-not (Test-Drive $cfg)) { return }
  $est = Get-Estructura
  $maestra = Join-Path $cfg.DriveRoot $est.skill
  foreach ($f in @('scripts\produccion.ps1', 'canales.json', 'estructura.json', 'SKILL.md')) {
    $m = Join-Path $maestra $f; $l = Join-Path $SkillDir $f
    if ((Test-Path -LiteralPath $m) -and (Test-Path -LiteralPath $l) -and (Get-FileHash -LiteralPath $m).Hash -ne (Get-FileHash -LiteralPath $l).Hash) {
      Write-Host ""
      Write-Host "AVISO: esta copia de la skill no es igual a la maestra de Drive. Para actualizarla:" -ForegroundColor Yellow
      Write-Host "  powershell -ExecutionPolicy Bypass -File `"$maestra\scripts\instalar.ps1`""
      break
    }
  }
  $viejas = @($est.vieja | Where-Object { $_ -and (Test-Path -LiteralPath (Join-Path $cfg.DriveRoot $_)) })
  if ($viejas.Count -gt 0) {
    Write-Host ""
    Write-Host ("AVISO: en Drive reapareció una carpeta de la estructura vieja ({0}). Alguna computadora tiene la skill sin actualizar." -f ($viejas -join ', ')) -ForegroundColor Yellow
    Write-Host "  Hay que correr instalar.ps1 ahí y pasar a su lugar lo que haya quedado en esa carpeta. No la borres sin mirar qué tiene."
  }
}
# Cosas de la carpeta temporal con más de 30 días. Solo avisa.
function Show-Temp($cfg) {
  $base = Get-DrivePath $cfg 'temp'
  if (-not (Test-Path -LiteralPath $base)) { return }
  $viejos = @()
  foreach ($x in Get-ChildItem -LiteralPath $base | Where-Object { $_.Name -ne 'desktop.ini' }) {
    $arch = if ($x.PSIsContainer) { @((Get-Contenido $x.FullName -IgnorarErrores).Archivos | Where-Object { $_.Name -ne 'desktop.ini' }) } else { @($x) }
    if ($arch.Count -eq 0) { continue }
    $ult = @($arch | ForEach-Object { $_.LastWriteTime; $_.CreationTime } | Sort-Object -Descending)[0]
    $dias = [int]((Get-Date) - $ult).TotalDays
    if ($dias -gt 30) { $viejos += [pscustomobject]@{ Nombre = $x.Name; Bytes = ($arch | Measure-Object Length -Sum).Sum; Dias = $dias } }
  }
  if ($viejos.Count -eq 0) { return }
  Write-Host ""
  Write-Host ("TEMPORALES: {0} cosa(s) en '{1}' con más de 30 días ({2}). Preguntar si se borran o se guardan en su canal." -f $viejos.Count, (Get-Estructura).temp, (Format-Tam ($viejos | Measure-Object Bytes -Sum).Sum)) -ForegroundColor Yellow
  foreach ($x in ($viejos | Sort-Object Bytes -Descending)) { Write-Host ("  {0}  {1}  ({2} días)" -f $x.Nombre, (Format-Tam $x.Bytes), $x.Dias) }
}

function Get-Proyecto([string]$ruta) {
  if (-not $ruta) { Stop-Error 'Falta -Ruta (carpeta del proyecto).' }
  $full = (Resolve-Path -LiteralPath $ruta -ErrorAction SilentlyContinue)
  if (-not $full) { Stop-Error "No existe la carpeta '$ruta'." }
  $full = $full.ProviderPath.TrimEnd('\')
  $v = Read-Json (Join-Path $full 'video.json')
  if (-not $v) { Stop-Error "La carpeta no tiene video.json. Si es un proyecto viejo, usá: produccion.ps1 adoptar -Ruta `"$full`" -Canal <canal>" }
  return @{ Ruta = $full; Video = $v }
}

function New-Id($canalObj, [string]$titulo, [string]$base) {
  $id0 = '{0}-{1}-{2}' -f $canalObj.codigo, (Get-Date -Format 'yyyyMMdd'), (Get-Slug $titulo)
  $id = $id0; $i = 2
  while (Test-Path -LiteralPath (Join-Path $base $id)) { $id = "$id0-$i"; $i++ }
  return $id
}

function New-VideoJson($cfg, $canalObj, [string]$id, [string]$titulo) {
  $ahora = Get-Ahora
  return [pscustomobject][ordered]@{
    id = $id; canal = $canalObj.nombre; titulo = $titulo; autor = $cfg.Autor; maquina = $cfg.Maquina
    estado = 'en_curso'; ubicacion = "local:$($cfg.Maquina)"; creado = $ahora; actualizado = $ahora
    archivado_en = $null; ruta_drive = $null; youtube_url = $null; notas = ''
  }
}

# ---------- clasificación de un proyecto ----------
function Get-Plan([string]$root, [string[]]$finales, $cfg, $crudos) {
  $archivos = New-Object System.Collections.ArrayList
  $basura = New-Object System.Collections.ArrayList
  $intermedios = New-Object System.Collections.ArrayList
  $stack = New-Object System.Collections.Stack
  $stack.Push($root)
  while ($stack.Count -gt 0) {
    $d = $stack.Pop()
    foreach ($sub in [IO.Directory]::EnumerateDirectories($d)) {
      $name = [IO.Path]::GetFileName($sub)
      $di = New-Object IO.DirectoryInfo $sub
      $rel = Get-Rel $root $sub
      if (Test-Enlace $di) {
        [void]$basura.Add([pscustomobject]@{ Ruta = "$rel\ (enlace)"; Bytes = 0 }); continue
      }
      if (($BasuraDirs -contains $name) -or (Test-Patron $name $BasuraDirPatrones) -or (Test-Path -LiteralPath (Join-Path $sub 'pyvenv.cfg'))) {
        [void]$basura.Add([pscustomobject]@{ Ruta = "$rel\"; Bytes = (Get-DirSize $sub) }); continue
      }
      if ($IntermedioDirs -contains $name) {
        [void]$intermedios.Add([pscustomobject]@{ Ruta = "$rel\"; Bytes = (Get-DirSize $sub); Full = $sub }); continue
      }
      $stack.Push($sub)
    }
    foreach ($f in [IO.Directory]::EnumerateFiles($d)) {
      $fi = New-Object IO.FileInfo $f
      $rel = Get-Rel $root $f
      if ($rel -ieq 'video.json') { continue }
      if (Test-Patron $fi.Name $BasuraArchivos) { [void]$basura.Add([pscustomobject]@{ Ruta = $rel; Bytes = $fi.Length }); continue }
      [void]$archivos.Add([pscustomobject]@{ Ruta = $rel; Full = $fi.FullName; Bytes = $fi.Length; Tipo = 'proyecto' })
    }
  }

  # Finales: los pasados por -Final, o lo que haya en 06_final / final
  $finFull = @()
  if ($finales) {
    # Con "powershell -File", varios finales llegan como un solo texto separado por comas.
    $lista = foreach ($f in $finales) {
      $p = if ([IO.Path]::IsPathRooted($f)) { $f } else { Join-Path $root $f }
      if ($f -notmatch ',' -or (Test-Path -LiteralPath $p)) { $f } else { $f -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ } }
    }
    foreach ($f in $lista) {
      $p = if ([IO.Path]::IsPathRooted($f)) { $f } else { Join-Path $root $f }
      if (-not (Test-Path -LiteralPath $p)) { Stop-Error "No existe el final '$f'." }
      $finFull += (Resolve-Path -LiteralPath $p).ProviderPath
    }
  } else {
    foreach ($a in $archivos) {
      $top = ($a.Ruta -split '\\')[0]
      if (($top -ieq '06_final' -or $top -ieq 'final') -and ($a.Ruta -match '\\')) { $finFull += $a.Full }
    }
  }
  foreach ($ff in $finFull) {
    $ya = $archivos | Where-Object { $_.Full -ieq $ff }
    if ($ya) { foreach ($y in $ya) { $y.Tipo = 'final' } }
    else {
      $fi = New-Object IO.FileInfo $ff
      [void]$archivos.Add([pscustomobject]@{ Ruta = (Get-Rel $root $ff); Full = $ff; Bytes = $fi.Length; Tipo = 'final' })
    }
  }

  # Archivos que ya están en Drive (crudos de cámara): no se vuelven a subir
  if ($crudos -and $crudos.Count -gt 0) {
    foreach ($a in $archivos) {
      if ($a.Tipo -ne 'proyecto' -or $a.Bytes -lt 10MB) { continue }
      $k = ([IO.Path]::GetFileName($a.Full)).ToLowerInvariant() + '|' + $a.Bytes
      if ($crudos.ContainsKey($k)) { $a.Tipo = 'en_drive'; Set-Prop $a 'Origen' $crudos[$k] }
    }
  }
  $limite = [int64]$cfg.PesadoMB * 1MB
  $n = 0
  $pesados = @()
  foreach ($a in ($archivos | Sort-Object Bytes -Descending)) {
    if ($a.Tipo -eq 'proyecto' -and $a.Bytes -ge $limite) { $n++; $a.Tipo = 'pesado'; Set-Prop $a 'Num' $n; $pesados += $a }
  }
  return @{ EnDrive = @($archivos | Where-Object { $_.Tipo -eq 'en_drive' }); Archivos = $archivos; Basura = $basura; Intermedios = $intermedios; Pesados = $pesados; Finales = @($archivos | Where-Object { $_.Tipo -eq 'final' }) }
}

# Qué hay en la carpeta local que no está igual en el archivo de Drive. No mira la caché (se regenera).
# Rápido: compara tamaño y calcula el hash solo de lo tocado después de archivar. -Completo: hash de todo (antes de borrar).
function Get-Cambios($cfg, [string]$root, $man, [switch]$Completo) {
  $desde = (Get-Fecha $man.archivado_en).AddSeconds(1)  # se guarda sin fracciones de segundo
  $enManifiesto = @{}
  foreach ($a in $man.archivos) { $enManifiesto[$a.ruta.ToLowerInvariant()] = $a }
  $omitidos = @{}
  foreach ($a in @($man.no_subido.pesados_omitidos | Where-Object { $_ })) { $omitidos[$a.ruta.ToLowerInvariant()] = $a }
  $plan = Get-Plan $root $null $cfg $null
  $lista = @($plan.Archivos | ForEach-Object { [pscustomobject]@{ Full = $_.Full; Inter = $false } })
  foreach ($i in $plan.Intermedios) {
    foreach ($f in (Get-Contenido $i.Full).Archivos) {
      if (-not (Test-Patron $f.Name $BasuraArchivos)) { $lista += [pscustomobject]@{ Full = $f.FullName; Inter = $true } }
    }
  }
  foreach ($x in $lista) {
    $fi = New-Object IO.FileInfo $x.Full
    $rel = Get-Rel $root $x.Full
    $k = $rel.ToLowerInvariant()
    $tocado = $fi.LastWriteTime -gt $desde
    $motivo = $null
    if ($enManifiesto.ContainsKey($k)) {
      $m = $enManifiesto[$k]
      if ($fi.Length -ne [int64]$m.bytes) { $motivo = 'modificado' }
      elseif (-not $m.sha256) { if ($tocado) { $motivo = 'modificado' } }
      elseif (($Completo -or $tocado) -and (Get-FileHash -LiteralPath $x.Full -Algorithm SHA256).Hash -ne $m.sha256) { $motivo = 'modificado' }
    } elseif ($omitidos.ContainsKey($k)) {
      if ($tocado -or $fi.Length -ne [int64]$omitidos[$k].bytes) { $motivo = 'modificado' }
    } elseif ($x.Inter) {
      # Los renders intermedios no se suben; solo avisa de los hechos después de archivar.
      if ($tocado -or $fi.CreationTime -gt $desde) { $motivo = 'render nuevo' }
    } else { $motivo = 'nuevo' }
    if ($motivo) { [pscustomobject]@{ Ruta = $rel; Motivo = $motivo; Bytes = $fi.Length } }
  }
}

function Get-Candidatos([string]$root) {
  Get-ChildItem -LiteralPath $root -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $VideoExt -contains $_.Extension.ToLowerInvariant() -and $_.FullName -notmatch '\\node_modules\\' } |
    Sort-Object LastWriteTime -Descending | Select-Object -First 10
}

function Get-Destino($cfg, $v, [string]$marca) {
  $ya = Get-RutaDrive $cfg $v
  if ($ya -and (Test-Path -LiteralPath (Join-Path $cfg.DriveRoot $ya))) { return (Join-Path $cfg.DriveRoot $ya) }
  $c = Get-CanalPorNombre $v.canal
  if ($marca) { return (Join-Path (Join-Path (Get-CanalDir $cfg $c 'marca') $marca) (Get-NombreFinal $v)) }
  $anio = (Get-Fecha $v.creado).Year
  return (Join-Path (Get-CanalDir $cfg $c 'proyectos') ("{0}\{1}" -f $anio, $v.id))
}
function Get-NombreFinal($v) {
  if ($v.nombre_final) { return $v.nombre_final }
  return (Get-NombreLimpio $v.titulo)
}
# Dónde va cada final: fuera del proyecto, con un nombre claro, en '1 Para publicar' o '2 Publicados' del canal.
# Devuelve ruta local -> ruta relativa en Drive. Las piezas de marca quedan en su carpeta (devuelve vacío).
function Get-RutasFinales($cfg, $v, $plan, [string]$dest, [bool]$publicado) {
  $mapa = @{}
  $c = Get-CanalPorNombre $v.canal
  $marcaDir = (Get-CanalDir $cfg $c 'marca') + '\'
  if ($dest.StartsWith($marcaDir, [StringComparison]::OrdinalIgnoreCase)) { return $mapa }
  $nombre = Get-NombreFinal $v
  $previos = @{}; $enProyecto = @{}
  $man = Read-Json (Join-Path $dest '_archivo.json')
  if ($man) { foreach ($a in $man.archivos) { if (-not $a.final) { $enProyecto[$a.ruta.ToLowerInvariant()] = $true } elseif ($a -and $a.origen) { $o = Find-Origen $cfg $a $v.canal; $previos[$a.ruta.ToLowerInvariant()] = if ($o) { $o } else { $a.origen } } } }
  $usados = @{}
  foreach ($o in $previos.Values) { $usados[$o.ToLowerInvariant()] = $true }
  # Una sola miniatura sale con el nombre del video; las variantes quedan en 06_final del proyecto.
  $img = @('.jpg', '.jpeg', '.png', '.webp')
  $mini = $null
  if (@($previos.Keys | Where-Object { $img -contains [IO.Path]::GetExtension($_) }).Count -eq 0) {
    $mini = $plan.Finales | Where-Object { $img -contains [IO.Path]::GetExtension($_.Full).ToLowerInvariant() -and -not $enProyecto.ContainsKey($_.Ruta.ToLowerInvariant()) } |
      Sort-Object @{ Expression = { $l = Split-Path -Leaf $_.Full; if ($l -match '(?i)variante|placa|borrador') { 3 } elseif ($l -match '(?i)youtube|final|elegida') { 0 } elseif ($l -match '(?i)mini|thumb') { 1 } else { 2 } } }, @{ Expression = 'Bytes'; Descending = $true } | Select-Object -First 1
  }
  foreach ($f in ($plan.Finales | Sort-Object Bytes -Descending)) {
    $k = $f.Ruta.ToLowerInvariant()
    if ($enProyecto.ContainsKey($k)) { continue }  # al archivarlo antes quedó en el proyecto: sigue ahí
    if (($img -contains [IO.Path]::GetExtension($k)) -and -not $previos.ContainsKey($k) -and -not ($mini -and $mini.Full -eq $f.Full)) { continue }
    if ($previos.ContainsKey($k)) { $mapa[$f.Full] = $previos[$k]; continue }  # ya archivado antes: se actualiza donde está
    $leaf = [IO.Path]::GetFileNameWithoutExtension($f.Full); $ext = [IO.Path]::GetExtension($f.Full).ToLowerInvariant()
    $short = $leaf -match '(?i)short[-_ ]*(\d+)'
    $n = if ($short) { "$nombre - Short $($Matches[1])" } else { $nombre }
    # Un short nuevo de un video ya archivado todavía no está subido, aunque el largo sí: va a '1 Para publicar' salvo que se pase -Publicado.
    $listo = $publicado -and (-not $short -or $previos.Count -eq 0 -or $script:Publicado)
    $carpeta = if (-not $listo) { Get-CanalDir $cfg $c 'para_publicar' } else { Join-Path (Get-CanalDir $cfg $c 'publicados') $(if ($short) { 'Shorts' } else { 'Largos' }) }
    foreach ($cand in @($n, "$n - $(Get-NombreLimpio $leaf)") + @(2..99 | ForEach-Object { "$n ($_)" })) {
      $p = Join-Path $carpeta ($cand + $ext); $rel = Get-Rel $cfg.DriveRoot $p
      if ($usados.ContainsKey($rel.ToLowerInvariant())) { continue }
      if ((Test-Path -LiteralPath $p) -and -not ((Get-Item -LiteralPath $p).Length -eq $f.Bytes -and (Get-FileHash -LiteralPath $p).Hash -eq (Get-FileHash -LiteralPath $f.Full).Hash)) { continue }  # es de otro video
      $usados[$rel.ToLowerInvariant()] = $true; $mapa[$f.Full] = $rel; break
    }
    if (-not $mapa.ContainsKey($f.Full)) { Stop-Error "No encontré un nombre libre en Drive para $($f.Ruta). Probá con -Nombre." }
  }
  return $mapa
}

function Show-Plan($proy, $plan, $cfg, [string]$destino, $rutas) {
  $v = $proy.Video
  Write-Host ""
  Write-Host "Proyecto: $($v.id)  ($($v.canal), $($v.estado))"
  Write-Host "Carpeta:  $($proy.Ruta)"
  Write-Host "Destino:  $destino"
  Write-Host ""
  Write-Host "FINAL(ES):" -ForegroundColor Cyan
  if ($plan.Finales.Count -eq 0) { Write-Host "  (ninguno)" -ForegroundColor Yellow }
  foreach ($f in $plan.Finales) {
    Write-Host ("  {0}  {1}" -f $f.Ruta, (Format-Tam $f.Bytes))
    if ($rutas -and $rutas.ContainsKey($f.Full)) { Write-Host ("      ->  {0}" -f $rutas[$f.Full]) }
    elseif ($rutas) { Write-Host "      ->  queda en la carpeta del proyecto" }
  }
  $livianos = @($plan.Archivos | Where-Object { $_.Tipo -eq 'proyecto' })
  $tl = ($livianos | Measure-Object Bytes -Sum).Sum
  Write-Host ("SE SUBE (proyecto y assets livianos): {0} archivos, {1}" -f $livianos.Count, (Format-Tam $tl)) -ForegroundColor Cyan
  if ($plan.EnDrive.Count -gt 0) {
    $te = ($plan.EnDrive | Measure-Object Bytes -Sum).Sum
    Write-Host ("YA ESTÁN EN DRIVE (crudos), no se vuelven a subir: {0} archivos, {1}" -f $plan.EnDrive.Count, (Format-Tam $te)) -ForegroundColor Cyan
    foreach ($e in $plan.EnDrive) { Write-Host ("  {0}  ->  {1}" -f $e.Ruta, $e.Origen) }
  }
  if ($plan.Pesados.Count -gt 0) {
    Write-Host ("PESADOS (>= {0} MB), hay que decidir:" -f $cfg.PesadoMB) -ForegroundColor Yellow
    foreach ($p in $plan.Pesados) { Write-Host ("  [{0}] {1}  {2}" -f $p.Num, $p.Ruta, (Format-Tam $p.Bytes)) }
  }
  $inter = @($plan.Intermedios | Where-Object { $_.Bytes -gt 0 })
  if ($inter.Count -gt 0) {
    Write-Host "NO SE SUBE, renders intermedios (se regeneran desde el proyecto):" -ForegroundColor DarkGray
    foreach ($i in $inter) { Write-Host ("  {0}  {1}" -f $i.Ruta, (Format-Tam $i.Bytes)) -ForegroundColor DarkGray }
  }
  if ($plan.Basura.Count -gt 0) {
    $tb = ($plan.Basura | Measure-Object Bytes -Sum).Sum
    Write-Host ("NO SE SUBE, basura/caché: {0} elementos, {1}" -f $plan.Basura.Count, (Format-Tam $tb)) -ForegroundColor DarkGray
    foreach ($b in ($plan.Basura | Sort-Object Bytes -Descending | Select-Object -First 8)) { Write-Host ("  {0}  {1}" -f $b.Ruta, (Format-Tam $b.Bytes)) -ForegroundColor DarkGray }
  }
  Write-Host ""
}

function Copy-Verificado([string]$src, [string]$dst) {
  $dir = Split-Path -Parent $dst
  if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  $hs = (Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash
  if (Test-Path -LiteralPath $dst) {
    if ((Get-Item -LiteralPath $dst).Length -eq (Get-Item -LiteralPath $src).Length -and (Get-FileHash -LiteralPath $dst -Algorithm SHA256).Hash -eq $hs) {
      return @{ Hash = $hs; Estado = 'ya estaba' }
    }
  }
  # Con otro nombre: se copia aparte y recién toma el nombre definitivo cuando está verificada (robocopy no renombra).
  if ((Split-Path -Leaf $src) -ine (Split-Path -Leaf $dst)) {
    $tmp = "$dst.parcial"
    Copy-Item -LiteralPath $src -Destination $tmp -Force
    if ((Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash -ne $hs) { Remove-Item -LiteralPath $tmp -Force; throw "La copia de $src no coincide (hash distinto)." }
    if (Test-Path -LiteralPath $dst) { Remove-Item -LiteralPath $dst -Force }
    [IO.File]::Move($tmp, $dst)
    return @{ Hash = $hs; Estado = 'copiado' }
  }
  $len = (Get-Item -LiteralPath $src).Length
  if ($len -gt 50MB) {
    $null = & robocopy (Split-Path -Parent $src) $dir (Split-Path -Leaf $src) /Z /IS /IT /R:3 /W:5 /NFL /NDL /NJH /NJS /NP
    if ($LASTEXITCODE -ge 8) { throw "robocopy falló ($LASTEXITCODE) copiando $src" }
  } else {
    Copy-Item -LiteralPath $src -Destination $dst -Force
  }
  $hd = (Get-FileHash -LiteralPath $dst -Algorithm SHA256).Hash
  if ($hd -ne $hs) { throw "La copia de $src no coincide (hash distinto)." }
  return @{ Hash = $hs; Estado = 'copiado' }
}

# ---------- comandos ----------
switch ($Comando) {

  'configurar' {
    if (-not $LocalRoot) { Stop-Error 'Falta -LocalRoot (ej: C:\Produccion).' }
    if (-not $Autor) { Stop-Error 'Falta -Autor (iniciales, ej: RA).' }
    if (-not $DriveRoot) { $DriveRoot = Find-DriveRoot }
    if (-not $DriveRoot) { Stop-Error 'No encuentro Google Drive (G:\Mi unidad). Instalá Drive para escritorio en modo Transmitir, o pasá -DriveRoot.' }
    $cfg = [pscustomobject][ordered]@{
      LocalRoot = $LocalRoot.TrimEnd('\'); DriveRoot = $DriveRoot.TrimEnd('\'); Autor = $Autor.ToUpperInvariant()
      Maquina = $env:COMPUTERNAME; PesadoMB = 500; HorasAntesDeLiberar = 6
    }
    Write-Json $cfg $ConfigPath
    $est = Get-Estructura
    foreach ($c in Get-Canales) {
      New-Item -ItemType Directory -Force -Path (Join-Path $cfg.LocalRoot $c.nombre) | Out-Null
      $k = $est.canal
      foreach ($sub in @($k.para_publicar, "$($k.publicados)\Largos", "$($k.publicados)\Shorts", $k.marca, $k.guiones, $k.crudos, $k.proyectos) | ForEach-Object { "$($c.drive)\$_" }) {
        $p = Join-Path $cfg.DriveRoot $sub
        if (-not (Test-Path -LiteralPath $p)) { New-Item -ItemType Directory -Force -Path $p | Out-Null; Write-Host "  creada en Drive: $sub" }
      }
    }
    foreach ($sub in @($est.temp, $est.catalogo)) {
      $p = Join-Path $cfg.DriveRoot $sub
      if (-not (Test-Path -LiteralPath $p)) { New-Item -ItemType Directory -Force -Path $p | Out-Null; Write-Host "  creada en Drive: $sub" }
    }
    Write-Host "Listo. Config guardada en $ConfigPath"
    Write-Host "  Local: $($cfg.LocalRoot)"
    Write-Host "  Drive: $($cfg.DriveRoot)"
    Write-Host "  Autor: $($cfg.Autor) en $($cfg.Maquina)"
  }

  'nuevo' {
    $cfg = Get-Cfg
    $quien = if ($Responsable) { Resolve-Persona $Responsable }
    if (-not $Titulo) { Stop-Error 'Falta -Titulo.' }
    $c = Resolve-Canal $Canal
    $base = Join-Path $cfg.LocalRoot $c.nombre
    New-Item -ItemType Directory -Force -Path $base | Out-Null
    $vid = New-Id $c $Titulo $base
    $dir = Join-Path $base $vid
    foreach ($s in $Subcarpetas) { New-Item -ItemType Directory -Force -Path (Join-Path $dir $s) | Out-Null }
    $v = New-VideoJson $cfg $c $vid $Titulo
    if ($quien) { Set-Prop $v 'responsable' $quien }
    Write-Json $v (Join-Path $dir 'video.json')
    Save-Catalogo $cfg $v
    Write-Host "Creado: $dir"
    Show-Avisos $cfg
    Show-Recordatorio (Get-Pendientes $cfg)
  }

  'adoptar' {
    $cfg = Get-Cfg
    $quien = if ($Responsable) { Resolve-Persona $Responsable }
    if (-not $Ruta -or -not (Test-Path -LiteralPath $Ruta)) { Stop-Error 'Falta -Ruta o no existe.' }
    $full = (Resolve-Path -LiteralPath $Ruta).ProviderPath.TrimEnd('\')
    if (Test-Path -LiteralPath (Join-Path $full 'video.json')) { Stop-Error 'Esa carpeta ya tiene video.json.' }
    $c = Resolve-Canal $Canal
    if (-not $Titulo) { $Titulo = Split-Path -Leaf $full }
    $vid = New-Id $c $Titulo (Join-Path $cfg.LocalRoot $c.nombre)
    $v = New-VideoJson $cfg $c $vid $Titulo
    if ($quien) { Set-Prop $v 'responsable' $quien }
    Set-Prop $v 'adoptado_de' $full
    Write-Json $v (Join-Path $full 'video.json')
    Save-Catalogo $cfg $v
    Write-Host "Adoptado como $vid (la carpeta queda donde está: $full)"
  }

  'estado' {
    $cfg = Get-Cfg
    if ($Todos) {
      if (-not (Test-Drive $cfg)) { Stop-Error 'Drive no disponible.' }
      $items = Get-ChildItem -LiteralPath (Get-CatalogoDir $cfg) -Filter '*.json' -File | ForEach-Object { Read-Json $_.FullName }
      $items | Sort-Object { Get-Fecha $_.actualizado } -Descending | Format-Table id, canal, estado, autor, ubicacion, @{ n = 'actualizado'; e = { (Get-Fecha $_.actualizado).ToString('yyyy-MM-dd HH:mm') } } -AutoSize | Out-String -Width 200 | Write-Host
      exit 0
    }
    $filas = @()
    $pend = @()
    $vistas = @()
    foreach ($c in Get-Canales) {
      $base = Join-Path $cfg.LocalRoot $c.nombre
      if (-not (Test-Path -LiteralPath $base)) { continue }
      foreach ($d in Get-ChildItem -LiteralPath $base -Directory) {
        $vistas += $d.FullName
        $v = Read-Json (Join-Path $d.FullName 'video.json')
        $est = if ($v) { $v.estado } else { '(sin video.json)' }
        $ult = (Get-ChildItem -LiteralPath $d.FullName -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\node_modules\\' } | Measure-Object LastWriteTime -Maximum).Maximum
        $dias = if ($ult) { [int]((Get-Date) - $ult).TotalDays } else { $null }
        $nota = ''
        if ($v -and $v.estado -eq 'archivado') { $np = New-Pendiente $cfg $v $d.FullName; $nota = Get-NotaPendiente $np; $pend += $np }
        elseif ($dias -ne $null -and $dias -ge 14) { $nota = 'sin tocar hace 2+ semanas' }
        $filas += [pscustomobject]@{ Proyecto = $d.Name; Canal = $c.nombre; Estado = $est; Tamano = (Format-Tam (Get-DirSize $d.FullName)); DiasSinTocar = $dias; Nota = $nota }
      }
    }
    # Proyectos adoptados fuera de LocalRoot (carpetas viejas que quedaron donde estaban)
    if (Test-Drive $cfg) {
      foreach ($cf in Get-ChildItem -LiteralPath (Get-CatalogoDir $cfg) -Filter '*.json' -File -ErrorAction SilentlyContinue) {
        $v = Read-Json $cf.FullName
        if (-not $v.adoptado_de -or $v.estado -eq 'liberado' -or -not (Test-Path -LiteralPath $v.adoptado_de)) { continue }
        if ($vistas -contains $v.adoptado_de.TrimEnd('\')) { continue }  # adoptado dentro de LocalRoot: ya está en la lista
        $lv = Read-Json (Join-Path $v.adoptado_de 'video.json')
        if (-not $lv) { continue }
        $nota = 'fuera de la carpeta de producción'
        if ($lv.estado -eq 'archivado') { $np = New-Pendiente $cfg $lv $v.adoptado_de; $nota = Get-NotaPendiente $np; $pend += $np }
        $filas += [pscustomobject]@{ Proyecto = $v.adoptado_de; Canal = $v.canal; Estado = $lv.estado; Tamano = (Format-Tam (Get-DirSize $v.adoptado_de)); DiasSinTocar = $null; Nota = $nota }
      }
    }
    if ($filas.Count -eq 0) { Write-Host "No hay proyectos en $($cfg.LocalRoot)."; if (Test-Drive $cfg) { $null = Show-DifusionPendiente $cfg 5; Show-Temp $cfg }; Show-Avisos $cfg; exit 0 }
    $filas | Format-Table -AutoSize | Out-String -Width 200 | Write-Host
    $drive = [IO.Path]::GetPathRoot($cfg.LocalRoot)
    $libre = (New-Object IO.DriveInfo $drive).AvailableFreeSpace
    Write-Host ("Libre en {0} {1}" -f $drive, (Format-Tam $libre))
    Show-Recordatorio $pend
    if (Test-Drive $cfg) { $null = Show-DifusionPendiente $cfg 5; Show-Temp $cfg }
    Show-Avisos $cfg
  }

  'analizar' {
    $cfg = Get-Cfg
    $proy = Get-Proyecto $Ruta
    $plan = Get-Plan $proy.Ruta $Final $cfg (Get-IndiceCrudos $cfg)
    Sync-Ficha $cfg $proy.Video
    if ($Nombre) { Set-Prop $proy.Video 'nombre_final' (Get-NombreLimpio $Nombre) }
    $dest = '(Drive no disponible)'; $rutas = $null
    if (Test-Drive $cfg) {
      $dest = Get-Destino $cfg $proy.Video $Marca
      $rutas = Get-RutasFinales $cfg $proy.Video $plan $dest ([bool]($Publicado -or $proy.Video.youtube_url -or $proy.Video.publicado_en))
    }
    Show-Plan $proy $plan $cfg $dest $rutas
    if ($plan.Finales.Count -eq 0) {
      Write-Host "Falta definir el final. Videos candidatos (pasar con -Final):" -ForegroundColor Yellow
      foreach ($f in Get-Candidatos $proy.Ruta) { Write-Host ("  {0}  {1}  {2:yyyy-MM-dd HH:mm}" -f (Get-Rel $proy.Ruta $f.FullName), (Format-Tam $f.Length), $f.LastWriteTime) }
    }
  }

  'archivar' {
    $cfg = Get-Cfg
    if (-not (Test-Drive $cfg)) { Stop-Error "Drive no disponible en $($cfg.DriveRoot). ¿Está abierto Google Drive para escritorio?" }
    $proy = Get-Proyecto $Ruta
    $v = $proy.Video
    $plan = Get-Plan $proy.Ruta $Final $cfg (Get-IndiceCrudos $cfg)
    Sync-Ficha $cfg $v
    if ($Nombre) { Set-Prop $v 'nombre_final' (Get-NombreLimpio $Nombre) }
    $dest = Get-Destino $cfg $v $Marca
    $rutas = Get-RutasFinales $cfg $v $plan $dest ([bool]($Publicado -or $v.youtube_url -or $v.publicado_en))
    Show-Plan $proy $plan $cfg $dest $rutas

    if ($plan.Finales.Count -eq 0) {
      Write-Host "No se archivó: falta el final. Candidatos (pasar con -Final):" -ForegroundColor Yellow
      foreach ($f in Get-Candidatos $proy.Ruta) { Write-Host ("  {0}  {1}  {2:yyyy-MM-dd HH:mm}" -f (Get-Rel $proy.Ruta $f.FullName), (Format-Tam $f.Length), $f.LastWriteTime) }
      exit 2
    }
    # Decisión sobre pesados
    $incluir = @()
    if ($plan.Pesados.Count -gt 0) {
      switch -Regex ($Pesados) {
        '^preguntar$' { Write-Host "No se archivó: hay archivos pesados. Volvé a correr con -Pesados todos | ninguno | 1,3" -ForegroundColor Yellow; exit 2 }
        '^todos$' { $incluir = $plan.Pesados }
        '^ninguno$' { $incluir = @() }
        '^[0-9, ]+$' {
          $nums = $Pesados -split '[, ]+' | Where-Object { $_ } | ForEach-Object { [int]$_ }
          $incluir = @($plan.Pesados | Where-Object { $nums -contains $_.Num })
        }
        default { Stop-Error "Valor de -Pesados no válido: $Pesados" }
      }
    }
    $omitidos = @($plan.Pesados | Where-Object { $incluir -notcontains $_ })
    $subir = @($plan.Archivos | Where-Object { $_.Tipo -ne 'pesado' -and $_.Tipo -ne 'en_drive' }) + $incluir
    $total = ($subir | Measure-Object Bytes -Sum).Sum
    Write-Host ("Subiendo {0} archivos ({1}) a Drive..." -f $subir.Count, (Format-Tam $total)) -ForegroundColor Cyan

    $manifest = New-Object System.Collections.ArrayList
    $i = 0
    foreach ($a in $subir) {
      $i++
      if ($rutas.ContainsKey($a.Full)) {
        $r = Copy-Verificado $a.Full (Join-Path $cfg.DriveRoot $rutas[$a.Full])
        [void]$manifest.Add([pscustomobject][ordered]@{ ruta = $a.Ruta; bytes = $a.Bytes; sha256 = $r.Hash; tipo = 'en_drive'; origen = $rutas[$a.Full]; final = $true })
      } else {
        $r = Copy-Verificado $a.Full (Join-Path $dest $a.Ruta)
        [void]$manifest.Add([pscustomobject][ordered]@{ ruta = $a.Ruta; bytes = $a.Bytes; sha256 = $r.Hash; tipo = $a.Tipo })
      }
      Write-Host ("  [{0}/{1}] {2}  {3}  {4}" -f $i, $subir.Count, $a.Ruta, (Format-Tam $a.Bytes), $r.Estado)
    }

    foreach ($e in $plan.EnDrive) {
      [void]$manifest.Add([pscustomobject][ordered]@{ ruta = $e.Ruta; bytes = $e.Bytes; sha256 = $null; tipo = 'en_drive'; origen = $e.Origen })
    }
    $ahora = Get-Ahora
    Set-Prop $v 'estado' 'archivado'; Set-Prop $v 'archivado_en' $ahora; Set-Prop $v 'actualizado' $ahora
    Set-Prop $v 'ruta_drive' (Get-Rel $cfg.DriveRoot $dest); Set-Prop $v 'ubicacion' "drive + local:$($cfg.Maquina)"
    if (-not $Marca) { Update-Difusion $v $manifest }
    Write-Json $v (Join-Path $proy.Ruta 'video.json')
    Write-Json $v (Join-Path $dest 'video.json')
    Write-Json ([pscustomobject][ordered]@{
        id = $v.id; archivado_en = $ahora; maquina = $cfg.Maquina; autor = $cfg.Autor
        archivos = $manifest
        no_subido = [pscustomobject][ordered]@{
          pesados_omitidos = @($omitidos | ForEach-Object { [pscustomobject]@{ ruta = $_.Ruta; bytes = $_.Bytes } })
          intermedios = @($plan.Intermedios | ForEach-Object { [pscustomobject]@{ ruta = $_.Ruta; bytes = $_.Bytes } })
          basura_bytes = ($plan.Basura | Measure-Object Bytes -Sum).Sum
        }
      }) (Join-Path $dest '_archivo.json')
    Save-Catalogo $cfg $v

    foreach ($f in $plan.Finales) { if ($rutas.ContainsKey($f.Full)) { Write-Host "Final: $($rutas[$f.Full])" } }
    if (@($rutas.Values | Where-Object { $_ -like "*\$((Get-Estructura).canal.para_publicar)\*" }).Count -gt 0) {
      if ($v.youtube_url) {
        Write-Host "El video largo ya tiene su enlace. Cuando estén subidos los shorts: produccion.ps1 publicado -Id $($v.id)  (sin -Url, para no cambiar el del largo)"
      } else {
        Write-Host "Antes de publicarlo en YouTube: buscar videos propios relacionados para tarjetas y pantalla final (ver SKILL.md)."
        Write-Host "Cuando esté subido o programado: produccion.ps1 publicado -Id $($v.id) -Url <enlace>"
      }
    }
    Write-Host ""
    Write-Host "ARCHIVADO y verificado (SHA-256) en $dest" -ForegroundColor Green
    Write-Host "Todavía NO se borró nada local. Esperá que Drive termine de subir (ícono de Drive: 'Todo sincronizado')"
    Write-Host "antes de borrar."
    if (-not $Marca) { Show-Difusion $v }
    Show-Recordatorio (Get-Pendientes $cfg)
    Show-Avisos $cfg
  }

  'liberar' {
    $cfg = Get-Cfg
    if (-not (Test-Drive $cfg)) { Stop-Error 'Drive no disponible.' }
    $proy = Get-Proyecto $Ruta
    $v = $proy.Video
    if ($v.estado -ne 'archivado') { Stop-Error "El proyecto está '$($v.estado)', no 'archivado'. Archivalo primero." }
    Sync-Ficha $cfg $v
    Set-Prop $v 'ruta_drive' (Get-RutaDrive $cfg $v)
    $dest = Join-Path $cfg.DriveRoot $v.ruta_drive
    $man = Read-Json (Join-Path $dest '_archivo.json')
    if (-not $man) { Stop-Error "No encuentro el manifiesto en $dest." }
    $faltan = @(); $movidos = $false
    foreach ($a in $man.archivos) {
      if ($a.tipo -eq 'en_drive') {
        $o = Find-Origen $cfg $a $v.canal
        if (-not $o) { $faltan += $a.ruta } elseif ($o -ne $a.origen) { $a.origen = $o; $movidos = $true }
        continue
      }
      $p = Join-Path $dest $a.ruta
      if (-not (Test-Path -LiteralPath $p) -or (Get-Item -LiteralPath $p).Length -ne [int64]$a.bytes) { $faltan += $a.ruta }
    }
    if ($faltan.Count -gt 0) { Stop-Error ("En Drive faltan o difieren {0} archivos (ej: {1}). No se borra nada." -f $faltan.Count, $faltan[0]) }
    if ($movidos) { Write-Json $man (Join-Path $dest '_archivo.json') }  # alguien movió un final o un crudo a mano: se anota dónde está
    Write-Host "Comparando la carpeta local con lo archivado (puede tardar si hay videos grandes)..."
    $cambios = @(Get-Cambios $cfg $proy.Ruta $man -Completo)
    if ($cambios.Count -gt 0) {
      Write-Host ("Hay {0} archivo(s) que no están en el archivo de Drive, o cambiaron después de archivar:" -f $cambios.Count) -ForegroundColor Yellow
      foreach ($x in $cambios) { Write-Host ("  {0,-12}  {1}  {2}" -f $x.Motivo, $x.Ruta, (Format-Tam $x.Bytes)) }
      if (@($cambios | Where-Object { $_.Motivo -eq 'render nuevo' }).Count -gt 0) { Write-Host "Los 'render nuevo' están en carpetas de intermedios, que no se suben: si alguno sirve, movelo a 06_final antes de volver a archivar." -ForegroundColor Yellow }
      Stop-Error 'No se borra nada. Volvé a archivar el proyecto para guardar esos cambios (-Forzar no saltea este control).'
    }
    $horas = ((Get-Date) - (Get-Fecha $v.archivado_en)).TotalHours
    if ($horas -lt $cfg.HorasAntesDeLiberar -and -not $Forzar) {
      Stop-Error ("Se archivó hace {0:N1} h; espero {1} h para que Drive termine de subir. Si el ícono de Drive ya dice 'Todo sincronizado', usá -Forzar." -f $horas, $cfg.HorasAntesDeLiberar)
    }
    $tam = Get-DirSize $proy.Ruta
    Write-Host ("En Drive están los {0} archivos del manifiesto." -f @($man.archivos).Count)
    $po = @($man.no_subido.pesados_omitidos)
    if ($po.Count -gt 0) { Write-Host ("OJO: se pierden {0} archivos pesados que decidieron no subir:" -f $po.Count) -ForegroundColor Yellow; $po | ForEach-Object { Write-Host "  $($_.ruta)" } }
    Write-Host ("Se borra la carpeta local {0} ({1}), incluidos intermedios y caché. No va a la papelera." -f $proy.Ruta, (Format-Tam $tam))
    if (-not $Confirmar) { Write-Host "Nada borrado. Para hacerlo, repetí con -Confirmar." -ForegroundColor Yellow; exit 2 }
    Write-Json $v (Join-Path $dest 'video.json')
    try { Remove-Carpeta $proy.Ruta }
    catch { Stop-Error "No se pudo borrar toda la carpeta (¿algún programa la está usando?): $($_.Exception.Message) Lo archivado sigue en Drive." }
    $ahora = Get-Ahora
    Set-Prop $v 'estado' 'liberado'; Set-Prop $v 'ubicacion' 'drive'; Set-Prop $v 'actualizado' $ahora; Set-Prop $v 'liberado_en' $ahora
    Write-Json $v (Join-Path $dest 'video.json')
    Save-Catalogo $cfg $v
    Write-Host ("Liberado: {0} recuperados en disco." -f (Format-Tam $tam)) -ForegroundColor Green
  }

  'recuperar' {
    $cfg = Get-Cfg
    if (-not (Test-Drive $cfg)) { Stop-Error 'Drive no disponible.' }
    if (-not $Id) { Stop-Error 'Falta -Id (ver: produccion.ps1 estado -Todos).' }
    $v = Read-Json (Join-Path (Get-CatalogoDir $cfg) "$Id.json")
    if (-not $v) {
      $cand = Get-ChildItem -LiteralPath (Get-CatalogoDir $cfg) -Filter "*$Id*.json" | Select-Object -First 10
      Stop-Error ("No encuentro '$Id' en el catálogo. Parecidos: " + (($cand | ForEach-Object { $_.BaseName }) -join ', '))
    }
    if (-not $v.ruta_drive) { Stop-Error "'$Id' nunca se archivó (está $($v.estado) en $($v.ubicacion))." }
    $src = Join-Path $cfg.DriveRoot $v.ruta_drive
    $dst = Join-Path (Join-Path $cfg.LocalRoot $v.canal) $v.id
    if (Test-Path -LiteralPath $dst) { Stop-Error "Ya existe $dst." }
    $man = Read-Json (Join-Path $src '_archivo.json')
    Write-Host "Bajando $($v.id) desde Drive..."
    $origenes = @{}
    foreach ($a in $man.archivos) {
      if ($a.tipo -ne 'en_drive') { $origenes[$a.ruta] = Join-Path $src $a.ruta; continue }
      $o = Find-Origen $cfg $a $v.canal
      if (-not $o) { Stop-Error "No encuentro en Drive '$($a.origen)' (va en $($a.ruta)). No se bajó nada. ¿Se borró o se movió a otro canal?" }
      $origenes[$a.ruta] = Join-Path $cfg.DriveRoot $o
    }
    foreach ($a in $man.archivos) {
      $o = $origenes[$a.ruta]
      $null = Copy-Verificado $o (Join-Path $dst $a.ruta); Write-Host "  $($a.ruta)"
    }
    $ahora = Get-Ahora
    Set-Prop $v 'estado' 'en_curso'; Set-Prop $v 'ubicacion' "drive + local:$($cfg.Maquina)"; Set-Prop $v 'actualizado' $ahora
    Set-Prop $v 'maquina' $cfg.Maquina
    Write-Json $v (Join-Path $dst 'video.json')
    Save-Catalogo $cfg $v
    Write-Host "Recuperado en $dst. Si era un proyecto de código, reinstalá dependencias (npm install, venv)." -ForegroundColor Green
  }

  'publicado' {
    $cfg = Get-Cfg
    if (-not (Test-Drive $cfg)) { Stop-Error 'Drive no disponible.' }
    if ($Url -and $Url -notmatch '^https://(www\.|m\.)?(youtube\.com|youtu\.be)/') { Stop-Error "'$Url' no parece un enlace de YouTube (https://...)." }
    if ($Ruta) { $Id = (Get-Proyecto $Ruta).Video.id }
    if (-not $Id) { Stop-Error 'Falta -Id o -Ruta (ver: produccion.ps1 estado -Todos).' }
    $v = Read-Json (Join-Path (Get-CatalogoDir $cfg) "$Id.json")
    if (-not $v) { Stop-Error "No encuentro '$Id' en el catálogo." }
    $ahora = Get-Ahora
    $dest = $null
    if ($v.ruta_drive) {
      $dest = Join-Path $cfg.DriveRoot $v.ruta_drive
      $man = Read-Json (Join-Path $dest '_archivo.json')
      if (-not $man) { Stop-Error "No encuentro el manifiesto en $dest." }
      $c = Get-CanalPorNombre $v.canal
      $espera = (Get-CanalDir $cfg $c 'para_publicar') + '\'
      foreach ($a in $man.archivos) {
        if (-not $a.final) { continue }
        $o = Find-Origen $cfg $a $v.canal
        if (-not $o) { Write-Host "  AVISO: no encuentro el final '$($a.origen)'." -ForegroundColor Yellow; continue }
        $p = Join-Path $cfg.DriveRoot $o
        if ($p.StartsWith($espera, [StringComparison]::OrdinalIgnoreCase)) {
          $leaf = Split-Path -Leaf $p
          $d = Join-Path (Join-Path (Get-CanalDir $cfg $c 'publicados') $(if ($leaf -match '(?i) - Short \d+') { 'Shorts' } else { 'Largos' })) $leaf
          if (Test-Path -LiteralPath $d) { Stop-Error "Ya existe $d. No lo piso." }
          New-Item -ItemType Directory -Force -Path (Split-Path -Parent $d) | Out-Null
          [IO.File]::Move($p, $d)
          $o = Get-Rel $cfg.DriveRoot $d
          Write-Host "  $leaf  ->  $o"
        }
        if ($a.origen -ne $o) { $a.origen = $o; Write-Json $man (Join-Path $dest '_archivo.json') }
      }
    } else { Write-Host "Todavía no está archivado; al archivarlo, el final va directo a '$((Get-Estructura).canal.publicados)'." }
    Update-Difusion $v $(if ($dest) { $man.archivos } else { @() })
    $dif = $v.difusion
    Update-Fichas $cfg $v {
      param($x)
      if ($Url) { Set-Prop $x 'youtube_url' $Url }
      if (-not $x.publicado_en) { Set-Prop $x 'publicado_en' $ahora }
      Set-Prop $x 'difusion' $dif
    }
    Write-Host "Anotado como publicado: $Id  $Url" -ForegroundColor Green
    if (-not $Url -and -not $v.youtube_url) { Write-Host "Falta el enlace de YouTube: cuando lo tengas, repetí con -Url." -ForegroundColor Yellow }
    Show-Difusion $v
  }

  'difusion' {
    $cfg = Get-Cfg
    if (-not (Test-Drive $cfg)) { Stop-Error 'Drive no disponible.' }
    if ($Ruta) { $Id = (Get-Proyecto $Ruta).Video.id }
    if (-not $Id) {
      if ($Shorts -or $Imagenes) { Stop-Error 'Falta -Id o -Ruta.' }
      if (-not (Show-DifusionPendiente $cfg)) { Write-Host 'No hay videos con shorts o imágenes pendientes.' }
      exit 0
    }
    $v = Read-Json (Join-Path (Get-CatalogoDir $cfg) "$Id.json")
    if (-not $v) { Stop-Error "No encuentro '$Id' en el catálogo." }
    $d = [pscustomobject][ordered]@{ shorts = $v.difusion.shorts; imagenes = $v.difusion.imagenes }
    if ($Shorts) { $d.shorts = $Shorts }
    if ($Imagenes) { $d.imagenes = $Imagenes }
    if ($Shorts -or $Imagenes) { Update-Fichas $cfg $v { param($x) Set-Prop $x 'difusion' $d } }
    Write-Host ("{0}: shorts = {1}; imágenes para redes = {2}" -f $Id, $(if ($d.shorts) { $d.shorts } else { 'sin decidir' }), $(if ($d.imagenes) { $d.imagenes } else { 'sin decidir' }))
  }

  'asignar' {
    $cfg = Get-Cfg
    if (-not (Test-Drive $cfg)) { Stop-Error 'Drive no disponible.' }
    if ($Ruta) { $Id = (Get-Proyecto $Ruta).Video.id }
    if (-not $Id -or -not $Responsable) { Stop-Error 'Falta -Id (o -Ruta) y -Responsable.' }
    $quien = Resolve-Persona $Responsable
    $v = Read-Json (Join-Path (Get-CatalogoDir $cfg) "$Id.json")
    if (-not $v) { Stop-Error "No encuentro '$Id' en el catálogo." }
    Update-Fichas $cfg $v { param($x) Set-Prop $x 'responsable' $quien }
    Write-Host "$Id  ->  $quien" -ForegroundColor Green
  }

  'inventario' {
    $cfg = Get-Cfg
    if (-not (Test-Drive $cfg)) { Stop-Error 'Drive no disponible.' }
    if ($Eliminados) { Import-Sacados $cfg $Eliminados }
    $inv = Get-Inventario $cfg
    # El panel recibe todo (ahí se puede recuperar lo eliminado); la planilla y el resumen, solo lo que cuenta
    $dp = Export-Panel $cfg $inv
    $sac = @(Get-Sacados $cfg); $fuera = 0
    foreach ($n in 'EnCurso', 'Listos', 'Publicados', 'Sueltos') {
      $antes = @($inv.$n).Count
      $inv.$n = @($inv.$n | Where-Object { -not (Test-Sacado $sac $_.Id $_.Canal $_.Video) })
      $fuera += $antes - $inv.$n.Count
    }
    $col = [ordered]@{ Video = 'Video'; Canal = 'Canal'; Responsable = 'Responsable'; Shorts = 'Shorts'; Imagenes = 'Imágenes para redes'; Fecha = 'Fecha'; Computadora = 'Computadora'; Enlace = 'YouTube'; Nota = 'Nota'; Id = 'Id' }
    $hojas = @()
    foreach ($h in @(@('En curso', $inv.EnCurso), @('Listos sin publicar', $inv.Listos), @('Publicados', $inv.Publicados), @('Shorts sin video asociado', $inv.Sueltos))) {
      Write-Host ""
      Write-Host "$($h[0].ToUpper()): $($h[1].Count)" -ForegroundColor Cyan
      foreach ($c in ($h[1] | Group-Object Canal)) {
        Write-Host "  $($c.Name)"
        foreach ($f in $c.Group) { Write-Host "    $($f.Video)  | $($f.Responsable) | shorts: $($f.Shorts) | imágenes: $($f.Imagenes)$(if ($f.Nota) { " | $($f.Nota)" })" }
      }
      $filas = @(); foreach ($f in $h[1]) { $filas += , @($col.Keys | ForEach-Object { $f.$_ }) }
      $hojas += @{ Nombre = $h[0]; Titulos = @($col.Values); Filas = $filas }
    }
    $hojas += @{ Nombre = 'Leeme'; Titulos = @('Inventario de videos'); Filas = @(
        , @("Actualizado: $((Get-Date).ToString('dd/MM/yyyy HH:mm')) (UTC$((Get-Date).ToString('zzz'))), desde $($cfg.Maquina).")
        , @('Lo genera la skill produccion-videos. No lo edites a mano: se reescribe entero. Para corregir algo, decíselo a la IA.')
        , @('Publicados: subidos o programados en YouTube. No comprueba si son públicos.')
        , @('Sin registrar: nadie anotó todavía si se hizo o no.')) }
    Write-Host ""
    if ($inv.Marca) { Write-Host "No se cuentan $($inv.Marca) pieza(s) de marca (outros, logos)." }
    if ($fuera) { Write-Host "No se cuentan $fuera eliminado(s) en el panel." }
    $x = Join-Path (Split-Path -Parent (Get-CatalogoDir $cfg)) 'Inventario de videos.xlsx'
    try { Write-Xlsx $x $hojas } catch { Stop-Error "No pude escribir '$x'. ¿Está abierto en Excel? $($_.Exception.Message)" }
    Write-Host "Planilla: $x" -ForegroundColor Green
    $p = Get-Panel
    if ($p -and $p.url) { Write-Host "Datos para el panel: $dp"; Write-Host "Panel: $($p.url)  (falta actualizarlo: SKILL.md, 'Panel compartido')" }
  }

  'limpiar' {
    $cfg = Get-Cfg
    $proy = Get-Proyecto $Ruta
    $plan = Get-Plan $proy.Ruta $null $cfg $null
    $tb = ($plan.Basura | Measure-Object Bytes -Sum).Sum
    Write-Host ("Basura/caché en {0}: {1}" -f $proy.Video.id, (Format-Tam $tb))
    foreach ($b in ($plan.Basura | Sort-Object Bytes -Descending)) { Write-Host ("  {0}  {1}" -f $b.Ruta, (Format-Tam $b.Bytes)) }
    if (-not $Confirmar) { Write-Host "Nada borrado. Para borrar, repetí con -Confirmar. (node_modules/venv se reinstalan con npm install / pip)" -ForegroundColor Yellow; exit 0 }
    foreach ($b in $plan.Basura) {
      $p = Join-Path $proy.Ruta ($b.Ruta -replace '\\ \(enlace\)$', '' ).TrimEnd('\')
      if ($b.Ruta -like '*(enlace)') { continue }
      if (Test-Path -LiteralPath $p -PathType Container) { Remove-Carpeta $p }
      elseif (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force }
    }
    Write-Host ("Limpio: {0} liberados." -f (Format-Tam $tb)) -ForegroundColor Green
  }

  'catalogo' {
    $cfg = Get-Cfg
    if (-not (Test-Drive $cfg)) { Stop-Error 'Drive no disponible.' }
    $items = Get-ChildItem -LiteralPath (Get-CatalogoDir $cfg) -Filter '*.json' -File | ForEach-Object { Read-Json $_.FullName }
    $csv = Join-Path (Split-Path -Parent (Get-CatalogoDir $cfg)) 'Catalogo.csv'
    $items | Sort-Object canal, { Get-Fecha $_.creado } | Select-Object id, canal, titulo, estado, autor, maquina, ubicacion, creado, archivado_en, youtube_url, ruta_drive |
      Export-Csv -LiteralPath $csv -NoTypeInformation -Encoding UTF8
    Write-Host "Catálogo exportado: $csv ($(@($items).Count) videos). Se abre con Google Sheets."
  }
}
if ($Comando -in 'nuevo', 'adoptar', 'archivar', 'publicado', 'asignar' -or ($Comando -eq 'difusion' -and ($Shorts -or $Imagenes))) { Show-Panel }
exit 0
