# sheen-gate

**What this gate does not measure, first, before anything green:** it does not open a window. A
GitHub Windows runner has no interactive desktop, so Sheen's window never presents a frame there,
and nothing here proves that a window opens on a real machine, that moving between screens does not
freeze, or that anything repaints. Those need a real desktop.

What it does measure, on a real Windows machine, with no source in this repository:

1. **The package downloads and is the package we meant to send.** Five parts joined, byte count and
   sha256 checked against the values pinned in the workflow.
2. **The package holds what the program needs.** Every path the code resolves beside the exe -
   the exe, ffmpeg, ffprobe, the three fonts, the music manifest, version.json, README - is in the
   archive, and `version.json` says the version we think it is.
3. **It launches from an empty folder and stays up.** Fifteen seconds, no crash, no missing-file
   message.
4. **Every screen draws.** All eight screens are drawn headlessly through the same view code the
   window uses, each to a real image, each under five seconds. This is the check that catches a
   screen that hangs the thread which would draw it.
5. **A real render.** The six-second synthetic clip is cut through the real pipeline with the
   packaged ffmpeg: 1080x1920, three pieces, a non-empty mp4.
6. **The install line, twice.** Once into an empty folder, once over an older version that already
   holds `settings.json`, `state.json`, a queued item and a `models` folder. The exe that lands must
   hash the same as the exe in the package, and all four of his files must survive.

**Why the update journey starts at 1.2.7, not 1.2.6:** the update button does not exist in 1.2.6.
Running `Sheen.exe update` on 1.2.6 opens the window, because 1.2.6 has no updater in it at all. The
button was born in 1.2.7, so that is the oldest version an update can be tested from.

The clip in `tests/fixtures/` is a generated test pattern with tone bursts. It is not anyone's
recording. This repository holds no source code and no binaries; it downloads the package it tests.
