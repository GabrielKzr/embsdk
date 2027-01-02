# Declare a platform core and its boot component.
function(core name)
    cmake_parse_arguments(CORE "" "BOOT" "" ${ARGN})
    _core_sanity("${name}" "${CORE_BOOT}" "${CORE_UNPARSED_ARGUMENTS}")

    set_property(GLOBAL APPEND PROPERTY EMBSDK_CORES "${name}")
    set_property(GLOBAL PROPERTY "EMBSDK_CORE_${name}_BOOT" "${CORE_BOOT}")
endfunction()
