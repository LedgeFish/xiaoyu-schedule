# 通过 ASCII 路径的目录联接跑 build_runner（规避中文路径下 AOT 写入失败）
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$link = 'D:\dev\xy_build'

if (-not (Test-Path $link)) {
  cmd /c mklink /J "$link" "$root" | Out-Null
}

Push-Location $link
try {
  dart run build_runner build --delete-conflicting-outputs
} finally {
  Pop-Location
}
