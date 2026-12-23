# Play Console screenshots

Capture these from the **English** Android build. Do not reuse the Chinese
listing shots in `bases/zh/packaging/google-play/screenshots/`.

Light theme, English UI, portrait. Each folder should have the same six screens.
Filenames are `N_screen_name.png` and match the phone listing order.

| # | Screen | Phone `1080×2400` | 7-inch `1200×1920` | 10-inch `1600×2560` |
|---|---|---|---|---|
| 1 | Home (Start Training, progress) | `phone/1_home.png` | `tablet7/1_home.png` | `tablet10/1_home.png` |
| 2 | Reference sample categories | `phone/2_categories.png` | `tablet7/2_categories.png` | `tablet10/2_categories.png` |
| 3 | Phrase list | `phone/3_phrase_list.png` | `tablet7/3_phrase_list.png` | `tablet10/3_phrase_list.png` |
| 4 | Training, reference contour | `phone/4_training.png` | `tablet7/4_training.png` | `tablet10/4_training.png` |
| 5 | Training result (score + overlay) | `phone/5_training_result.png` | `tablet7/5_training_result.png` | `tablet10/5_training_result.png` |
| 6 | Settings | `phone/6_settings.png` | `tablet7/6_settings.png` | `tablet10/6_settings.png` |

Build and capture:

```bash
INTON_BASE=en ./scripts/build_android.sh x86_64 debug
INTON_BASE=en ./scripts/run_emulator.sh --screenshot home
```
