set(PLATFORM_NAME esp32_wroom)
set(CMAKE_TOOLCHAIN_FILE "${CMAKE_CURRENT_LIST_DIR}/../../toolchain/xtensa_esp32_wroom/xtensa_esp32_wroom.cmake")

include("${CMAKE_CURRENT_LIST_DIR}/../../common/dsl.cmake")
include("${CMAKE_CURRENT_LIST_DIR}/platform.cmake")
