$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$env:ZIG_GLOBAL_CACHE_DIR="$PSScriptRoot/.tools/cache"
$env:ZIG_LOCAL_CACHE_DIR="$PSScriptRoot/.tools/local"
$inc=Join-Path (Split-Path (Split-Path (Get-Command matlab).Source)) 'extern/include'
$src=(Get-ChildItem generated/*.c).FullName
& ./.tools/ziglang/zig.exe cc -shared -O2 -ffp-contract=off -Igenerated "-I$inc" host.c @src -o controller.dll
if ($LASTEXITCODE) {throw 'Native compilation failed'}
