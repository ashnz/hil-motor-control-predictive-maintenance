# Compile and combine the generated controller with its disarmed I/O adapter.
$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$bin='C:/ST/STM32CubeCLT_1.17.0/GNU-tools-for-STM32/bin'
$cmsis="$HOME/STM32Cube/Repository/STM32Cube_FW_F4_V1.28.3/Drivers/CMSIS"
$inc=Join-Path (Split-Path (Split-Path (Get-Command matlab).Source)) 'extern/include'
$src=(Get-ChildItem ../06_sil/generated/*.c).FullName
& "$bin/arm-none-eabi-gcc.exe" -mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=hard -ffp-contract=off -Os -ffreestanding -I../06_sil/generated "-I$inc" "-I$cmsis/Include" "-I$cmsis/Device/ST/STM32F4xx/Include" -nostdlib -r f446_io.c @src -o disarmed.o
if($LASTEXITCODE){throw 'I/O link failed'}
& "$bin/arm-none-eabi-nm.exe" disarmed.o | Select-String 'hil_io_|speed_tick$| U '
