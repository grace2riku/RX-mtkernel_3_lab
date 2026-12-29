cmake_minimum_required(VERSION 3.24)
project(host_tests LANGUAGES C CXX)

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
include(dependencies.cmake)
set(BUILD_GMOCK OFF CACHE BOOL "Build GoogleMock")
set(INSTALL_GTEST OFF CACHE BOOL "Install GoogleTest")
add_subdirectory("${googletest_SOURCE_DIR}" googletest EXCLUDE_FROM_ALL)

enable_testing()
add_executable(host_smoke forward.c forward_test.cpp)
# FFF 同梱の古い gtest/ を検索対象に含めない。
configure_file("${fff_SOURCE_DIR}/fff.h" include/fff.h COPYONLY)
target_include_directories(host_smoke PRIVATE "${CMAKE_CURRENT_BINARY_DIR}/include")
target_link_libraries(host_smoke PRIVATE GTest::gtest_main)
add_test(NAME host_smoke COMMAND host_smoke)
