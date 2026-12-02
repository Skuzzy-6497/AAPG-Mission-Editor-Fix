# AAPG Mission Editor patch - makes AAMissionEditor.exe run on 64-bit Windows 10/11
# Applies 2 tiny in-place changes to the IL code. Only works on the known original build (checked by SHA256).
param([string]$ExePath = "", [switch]$Restore)
$ErrorActionPreference = 'Stop'
$KnownOriginalSha = 'B305F749B61F470E18DB84779EEDF89B6E22952AF6159683A00C8FA36C9E8A02'
# offset, expected original bytes, replacement bytes
$Patches = @(
  @{ Name='Fix 1 (crash on startup: IntPtr cast overflow)'; Offset=0x1866CCA; Orig=[byte[]](0x28,0x28,0x04,0x00,0x0A); New=[byte[]](0x69,0x00,0x00,0x00,0x00) },
  @{ Name='Fix 2 (XAML "XPS package" error)';               Offset=0x16FFDD2; Orig=[byte[]](0x28,0x38,0x02,0x00,0x0A); New=[byte[]](0x00,0x00,0x00,0x00,0x00) }
)
function Find-Exe {
  $rel = "steamapps\common\America's Army\AAPG\Binaries\Win64\AAMissionEditor.exe"
  $roots = @()
  foreach ($k in 'HKCU:\Software\Valve\Steam','HKLM:\SOFTWARE\WOW6432Node\Valve\Steam') {
    try { $p = (Get-ItemProperty $k -ErrorAction Stop); if ($p.SteamPath) { $roots += $p.SteamPath } ; if ($p.InstallPath) { $roots += $p.InstallPath } } catch {}
  }
  $roots += "${env:ProgramFiles(x86)}\Steam", "$env:ProgramFiles\Steam"
  $more = @()
  foreach ($r in $roots) {
    $vdf = Join-Path $r 'steamapps\libraryfolders.vdf'
    if (Test-Path $vdf) { foreach ($l in Get-Content $vdf) { if ($l -match '"path"\s+"([^"]+)"') { $more += ($Matches[1] -replace '\\\\','\') } } }
  }
  foreach ($r in ($roots + $more | Select-Object -Unique)) {
    $c = Join-Path $r $rel
    if (Test-Path $c) { return $c }
  }
  return $null
}
if (-not $ExePath) { $ExePath = Find-Exe }
if (-not $ExePath -or -not (Test-Path $ExePath)) {
  Write-Host "Could not find AAMissionEditor.exe automatically." -ForegroundColor Yellow
  $ExePath = (Read-Host "Paste the full path to AAMissionEditor.exe (in ...\AAPG\Binaries\Win64)").Trim('"')
}
if (-not (Test-Path $ExePath)) { throw "File not found: $ExePath" }
$Backup = "$ExePath.original"
Write-Host "Found: $ExePath"

if ($Restore) {
  if (-not (Test-Path $Backup)) { throw "No backup found at $Backup" }
  Copy-Item $Backup $ExePath -Force
  Write-Host "Restored the original AAMissionEditor.exe." -ForegroundColor Green
  return
}

$bytes = [System.IO.File]::ReadAllBytes($ExePath)
$sha = (Get-FileHash $ExePath -Algorithm SHA256).Hash
function Matches-At($b, $off, $pat) { for ($i=0; $i -lt $pat.Length; $i++) { if ($b[$off+$i] -ne $pat[$i]) { return $false } } return $true }

$allPatched = $true; foreach ($p in $Patches) { if (-not (Matches-At $bytes $p.Offset $p.New)) { $allPatched = $false } }
if ($allPatched -and $sha -ne $KnownOriginalSha) { Write-Host "This exe is already patched. Nothing to do." -ForegroundColor Green; return }
if ($sha -ne $KnownOriginalSha) {
  Write-Host "This AAMissionEditor.exe is not the version this patch was made for, so nothing was changed." -ForegroundColor Red
  Write-Host "Its SHA256 is: $sha"
  Write-Host "Tip: in Steam, right-click the game > Properties > Installed Files > Verify integrity, then run this patcher again."
  return
}
if (-not (Test-Path $Backup)) { Copy-Item $ExePath $Backup; Write-Host "Backup saved: $Backup" }
foreach ($p in $Patches) {
  if (-not (Matches-At $bytes $p.Offset $p.Orig)) { throw "Unexpected bytes for $($p.Name); aborting, file untouched." }
  for ($i=0; $i -lt $p.New.Length; $i++) { $bytes[$p.Offset+$i] = $p.New[$i] }
  Write-Host "Applied: $($p.Name)"
}
[System.IO.File]::WriteAllBytes($ExePath, $bytes)
Write-Host "Done. The Mission Editor is patched." -ForegroundColor Green
