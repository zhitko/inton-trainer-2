# Language bases

Each trained language is a separate build. Copy `.env.example` to `.env` and
set `INTON_BASE=zh` or `INTON_BASE=en`. CMake, the IDE, and the packaging
scripts read that file, so the base does not need to be passed on every
command. After editing `.env`, rebuild: CMake treats `.env` as a configure
dependency, so the next IDE Run picks up the new base. `-DINTON_BASE=...`, a
leading `zh|en` script argument, or `INTON_BASE=...` in the environment still
override `.env`. Default without `.env` is `zh`.

| Base | Folder | Android package | App name |
|---|---|---|---|
| Chinese | `bases/zh/` | `by.intoncore.intontrainer2.zh` | Intonation Trainer 2 (Chinese) |
| English | `bases/en/` | `by.intoncore.intontrainer2.en` | Intonation Trainer 2 (English) |

Each base folder contains:

- `settings.ini` — default settings for that edition
- `icons/` — desktop / window / hicolor icons
- `android/res/` — launcher and adaptive icons
- `docs/quick_guide_en.md` and `docs/quick_guide_ru.md` — in-app quick guide
- `packaging/google-play/` — Play listing text and artwork
- `data/patterns/` — reference WAV templates (local, gitignored)

Build directories are separate:

```bash
cp .env.example .env   # then set INTON_BASE=zh or INTON_BASE=en

cmake -S . -B build_zh
cmake -S . -B build_en

./scripts/build_android.sh arm64-v8a release
```

Place missing WAV templates in `bases/<base>/data/patterns/` before building.
