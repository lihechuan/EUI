function(eui_find_pdf major)
    if(EMSCRIPTEN OR TARGET Qt${major}::Pdf)
        return()
    endif()
    find_package(Qt${major}Pdf QUIET CONFIG)
    if(TARGET Qt${major}::Pdf OR NOT major EQUAL 5 OR NOT WIN32)
        return()
    endif()

    # Some Qt 5.15 kits ship Pdf libraries with WebEngine and the public headers with Sources.
    get_filename_component(prefix "${Qt5Core_DIR}/../../.." ABSOLUTE)
    find_path(EUI_PDF_INCLUDE QtPdf/qpdfdocument.h
        PATHS "${prefix}/include" "${prefix}/../Src/qtwebengine/include" NO_DEFAULT_PATH)
    find_library(EUI_PDF_LIBRARY Qt5Pdf PATHS "${prefix}/lib" NO_DEFAULT_PATH)
    find_library(EUI_PDF_LIBRARY_DEBUG Qt5Pdfd PATHS "${prefix}/lib" NO_DEFAULT_PATH)
    if(EUI_PDF_INCLUDE AND EUI_PDF_LIBRARY)
        add_library(Qt5::Pdf UNKNOWN IMPORTED)
        set_target_properties(Qt5::Pdf PROPERTIES
            IMPORTED_LOCATION "${EUI_PDF_LIBRARY}"
            INTERFACE_INCLUDE_DIRECTORIES "${EUI_PDF_INCLUDE}"
        )
        if(EUI_PDF_LIBRARY_DEBUG)
            set_target_properties(Qt5::Pdf PROPERTIES IMPORTED_LOCATION_DEBUG "${EUI_PDF_LIBRARY_DEBUG}")
        endif()
    endif()
endfunction()
