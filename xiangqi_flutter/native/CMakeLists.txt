cmake_minimum_required(VERSION 3.18)
project(pikafish_ffi LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -O3 -DNDEBUG -DUSE_PTHREADS -DNO_PREFETCH -DIS_64BIT -DZSTD_DISABLE_ASM")

set(PIKAFISH_SRC "${CMAKE_CURRENT_SOURCE_DIR}/pikafish/src")

file(GLOB_RECURSE PIKAFISH_SOURCES "${PIKAFISH_SRC}/*.cpp")
list(REMOVE_ITEM PIKAFISH_SOURCES "${PIKAFISH_SRC}/main.cpp")
file(GLOB_RECURSE UNIVERSAL_SOURCES "${PIKAFISH_SRC}/universal/*.cpp")
list(REMOVE_ITEM PIKAFISH_SOURCES ${UNIVERSAL_SOURCES})

add_library(pikafish SHARED
    ffi_bridge.cpp
    ${PIKAFISH_SOURCES}
)

target_include_directories(pikafish PRIVATE ${PIKAFISH_SRC})

if(NOT ANDROID)
    target_link_libraries(pikafish pthread)
endif()
