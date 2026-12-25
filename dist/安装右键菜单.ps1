$ErrorActionPreference = "Stop"
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  Start-Process -FilePath "powershell.exe" -Verb RunAs -ArgumentList @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$PSCommandPath`"")
  exit
}
$ErrorActionPreference = "Stop"
$clsid = "{23170F69-40C1-278A-1000-000100020000}"
$dll = Join-Path $PSScriptRoot "7-zip.dll"
if (-not (Test-Path -LiteralPath $dll)) { throw "找不到 Shell Extension：$dll" }
$regsvr = Join-Path $env:WINDIR "System32\regsvr32.exe"
$p = Start-Process -FilePath $regsvr -ArgumentList @("/s", "`"$dll`"") -Wait -PassThru
if ($p.ExitCode -ne 0) { throw "注册 7-Zip Shell Extension 失败，regsvr32 退出码：$($p.ExitCode)" }
$installDir = $PSScriptRoot
$settings = "Registry::HKEY_LOCAL_MACHINE\Software\7-Zip"
New-Item -Path $settings -Force | Out-Null
Set-ItemProperty -Path $settings -Name "Path" -Value ($installDir.TrimEnd("\") + "\")
Set-ItemProperty -Path $settings -Name "Path64" -Value ($installDir.TrimEnd("\") + "\")
$keys = @("Registry::HKEY_CLASSES_ROOT\*\shellex\ContextMenuHandlers\7-Zip","Registry::HKEY_CLASSES_ROOT\Directory\shellex\ContextMenuHandlers\7-Zip","Registry::HKEY_CLASSES_ROOT\Folder\shellex\ContextMenuHandlers\7-Zip")
foreach ($key in $keys) { New-Item -Path $key -Force | Out-Null; Set-Item -Path $key -Value $clsid }
Write-Host "资源管理器右键菜单已安装。若菜单暂未刷新，请重新启动 Windows 资源管理器。" -ForegroundColor Green
