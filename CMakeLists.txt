cmake_minimum_required(VERSION 3.15)

project(cfury C)
 
set(CMAKE_C_COMPILER clang)

# Enforce C23 standard
set(CMAKE_C_STANDARD 23)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)


# Set this BEFORE project() to ensure it's available during compiler checks
if(WIN32)
    # Define paths early - using splat directories which have proper casing
    set(XWIN_VCRT_HEADERS "${CMAKE_SOURCE_DIR}/.xwin-cache/splat/VC/Tools/MSVC/14.44.17.14/include")
    set(XWIN_SDK_UCRT_HEADERS "${CMAKE_SOURCE_DIR}/.xwin-cache/splat/Windows Kits/10/Include/10.0.26100/ucrt")
    set(XWIN_SDK_UM_HEADERS "${CMAKE_SOURCE_DIR}/.xwin-cache/splat/Windows Kits/10/Include/10.0.26100/um")
    set(XWIN_SDK_SHARED_HEADERS "${CMAKE_SOURCE_DIR}/.xwin-cache/splat/Windows Kits/10/Include/10.0.26100/shared")
    set(XWIN_VCRT_LIBS "${CMAKE_SOURCE_DIR}/.xwin-cache/splat/VC/Tools/MSVC/14.44.17.14/lib")
    set(XWIN_SDK_LIBS "${CMAKE_SOURCE_DIR}/.xwin-cache/splat/Windows Kits/10/Lib/10.0.26100")
endif()

# Create build output directory variables
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)

# Set default build type if not specified
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type (Release or Debug)" FORCE)
endif()

# Clang compiler flags
# Release build: aggressive optimizations including LTO
if(CMAKE_BUILD_TYPE STREQUAL "Release")
    add_compile_options(-march=native -O3 -flto)
    add_link_options(-flto)
    # Clang-specific optimizations
    add_compile_options(-fvectorize -fslp-vectorize)
endif()

# Debug build: -g for debug symbols
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    add_compile_options(-g)
endif()

# Enable all warnings
add_compile_options(-Wall -Wextra -Wpedantic)

# Source files
set(SOURCES
    src/main.c
)

# Create executable
add_executable(${PROJECT_NAME} ${SOURCES})

# Add xwin include directories for Windows
if(WIN32)
    target_include_directories(${PROJECT_NAME} SYSTEM PRIVATE
        "${XWIN_VCRT_HEADERS}"
        "${XWIN_SDK_UCRT_HEADERS}"
        "${XWIN_SDK_UM_HEADERS}"
        "${XWIN_SDK_SHARED_HEADERS}"
    )
    
    # Add library search directories
    target_link_directories(${PROJECT_NAME} PRIVATE
        "${XWIN_VCRT_LIBS}/x86_64"
        "${XWIN_SDK_LIBS}/ucrt/x86_64"
        "${XWIN_SDK_LIBS}/um/x86_64"
    )
    
    # Add linker options
    target_link_options(${PROJECT_NAME} PRIVATE
        -fuse-ld=lld-link
        "SHELL:-Xlinker /NODEFAULTLIB:libcmt.lib"
        "SHELL:-Xlinker /NODEFAULTLIB:libcmtd.lib"
        "SHELL:-Xlinker /DEFAULTLIB:libvcruntime.lib"
        "SHELL:-Xlinker /MANIFEST:EMBED"
        "SHELL:-Xlinker /MANIFESTINPUT:${CMAKE_SOURCE_DIR}/src/manifest.xml"
    )
endif()


message(STATUS "==============================")
message(STATUS "C Fury Build Configuration")
message(STATUS "==============================")
message(STATUS "C Standard: C${CMAKE_C_STANDARD}")
message(STATUS "Compiler: ${CMAKE_C_COMPILER_ID} (${CMAKE_C_COMPILER})")
message(STATUS "Build Type: ${CMAKE_BUILD_TYPE}")
message(STATUS "==============================")
