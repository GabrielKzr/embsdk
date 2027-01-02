add_external(newlib::xtensa)

target_link_libraries(${TARGET}
    PRIVATE
        newlib::xtensa
)
