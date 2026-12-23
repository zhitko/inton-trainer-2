# Language-base selection. Each base lives in bases/<id>/ and ships its own
# settings.ini, icons, pattern library, Android launcher rasters, and Play listing.
#
# Selection order:
#   1. INTON_BASE environment variable
#   2. INTON_BASE in the project-root .env file
#   3. -DINTON_BASE / CMake cache
#   4. default: zh
#
# .env is a configure dependency: changing INTON_BASE re-runs CMake on the
# next build, including IDE Run, so the launched binary matches the file.

set_property(DIRECTORY "${CMAKE_SOURCE_DIR}" APPEND PROPERTY
    CMAKE_CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/.env")

function(inton_read_dotenv out_var)
    set(_value "")
    set(_env_file "${CMAKE_SOURCE_DIR}/.env")
    if(EXISTS "${_env_file}")
        file(STRINGS "${_env_file}" _lines)
        foreach(_line IN LISTS _lines)
            string(STRIP "${_line}" _line)
            if(_line STREQUAL "" OR _line MATCHES "^#")
                continue()
            endif()
            if(_line MATCHES "^export[ \t]+(.*)$")
                set(_line "${CMAKE_MATCH_1}")
            endif()
            if(_line MATCHES "^INTON_BASE[ \t]*=[ \t]*(.*)$")
                set(_value "${CMAKE_MATCH_1}")
                string(STRIP "${_value}" _value)
                if(_value MATCHES "^\"(.*)\"$" OR _value MATCHES "^'(.*)'$")
                    set(_value "${CMAKE_MATCH_1}")
                endif()
            endif()
        endforeach()
    endif()
    set(${out_var} "${_value}" PARENT_SCOPE)
endfunction()

set(_inton_base_cached "${INTON_BASE}")
inton_read_dotenv(_inton_base_dotenv)

if(DEFINED ENV{INTON_BASE} AND NOT "$ENV{INTON_BASE}" STREQUAL "")
    set(_inton_base_resolved "$ENV{INTON_BASE}")
    set(_inton_base_source "environment")
elseif(NOT _inton_base_dotenv STREQUAL "")
    set(_inton_base_resolved "${_inton_base_dotenv}")
    set(_inton_base_source ".env")
elseif(NOT _inton_base_cached STREQUAL "")
    set(_inton_base_resolved "${_inton_base_cached}")
    set(_inton_base_source "CMake cache")
else()
    set(_inton_base_resolved "zh")
    set(_inton_base_source "default")
endif()

set(INTON_BASE "${_inton_base_resolved}" CACHE STRING "Training language base: zh or en" FORCE)
set_property(CACHE INTON_BASE PROPERTY STRINGS zh en)
string(TOLOWER "${INTON_BASE}" INTON_BASE)

if(NOT INTON_BASE MATCHES "^(zh|en)$")
    message(FATAL_ERROR "INTON_BASE must be zh or en, got '${INTON_BASE}'")
endif()

set(INTON_BASE_DIR "${CMAKE_SOURCE_DIR}/bases/${INTON_BASE}")
set(INTON_SETTINGS_FILE "${INTON_BASE_DIR}/settings.ini")
set(INTON_DATA_DIR "${INTON_BASE_DIR}/data")
set(INTON_PATTERNS_DIR "${INTON_DATA_DIR}/patterns")
set(INTON_ICONS_DIR "${INTON_BASE_DIR}/icons")
set(INTON_ICON_PNG "${INTON_ICONS_DIR}/intontrainer.png")
set(INTON_ICON_ICO "${INTON_ICONS_DIR}/intontrainer.ico")
set(INTON_ICON_ICNS "${INTON_ICONS_DIR}/intontrainer.icns")
set(INTON_HICOLOR_DIR "${INTON_ICONS_DIR}/hicolor")
set(INTON_ANDROID_RES_DIR "${INTON_BASE_DIR}/android/res")
set(INTON_GUIDE_EN "${INTON_BASE_DIR}/docs/quick_guide_en.md")
set(INTON_GUIDE_RU "${INTON_BASE_DIR}/docs/quick_guide_ru.md")
set(INTON_PACKAGING_DIR "${INTON_BASE_DIR}/packaging/google-play")

if(INTON_BASE STREQUAL "zh")
    set(INTON_APP_NAME "Intonation Trainer 2 (Chinese)")
    set(INTON_PACKAGE_NAME "by.intoncore.intontrainer2.zh")
    set(INTON_DESKTOP_COMMENT "Practice and analyze Chinese speech intonation")
elseif(INTON_BASE STREQUAL "en")
    set(INTON_APP_NAME "Intonation Trainer 2 (English)")
    set(INTON_PACKAGE_NAME "by.intoncore.intontrainer2.en")
    set(INTON_DESKTOP_COMMENT "Practice and analyze English speech intonation")
endif()

foreach(_required
        "${INTON_SETTINGS_FILE}"
        "${INTON_ICON_PNG}"
        "${INTON_GUIDE_EN}"
        "${INTON_GUIDE_RU}")
    if(NOT EXISTS "${_required}")
        message(FATAL_ERROR "Language base '${INTON_BASE}' is missing ${_required}")
    endif()
endforeach()

if(NOT EXISTS "${INTON_PATTERNS_DIR}")
    message(FATAL_ERROR
        "Language base '${INTON_BASE}' is missing ${INTON_PATTERNS_DIR}. "
        "Place the reference WAV templates there before configuring.")
endif()

message(STATUS "Language base: ${INTON_BASE} (${INTON_APP_NAME}, from ${_inton_base_source})")
message(STATUS "  settings: ${INTON_SETTINGS_FILE}")
message(STATUS "  patterns: ${INTON_PATTERNS_DIR}")
message(STATUS "  icons:    ${INTON_ICONS_DIR}")
message(STATUS "  package:  ${INTON_PACKAGE_NAME}")

set(_inton_base_stamp "${CMAKE_BINARY_DIR}/.inton_base")
if(EXISTS "${_inton_base_stamp}")
    file(READ "${_inton_base_stamp}" _inton_base_previous)
    string(STRIP "${_inton_base_previous}" _inton_base_previous)
    if(NOT _inton_base_previous STREQUAL INTON_BASE)
        file(REMOVE "${CMAKE_BINARY_DIR}/statistics.json")
        message(STATUS "  base changed from ${_inton_base_previous} to ${INTON_BASE}; cleared statistics.json")
    endif()
endif()
file(WRITE "${_inton_base_stamp}" "${INTON_BASE}\n")
