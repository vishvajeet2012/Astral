# Build notes

## Engine and distribution

The workspace had no existing project. The installed editor was Godot 4.7.2 stable. Both targets use that editor and matching official templates, the compatibility renderer and 60 Hz physics. The Android export used the installed JDK 21, Android SDK 36 and a debug key outside the project. The standard Godot template already targets API 36. Overriding the target SDK on a non-Gradle APK is rejected by this editor, so the override belongs on a separate Gradle release preset.

## World and combat

- The route uses 38 authored maps. `6.1` is the Ember Chamber. The first two boss arenas include their entry lantern and blossom within the 20-tile camera lock. The final lantern and blossom sit in Clawed Gate. The Hollow Oak has an optional high path above the main floor.
- The loader caches map text for one area and creates physics bodies for the active room. A room exit leads directly to the next entrance. The camera resets at a room boundary, and only area changes use a fade. There is no backtracking between rooms or single continuous physics world for the whole area.
- The enemy tables and the room list give the same per-kind totals when optional placements are counted cumulatively. The Nightmare additions in 2.2 and 3.6 are replacements at existing markers. In 4.6 the first Hound starts at Normal and turns Umbral at Hard.
- The twelve monsters use one state machine with per-kind branches and a data table. Guardians share a separate controller. The Hexlantern has no damaging attack. Its warning is the continuous beam. Boss damage is accepted during gold-spark openings. The ordinary enemy test and the story test use controlled combat fixtures. They cannot establish the difficulty of an unaided playthrough.
- Mobile touch buttons share the InputMap with keyboard and controller. Visibility drops near the player and during boss warnings. Changing difficulty restores the checkpoint and retains the lowest setting. A checkpoint snapshot is copied on restore so a second death cannot retain unbanked kills.
- Hand-authored vector parts are transformed by GDScript and batched into indexed triangles. Terrain is cached on entry. Each area has five parallax layers in a single atlas. The title and cutscenes use the same visual language. Cutscenes are compact illustrated sequences with movement, dialogue, sky and lamp changes. Some story moments use symbols and light in place of detailed character acting.
- Projectiles and spark bursts use bounded or reusable storage. Pickups are records in the current room. Some tuning values and UI strings live beside their behaviour or drawing code. This differs from an entirely centralized tuning and text catalog. No listed optional feature group was intentionally removed. Some behaviours are simplified. For example, some attack variations use the same warning pose, floor returns reuse the original marked pattern, footstep material does not change by surface, and motion timing, visual effects and monster positioning still need human tuning.
- The first route test ran on plain maps. Checks expanded as the relevant systems became available. Full exports, the rendered gallery and the benchmark were done in later stages. The complete final test suite could not be applied retrospectively at each earlier stage.

## Audio and device checks

Village Path is the only completed music track. Effects and six non-musical ambience loops were rendered locally using the permitted offline sound-effects fallback. See [audio provenance](AUDIO.md) and [remaining prompts](AUDIO_TODO.md).

The phone target, first-play duration, difficulty balance, physical controller behaviour and Windows launch still need real-device testing. See [verification](VERIFICATION.md).
