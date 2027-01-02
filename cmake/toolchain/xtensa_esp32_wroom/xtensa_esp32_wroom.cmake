set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR xtensa)

set(CMAKE_C_COMPILER xtensa-esp32-elf-gcc)
set(CMAKE_ASM_COMPILER xtensa-esp32-elf-gcc)
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

set(CMAKE_C_FLAGS_INIT "-mabi=windowed")
set(CMAKE_ASM_FLAGS_INIT "-mabi=windowed")

set(CMAKE_EXE_LINKER_FLAGS_INIT "-specs=sim.elf.specs -specs=sys.qemu.specs")
