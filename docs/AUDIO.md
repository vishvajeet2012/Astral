# Audio provenance and mix

## Village Path

The game uses the original ElevenLabs **Eleven Music v2** track in `audio/music/village_path.ogg`. The original request was for a plucked lute, hand drum and low strings in F major at 90 BPM, in a gentle but uneasy mood. The result lasts 64 seconds. Exact motif, key, bar alignment and tempo were not verified by ear.

The source was a 48 kHz stereo MP3. FFmpeg high-passed at 80 Hz and normalized it. The final pass trimmed to 64 seconds at 44.1 kHz, blended the last 1,200 samples toward the head of the loop and encoded stereo Vorbis at quality 5. Two consecutive decodes measured −15.9 LUFS integrated and −2.2 dB true peak. This was a signal-level check. Listen for seam quality on actual speakers before release.

The [ElevenLabs Music Terms](https://elevenlabs.io/music-terms) distinguish indie games from studio games and restrict downloads by plan. Confirm the plan covers the intended release before publishing the game. Do not redistribute the soundtrack as a stock music library.

## Effects and ambience

The reproducible script `tools/foley.py` renders 60 mono PCM WAV files, 44.1 kHz, signed 16-bit, with sample peaks around −3 dB. Six stereo 30-second Vorbis sound beds use filtered noise, gusts, rustles and short transients. The script does not synthesize music. The music manager deliberately leaves 13 empty slots for nine tracks and four short cues. Every expected filename and prompt appears in [AUDIO_TODO.md](AUDIO_TODO.md).

The Master bus uses a hard limiter. Music, effects and ambience have independent levels and mutes. The mixer pools 16 effects, prioritizes attack warnings, ducks music for danger and dialogue, and applies a low-pass filter at one health or in Pause.
