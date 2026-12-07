<#
.SYNOPSIS
  把实验画图产出的 SVG 渲染成白底 PNG（Edge 无头截图），并校验尺寸与白底。

.EXAMPLE
  powershell -NoProfile -File render_svg.ps1 -SvgPath "C:\work\用例图.svg" -Scale 3
#>
param(
    [Parameter(Mandatory = $true)][string]$SvgPath,
    [int]$Scale = 3,
    [string]$OutPath,
    [string]$EdgePath = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
)

$ErrorActionPreference = 'Stop'

$SvgPath = (Resolve-Path -LiteralPath $SvgPath).Path
if (-not $OutPath) { $OutPath = [IO.Path]::ChangeExtension($SvgPath, '.png') }

$text = [IO.File]::ReadAllText($SvgPath)

# 画布尺寸：优先读顶层 width/height，其次读 viewBox
$m = [regex]::Match($text, '<svg[^>]*\swidth="([\d.]+)"[^>]*\sheight="([\d.]+)"')
if (-not $m.Success) {
    $m = [regex]::Match($text, '<svg[^>]*\sviewBox="0 0 ([\d.]+) ([\d.]+)"')
}
if (-not $m.Success) { throw "SVG 顶层缺少 width/height 或 viewBox，无法确定画布尺寸" }
$w = [int][double]$m.Groups[1].Value
$h = [int][double]$m.Groups[2].Value

if (-not $text.Contains('fill="#FFFFFF"')) {
    Write-Warning 'SVG 中未发现 fill="#FFFFFF"，可能不是白底，检查首行是否缺少白底 rect'
}
if (-not (Test-Path -LiteralPath $EdgePath)) { throw "找不到 Edge 可执行文件：$EdgePath" }

if (Test-Path -LiteralPath $OutPath) { Remove-Item -LiteralPath $OutPath -Force }
$uri = 'file:///' + ($SvgPath -replace '\\', '/')
$wsArg = '--window-size=' + $w + ',' + $h
$shotArg = '--screenshot=' + $OutPath
$scaleArg = '--force-device-scale-factor=' + $Scale

$prevEap = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
& $EdgePath --headless=new --disable-gpu --hide-scrollbars $scaleArg $wsArg $shotArg $uri 2>$null | Out-Null
$ErrorActionPreference = $prevEap

for ($i = 0; $i -lt 25; $i++) {
    if (Test-Path -LiteralPath $OutPath) { Start-Sleep -Milliseconds 300; break }
    Start-Sleep -Milliseconds 300
}
if (-not (Test-Path -LiteralPath $OutPath)) { throw '渲染失败：未生成 PNG' }

Add-Type -AssemblyName System.Drawing
$bmp = [System.Drawing.Bitmap]::new($OutPath)
$px = $bmp.GetPixel(3, 3)
Write-Output ("PNG     : {0}" -f $OutPath)
Write-Output ("SIZE    : {0}x{1}  (期望 {2}x{3})" -f $bmp.Width, $bmp.Height, ($w * $Scale), ($h * $Scale))
Write-Output ("PIXEL3,3: A={0} RGB=({1},{2},{3})" -f $px.A, $px.R, $px.G, $px.B)
if ($px.A -ne 255 -or $px.R -lt 245 -or $px.G -lt 245 -or $px.B -lt 245) {
    Write-Warning '左上角不是纯白不透明：SVG 首行必须放 <rect width="W" height="H" fill="#FFFFFF"/>，且不要加透明背景参数'
}
else {
    Write-Output 'WHITE-BG: OK'
}
$bmp.Dispose()
Write-Output 'NEXT    : 用 Read 打开该 PNG 逐项过自检清单，不要跳过'