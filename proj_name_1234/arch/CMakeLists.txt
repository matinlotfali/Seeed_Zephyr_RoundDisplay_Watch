cmake_minimum_required(VERSION 3.20.0)

find_package(Zephyr REQUIRED HINTS $ENV{ZEPHYR_BASE})
project(project_name_1234)
zephyr_compile_definitions(PROJECT_NAME=${PROJECT_NAME})

target_sources(app PRIVATE src/main.c)


# Treat all app warnings as errors
target_compile_options(app PRIVATE -Werror)


# Include source directory
target_include_directories(app PRIVATE src)
target_include_directories(app PRIVATE src/common/inc)

# Include files that are common for all modules
add_subdirectory(src/common)
add_subdirectory(src/app)


# Include modules

if (CONFIG_APP_BUTTON_DRIVER)
    add_subdirectory(src/button)
endif()

if (CONFIG_APP_LED_DRIVER)
    add_subdirectory(src/led)
endif()

if (CONFIG_APP_TEMPLATE_DRIVER)
    add_subdirectory(src/template)
endif()