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

set(app "${CMAKE_CURRENT_SOURCE_DIR}/../../RX-mtkernel_3/mtkernel_3/kernel/usermain/app")
add_executable(host_led "${app}/led.c" led_test.cpp)
target_include_directories(host_led PRIVATE "${app}")

add_executable(host_button "${app}/button.c" button_test.cpp)
target_include_directories(host_button PRIVATE "${app}")

foreach(target host_smoke host_led host_button)
    target_include_directories(${target} PRIVATE "${CMAKE_CURRENT_BINARY_DIR}/include")
    target_link_libraries(${target} PRIVATE GTest::gtest_main)
    add_test(NAME ${target} COMMAND ${target})
endforeach()
