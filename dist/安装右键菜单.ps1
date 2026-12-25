$ErrorActionPreference = "Stop"
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  Start-Process -FilePath "powershell.exe" -Verb RunAs -ArgumentList @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$PSCommandPath`"")
  exit
}
$clsid = "{23170F69-40C1-278A-1000-000100020000}"
$dll = Join-Path $PSScriptRoot "7-zip.dll"
if (-not (Test-Path -LiteralPath $dll)) { throw "Shell Extension DLL not found: $dll" }
$regsvr = Join-Path $env:WINDIR "System32\regsvr32.exe"
$p = Start-Process -FilePath $regsvr -ArgumentList @("/s", "`"$dll`"") -Wait -PassThru
if ($p.ExitCode -ne 0) { throw "Shell Extension registration failed. regsvr32 exit code: $($p.ExitCode)" }
$installDir = $PSScriptRoot
$settings = "Registry::HKEY_LOCAL_MACHINE\Software\7-Zip"
New-Item -Path $settings -Force | Out-Null
Set-ItemProperty -Path $settings -Name "Path" -Value ($installDir.TrimEnd("\") + "\")
Set-ItemProperty -Path $settings -Name "Path64" -Value ($installDir.TrimEnd("\") + "\")
$keys = @("Registry::HKEY_CLASSES_ROOT\*\shellex\ContextMenuHandlers\7-Zip","Registry::HKEY_CLASSES_ROOT\Directory\shellex\ContextMenuHandlers\7-Zip","Registry::HKEY_CLASSES_ROOT\Folder\shellex\ContextMenuHandlers\7-Zip")
foreach ($key in $keys) { New-Item -Path $key -Force | Out-Null; Set-Item -Path $key -Value $clsid }
Write-Host "7-Zip Explorer context menu installed. Restart Windows Explorer if the menu does not appear immediately." -ForegroundColor Green
