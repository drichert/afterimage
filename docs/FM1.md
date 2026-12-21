# FM-1 hardware feasibility

Research snapshot: 2026-12-20. No physical unit has been inspected, built for, or flashed by the hosted assistant. All upstream capabilities below are documentation claims pending confirmation on Dan's exact hardware and Linux workstation.

## Candidate foundations

| Project | Fit |
| --- | --- |
| [fm1-base](https://github.com/charlesvestal/fm1-base) | Preferred candidate. Application scaffold, platform functions for audio/panel/MIDI/storage, native simulator and browser emulator; upstream template is reported to run on FM-1. Beta interface; pin the reviewed revision. |
| [felucca-bsp](https://github.com/hugelton/felucca-bsp) | Lower-layer board support. Has FM1 hardware test example, LCD, keys, audio and update tooling. Use indirectly through fm1-base where possible; direct fallback if platform gets in the way. |
| [Optimist](https://github.com/w0ts/optimist) | Working ecosystem reference and alternate build/test approach. Do not fork its complete synth UI merely to replace it. |
| [FM1 Open](https://github.com/m-vave/fm1_open) | Official application and SDK; reference for factory recovery and device capabilities. Binary sound engine makes it less attractive for custom DSP. |

Read upstream build instructions, [fm1-base licensing](https://github.com/charlesvestal/fm1-base/blob/main/LICENSING.md), [BSP licensing](https://github.com/hugelton/felucca-bsp/blob/main/LICENSING.md), [BSP experimental notes](https://github.com/hugelton/felucca-bsp/blob/main/docs/EXPERIMENTAL.md), and [Optimist installation paths](https://github.com/w0ts/optimist/blob/main/docs/INSTALL-PATHS.md) before choosing a dependency or installer.

## Known and unknown

- The community stack targets JieLi and documents a Linux x86-64 compiler setup. fm1-base documents a native host simulator using the same app.
- fm1-base can expose USB MIDI and USB audio; optional USB console/mirroring features depend on selected configuration. Verify what factory firmware and candidate firmware actually enumerate.
- The BSP identifies ST7789 display support and stereo Q23 audio DMA. Confirm the app callback sample format, native sample rate, buffer length, available RAM/flash, cycles and compiler floating-point behavior from the pinned sources; do not infer them from the stock synth.
- Some secondary-core, clock, flash and host features are experimental. Start with conservative defaults, one core, no radio/network features, no experimental memory layout or bootloader replacement.
- MPL-2.0 is reported for the platform and BSP; optional components can change obligations. Do not choose AFTERIMAGE's license or vendor third-party sources until dependency/license review and owner decision. Preserve all required notices and source/SDK restrictions.

## Phase 0 safety gates

1. Record exact unit/revision, running firmware version and Linux distribution. Take a device/user-data backup using documented tools (or explicitly record which data cannot be recovered); obtain matching official recovery image from a trusted source and document hash and restore procedure.
2. Review the normal firmware-update path and independent recovery path for the actual unit. Confirm required host OS and tools; do not assume upstream USB rescue runs under Linux. If independent recovery is unavailable, stop before custom flash.
3. Pin upstream commit and recursive submodule SHAs. Build a clean upstream template using the instructions for that revision, record toolchain/version/checksums and commands. Run the host simulator/test first.
4. Obtain explicit user agreement before the first firmware write. Use the standard, documented app-level update only. Never erase the full chip, replace the bootloader, write guessed addresses, or bypass device checks. Ensure charged/powered device and stable data cable. If any check fails, stop rather than try arbitrary flash commands.
5. Verify boot, display, keys, encoders, MASTER, audio, USB MIDI and (if enabled) USB audio. Record actual device IDs, loopback/recording results, and reset/reboot behavior. Prepare recovery test plan before subsequent builds.

No firmware binary should be labeled usable until these gates and a hardware smoke test pass.
