include("${CMAKE_CURRENT_LIST_DIR}/sanity.cmake")

# Resolve registered external dependencies.
function(_resolve_externals)
    set(index 0)
    while(TRUE)
        get_property(externals GLOBAL PROPERTY EMBSDK_EXTERNALS)
        list(LENGTH externals count)
        if(index GREATER_EQUAL count)
            break()
        endif()
        list(GET externals ${index} external)
        string(REPLACE "::" "/" external_path "${external}")
        set(definition "${CMAKE_SOURCE_DIR}/cmake/dependencies/${external_path}.cmake")
        _external_definition_sanity("${external}" "${definition}")
        include("${definition}")
        _external_target_sanity("${external}")
        math(EXPR index "${index} + 1")
    endwhile()
endfunction()

# Create an application executable from the sources in a directory.
function(add_application directory)
    file(GLOB_RECURSE application_sources CONFIGURE_DEPENDS
        "${directory}/*.c"
        "${directory}/*.s"
        "${directory}/*.S"
    )
    _add_application_sanity("${directory}" "${application_sources}")

    get_filename_component(application_name "${directory}" NAME)
    add_executable(${application_name} ${application_sources})
    add_executable(embsdk::${application_name} ALIAS ${application_name})
    set_target_properties(${application_name} PROPERTIES SUFFIX .elf)
    _load_component_meta("${directory}" "${application_name}")
endfunction()

# Create a library or recursively discover selected libraries.
function(add_lib directory)
    cmake_parse_arguments(LIB "RECURSIVE" "" "" ${ARGN})
    _add_lib_arguments_sanity("${LIB_UNPARSED_ARGUMENTS}")
    _add_lib_directory_sanity("${directory}")
    if(LIB_RECURSIVE)
        _discover_libs("${directory}" found)
    else()
        _create_lib("${directory}")
    endif()
endfunction()

# Create a library and its SDK alias from the sources in a directory.
function(_create_lib directory)
    file(GLOB_RECURSE lib_sources CONFIGURE_DEPENDS
        "${directory}/src/*.c"
        "${directory}/src/*.s"
        "${directory}/src/*.S"
    )
    _add_lib_sanity("${directory}" "${lib_sources}")

    get_filename_component(lib_name "${directory}" NAME)
    add_library(${lib_name} STATIC ${lib_sources})
    add_library(embsdk::${lib_name} ALIAS ${lib_name})
    _load_component_meta("${directory}" "${lib_name}")
endfunction()

# Discover libraries selected by the current platform.
function(_discover_libs directory result)
    if(IS_DIRECTORY "${directory}/src")
        get_filename_component(lib_name "${directory}" NAME)
        get_property(selected GLOBAL PROPERTY EMBSDK_SELECTED_COMPONENTS)
        if(lib_name IN_LIST selected)
            _create_lib("${directory}")
            set(${result} TRUE PARENT_SCOPE)
        else()
            set(${result} FALSE PARENT_SCOPE)
        endif()
        return()
    endif()

    set(found FALSE)
    set(common_directories "")
    file(GLOB entries CONFIGURE_DEPENDS LIST_DIRECTORIES true "${directory}/*")
    foreach(entry IN LISTS entries)
        if(NOT IS_DIRECTORY "${entry}" OR IS_SYMLINK "${entry}")
            continue()
        endif()
        get_filename_component(name "${entry}" NAME)
        if(EXISTS "${entry}/CMakeLists.txt")
            _has_selected_lib("${entry}" child_selected)
            if(child_selected)
                file(RELATIVE_PATH binary_path "${CMAKE_SOURCE_DIR}" "${entry}")
                add_subdirectory("${entry}" "${CMAKE_BINARY_DIR}/_components/${binary_path}")
                set(found TRUE)
            endif()
        # ACCEPTED: common directories create interface targets for selected components.
        elseif(name STREQUAL "common")
            list(APPEND common_directories "${entry}")
        else()
            _discover_libs("${entry}" child_found)
            if(child_found)
                set(found TRUE)
            endif()
        endif()
    endforeach()
    if(found)
        foreach(common_dir IN LISTS common_directories)
            _create_common("${common_dir}")
        endforeach()
    endif()
    set(${result} "${found}" PARENT_SCOPE)
endfunction()

# Check whether a directory contains a selected component.
function(_has_selected_lib directory result)
    get_filename_component(name "${directory}" NAME)
    get_property(selected GLOBAL PROPERTY EMBSDK_SELECTED_COMPONENTS)
    if(name IN_LIST selected)
        set(${result} TRUE PARENT_SCOPE)
        return()
    endif()

    file(GLOB entries CONFIGURE_DEPENDS LIST_DIRECTORIES true "${directory}/*")
    foreach(entry IN LISTS entries)
        if(IS_DIRECTORY "${entry}" AND NOT IS_SYMLINK "${entry}")
            _has_selected_lib("${entry}" child_selected)
            if(child_selected)
                set(${result} TRUE PARENT_SCOPE)
                return()
            endif()
        endif()
    endforeach()
    set(${result} FALSE PARENT_SCOPE)
endfunction()

# Load optional component metadata in the target's local scope.
function(_load_component_meta directory TARGET)
    get_filename_component(component_name "${directory}" NAME)
    set(meta_file "${directory}/${component_name}.meta.cmake")
    _component_meta_sanity("${directory}" "${meta_file}")
    if(EXISTS "${meta_file}")
        include("${meta_file}")
    endif()
endfunction()

# Create an interface library for a common directory.
function(add_common directory)
    _create_common("${directory}")
endfunction()

# Create the interface target for a common directory.
function(_create_common directory)
    _add_common_sanity("${directory}")
    file(RELATIVE_PATH common_path "${CMAKE_SOURCE_DIR}" "${directory}")
    string(REPLACE "/" "_" common_name "${common_path}")
    add_library(${common_name} INTERFACE)
    add_library(embsdk::${common_name} ALIAS ${common_name})
    target_include_directories(${common_name} INTERFACE "${directory}/inc")
    _load_component_meta("${directory}" "${common_name}")
endfunction()
