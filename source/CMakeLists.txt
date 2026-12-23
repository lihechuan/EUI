cmake_minimum_required(VERSION 3.20)

project(euiplugin VERSION 1.0)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

if (EUI_BUILD_STATIC_LIB)
    add_definitions(-DEUI_BUILD_STATIC_LIB -DQT_STATICPLUGIN)
endif()

set(EUI_QT_COMPONENTS Core Quick Qml Widgets Network PrintSupport)
if(EMSCRIPTEN)
    find_package(Qt${QT_VERSION_MAJOR} QUIET COMPONENTS Concurrent)
endif()
if(NOT EMSCRIPTEN OR TARGET Qt${QT_VERSION_MAJOR}::Concurrent)
    list(APPEND EUI_QT_COMPONENTS Concurrent)
endif()
find_package(Qt${QT_VERSION_MAJOR} REQUIRED COMPONENTS ${EUI_QT_COMPONENTS})

set(EUI_QML_IMPORTS_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/qt5/imports")
set(EUI_RESOURCE_FILE "${EUI_QML_IMPORTS_DIRECTORY}/eui.qrc")
if(QT_VERSION_MAJOR EQUAL 6)
    find_package(Python3 REQUIRED COMPONENTS Interpreter)
    find_package(Qt6 6.5 REQUIRED COMPONENTS Core5Compat ShaderTools)
    file(GLOB_RECURSE EUI_QML_INPUTS CONFIGURE_DEPENDS "${EUI_QML_IMPORTS_DIRECTORY}/*")
    set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS
        ${EUI_QML_INPUTS} "${CMAKE_CURRENT_SOURCE_DIR}/.cmake/prepare_qt6.py"
    )
    set(EUI_QT6_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/qt6")
    execute_process(
        COMMAND "${Python3_EXECUTABLE}" "${CMAKE_CURRENT_SOURCE_DIR}/.cmake/prepare_qt6.py"
            "${CMAKE_CURRENT_SOURCE_DIR}/qt5" "${EUI_QT6_DIRECTORY}"
        COMMAND_ERROR_IS_FATAL ANY
    )
    set(EUI_RESOURCE_FILE "${EUI_QT6_DIRECTORY}/eui.qrc")
    set(EUI_QML_IMPORTS_DIRECTORY "${EUI_QT6_DIRECTORY}/imports")
endif()

file(GLOB_RECURSE CPP_FILES CONFIGURE_DEPENDS *.cpp *.h)
list(REMOVE_ITEM CPP_FILES "${CMAKE_CURRENT_SOURCE_DIR}/static/EUIPluginImport.cpp")
foreach(filepath ${CPP_FILES})
    string(REPLACE "${CMAKE_CURRENT_SOURCE_DIR}/" "" filename ${filepath})
    list(APPEND sources_files ${filename})
endforeach(filepath)

if (EUI_BUILD_STATIC_LIB)
    set(LIB_TYPE "STATIC")
else()
    set(LIB_TYPE "SHARED")
endif()

if (EUI_BUILD_STATIC_LIB)
    set(PLUGIN_TARGET_NAME "")
else()
    set(PLUGIN_TARGET_NAME ${PROJECT_NAME})
endif()

set(EUI_DIRECTORY ${CMAKE_CURRENT_LIST_DIR})

list(APPEND CMAKE_MODULE_PATH ${EUI_DIRECTORY}/.cmake)
include(QmlPlugin)
add_qmlplugin(${PROJECT_NAME}
    URI "EUI"
    VERSION 1.0
    SOURCES ${sources_files} ${EUI_VERSION_RC_PATH} ${EUI_RESOURCE_FILE} Charts.qrc
    QMLFILES ${qml_files}
    QMLDIR "${EUI_QML_IMPORTS_DIRECTORY}/eui"
    BINARY_DIR ${EUI_QML_PLUGIN_DIRECTORY}
    LIBTYPE ${LIB_TYPE}
)

if(EUI_BUILD_STATIC_LIB)
    include(GNUInstallDirs)
    set(EUI_CMAKE_DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/EUI")
    add_library(EUI::Plugin ALIAS ${PROJECT_NAME})
    set_target_properties(${PROJECT_NAME} PROPERTIES EXPORT_NAME Plugin)
    set_property(TARGET ${PROJECT_NAME} APPEND PROPERTY AUTOMOC_MOC_OPTIONS "-Muri=EUI")
    if(EMSCRIPTEN AND QT_VERSION_MAJOR EQUAL 5)
        target_link_options(${PROJECT_NAME} INTERFACE
            --bind "SHELL:-s FETCH=1" "SHELL:-s EXTRA_EXPORTED_RUNTIME_METHODS=[UTF16ToString,stringToUTF16]"
        )
    endif()
    target_sources(${PROJECT_NAME}
        PRIVATE static/EUIStaticModule.qrc
        INTERFACE
            "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/static/EUIPluginImport.cpp>"
            "$<INSTALL_INTERFACE:${EUI_CMAKE_DESTINATION}/EUIPluginImport.cpp>"
    )
endif()

if(QT_VERSION_MAJOR EQUAL 6)
    qt_add_shaders(${PROJECT_NAME} eui_shaders
        OUTPUT_TARGETS EUI_SHADER_TARGETS
        PREFIX "/qt/qml/EUI/Shaders"
        BASE "${EUI_QT6_DIRECTORY}/shaders"
        FILES
            "${EUI_QT6_DIRECTORY}/shaders/motion-blur.frag"
            "${EUI_QT6_DIRECTORY}/shaders/theme-reveal.frag"
            "${EUI_QT6_DIRECTORY}/shaders/theme-switch.frag"
    )
endif()

if(MINGW)
    set_target_properties(${PROJECT_NAME} PROPERTIES PREFIX "")
endif()

if(MSVC OR MINGW OR EUI_BUILD_STATIC_LIB)
    set_target_properties(${PROJECT_NAME} PROPERTIES DEBUG_POSTFIX "d")
endif()
if(EUI_BUILD_STATIC_LIB)
    set_target_properties(${PROJECT_NAME} PROPERTIES
        MINSIZEREL_POSTFIX "-minsizerel"
        RELWITHDEBINFO_POSTFIX "-relwithdebinfo")
endif()

target_link_libraries(${PROJECT_NAME} PUBLIC
    Qt${QT_VERSION_MAJOR}::Core
    Qt${QT_VERSION_MAJOR}::Quick
    Qt${QT_VERSION_MAJOR}::Qml
    Qt${QT_VERSION_MAJOR}::Network
    Qt${QT_VERSION_MAJOR}::Widgets
    Qt${QT_VERSION_MAJOR}::PrintSupport
)
include(.cmake/FindEuiPdf.cmake)
eui_find_pdf(${QT_VERSION_MAJOR})
if(TARGET Qt${QT_VERSION_MAJOR}::Pdf)
    target_compile_definitions(${PROJECT_NAME} PRIVATE EUI_HAS_PDF)
    target_link_libraries(${PROJECT_NAME} PRIVATE Qt${QT_VERSION_MAJOR}::Pdf)
    set(EUI_HAS_PDF ON)
else()
    set(EUI_HAS_PDF OFF)
endif()
if(TARGET Qt${QT_VERSION_MAJOR}::Concurrent)
    target_link_libraries(${PROJECT_NAME} PUBLIC Qt${QT_VERSION_MAJOR}::Concurrent)
endif()

target_link_libraries(${PROJECT_NAME} PRIVATE Qt${QT_VERSION_MAJOR}::GuiPrivate Qt${QT_VERSION_MAJOR}::QmlPrivate)

find_program(QML_PLUGIN_DUMP NAMES qmlplugindump HINTS "${QT_SDK_DIR}/bin" NO_DEFAULT_PATH)
if(QML_PLUGIN_DUMP AND QT_VERSION_MAJOR EQUAL 5 AND NOT EUI_BUILD_STATIC_LIB)
    set(EUI_QMLTYPES_FILE ${CMAKE_CURRENT_SOURCE_DIR}/qt5/imports/eui/plugins.qmltypes)
    add_custom_target(Script-Generate-QmlTypes
        COMMAND ${CMAKE_COMMAND}
            -DQML_PLUGIN_DUMP=${QML_PLUGIN_DUMP}
            -DQML_IMPORT_PATH=$<TARGET_FILE_DIR:${PROJECT_NAME}>
            -DOUTPUT_FILE=${EUI_QMLTYPES_FILE}
            -P ${CMAKE_CURRENT_SOURCE_DIR}/.cmake/GenerateQmlTypes.cmake
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            ${EUI_QMLTYPES_FILE}
            $<TARGET_FILE_DIR:${PROJECT_NAME}>/EUI/plugins.qmltypes
        DEPENDS ${PROJECT_NAME}
        COMMENT "Generating EUI/plugins.qmltypes"
        VERBATIM
    )
endif()

if(EUI_BUILD_STATIC_LIB)
    include(CMakePackageConfigHelpers)
    configure_package_config_file(.cmake/EUIConfig.cmake.in "${CMAKE_CURRENT_BINARY_DIR}/EUIConfig.cmake"
        INSTALL_DESTINATION "${EUI_CMAKE_DESTINATION}")
    write_basic_package_version_file("${CMAKE_CURRENT_BINARY_DIR}/EUIConfigVersion.cmake"
        VERSION "${EUI_VERSION}" COMPATIBILITY SameMajorVersion)
    install(TARGETS ${PROJECT_NAME} ${EUI_SHADER_TARGETS} EXPORT EUITargets
        ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
        OBJECTS DESTINATION "${CMAKE_INSTALL_LIBDIR}/EUI")
    install(EXPORT EUITargets NAMESPACE EUI:: DESTINATION "${EUI_CMAKE_DESTINATION}")
    install(FILES static/EUIPluginImport.cpp .cmake/FindEuiPdf.cmake "${CMAKE_CURRENT_BINARY_DIR}/EUIConfig.cmake"
        "${CMAKE_CURRENT_BINARY_DIR}/EUIConfigVersion.cmake" DESTINATION "${EUI_CMAKE_DESTINATION}")
else()
    install(TARGETS ${PROJECT_NAME}
        RUNTIME DESTINATION imports/EUI
        LIBRARY DESTINATION imports/EUI
        ARCHIVE DESTINATION lib
    )
    install(DIRECTORY ${EUI_QML_IMPORTS_DIRECTORY}/eui/ DESTINATION imports/EUI)
endif()
