# VS Code / local agent handoff

Start here if working with Codex or Claude on Dan's Linux machine. AFTERIMAGE is a separate repository. Read README.md, DESIGN.md and docs/FM1.md before changing direction. Hosted ChatGPT can review PRs; the local agent owns device access and physical verification.

## First session: no device writes

1. Clone this repository and create a working branch off the merged design PR. Keep hardware notes and commands reproducible.
2. Connect the FM1 through a data-capable USB cable. Record firmware/version from device UI if available.
3. With ordinary read-only discovery tools, capture relevant output before and after connection:
   - `lsusb`
   - `aconnect -l` and `amidi -l` (ALSA MIDI)
   - `arecord -l` and `aplay -l` (ALSA audio)
   - `ls -l /dev/serial/by-id/` if present
   - `journalctl -k --since "5 minutes ago"` if permitted; filter to the device
   Do not install packages with elevated privileges, modify udev rules, or claim a serial interface exists without checking. Record only relevant output, redact serials/private data from public commits.
4. Inspect upstream fm1-base and its pinned BSP revision. Follow upstream Linux toolchain instructions for that version, inspect download sources and checksums, and build/run the stock template in its host simulator. Record successful commands and logs. Prefer a separate scratch checkout for upstream evaluation rather than copying it wholesale into AFTERIMAGE.
5. Locate and verify backup and recovery workflow as described in docs/FM1.md. If there is no documented applicable Linux rescue path, report that as a blocker and discuss alternatives with Dan. Do not flash until Dan approves the exact target artifact and procedure.
6. Open a PR documenting findings, recommendation and next steps. Include pinned dependencies, observed USB interfaces, host test output, recovery readiness, and explicit untested items.

## Next slice: host-first instrument

After the candidate platform is validated, build a tiny portable sound engine with note on/off, voice allocation, memory trace update/decay and a deterministic offline WAV renderer. Expose history and baseline probe renders. Start with MEMORY and DECAY; do not pretend future controls are implemented. Add actual FM1 adapter once the safe template is proven.

## Handoff protocol

GitHub is the durable coordination layer. At the end of each session update this handoff or a new dated test report with:
- What changed and which branch/commit.
- Commands and evidence (distinguish simulator from physical hardware).
- Open decisions and blockers.
- One specific next action, and whether it requires the physical device.

Do not expose USB flashing or a general shell across the internet. Direct local VS Code access is sufficient now. If remote coordination is later needed, prefer a narrowly scoped local MCP toolset for read-only device inventory and capture/test results before considering write tools. Flash remains an explicit locally approved action.

## Current status

See the [Phase 0A bench report](docs/phase-0a.md). USB inventory, host simulation and USB-only cross-build passed. REC entry, fresh backup integrity and return to normal USB enumeration passed. The operator confirmed normal V15 operation after reboot. Private comparison with earlier unit IDs remains open. Restore is untested. No flashing.
