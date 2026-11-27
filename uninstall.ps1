<#
.SYNOPSIS
    卸载 FF14 Pink ReShade 预设（只删本仓库安装的 ini）。
#>
param([string]$GamePath = "D:\FF14\FFXIV\game")

$ErrorActionPreference = "Stop"
$presetDir = Join-Path $GamePath "reshade-presets"
$names = @("00_Off.ini","Pink_Sakura_Soft.ini","Pink_Sakura.ini","Pink_Sakura_Day.ini","Pink_Rose.ini",
           "Pink_Portrait.ini","Pink_Portrait_UI.ini","Pink_Portrait_Detail.ini")
if (-not (Test-Path $presetDir)) { throw "预设目录不存在：$presetDir" }
foreach ($n in $names) {
    $p = Join-Path $presetDir $n
    if (Test-Path $p) { Remove-Item -LiteralPath $p -Force; Write-Host "    - $n" }
}
Write-Host "已卸载。"
