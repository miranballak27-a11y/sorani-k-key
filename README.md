# Sorani Kurdish iOS Keyboard (کوردیی سۆرانی)

A lightweight, native-feeling Sorani Kurdish iOS keyboard built with UIKit (`UIInputViewController`), featuring:

- **Apple-style iOS design**: Adaptive light & dark mode, key shadows, touch key-preview popups, and long-press alternate characters (`ڕ`, `ڵ`, `ۆ`, `ێ`, `چ`, `ژ`, `پ`, `ڤ`, `ھ`).
- **Native Apple keyboard sound effects**: Uses `UIInputViewAudioFeedback` + `UIDevice.current.playInputClick()` for authentic iOS key click sounds.
- **Sorani Kurdish Auto-Correction & Suggestions**: 3-slot prediction bar, spacebar autocorrect, and automatic Arabic-to-Sorani character normalization (`ي` → `ی`, `ك` → `ک`, `ة` → `ە`).
- **Custom App Icon Logo**: Included in `SoraniKeyboard/Assets.xcassets/AppIcon.appiconset`.

## Build the `.ipa` on GitHub Actions

1. Create a new repository on GitHub (e.g. `sorani-kurdish-keyboard`).
2. Push this folder to GitHub:
   ```bash
   git remote add origin https://github.com/<your-username>/sorani-kurdish-keyboard.git
   git branch -M main
   git push -u origin main
   ```
3. Open your repository's **Actions** tab on GitHub, click the latest **Build Sorani Kurdish IPA** run, and download **`SoraniKurdishKeyboard-ipa`** (`SoraniKurdishKeyboard.ipa`).
4. Sideload `SoraniKurdishKeyboard.ipa` onto your iPhone using **Sideloadly** or **AltStore**.
5. On your iPhone: **Settings → General → Keyboard → Keyboards → Add New Keyboard… → Sorani Keyboard**, and enable **Allow Full Access** for native key click sounds and preferences.
