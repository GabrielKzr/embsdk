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

# Check the contents of common directories before configuring the project.
function(_common_directories_sanity directory)
    file(GLOB entries CONFIGURE_DEPENDS LIST_DIRECTORIES true "${directory}/*")
    foreach(entry IN LISTS entries)
        get_filename_component(name "${entry}" NAME)
        if(IS_SYMLINK "${entry}")
            continue()
        endif()
        if(IS_DIRECTORY "${entry}")
            if("${directory}" STREQUAL "${CMAKE_SOURCE_DIR}" AND
               (name STREQUAL "cmake" OR name STREQUAL ".git" OR
                name MATCHES "^build" OR name MATCHES "^venv"))
                continue()
            endif()
            if(name STREQUAL "common")
                _common_files_sanity("${entry}")
            else()
                _common_directories_sanity("${entry}")
            endif()
        endif()
    endforeach()
endfunction()

# Check that common contains only headers and permitted build metadata.
function(_common_files_sanity directory)
    file(GLOB entries CONFIGURE_DEPENDS LIST_DIRECTORIES true "${directory}/*")
    foreach(entry IN LISTS entries)
        get_filename_component(name "${entry}" NAME)
        if(IS_DIRECTORY "${entry}")
            _common_files_sanity("${entry}")
        # ACCEPTED: Allow specific metadata files alongside .h headers.
        elseif(NOT name STREQUAL ".gitkeep" AND
               NOT name STREQUAL "CMakeLists.txt" AND
               NOT name MATCHES "\\.h$")
            message(FATAL_ERROR "Invalid file in common directory: ${entry}; only .h files are allowed")
        endif()
    endforeach()
endfunction()
