<#
  produccion.ps1 — organización y archivo de videos en curso (Raisen)
  Funciona en Windows PowerShell 5.1 y PowerShell 7. Sin dependencias.

  Comandos:
    configurar  -LocalRoot <ruta> -Autor <iniciales> [-DriveRoot <ruta>]
    nuevo       -Canal <canal> -Titulo <titulo>
    adoptar     -Ruta <carpeta existente> -Canal <canal> [-Titulo <titulo>]
    estado      [-Todos]
    analizar    -Ruta <proyecto> [-Final <archivo>[,<archivo>]]
    archivar    -Ruta <proyecto> [-Final ...] [-Pesados preguntar|todos|ninguno|1,3] [-ParaSubir]
    liberar     -Ruta <proyecto> -Confirmar [-Forzar]
    recuperar   -Id <id>
    limpiar     -Ruta <proyecto> [-Confirmar]
    catalogo
#>
[CmdletBinding()]
param(
  [Parameter(Position = 0, Mandatory = $true)]
  [ValidateSet('configurar', 'nuevo', 'adoptar', 'estado', 'analizar', 'archivar', 'liberar', 'recuperar', 'limpiar', 'catalogo')]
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
  [switch]$ParaSubir,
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
function Get-Ahora { (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss') }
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
# Índice de crudos que ya viven en Drive (nombre|tamaño -> ruta relativa). Solo lee metadatos, no baja nada.
function Get-IndiceCrudos($cfg) {
  $idx = @{}
  if (-not (Test-Drive $cfg)) { return $idx }
  foreach ($rel in @((Get-Estructura).crudos)) {
    $base = Join-Path $cfg.DriveRoot $rel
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
function Set-Prop($obj, [string]$name, $value) { $obj | Add-Member -NotePropertyName $name -NotePropertyValue $value -Force }

# Proyectos ya archivados en Drive cuya carpeta local sigue ocupando disco en esta máquina.
function New-Pendiente($cfg, $v, [string]$ruta) {
  $cambios = $null  # $null = no se pudo revisar
  try {
    $man = Read-Json (Join-Path (Join-Path $cfg.DriveRoot $v.ruta_drive) '_archivo.json')
    if ($man) { $cambios = @(Get-Cambios $cfg $ruta $man).Count }
  } catch {}
  return [pscustomobject]@{ Id = $v.id; Ruta = $ruta; Bytes = (Get-DirSize $ruta); Desde = ([datetime]$v.archivado_en).AddHours($cfg.HorasAntesDeLiberar); Cambios = $cambios }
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
    foreach ($f in $finales) {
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
  $desde = ([datetime]$man.archivado_en).AddSeconds(1)  # se guarda sin fracciones de segundo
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

function Get-Destino($cfg, $v) {
  $anio = ([datetime]::Parse($v.creado)).Year
  $c = Get-CanalPorNombre $v.canal
  return (Join-Path $cfg.DriveRoot ("{0}\Videos\{1}\{2}" -f $c.drive, $anio, $v.id))
}

function Show-Plan($proy, $plan, $cfg, [string]$destino) {
  $v = $proy.Video
  Write-Host ""
  Write-Host "Proyecto: $($v.id)  ($($v.canal), $($v.estado))"
  Write-Host "Carpeta:  $($proy.Ruta)"
  Write-Host "Destino:  $destino"
  Write-Host ""
  Write-Host "FINAL(ES):" -ForegroundColor Cyan
  if ($plan.Finales.Count -eq 0) { Write-Host "  (ninguno)" -ForegroundColor Yellow }
  foreach ($f in $plan.Finales) { Write-Host ("  {0}  {1}" -f $f.Ruta, (Format-Tam $f.Bytes)) }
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
      foreach ($sub in @("$($c.drive)\Videos", "$($est.entrada)\$($c.nombre)")) {
        $p = Join-Path $cfg.DriveRoot $sub
        if (-not (Test-Path -LiteralPath $p)) { New-Item -ItemType Directory -Force -Path $p | Out-Null; Write-Host "  creada en Drive: $sub" }
      }
    }
    foreach ($sub in @($est.para_subir, $est.catalogo)) {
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
    if (-not $Titulo) { Stop-Error 'Falta -Titulo.' }
    $c = Resolve-Canal $Canal
    $base = Join-Path $cfg.LocalRoot $c.nombre
    New-Item -ItemType Directory -Force -Path $base | Out-Null
    $vid = New-Id $c $Titulo $base
    $dir = Join-Path $base $vid
    foreach ($s in $Subcarpetas) { New-Item -ItemType Directory -Force -Path (Join-Path $dir $s) | Out-Null }
    $v = New-VideoJson $cfg $c $vid $Titulo
    Write-Json $v (Join-Path $dir 'video.json')
    Save-Catalogo $cfg $v
    Write-Host "Creado: $dir"
    Show-Recordatorio (Get-Pendientes $cfg)
  }

  'adoptar' {
    $cfg = Get-Cfg
    if (-not $Ruta -or -not (Test-Path -LiteralPath $Ruta)) { Stop-Error 'Falta -Ruta o no existe.' }
    $full = (Resolve-Path -LiteralPath $Ruta).ProviderPath.TrimEnd('\')
    if (Test-Path -LiteralPath (Join-Path $full 'video.json')) { Stop-Error 'Esa carpeta ya tiene video.json.' }
    $c = Resolve-Canal $Canal
    if (-not $Titulo) { $Titulo = Split-Path -Leaf $full }
    $vid = New-Id $c $Titulo (Join-Path $cfg.LocalRoot $c.nombre)
    $v = New-VideoJson $cfg $c $vid $Titulo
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
      $items | Sort-Object actualizado -Descending | Format-Table id, canal, estado, autor, ubicacion, actualizado -AutoSize | Out-String -Width 200 | Write-Host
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
    if ($filas.Count -eq 0) { Write-Host "No hay proyectos en $($cfg.LocalRoot)."; exit 0 }
    $filas | Format-Table -AutoSize | Out-String -Width 200 | Write-Host
    $drive = [IO.Path]::GetPathRoot($cfg.LocalRoot)
    $libre = (New-Object IO.DriveInfo $drive).AvailableFreeSpace
    Write-Host ("Libre en {0} {1}" -f $drive, (Format-Tam $libre))
    Show-Recordatorio $pend
  }

  'analizar' {
    $cfg = Get-Cfg
    $proy = Get-Proyecto $Ruta
    $plan = Get-Plan $proy.Ruta $Final $cfg (Get-IndiceCrudos $cfg)
    $dest = if (Test-Drive $cfg) { Get-Destino $cfg $proy.Video } else { '(Drive no disponible)' }
    Show-Plan $proy $plan $cfg $dest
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
    $dest = Get-Destino $cfg $v
    Show-Plan $proy $plan $cfg $dest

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
      $dst = Join-Path $dest $a.Ruta
      $r = Copy-Verificado $a.Full $dst
      [void]$manifest.Add([pscustomobject][ordered]@{ ruta = $a.Ruta; bytes = $a.Bytes; sha256 = $r.Hash; tipo = $a.Tipo })
      Write-Host ("  [{0}/{1}] {2}  {3}  {4}" -f $i, $subir.Count, $a.Ruta, (Format-Tam $a.Bytes), $r.Estado)
    }

    foreach ($e in $plan.EnDrive) {
      [void]$manifest.Add([pscustomobject][ordered]@{ ruta = $e.Ruta; bytes = $e.Bytes; sha256 = $null; tipo = 'en_drive'; origen = $e.Origen })
    }
    $ahora = Get-Ahora
    Set-Prop $v 'estado' 'archivado'; Set-Prop $v 'archivado_en' $ahora; Set-Prop $v 'actualizado' $ahora
    Set-Prop $v 'ruta_drive' (Get-Rel $cfg.DriveRoot $dest); Set-Prop $v 'ubicacion' "drive + local:$($cfg.Maquina)"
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

    if ($ParaSubir) {
      foreach ($f in $plan.Finales) {
        $null = Copy-Verificado $f.Full (Join-Path (Get-DrivePath $cfg 'para_subir') ("{0}__{1}" -f $v.id, (Split-Path -Leaf $f.Full)))
      }
      Write-Host "Final copiado a $((Get-Estructura).para_subir)."
      Write-Host "Antes de publicarlo en YouTube: buscar videos propios relacionados para tarjetas y pantalla final (ver SKILL.md)."
    }
    Write-Host ""
    Write-Host "ARCHIVADO y verificado (SHA-256) en $dest" -ForegroundColor Green
    Write-Host "Todavía NO se borró nada local. Esperá que Drive termine de subir (ícono de Drive: 'Todo sincronizado')"
    Write-Host "antes de borrar."
    Show-Recordatorio (Get-Pendientes $cfg)
  }

  'liberar' {
    $cfg = Get-Cfg
    if (-not (Test-Drive $cfg)) { Stop-Error 'Drive no disponible.' }
    $proy = Get-Proyecto $Ruta
    $v = $proy.Video
    if ($v.estado -ne 'archivado') { Stop-Error "El proyecto está '$($v.estado)', no 'archivado'. Archivalo primero." }
    $dest = Join-Path $cfg.DriveRoot $v.ruta_drive
    $man = Read-Json (Join-Path $dest '_archivo.json')
    if (-not $man) { Stop-Error "No encuentro el manifiesto en $dest." }
    $faltan = @()
    foreach ($a in $man.archivos) {
      $p = if ($a.tipo -eq 'en_drive') { Join-Path $cfg.DriveRoot $a.origen } else { Join-Path $dest $a.ruta }
      if (-not (Test-Path -LiteralPath $p) -or (Get-Item -LiteralPath $p).Length -ne [int64]$a.bytes) { $faltan += $a.ruta }
    }
    if ($faltan.Count -gt 0) { Stop-Error ("En Drive faltan o difieren {0} archivos (ej: {1}). No se borra nada." -f $faltan.Count, $faltan[0]) }
    Write-Host "Comparando la carpeta local con lo archivado (puede tardar si hay videos grandes)..."
    $cambios = @(Get-Cambios $cfg $proy.Ruta $man -Completo)
    if ($cambios.Count -gt 0) {
      Write-Host ("Hay {0} archivo(s) que no están en el archivo de Drive, o cambiaron después de archivar:" -f $cambios.Count) -ForegroundColor Yellow
      foreach ($x in $cambios) { Write-Host ("  {0,-12}  {1}  {2}" -f $x.Motivo, $x.Ruta, (Format-Tam $x.Bytes)) }
      if (@($cambios | Where-Object { $_.Motivo -eq 'render nuevo' }).Count -gt 0) { Write-Host "Los 'render nuevo' están en carpetas de intermedios, que no se suben: si alguno sirve, movelo a 06_final antes de volver a archivar." -ForegroundColor Yellow }
      Stop-Error 'No se borra nada. Volvé a archivar el proyecto para guardar esos cambios (-Forzar no saltea este control).'
    }
    $horas = ((Get-Date) - [datetime]::Parse($v.archivado_en)).TotalHours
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
    foreach ($a in $man.archivos) {
      $o = if ($a.tipo -eq 'en_drive') { Join-Path $cfg.DriveRoot $a.origen } else { Join-Path $src $a.ruta }
      $null = Copy-Verificado $o (Join-Path $dst $a.ruta); Write-Host "  $($a.ruta)"
    }
    $ahora = Get-Ahora
    Set-Prop $v 'estado' 'en_curso'; Set-Prop $v 'ubicacion' "drive + local:$($cfg.Maquina)"; Set-Prop $v 'actualizado' $ahora
    Set-Prop $v 'maquina' $cfg.Maquina
    Write-Json $v (Join-Path $dst 'video.json')
    Save-Catalogo $cfg $v
    Write-Host "Recuperado en $dst. Si era un proyecto de código, reinstalá dependencias (npm install, venv)." -ForegroundColor Green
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
    $items | Sort-Object canal, creado | Select-Object id, canal, titulo, estado, autor, maquina, ubicacion, creado, archivado_en, youtube_url, ruta_drive |
      Export-Csv -LiteralPath $csv -NoTypeInformation -Encoding UTF8
    Write-Host "Catálogo exportado: $csv ($(@($items).Count) videos). Se abre con Google Sheets."
  }
}
exit 0
