# Phase 0A bench report · 2026-12-20

Branch `phase-0a` from `08457df`. Recommend fm1-base for host development and a single-core USB build. **Hardware writes remain blocked.** REC entry, backup integrity and normal V15 reboot passed. Restore, firmware installation and physical signal tests remain untested.

## Connected unit

Ubuntu 26.04.1 LTS x86-64, kernel 7.0.0-48-generic. Already attached at first sample, so no disconnected baseline. Filter inventory to the FM-1 and omit serials. Card/client numbers can change.

| Read-only command | Observed |
| --- | --- |
| `lsusb -d 4c4a:c755` | Bus 003 Device 014, FM-1 |
| `aconnect -l`, `amidi -l` | client 28 port 0, FM-1 MIDI 1, IO hw:3,0,0 |
| `arecord -l`, `aplay -l` | both card 3 FM1 device 0 USB Audio |
| `cat /proc/asound/card3/stream0` | stereo S24_3LE 44100 Hz both ways, playback EP 02 adaptive, capture EP 83 async |
| `ls -l /dev/serial/by-id/` | directory absent |
| `journalctl -k --since "5 minutes ago"` | no matching lines |

Under `/sys/bus/usb/devices/3-7`, speed 12 Mb/s, bcdDevice 0100. Sibling interfaces 1.0–1.4 report class/subclass 01/01, 01/02, 01/02, 01/01, 01/03. No serial interface observed. USB release number does not identify installed firmware. A normal-mode USB MIDI HS_QUERY decoded via tools/fm1_install.py parse_identity returned `FM-1_015` (V15). Flash ID field was zero (unknown). Hardware revision pending.

## Repeatable build

Run `tools/check-fm1.sh` from this repo on Linux x86-64. It uses an ignored independent checkout and upstream's locked setup, then runs the stock simulator before cross-compiling. No sudo or device tools. This workstation used uv 0.11.25, Python 3.13.14 and Pillow 13.0.0. Local log in `.fm1-dev/check.log`.

- [fm1-base](https://github.com/charlesvestal/fm1-base/tree/290bd39f75600e425d662f7c448562bc080bf5a1) at 290bd39f75600e425d662f7c448562bc080bf5a1, sole recursive [BSP](https://github.com/hugelton/felucca-bsp/tree/033f8279df35af942973964fae01872be12759a1) at 033f8279df35af942973964fae01872be12759a1. MPL-2.0 platform, retain notices and review SDK and optional component terms before distribution. No project license decision.
- JieLi pi32v2 clang 4.0.1, unsigned archive 20260730.1 matched tools/toolchain.lock SHA-256 `a1545cddbc451a06bac43eb5cd96d831470c42a97c5c0b1f98879a20fc7647bd`. AC79NN_SDK_V1.2.1_2023-12-13 at d179b4484759423312073f5fbb232501aa491047. Three packaging files checked by upstream build.
- Stock basic.txt passed, including note release, simulated MIDI, saved settings after simulated reboot and peak −26.3 dBFS. 13186 ms simulated, 225 blits. Upstream host warnings about signedness and unused variables. Host timings say nothing about DSP headroom.
- Template app.h specifies 256 stereo frames, 24-bit samples in int32_t, about 5.8 ms at 44.1 kHz. USB-only build passed single-precision and no-Bluetooth checks. App 88612 bytes, RAM data+BSS 27972/98304, RAM code 3408/32768, pool 73816/344064 bytes. No second core or Wi-Fi. Two local builds produced identical template-usb.fwsc SHA-256 `2499f765213cd722ab4263dac20cb2752616ccaa7dcab10ab77e201be84501aa`. Build evidence only.

The default Bluetooth build initially failed with the sparse SDK. A full clone of the same verified SDK tag in .toolchain/full-sdk resolved it. From .fm1-dev/fm1-base, `AC79_SDK="$PWD/.toolchain/full-sdk" .venv/bin/python tools/build.py template` passed (227344-byte app, template.fwsc SHA-256 `399b0fc90fd6fb85e4395c03ca8991312a7655e58ec82cab09f883c706c42749`). Both variants report the same package identity FM-1_1100 and build ID 269840F5. Identify artifacts by hash.

## Recovery gate

1. **Next physical step** — record the external revision if marked. Confirm any user content to preserve. No version-specific backup yet. Template backup support is disabled and its object format cannot be assumed to cover factory saves.
2. [Vendor download](https://yms-file-store.oss-cn-hongkong.aliyuncs.com/software/firmware/FM-1.fwsc) saved locally as .fm1-dev/fm1-base/.toolchain/stock.fwsc. SHA-256 `d017fb65e70aca97ee29d944470c3515a74581df5c0576bf70de917c7b2b61d5` matches V16 in the [pinned rescue source](https://github.com/hugelton/felucca-bsp/blob/033f8279df35af942973964fae01872be12759a1/tools/fm1_rescue.py). Offline package_flash_image parsed 0xA9000 bytes. Applicability unknown. For the observed V15, downloaded the archived vendor file from URL15 in the pinned BSP fm1_rescue.sh to .toolchain/stock-v15.fwsc. SHA-256 `db1642b2b6fa5c2cccb11ffd13878068bb28601678d3644049f99dc40e7edb8a` matches the BSP V15 pin. Boot header compatibility remains unverified.
3. Normal application update uses the running updater over USB MIDI. Independent rescue requires ROM mode 4c4a:8057. [Optimist notes](https://github.com/w0ts/optimist/blob/main/docs/INSTALL-PATHS.md) distinguish stock software entry from REC on alternative firmware/bootloaders. Do not assume REC works on stock or that software entry survives a broken app. Verify independent entry and safe exit for this revision before relying on rescue.
4. BSP Python rescue documents Linux with root USB access, PyUSB and libusb-package. Even check mode detaches a driver and runs a downloaded loader in RAM. Review and hash-check that loader before a separately agreed backup session. Avoid the interactive shell wrapper. Require supported flash ID, valid chip check, private 1 MiB dump with recorded hash and verified matching boot header. Confirm how to restore user content separately.
5. The documented stock restore compares and replaces changed application sectors only, preserves the boot region and trailing data, then verifies full readback and restarts. Untested here. Stop on any mismatch. No full erase, bootloader replacement or automatic fallback. Require Dan's approval of exact artifact and procedure before any flash. Physical boot, panel, MASTER, MIDI and audio tests remain pending.

## Existing backups and revised recovery plan

M-Flasher 0.12.1 and its Linux udev rules were already installed. Two pre-existing local FM-1 dumps each measured 1,048,576 bytes and passed SHA-256 against their respective JSON files. Both metadata records report the same unit ID, flash B36014, V15 and an OK application. Only sectors 0–3 differ. The earlier dump's first 16 KiB match the archived V15 package. The later dump records m-bootloader 2.4-395e6cc. Neither dump's application bytes equal the raw package entry, so do not treat the package as an equivalent backup. No unit identifiers or dumps belong in Git.

The [BSP rescue script](https://github.com/hugelton/felucca-bsp/blob/033f8279df35af942973964fae01872be12759a1/tools/fm1_rescue.py) requires a matching stock boot area. Do not use it on m-bootloader. Prefer the existing [M-Flasher](https://github.com/jvitkauskas/m-flasher/blob/main/docs/usage.md) for a backup drill.

- REC entry verified by operator with USB connected. Before power cycling, only 4c4a:c755 (FM-1) matched. After holding REC at power-on, only 4c4a:8057 (WL80UBOOT1.00) matched. This confirms download-mode access consistent with [m-bootloader](https://github.com/jvitkauskas/m-bootloader). Operator ran `m-flasher info` with loader 1.3 and confirmed FM-1 m-bootloader 2.4-395e6cc, stock 015, app OK and flash B36014. The read matched the chip CRC32. Do not mount or format the device.
- The fresh private backup passed the full-size and sidecar SHA-256 checks. Device details matched the live inspection. After the backup, the operator confirmed normal USB enumeration as `4c4a:c755` (FM-1). The operator also confirmed normal boot, V15 on the display and expected operation. Compare the unit ID privately against the earlier pair. Stop on any mismatch.
- For a future separately approved recovery, select the verified same-unit pre-test dump and M-Flasher restore with the keep-bootloader option. Review the proposed differences, including potential loss of newer user state. Reject any boot-area change. After readback verification, check normal boot, version, user content and I/O. Restore remains untested.
