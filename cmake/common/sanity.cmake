# Check that an application directory and its sources exist.
function(_add_application_sanity directory sources)
    if(NOT IS_DIRECTORY "${directory}")
        message(FATAL_ERROR "Application directory does not exist: ${directory}")
    endif()
    if(NOT sources)
        message(FATAL_ERROR "Application directory has no sources: ${directory}")
    endif()
endfunction()

# Check that a platform was selected and its entry point exists.
function(_add_platform_sanity platform)
    if("${platform}" STREQUAL "")
        message(FATAL_ERROR "Select a platform with -DPLATFORM=<name>")
    endif()
    if(NOT EXISTS "${CMAKE_SOURCE_DIR}/cmake/platform/${platform}/main.cmake")
        message(FATAL_ERROR "Unknown platform: ${platform}")
    endif()
endfunction()

# Check that a boot directory and its sources exist.
function(_add_boot_sanity directory sources)
    if(NOT IS_DIRECTORY "${directory}")
        message(FATAL_ERROR "Boot directory does not exist: ${directory}")
    endif()
    if(NOT sources)
        message(FATAL_ERROR "Boot directory has no sources: ${directory}")
    endif()
endfunction()
