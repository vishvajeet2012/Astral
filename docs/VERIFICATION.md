# Verification

Tested with Godot 4.7.2 stable on Linux. The source ZIP excludes editor cache, SDKs and signing keys. A clean checkout needs an import before running tests.

| Check | Result and scope |
| --- | --- |
| Import and headless start | Passed with no script errors. Empty music slots log one informational line per key. |
| 38 maps | Equal rows, unique entrances and exits, marker coverage, graph reachability to exits and required objects, and a return-path check passed. The graph approximates jump reach and includes moving platforms. It cannot prove every possible input is recoverable. |
| Physics route | A CharacterBody2D bot ran each room with ordinary monsters and story triggers disabled. It broke the hay, picked up the Spark, cast at the switches and used scripted jumps and dashes. Boss unlocks are supplied in this traversal test. |
| Encounters | The 12 enemy types ran at all four difficulties. Placement totals match the tables. The Hexlantern protects allies instead of striking. Blastcap defeat and explosion happen in one tick. |
| Fairness | Warning minima passed. The smallest calculated slack for modeled jump hazards was 0.257 s, using a held stationary jump and the implemented hit spans. This does not cover every moving, chained or overlapping pattern. |
| Touch and keyboard | Three simulated fingers, direction slide, pause release, keyboard selection, D plus Space and focus loss passed. A separate two-process test wrote a lantern checkpoint, quit, reopened, used Continue and exercised the end-screen buttons. |
| Story and persistence | The story fixture checked the Spark, door, three boss cycles, both Ember gates, ending and Demo Complete. It applied damage at openings directly. Respawn, checkpoint state and a damaged save fixture passed. |
| Audio | Effect variants, ambience loops, available music, documented empty keys, bus levels and mutes passed. |
| Gallery | Inspected 51 rendered captures, 17 per size, at 1280×720, 1600×720 and 960×720. Fixtures show unlocked touch controls even in the first area. The gallery does not represent a timed playthrough. |
| Performance | Room 4.6, Nightmare, 1280×720, 120 rendered frames after warm-up. The software renderer reported 103.14 ms mean, 584.96 ms worst and 26 maximum draw calls after batching. An earlier pass reached 638 calls. The 60 FPS target was missed on this renderer. Phone speed and memory are unknown. |
| Windows | The release export produced a 64-bit executable and PCK. Godot on Linux opened the exported Windows pack and instantiated all 38 maps. A rendered test entered via mouse, crossed an area boundary, defeated a Thornling with a held sword and took Warden HP from 30 to 28. The test moved Rivan into range. The Windows executable itself has not been launched on Windows. |
| Android | Debug export passed. Android Build Tools verified APK v2 and v3 signatures, package ID, API 36 target, both ARM ABIs and vibration permission. All 38 map files are present. No physical device or Android emulator was used. |

The graphical runner used Mesa llvmpipe under Xvfb. Its driver reported that changing VSync was unsupported. The check that matters for release is a sustained run on the intended hardware.

## Five phone checks

1. Hold Right + Jump + Sword, slide to Left and release each thumb separately. Check for a stuck action.
2. Rotate landscape orientation, swap hands and drag the buttons around a notch. Reopen Options and check placement.
3. In Twin Crystals, jump and cast at the high switch. Repeat after all charges refill. Test the first dash gap after the Brute.
4. Lock the phone mid-run, resume and die after a lantern. Close the app and check Continue, healing, ability state and saved kills.
5. Run the Nightmare smelter and a guardian fight on phone speakers. Check frame pacing, heat, rumble, audible warnings and whether a thumb obscures the safe floor.
