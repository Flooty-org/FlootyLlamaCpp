cmake_minimum_required(VERSION 3.14)
project(batch_shim VERSION 1.0.0 LANGUAGES C)

# Find the llama library
# On Windows, we need to link against the artifact-provided llama.dll
set(LLAMA_INCLUDE_DIR "$ENV{JULIA_DEPOT_PATH}/artifacts/..." CACHE PATH "Path to llama.h")
set(LLAMA_LIBRARY_DIR "$ENV{JULIA_DEPOT_PATH}/artifacts/..." CACHE PATH "Path to llama.dll")

# Create shared library
add_library(batch_shim SHARED
    batch_shim.c
    batch_shim.h
)

# Include directories
target_include_directories(batch_shim PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${LLAMA_INCLUDE_DIR}
)

# Link against llama (if needed - shim mostly uses inline operations)
# target_link_libraries(batch_shim ${LLAMA_LIBRARY_DIR}/llama.lib)

# Set library properties
set_target_properties(batch_shim PROPERTIES
    C_STANDARD 11
    C_STANDARD_REQUIRED ON
    POSITION_INDEPENDENT_CODE ON
)

# Installation rules
install(TARGETS batch_shim
    LIBRARY DESTINATION lib
    RUNTIME DESTINATION bin
    ARCHIVE DESTINATION lib
)

install(FILES batch_shim.h DESTINATION include)

# Platform-specific settings
if(WIN32)
    set_target_properties(batch_shim PROPERTIES
        WINDOWS_EXPORT_ALL_SYMBOLS ON
    )
endif()

# Print configuration
message(STATUS "Building batch_shim version ${PROJECT_VERSION}")
message(STATUS "Install prefix: ${CMAKE_INSTALL_PREFIX}")
