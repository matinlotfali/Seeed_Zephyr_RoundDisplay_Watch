# Add include directory
target_include_directories(app PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/inc)

# Add source files
target_sources(app PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/appBtnLed.c
)