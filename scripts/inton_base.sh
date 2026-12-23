# Shared language-base selection for packaging scripts.
# Source this file after PROJECT_ROOT is set.
#
# Selection order:
#   1. INTON_BASE environment variable
#   2. caller-provided INTON_BASE_ARG (zh|en)
#   3. INTON_BASE in the project-root .env file
#   4. default: zh
#
# After inton_base_resolve:
#   INTON_BASE, INTON_BASE_DIR, INTON_SETTINGS, INTON_DATA,
#   INTON_PATTERNS, INTON_ICONS, INTON_PACKAGE, INTON_APP_NAME

inton_base_usage_line() {
    printf 'Language base: INTON_BASE=zh|en (from .env, default: zh)\n'
}

inton_base_from_dotenv() {
    local env_file="${PROJECT_ROOT}/.env"
    local line value=""
    [[ -f "$env_file" ]] || return 0
    while IFS= read -r line || [[ -n "$line" ]]; do
        line="${line#"${line%%[![:space:]]*}"}"
        line="${line%"${line##*[![:space:]]}"}"
        [[ -z "$line" || "$line" == \#* ]] && continue
        if [[ "$line" == export[[:space:]]* ]]; then
            line="${line#export}"
            line="${line#"${line%%[![:space:]]*}"}"
        fi
        if [[ "$line" == INTON_BASE=* ]]; then
            value="${line#INTON_BASE=}"
            value="${value#"${value%%[![:space:]]*}"}"
            value="${value%"${value##*[![:space:]]}"}"
            if [[ "$value" == \"*\" && "$value" == *\" ]]; then
                value="${value:1:-1}"
            elif [[ "$value" == \'*\' && "$value" == *\' ]]; then
                value="${value:1:-1}"
            fi
        fi
    done < "$env_file"
    printf '%s' "$value"
}

inton_base_resolve() {
    local requested="${INTON_BASE:-${INTON_BASE_ARG:-}}"
    if [[ -z "$requested" ]]; then
        requested="$(inton_base_from_dotenv)"
    fi
    requested="${requested:-zh}"
    requested="$(printf '%s' "$requested" | tr '[:upper:]' '[:lower:]')"
    case "$requested" in
        zh|en) INTON_BASE="$requested" ;;
        *)
            echo "ERROR: unknown language base '$requested'. Use zh or en." >&2
            exit 1
            ;;
    esac
    export INTON_BASE

    INTON_BASE_DIR="$PROJECT_ROOT/bases/$INTON_BASE"
    INTON_SETTINGS="$INTON_BASE_DIR/settings.ini"
    INTON_DATA="$INTON_BASE_DIR/data"
    INTON_PATTERNS="$INTON_DATA/patterns"
    INTON_ICONS="$INTON_BASE_DIR/icons"
    INTON_PACKAGING="$INTON_BASE_DIR/packaging/google-play"

    case "$INTON_BASE" in
        zh)
            INTON_PACKAGE="by.intoncore.intontrainer2.zh"
            INTON_APP_NAME="Intonation Trainer 2 (Chinese)"
            ;;
        en)
            INTON_PACKAGE="by.intoncore.intontrainer2.en"
            INTON_APP_NAME="Intonation Trainer 2 (English)"
            ;;
    esac
}

inton_base_require_files() {
    [[ -f "$INTON_SETTINGS" ]] || {
        echo "ERROR: $INTON_SETTINGS is missing" >&2
        exit 1
    }
    [[ -d "$INTON_PATTERNS" ]] || {
        echo "ERROR: $INTON_PATTERNS is missing. Place the $INTON_BASE reference recordings there." >&2
        exit 1
    }
    local wavs
    wavs="$(find "$INTON_PATTERNS" -iname '*.wav' -type f 2>/dev/null | wc -l | tr -d ' ')"
    [[ "${wavs:-0}" -gt 0 ]] || {
        echo "ERROR: $INTON_PATTERNS has no WAV templates." >&2
        exit 1
    }
    [[ -f "$INTON_ICONS/intontrainer.png" ]] || {
        echo "ERROR: $INTON_ICONS/intontrainer.png is missing" >&2
        exit 1
    }
}
