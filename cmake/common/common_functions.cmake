include("${CMAKE_CURRENT_LIST_DIR}/sanity.cmake")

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

# Create a library and its SDK alias from the sources in a directory.
function(add_lib directory)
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

# Load optional component metadata in the target's local scope.
function(_load_component_meta directory TARGET)
    get_filename_component(component_name "${directory}" NAME)
    set(meta_file "${directory}/${component_name}.meta.cmake")
    _component_meta_sanity("${directory}" "${meta_file}")
    if(EXISTS "${meta_file}")
        include("${meta_file}")
    endif()
endfunction()
