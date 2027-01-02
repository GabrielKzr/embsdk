cmake_minimum_required(VERSION 3.20)

include(cmake/common/sanity.cmake)
_common_directories_sanity("${CMAKE_CURRENT_SOURCE_DIR}")
_directory_nesting_sanity("${CMAKE_CURRENT_SOURCE_DIR}" "" "" "")
_add_platform_sanity("${PLATFORM}")
include("${CMAKE_CURRENT_SOURCE_DIR}/cmake/platform/${PLATFORM}/main.cmake")

project(embsdk LANGUAGES C ASM)

include(cmake/common/common_flags.cmake)
include(cmake/common/common_functions.cmake)

add_subdirectory(boot)
add_subdirectory(application)

_resolve_externals()
_resolve_images()
