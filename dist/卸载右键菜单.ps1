$ErrorActionPreference = "Stop"
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  Start-Process -FilePath "powershell.exe" -Verb RunAs -ArgumentList @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$PSCommandPath`"")
  exit
}
$dll = Join-Path $PSScriptRoot "7-zip.dll"
$settings = "Registry::HKEY_LOCAL_MACHINE\Software\7-Zip"
if (Test-Path -LiteralPath $settings) {
  $registered = (Get-ItemProperty -Path $settings -Name "Path64" -ErrorAction SilentlyContinue).Path64
  if ($registered -and $registered.TrimEnd("\") -eq $PSScriptRoot.TrimEnd("\")) { Remove-ItemProperty -Path $settings -Name "Path64" -ErrorAction SilentlyContinue }
  $registered = (Get-ItemProperty -Path $settings -Name "Path" -ErrorAction SilentlyContinue).Path
  if ($registered -and $registered.TrimEnd("\") -eq $PSScriptRoot.TrimEnd("\")) { Remove-ItemProperty -Path $settings -Name "Path" -ErrorAction SilentlyContinue }
}
$keys = @("Registry::HKEY_CLASSES_ROOT\*\shellex\ContextMenuHandlers\7-Zip","Registry::HKEY_CLASSES_ROOT\Directory\shellex\ContextMenuHandlers\7-Zip","Registry::HKEY_CLASSES_ROOT\Folder\shellex\ContextMenuHandlers\7-Zip")
foreach ($key in $keys) { if (Test-Path -LiteralPath $key) { Remove-Item -LiteralPath $key -Recurse -Force } }
if (Test-Path -LiteralPath $dll) { $regsvr = Join-Path $env:WINDIR "System32\regsvr32.exe"; $p = Start-Process -FilePath $regsvr -ArgumentList @("/s", "/u", "`"$dll`"") -Wait -PassThru; if ($p.ExitCode -ne 0) { throw "Shell Extension unregistration failed. regsvr32 exit code: $($p.ExitCode)" } }
Write-Host "7-Zip Explorer context menu uninstalled." -ForegroundColor Green
