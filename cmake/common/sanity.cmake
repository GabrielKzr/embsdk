# Check that an application directory and its sources exist.
function(_add_application_sanity directory sources)
    if(NOT IS_DIRECTORY "${directory}")
        message(FATAL_ERROR "Application directory does not exist: ${directory}")
    endif()
    if(NOT sources)
        message(FATAL_ERROR "Application directory has no sources: ${directory}")
    endif()
endfunction()

# Check that image resolution has exactly one core for now.
function(_image_cores_sanity cores)
    list(LENGTH cores count)
    if(NOT count EQUAL 1)
        message(FATAL_ERROR "Image resolution currently requires exactly one core; found ${count}")
    endif()
endfunction()

# Check that the selected core's boot target exists.
function(_image_boot_sanity core boot)
    if("${boot}" STREQUAL "" OR NOT TARGET "embsdk::${boot}")
        message(FATAL_ERROR "Boot target for core ${core} is unavailable: ${boot}")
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
               (name STREQUAL "cmake" OR name STREQUAL ".git" OR name STREQUAL ".cache" OR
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

# Check that common contains no C or Assembly sources.
function(_common_files_sanity directory)
    file(GLOB entries CONFIGURE_DEPENDS LIST_DIRECTORIES true "${directory}/*")
    foreach(entry IN LISTS entries)
        get_filename_component(name "${entry}" NAME)
        if(IS_DIRECTORY "${entry}")
            _common_files_sanity("${entry}")
        # ACCEPTED: Reject the source extensions used by this C and Assembly project.
        elseif(name MATCHES "\\.(c|s|S|asm)$")
            message(FATAL_ERROR "Source file in common directory: ${entry}")
        endif()
    endforeach()
endfunction()

# Check that a library directory and its sources exist.
function(_add_lib_sanity directory sources)
    if(NOT IS_DIRECTORY "${directory}")
        message(FATAL_ERROR "Library directory does not exist: ${directory}")
    endif()
    if(NOT sources)
        message(FATAL_ERROR "Library directory has no sources: ${directory}")
    endif()
endfunction()

# Warn about component metadata files with unexpected names.
function(_component_meta_sanity directory expected_file)
    file(GLOB meta_files CONFIGURE_DEPENDS LIST_DIRECTORIES false "${directory}/*.meta.cmake")
    foreach(meta_file IN LISTS meta_files)
        if(NOT meta_file STREQUAL expected_file)
            message(WARNING "Unexpected component metadata: ${meta_file}; expected ${expected_file}")
        endif()
    endforeach()
endfunction()

# Check that src, inc and tst directories do not repeat within a component.
function(_directory_nesting_sanity directory src_owner inc_owner tst_owner)
    foreach(kind IN ITEMS src inc tst)
        if(IS_DIRECTORY "${directory}/${kind}")
            if(NOT "${${kind}_owner}" STREQUAL "")
                message(FATAL_ERROR "Nested ${kind} directory: ${directory}/${kind}; ${${kind}_owner} already contains ${kind}")
            endif()
            set(${kind}_owner "${directory}")
        endif()
    endforeach()

    file(GLOB entries CONFIGURE_DEPENDS LIST_DIRECTORIES true "${directory}/*")
    foreach(entry IN LISTS entries)
        if(NOT IS_DIRECTORY "${entry}" OR IS_SYMLINK "${entry}")
            continue()
        endif()
        get_filename_component(name "${entry}" NAME)
        if("${directory}" STREQUAL "${CMAKE_SOURCE_DIR}" AND
           (name STREQUAL ".git" OR name STREQUAL ".cache" OR name MATCHES "^build" OR name MATCHES "^venv"))
            continue()
        endif()
        _directory_nesting_sanity("${entry}" "${src_owner}" "${inc_owner}" "${tst_owner}")
    endforeach()
endfunction()

# Check the name of an external dependency.
function(_external_name_sanity name)
    if(NOT name MATCHES "^[A-Za-z0-9_.+-]+(::[A-Za-z0-9_.+-]+)+$" OR name MATCHES "(^|::)\\.\\.?($|::)")
        message(FATAL_ERROR "Invalid external dependency name: ${name}")
    endif()
endfunction()

# Check that an external dependency has a definition.
function(_external_definition_sanity name definition)
    if(NOT EXISTS "${definition}")
        message(FATAL_ERROR "No definition for external dependency ${name}: ${definition}")
    endif()
endfunction()

# Check that an external dependency created its target.
function(_external_target_sanity name)
    if(NOT TARGET "${name}")
        message(FATAL_ERROR "External dependency did not create target: ${name}")
    endif()
endfunction()

# Check that the required Newlib headers are available.
function(_newlib_xtensa_sanity directory)
    if(NOT EXISTS "${directory}/syscalls.h" OR NOT EXISTS "${directory}/xtensa/corebits.h")
        message(FATAL_ERROR "Newlib Xtensa headers are missing: ${directory}")
    endif()
endfunction()

# Check the arguments of a core declaration.
function(_core_sanity name boot unparsed)
    if("${name}" STREQUAL "" OR "${boot}" STREQUAL "")
        message(FATAL_ERROR "A core name and BOOT component are required")
    endif()
    if(NOT "${unparsed}" STREQUAL "")
        message(FATAL_ERROR "Unknown core arguments: ${unparsed}")
    endif()
endfunction()

# Check that a common directory has an include directory.
function(_add_common_sanity directory)
    if(NOT IS_DIRECTORY "${directory}/inc")
        message(FATAL_ERROR "Common include directory does not exist: ${directory}/inc")
    endif()
endfunction()

# Check the arguments of a library declaration.
function(_add_lib_arguments_sanity unparsed)
    if(NOT "${unparsed}" STREQUAL "")
        message(FATAL_ERROR "Unknown library arguments: ${unparsed}")
    endif()
endfunction()

# Check that a library discovery directory exists.
function(_add_lib_directory_sanity directory)
    if(NOT IS_DIRECTORY "${directory}")
        message(FATAL_ERROR "Library directory does not exist: ${directory}")
    endif()
endfunction()
