cmake_minimum_required(VERSION 3.20)
project(ChromeCore VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_library(ChromeCore STATIC
    Sources/ChromeCore/AutoMix/ChromeAutoMixPlanner.cpp
    Sources/ChromeCore/Audio/ChromeAudioDiagnostics.cpp
)
target_include_directories(ChromeCore PUBLIC Sources/ChromeCore)
target_compile_options(ChromeCore PRIVATE -Wall -Wextra -Wpedantic)

include(CTest)
if(BUILD_TESTING)
    add_executable(ChromeCoreTests Tests/ChromeCoreTests/ChromeCoreTests.cpp)
    target_link_libraries(ChromeCoreTests PRIVATE ChromeCore)
    add_test(NAME ChromeCoreTests COMMAND ChromeCoreTests)
endif()
