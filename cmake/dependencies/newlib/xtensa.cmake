set(newlib_revision 76c41acb9497be7983108f00b4e2b8237853cd75)
set(newlib_source "${CMAKE_SOURCE_DIR}/.cache/dependencies/newlib/${newlib_revision}")
set(newlib_include "${newlib_source}/libgloss/xtensa/include")

if(NOT EXISTS "${newlib_source}/.embsdk-complete" OR
   NOT EXISTS "${newlib_include}/syscalls.h" OR
   NOT EXISTS "${newlib_include}/xtensa/corebits.h")
    include(FetchContent)
    file(REMOVE_RECURSE "${newlib_source}" "${CMAKE_BINARY_DIR}/_deps/embsdk-newlib-subbuild")
    FetchContent_Populate(embsdk-newlib
        URL "https://codeload.github.com/espressif/newlib-esp32/tar.gz/${newlib_revision}"
        URL_HASH SHA256=f65c599a0f0687e7252d0bd4020f66a2db18cb9c1637cbb2738b153bdecf3924
        SOURCE_DIR "${newlib_source}"
        SUBBUILD_DIR "${CMAKE_BINARY_DIR}/_deps/embsdk-newlib-subbuild"
    )
    _newlib_xtensa_sanity("${newlib_include}")
    file(WRITE "${newlib_source}/.embsdk-complete" "${newlib_revision}\n")
endif()

add_library(newlib_xtensa INTERFACE)
add_library(newlib::xtensa ALIAS newlib_xtensa)
target_include_directories(newlib_xtensa INTERFACE "${newlib_include}")
