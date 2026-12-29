# Google Play listing assets

Files for the Play Console store listing of **Intonation Trainer 2 (English)**
(`by.intoncore.intontrainer2.en`). This English edition is a separate Play app
from the Chinese listing:

https://play.google.com/store/apps/details?id=by.intoncore.intontrainer2.zh

| File | Role |
|---|---|
| `store-listing.md` | All required listing **text** (EN + RU), contact fields, category, What’s new, alt text |
| `icon-512.png` | English Play icon (512×512 RGBA PNG) |
| `icon-512-en.png` | Same English listing icon (upload this for `.en`). Also the source for the Android launcher icons in `bases/en/android/res/` |
| `feature-graphic-en.png` | Upload-ready English-edition feature graphic (1024×500, 24-bit sRGB PNG, no alpha) |
| `feature-graphic-en.svg` | Editable vector source for the feature graphic; do not upload this file |
| `screenshots/phone/` | 6 portrait phone captures (`1080×2400`) for the Play listing |
| `screenshots/tablet7/` | 6 portrait 7-inch tablet captures (`1200×1920`) for the Play listing |
| `screenshots/tablet10/` | 6 portrait 10-inch tablet captures (`1600×2560`) for the Play listing |
| `screenshots/README.md` | Filename-to-screen index for those captures |

Launcher icons for the APK/AAB are generated from `icon-512-en.png` into
`bases/en/android/res/` (legacy, round, and adaptive foreground).

## Paste order

1. Open **Grow users → Store presence → Main store listing**.
2. Copy the English name, short description, and full description from
   `store-listing.md`.
3. Add a **Russian** translation and paste the RU fields.
4. Upload `icon-512-en.png`.
5. Upload `feature-graphic-en.png`.
6. Upload the phone, 7-inch, and 10-inch screenshots from `screenshots/`
   (index in `screenshots/README.md`).
7. Open **Store settings** and fill category, tags, email, and website.
8. Paste the privacy-policy URL in **App content** / **Data safety**:
   https://intontrainer.by/intontrainer2policy.html

## Release tags

Every Play AAB is built from an annotated git tag. This English package has
its own Play listing. The first English upload tag is **`1.0.2`**
(`versionCode` 3). Existing tags `1.0.0` and `1.0.1` are the Chinese Play
releases; do not reuse or move them. Build with:

```bash
INTON_BASE=en ./scripts/build_android.sh arm64-v8a release
```

See `scripts/android_build_guide.md` for the rest of the Play readiness checklist.
