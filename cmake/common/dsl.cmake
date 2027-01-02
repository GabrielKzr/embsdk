# Declare a platform core and its boot component.
function(core name)
    cmake_parse_arguments(CORE "" "BOOT" "" ${ARGN})
    _core_sanity("${name}" "${CORE_BOOT}" "${CORE_UNPARSED_ARGUMENTS}")

    set_property(GLOBAL APPEND PROPERTY EMBSDK_CORES "${name}")
    set_property(GLOBAL PROPERTY "EMBSDK_CORE_${name}_BOOT" "${CORE_BOOT}")
    set_property(GLOBAL APPEND PROPERTY EMBSDK_SELECTED_COMPONENTS "${CORE_BOOT}")
endfunction()

# Register an external dependency for later resolution.
function(add_external name)
    _external_name_sanity("${name}")
    get_property(externals GLOBAL PROPERTY EMBSDK_EXTERNALS)
    if(NOT name IN_LIST externals)
        set_property(GLOBAL APPEND PROPERTY EMBSDK_EXTERNALS "${name}")
    endif()
endfunction()
