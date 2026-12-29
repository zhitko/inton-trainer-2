cmake_minimum_required(VERSION 3.16)

# Play versionName / git tag. Bump with QT_ANDROID_VERSION_CODE for each
# Play upload. See scripts/android_build_guide.md (Release versioning).
project(inton-trainer-2 VERSION 1.0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_STANDARD 17)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")
include(IntonBase)

find_package(Qt6 6.12.1 REQUIRED COMPONENTS Quick Multimedia LinguistTools)

# ---------------------------------------------------------------------------
# OpenMP: on Android the NDK ships libomp (clang runtime) but CMake's
# FindOpenMP won't discover it automatically when cross-compiling.
# We locate it manually and create a thin imported target that wraps it.
# ---------------------------------------------------------------------------
if(ANDROID)
    # Use CMAKE_ANDROID_ARCH_ABI to find the correct libomp for the target architecture
    find_library(OMP_LIBRARY
        NAMES omp
        PATHS "${CMAKE_ANDROID_NDK}/toolchains/llvm/prebuilt/linux-x86_64/lib/clang/*/lib/linux/${CMAKE_ANDROID_ARCH_ABI_TRIPLET}"
        NO_DEFAULT_PATH
    )
    if(NOT OMP_LIBRARY)
        # Fallback: try with ANDROID_ABI
        find_library(OMP_LIBRARY
            NAMES omp
            PATHS "${CMAKE_ANDROID_NDK}/toolchains/llvm/prebuilt/linux-x86_64/lib/clang/*/lib/linux/${ANDROID_ABI}"
            NO_DEFAULT_PATH
        )
    endif()
    if(NOT OMP_LIBRARY)
        message(WARNING
            "libomp not found in NDK. OpenMP support will be disabled on Android. "
            "Set OMP_LIBRARY manually to the path of libomp.so for your ABI."
        )
        set(ANDROID_OMP_FLAGS "")
    else()
        message(STATUS "Android OpenMP library: ${OMP_LIBRARY}")
        set(ANDROID_OMP_FLAGS "-fopenmp")
        add_library(AndroidOMP SHARED IMPORTED)
        set_target_properties(AndroidOMP PROPERTIES
            IMPORTED_LOCATION "${OMP_LIBRARY}"
        )
    endif()
else()
    find_package(OpenMP REQUIRED)
endif()

if(ANDROID)
    # Keep DWARF in Release objects so AGP can embed Play native debug symbols
    # (android/build.gradle: ndk.debugSymbolLevel = FULL). Packaged .so files
    # are still stripped; symbols go into AAB BUNDLE-METADATA.
    add_compile_options("$<$<CONFIG:Release>:-g>")
endif()

qt_standard_project_setup(REQUIRES 6.12.1 I18N_TRANSLATED_LANGUAGES en ru)

qt_add_executable(appinton-trainer-2
    main.cpp
    src/mingw_libstdcxx_compat.cpp
    src/api/audioapi.h
    src/api/audioapi.cpp
    src/api/fileapi.h
    src/api/fileapi.cpp
    src/api/wavfileapi.h
    src/api/wavfileapi.cpp
    src/api/analysisapi.h
    src/api/analysisapi.cpp
    src/api/settingsapi.h
    src/api/settingsapi.cpp
    src/api/statisticsapi.h
    src/api/statisticsapi.cpp
    src/api/qmllogger.h
    src/api/qmllogger.cpp
    src/api/helpers/settings.h
    src/api/helpers/settings.cpp
    src/api/helpers/statistics.h
    src/api/helpers/statistics.cpp
    src/api/helpers/beepplayer.h
    src/services/wavfileservice.h
    src/services/wavfileservice.cpp
    src/services/vadenergryservice.h
    src/services/vadenergryservice.cpp
    src/services/vadautocorrelationservice.h
    src/services/vadautocorrelationservice.cpp
    src/services/pitchservice.h
    src/services/pitchservice.cpp
    src/services/specservice.h
    src/services/specservice.cpp
    src/services/amplitudeservice.h
    src/services/amplitudeservice.cpp
    src/services/umpservice.h
    src/services/umpservice.cpp
    src/services/dpservice.h
    src/services/dpservice.cpp
    src/services/cdtwservice.h
    src/services/cdtwservice.cpp
    src/services/helpers/wavFile.h
    src/services/helpers/wavFile.cpp
    src/services/helpers/vectorutils.h
    src/services/helpers/vectorutils.cpp
    src/services/helpers/vectorutils_normalization.cpp
    src/services/helpers/vectorutils_interpolation.cpp
    src/services/helpers/vectorutils_smoothing.cpp
    src/services/helpers/fileLogger.h
)

target_include_directories(appinton-trainer-2 PRIVATE 
    ${CMAKE_CURRENT_SOURCE_DIR}/src/api
    ${CMAKE_CURRENT_SOURCE_DIR}/src/services
    ${CMAKE_CURRENT_SOURCE_DIR}/3rdparty/alglib-cpp/src
)

# alglib: AVX2/FMA/SSE2 kernels are x86-only; skip them on ARM Android
if(ANDROID)
    target_sources(appinton-trainer-2 PRIVATE
        3rdparty/alglib-cpp/src/alglibinternal.cpp
        3rdparty/alglib-cpp/src/alglibmisc.cpp
        3rdparty/alglib-cpp/src/ap.cpp
        3rdparty/alglib-cpp/src/dataanalysis.cpp
        3rdparty/alglib-cpp/src/diffequations.cpp
        3rdparty/alglib-cpp/src/fasttransforms.cpp
        3rdparty/alglib-cpp/src/integration.cpp
        3rdparty/alglib-cpp/src/interpolation.cpp
        3rdparty/alglib-cpp/src/linalg.cpp
        3rdparty/alglib-cpp/src/minlp.cpp
        3rdparty/alglib-cpp/src/optimization.cpp
        3rdparty/alglib-cpp/src/solvers.cpp
        3rdparty/alglib-cpp/src/specialfunctions.cpp
        3rdparty/alglib-cpp/src/statistics.cpp
    )
else()
    target_sources(appinton-trainer-2 PRIVATE
        3rdparty/alglib-cpp/src/alglibinternal.cpp
        3rdparty/alglib-cpp/src/alglibmisc.cpp
        3rdparty/alglib-cpp/src/ap.cpp
        3rdparty/alglib-cpp/src/dataanalysis.cpp
        3rdparty/alglib-cpp/src/diffequations.cpp
        3rdparty/alglib-cpp/src/fasttransforms.cpp
        3rdparty/alglib-cpp/src/integration.cpp
        3rdparty/alglib-cpp/src/interpolation.cpp
        3rdparty/alglib-cpp/src/kernels_avx2.cpp
        3rdparty/alglib-cpp/src/kernels_fma.cpp
        3rdparty/alglib-cpp/src/kernels_sse2.cpp
        3rdparty/alglib-cpp/src/linalg.cpp
        3rdparty/alglib-cpp/src/minlp.cpp
        3rdparty/alglib-cpp/src/optimization.cpp
        3rdparty/alglib-cpp/src/solvers.cpp
        3rdparty/alglib-cpp/src/specialfunctions.cpp
        3rdparty/alglib-cpp/src/statistics.cpp
    )
endif()

set(SPTK_BUILD_COMMANDS OFF CACHE BOOL "Build SPTK commands" FORCE)
add_subdirectory(3rdparty/SPTK)

set(qml_singletons
    ui/utils/AppScale.qml
    ui/utils/Icons.qml
    ui/utils/Logger.qml
    ui/utils/Theme.qml
)

set_source_files_properties(${qml_singletons}
    PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

set_source_files_properties(${INTON_ICON_PNG}
    PROPERTIES QT_RESOURCE_ALIAS res/icons/intontrainer.png)
set_source_files_properties(${INTON_GUIDE_EN}
    PROPERTIES QT_RESOURCE_ALIAS docs/quick_guide_en.md)
set_source_files_properties(${INTON_GUIDE_RU}
    PROPERTIES QT_RESOURCE_ALIAS docs/quick_guide_ru.md)

qt_add_qml_module(appinton-trainer-2
    URI inton-trainer-2
    VERSION 1.0
    QML_FILES
        ui/Main.qml
        ui/pages/RecordingPage.qml
        ui/pages/HomePage.qml
        ui/pages/RecordsPage.qml
        ui/pages/TemplatesPage.qml
        ui/pages/TemplateCategoriesPage.qml
        ui/pages/TemplateFilesPage.qml
        ui/pages/TemplatePage.qml
        ui/pages/TrainingPage.qml
        ui/pages/SettingsPage.qml
        ui/pages/UserGuidePage.qml
        ui/pages/PrivacyPolicyPage.qml
        ui/pages/LicensesPage.qml
        ui/components/cards/Card.qml
        ui/components/GraphCard.qml
        ui/components/FileTreeView.qml
        ui/components/FileTreeViewItem.qml
        ui/components/ListItem.qml
        ui/components/RecordItem.qml
        ui/components/PlayButton.qml
        ui/components/PlayRoundButton.qml
        ui/components/RecordRoundButton.qml
        ui/components/CustomButton.qml
        ui/components/DeleteButton.qml
        ui/components/WaveFormGraph.qml
        ui/components/Spectrogram2DGraph.qml
        ui/components/CircularProgress.qml
        ui/components/StatBox.qml
        ui/components/StartTrainingButton.qml
        ui/components/NavigationItem.qml
        ui/components/IconButton.qml
        ui/components/SurfaceCard.qml
        ui/components/ScoreRing.qml
        ui/components/ResultMetric.qml
        ui/components/SearchActionBar.qml
        ui/components/ListSectionHeader.qml
        ui/components/EmptyState.qml
        ui/components/ConfirmDialog.qml
        ui/components/VadCalibrationDialog.qml
        ui/components/SearchBar.qml
        ui/components/Chip.qml
        ${qml_singletons}
    RESOURCES
        res/fonts/fa-brands-400.ttf
        res/fonts/fa-regular-400.ttf
        res/fonts/fa-solid-900.ttf
        ${INTON_ICON_PNG}
        res/images/wave.png
        LICENSE
        ${INTON_GUIDE_EN}
        ${INTON_GUIDE_RU}
        docs/privacy_policy_en.md
        docs/privacy_policy_ru.md
        licenses/THIRD_PARTY_NOTICES.md
        licenses/LGPL-3.0.txt
        licenses/Font-Awesome-Free-LICENSE.txt
        licenses/LLVM-OpenMP-LICENSE.txt
        3rdparty/alglib-cpp/gpl2.txt
        3rdparty/alglib-cpp/gpl3.txt
        3rdparty/SPTK/LICENSE
        3rdparty/SPTK/third_party/WORLD/LICENSE
        3rdparty/SPTK/third_party/REAPER/LICENSE
        3rdparty/SPTK/third_party/SWIPE/LICENSE
        3rdparty/SPTK/third_party/Snack/LICENSE
        3rdparty/SPTK/third_party/GETOPT/LICENSE
)

qt_add_translations(appinton-trainer-2
    TS_FILES
        i18n/inton-trainer-2_en.ts
        i18n/inton-trainer-2_ru.ts
    QM_FILES_OUTPUT_VARIABLE
        qm_files
)

if(WIN32)
    set(INTON_RC_FILE "${CMAKE_BINARY_DIR}/intontrainer.rc")
    file(WRITE "${INTON_RC_FILE}" "IDI_ICON1 ICON \"${INTON_ICON_ICO}\"\n")
    target_sources(appinton-trainer-2 PRIVATE "${INTON_RC_FILE}")
endif()

if(APPLE AND EXISTS "${INTON_ICON_ICNS}")
    set_source_files_properties(${INTON_ICON_ICNS}
        PROPERTIES MACOSX_PACKAGE_LOCATION Resources)
    target_sources(appinton-trainer-2 PRIVATE ${INTON_ICON_ICNS})
endif()

set_target_properties(appinton-trainer-2 PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE_ICON_FILE intontrainer.icns
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

set_property(SOURCE main.cpp APPEND PROPERTY
    COMPILE_DEFINITIONS
        PROJECT_VERSION="${PROJECT_VERSION}"
        INTON_BASE="${INTON_BASE}"
        INTON_APP_NAME="${INTON_APP_NAME}"
)

if(ANDROID)
    set(INTON_ANDROID_PACKAGE_DIR "${CMAKE_BINARY_DIR}/android-package")
    file(MAKE_DIRECTORY "${INTON_ANDROID_PACKAGE_DIR}")
    file(COPY "${CMAKE_CURRENT_SOURCE_DIR}/android/"
        DESTINATION "${INTON_ANDROID_PACKAGE_DIR}"
        PATTERN "assets" EXCLUDE
        PATTERN "AndroidManifest.xml" EXCLUDE
        PATTERN "AndroidManifest.xml.in" EXCLUDE)
    configure_file(
        "${CMAKE_CURRENT_SOURCE_DIR}/android/AndroidManifest.xml.in"
        "${INTON_ANDROID_PACKAGE_DIR}/AndroidManifest.xml"
        @ONLY)
    file(COPY "${INTON_ANDROID_RES_DIR}/"
        DESTINATION "${INTON_ANDROID_PACKAGE_DIR}/res")

    set_target_properties(appinton-trainer-2 PROPERTIES
        QT_ANDROID_PACKAGE_SOURCE_DIR "${INTON_ANDROID_PACKAGE_DIR}"
        QT_ANDROID_TARGET_SDK_VERSION 36
        QT_ANDROID_COMPILE_SDK_VERSION 36
        QT_ANDROID_MIN_SDK_VERSION 26
        QT_ANDROID_VERSION_CODE 2  # increment on every Play AAB; must match the git tag table
        QT_ANDROID_VERSION_NAME "${PROJECT_VERSION}"
        QT_ANDROID_APP_NAME "${INTON_APP_NAME}"
        QT_ANDROID_PACKAGE_NAME "${INTON_PACKAGE_NAME}"
        # Uncompressed native libs, 16 KB zip-aligned by AGP 9.2. Required
        # so Play-generated APKs mmap .so files on 16 KB page-size devices.
        # Address Sanitizer builds should override this to TRUE.
        QT_ANDROID_LEGACY_PACKAGING FALSE
    )
    # Google Play (API 35+ / 16 KB page size): ELF LOAD segments must be
    # 16 KB aligned. NDK r28+ does this by default; keep the flags explicit.
    target_link_options(appinton-trainer-2 PRIVATE
        "-Wl,-z,max-page-size=16384"
        "-Wl,-z,common-page-size=16384"
    )
endif()

if(ANDROID)
    if(TARGET AndroidOMP)
        target_compile_options(appinton-trainer-2 PRIVATE ${ANDROID_OMP_FLAGS})
        target_link_libraries(appinton-trainer-2
            PRIVATE Qt6::Quick Qt6::Multimedia sptk AndroidOMP
        )
    else()
        target_link_libraries(appinton-trainer-2
            PRIVATE Qt6::Quick Qt6::Multimedia sptk
        )
    endif()

    # Copy runtime resources into android/assets/ so androiddeployqt bundles
    # them into the APK (extracted to AppDataLocation on device).
    add_custom_target(copy_runtime_resources ALL
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "${INTON_SETTINGS_FILE}"
            "${INTON_ANDROID_PACKAGE_DIR}/assets/settings.ini"
        COMMAND ${CMAKE_COMMAND} -E rm -rf
            "${INTON_ANDROID_PACKAGE_DIR}/assets/data/patterns"
        COMMAND ${CMAKE_COMMAND} -E copy_directory
            "${INTON_PATTERNS_DIR}"
            "${INTON_ANDROID_PACKAGE_DIR}/assets/data/patterns"
        COMMAND ${CMAKE_COMMAND} -E copy_directory
            "${INTON_DATA_DIR}/test"
            "${INTON_ANDROID_PACKAGE_DIR}/assets/data/test"
        COMMENT "Copying ${INTON_BASE} settings.ini and data/ to APK assets"
        DEPENDS "${CMAKE_SOURCE_DIR}/.env"
            "${INTON_SETTINGS_FILE}"
    )
else()
    target_link_libraries(appinton-trainer-2
        PRIVATE Qt6::Quick Qt6::Multimedia sptk OpenMP::OpenMP_CXX
    )

    # Copy runtime resources to build directory so settings.ini and data/ are
    # available next to the built executable. This runs at build time.
    add_custom_target(copy_runtime_resources ALL
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "${INTON_SETTINGS_FILE}"
            "${CMAKE_BINARY_DIR}/settings.ini"
        COMMAND ${CMAKE_COMMAND} -E rm -rf
            "${CMAKE_BINARY_DIR}/data/patterns"
        COMMAND ${CMAKE_COMMAND} -E copy_directory
            "${INTON_PATTERNS_DIR}"
            "${CMAKE_BINARY_DIR}/data/patterns"
        COMMAND ${CMAKE_COMMAND} -E copy_directory
            "${INTON_DATA_DIR}/test"
            "${CMAKE_BINARY_DIR}/data/test"
        COMMENT "Copying ${INTON_BASE} settings.ini and data/ to build directory"
        DEPENDS "${CMAKE_SOURCE_DIR}/.env"
            "${INTON_SETTINGS_FILE}"
    )
endif()

add_dependencies(appinton-trainer-2 copy_runtime_resources)

include(GNUInstallDirs)
install(TARGETS appinton-trainer-2
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
configure_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/packaging/by.intontrainer.IntonTrainer2.desktop.in"
    "${CMAKE_BINARY_DIR}/by.intontrainer.IntonTrainer2.desktop"
    @ONLY)
install(FILES "${CMAKE_BINARY_DIR}/by.intontrainer.IntonTrainer2.desktop"
    DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
install(DIRECTORY "${INTON_HICOLOR_DIR}/"
    DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor
    FILES_MATCHING PATTERN "*.png")
