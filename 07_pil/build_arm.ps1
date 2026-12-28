$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$bin='C:/ST/STM32CubeCLT_1.17.0/GNU-tools-for-STM32/bin'
$cmsis="$HOME/STM32Cube/Repository/STM32Cube_FW_F4_V1.28.3/Drivers/CMSIS"
$inc=Join-Path (Split-Path (Split-Path (Get-Command matlab).Source)) 'extern/include'
$opts=@('-mcpu=cortex-m4','-mthumb','-mfpu=fpv4-sp-d16','-mfloat-abi=hard','-ffp-contract=off','-Os','-ffunction-sections','-fdata-sections','-ffreestanding','-I../06_sil/generated',"-I$inc","-I$cmsis/Include","-I$cmsis/Device/ST/STM32F4xx/Include")
$src=(Get-ChildItem ../06_sil/generated/*.c).FullName
& "$bin/arm-none-eabi-gcc.exe" @opts -Wall -Werror -c ../05_stm32_integration/f446_io.c -o io.o
if($LASTEXITCODE){throw 'Peripheral compile failed'}
& "$bin/arm-none-eabi-gcc.exe" @opts -nostartfiles -T board.ld '-Wl,--gc-sections,-Map=pil.map' pil.c @src -lm -lc -lgcc -o pil.elf
if($LASTEXITCODE){throw 'PIL link failed'}
& "$bin/arm-none-eabi-objcopy.exe" -O binary pil.elf pil.bin
if($LASTEXITCODE){throw 'Image generation failed'}
& "$bin/arm-none-eabi-size.exe" pil.elf io.o
Get-FileHash pil.bin | Format-List Hash
