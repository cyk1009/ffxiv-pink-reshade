<#
.SYNOPSIS
    安装 FF14 Pink ReShade 预设。
.PARAMETER GamePath
    FF14 的 game 目录，默认 D:\FF14\FFXIV\game
.PARAMETER PatchLightroom
    顺便下载并修补 qUINT_lightroom.fx（推荐）
#>
param(
    [string]$GamePath = "D:\FF14\FFXIV\game",
    [switch]$PatchLightroom
)

$ErrorActionPreference = "Stop"
$presetDir = Join-Path $GamePath "reshade-presets"
$shaderDir = Join-Path $GamePath "reshade-shaders\Shaders"

if (-not (Test-Path $GamePath)) { throw "游戏目录不存在：$GamePath" }
if (-not (Test-Path $presetDir)) { New-Item -ItemType Directory -Path $presetDir | Out-Null }

Write-Host "==> 复制预设到 $presetDir"
Copy-Item -Path (Join-Path $PSScriptRoot "presets\*.ini") -Destination $presetDir -Force
Get-ChildItem -Path (Join-Path $PSScriptRoot "presets") -Filter *.ini | ForEach-Object { Write-Host "    + $($_.Name)" }

Write-Host "==> 检查依赖着色器"
$need = @("qUINT_lightroom.fx","qUINT_bloom.fx","qUINT_sharp.fx","qUINT_dof.fx","KeepUIX.fx","Clarity.fx")
$all = @()
if (Test-Path $shaderDir) { $all = Get-ChildItem -Path $shaderDir -Recurse -Filter *.fx | ForEach-Object { $_.Name } }
foreach ($n in $need) {
    if ($all -contains $n) { Write-Host "    OK   $n" }
    else { Write-Host "    MISS $n" -ForegroundColor Yellow }
}

if ($PatchLightroom) {
    Write-Host "==> 下载 qUINT_lightroom.fx 并打补丁"
    $url = "https://raw.githubusercontent.com/martymcmodding/qUINT/master/Shaders/qUINT_lightroom.fx"
    $tmp = Join-Path $env:TEMP "qUINT_lightroom.fx"
    Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing
    $text = Get-Content -LiteralPath $tmp -Raw -Encoding UTF8
    $oldCond = 'color.rgb = LIGHTROOM_GLOBAL_TEMPERATURE > 0 ? lerp(color.rgb, hsl_to_rgb(float3(0.31111, 1.0, hsl_color.z)), LIGHTROOM_GLOBAL_TINT)'
    $newCond = 'color.rgb = LIGHTROOM_GLOBAL_TINT > 0 ? lerp(color.rgb, hsl_to_rgb(float3(0.93000, 1.0, hsl_color.z)), LIGHTROOM_GLOBAL_TINT)'
    if ($text.Contains($oldCond)) {
        $text = $text.Replace($oldCond, $newCond)
        $target = Get-ChildItem -Path $shaderDir -Recurse -Filter qUINT_lightroom.fx | Select-Object -First 1
        if ($target) {
            Copy-Item -LiteralPath $target.FullName -Destination "$($target.FullName).bak" -Force
            Set-Content -LiteralPath $target.FullName -Value $text -Encoding UTF8
            Write-Host "    已修补：$($target.FullName)"
        } else {
            Write-Host "    未找到已安装的 qUINT_lightroom.fx，请先装 qUINT" -ForegroundColor Yellow
        }
    } else {
        Write-Host "    源文件与预期不一致，跳过补丁（可能上游已修复）" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "完成。进游戏按 Home 打开 ReShade，在预设下拉框选择 Pink_Sakura / Pink_Portrait 等。"
