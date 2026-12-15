cmake_minimum_required(VERSION 3.20)

if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
    project(EUIStaticConsumer LANGUAGES CXX)
    find_package(EUI CONFIG REQUIRED)
    enable_testing()
else()
    find_package(Qt${QT_VERSION_MAJOR} REQUIRED COMPONENTS QuickTest)
    add_executable(eui_static_qml_tests qml.cpp)
    target_link_libraries(eui_static_qml_tests PRIVATE EUI::Plugin Qt${QT_VERSION_MAJOR}::QuickTest)
endif()

add_executable(eui_static_consumer main.cpp)
target_link_libraries(eui_static_consumer PRIVATE EUI::Plugin)
add_test(NAME EUI.StaticConsumer COMMAND eui_static_consumer)
set_tests_properties(EUI.StaticConsumer PROPERTIES
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software"
)
