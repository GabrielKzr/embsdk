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
    set_target_properties(${application_name} PROPERTIES SUFFIX .elf)
endfunction()

# Create a boot library from the sources in a directory.
function(add_boot directory)
    file(GLOB_RECURSE boot_sources CONFIGURE_DEPENDS
        "${directory}/src/*.c"
        "${directory}/src/*.s"
        "${directory}/src/*.S"
    )
    _add_boot_sanity("${directory}" "${boot_sources}")

    get_filename_component(boot_name "${directory}" NAME)
    add_library(${boot_name} STATIC ${boot_sources})
endfunction()
