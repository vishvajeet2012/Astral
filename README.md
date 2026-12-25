# The Last Ember · Asterfall Demo

Carry the Ember home. Follow the golden chevrons through seven areas, free the three guardians and use Interact at the Beacon. The game runs offline.

## Download a GitHub Actions build

Both workflows run on pushes to `main`, version tags starting with `v` and manual runs. Each uses the official Godot 4.7.2 release editor and templates with pinned SHA-512 checksums. Both run the gameplay and save tests before exporting.

1. Open [Windows x64 release](https://github.com/vishvajeet2012/Astral/actions/workflows/windows.yml) or [Android APK release](https://github.com/vishvajeet2012/Astral/actions/workflows/android.yml). To build again, choose **Run workflow** on `main`.
2. Sign in to GitHub, open a successful run and download the ZIP under **Artifacts**. Artifacts are kept for 30 days.
3. Extract the ZIP. Windows needs both the EXE and PCK files. On Android, copy the APK to the phone and open it in Files. The ZIP includes SHA-256 checksums.

### Android production signing

The APK targets Android API 36 and supports ARM64 and ARMv7. With no signing secrets configured, normal branch builds generate **LastEmber-test.apk** using a temporary key and package `com.asterfall.lastember.preview`. It installs separately from the production app. A new preview uses a new key, so uninstalling the old preview may be necessary and erases preview saves.

To build **LastEmber-production.apk** for `com.asterfall.lastember`, open **Settings → Secrets and variables → Actions → New repository secret**. Use your existing production key for updates, keep a secure backup and never commit passwords, keystores or base64 files.

| Repository secret | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Complete JKS or PKCS12 file encoded as one base64 line |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | Signing key alias |
| `ANDROID_KEY_PASSWORD` | Private key password, optional if it matches the keystore password |

On Windows, copy the encoded keystore to the clipboard in PowerShell. Change the file path first and clear the clipboard after saving the secret.

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes('C:\keys\release.jks')) | Set-Clipboard
```

On Linux with the GitHub CLI, send the encoded value directly to the repository secret.

```sh
base64 -w 0 ~/keys/release.jks | gh secret set ANDROID_KEYSTORE_BASE64 -R vishvajeet2012/Astral
```

With the required secrets present, the workflow signs the production APK. **Require the production keystore** and `v*` tags always require production credentials. Partial or invalid settings stop the build. The workflow checks package metadata, room files, 16 KB alignment and the APK signature. Before publishing an update, increment `version/code` in `export_presets.cfg`. The workflow uploads artifacts to GitHub Actions only. It does not publish to Google Play.

## Start on Windows

Extract the entire Windows ZIP to one folder. Double-click **The Last Ember.exe**. Keep **The Last Ember.pck** beside it. The build targets 64-bit Windows and uses OpenGL compatibility rendering. No Godot installation is needed to play. The executable has no publisher certificate.

Choose **New Game**, then **Normal** for the intended starting balance. Continue appears after the first save. The desktop save directory is `%APPDATA%\Godot\app_userdata\The Last Ember`. Progress lives in `save.cfg` and settings in `options.cfg`.

## Controls

| Action | Keyboard | Controller | Touch |
| --- | --- | --- | --- |
| Move | A / D, left / right arrows | Stick or D-pad | Slide between arrows |
| Jump | Space | Bottom face | Up arrow |
| Sword | J | Left face | Sword |
| Magic | K | Top face | Teal crystal |
| Dash | L or Shift | Right face | Double chevron |
| Interact | E | Right shoulder | E when near a target |
| Pause or skip | Esc | Start | Pause, or hold Skip for 0.6 s |
| Advance dialogue | Enter or Space | Bottom face | Tap |

Hold Jump for height. Hold Sword for the three-hit combo. A pink warning precedes an attack. Look for gold sparks over a guardian before striking. A jump and bolt will reach the higher switch in Twin Crystals. The dash unlocks after the Cinder Brute. The last guardian releases the Ember only after the corruption breaks. Press Interact by the Ember and again at the Beacon.

Options → Touch controls changes the button size, visibility, handedness, layout, vibration and automatic sword attacks. **Show on PC** emulates a single touch with a mouse. The game accepts concurrent finger indices on a touch device.

## Difficulty and saves

| Mode | Starting flames | Monsters | Lanterns |
| --- | ---: | ---: | ---: |
| Easy | 8 | 30 | 8 |
| Normal | 6 | 43 | 8 |
| Hard | 5 | 54 | 8 |
| Nightmare | 4 | 66 | 6 |

Hard and Nightmare add Umbral variants, tighter openings and extra attacks. Easy reduces heavy hits and forgives slag damage. On Easy or Normal, four deaths at one checkpoint offer Sera’s Blessing. Every 20 crystals add a flame. There are 60 crystals and five secrets. None are required for the ending.

Lanterns heal and save. Crossing an area boundary creates a fallback checkpoint. Death, Continue and changing difficulty restore the checkpoint. Progress since that checkpoint can be lost. Demo Complete reports the lowest difficulty played.

## Install the debug APK

The debug APK targets Android API 36, requires API 24 or newer and supports ARMv7 and ARM64. Transfer **LastEmber-debug.apk** to your phone, open it in Files and allow installation from that app if Android prompts. You can turn the permission back off after installation. To install with a USB debugging connection, authorize the computer on your phone and run the following command.

```sh
adb install -r LastEmber-debug.apk
```

A debug build made with another key cannot replace an existing installation signed by a different key. Uninstalling erases local progress. Preserve any progress you need before changing keys.

## Work on the project

Import `project.godot` in **Godot 4.7.2 stable**. Let the editor import the textures, font and audio, then press F5. No plugins or online services are needed. The included art and effects are already rendered.

- `autoload/` holds run state, saves, the audio mixer and the room sequence.
- `levels/` contains 38 editable maps and their loader.
- `data/` contains player tuning, difficulty multipliers, enemy statistics and dialogue.
- `scenes/` contains the main scene and scripts for Rivan, monsters, guardians, world objects, controls and story.
- `art/` contains seven layered atlases and the drawing scripts. `tools/landscapes.py` regenerates the scenery with Python, Pillow and NumPy.
- `audio/` holds the catalog and local sound assets. `tools/foley.py` uses NumPy, SciPy and FFmpeg to reproduce the effects and environmental sound beds. See [open music slots](docs/AUDIO_TODO.md).
- `tests/` contains the verification scenes. [Implementation notes](docs/DECISIONS.md) cover design choices and limits.

### Edit a room

Open `levels/2.2.txt` as an example. Keep the three header lines and both `---` separators. Each character is a 64 px tile. Keep rows equal in width, with one `P` entrance and one `>` exit, both over floors. Place `#` for solid ground, `=` for one-way ledges, `^` for hazards, `*` for crystals, `+` for healing or `L` for a checkpoint. Dots are air. The loader joins adjacent solids. Every digit or lowercase letter needs an entry below the second separator.

For example, `0 = thorn, 0, 3` places a Thornling at marker 0 from Easy onward, becoming Umbral on Nightmare. The numbers 0 through 3 mean Easy through Nightmare. Omit the last number for ordinary foes. For a blossom, a numbered marker such as `2 = +, 1` sets its **maximum** difficulty. See the existing maps for moving-platform and story markers. Update `SceneRouter.ROOMS`, next-room headers and the bot’s takeoff columns if you change the route.

### Tune and test

Keep the height, apex time, gravity and jump speed relationships in `data/balance.gd`. Its arrays follow difficulty order. Enemy HP and timings are in `data/monsters.gd`, boss attacks in `scenes/bosses/guardian.gd`. Rerun the reach and physics tests after changing movement. On Windows use the Godot executable ending in `_console.exe` in place of `godot`.

```sh
godot --headless --path . --import
godot --headless --fixed-fps 60 --path . res://tests/run_tests.tscn
godot --headless --fixed-fps 60 --path . res://tests/session.tscn -- --write
godot --headless --fixed-fps 60 --path . res://tests/session.tscn -- --read
godot --resolution 1280x720 --path . res://tests/shots.tscn
godot --resolution 1280x720 --path . res://tests/benchmark.tscn
```

Screenshots require a graphical display. Repeat with 1600x720 and 960x720. They go to `user://screenshots` or the directory in `ASTERFALL_GALLERY`. The benchmark measures 120 frames after warm-up in room 4.6 on Nightmare.

## Rebuild and publish

1. Install the **4.7.2** export templates via Editor → Manage Export Templates. Create a local `build` directory.
2. Install OpenJDK 17, Android SDK Platform 36, Platform Tools, Build Tools 36.0.0 and the current command-line tools. In Editor Settings → Export → Android set the Java SDK and Android SDK paths. Use Godot’s debug keystore or create a local debug key outside the repository. OpenJDK 21 was used for the original test build.
3. In Project → Export choose **Windows Desktop** for the PC executable and pack, or **Android** with debug enabled for the APK. Leave Gradle disabled for this debug build. The command-line equivalents follow.

```sh
godot --headless --path . --export-release "Windows Desktop" "build/The Last Ember.exe"
godot --headless --path . --export-debug "Android" "build/LastEmber-debug.apk"
godot --headless --main-pack "build/The Last Ember.pck" -- --check-maps
```

For Google Play, install Godot’s Android build template, duplicate the Android preset, enable Gradle, select **AAB**, set your unique package name and target API 36 or the newer requirement in Play Console. Increment the version code and use your own protected release key. Keep keys and credentials out of source control. Turn off debug export and test the signed bundle through internal testing. Use debug APKs for local testing.

## Known limits

Only Village Path has a completed music track. All areas have environmental effects. See [the verification report](docs/VERIFICATION.md) for test coverage, performance and device checks. There has been no native Windows or physical phone playthrough. Completion time and difficulty still need player feedback.

The title font is Cinzel, under the [SIL Open Font License](docs/LICENSE-Cinzel.txt). See [Godot and bundled library notices](docs/GODOT-LICENSE.txt) and [audio provenance](docs/AUDIO.md).
