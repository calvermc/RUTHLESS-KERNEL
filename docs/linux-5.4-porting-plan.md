# Linux 5.4 Porting Plan — angelica

## Rule

Do not label a build as a Linux 5.4 port until the compiled kernel reports 5.4.x and the required Redmi 9C hardware functions have been tested. A changed `LOCALVERSION` or displayed release string is not a port.

## Phase 0 — Establish the known-good baseline

- [ ] Fetch the official Xiaomi `dandelion-q-oss` source.
- [ ] Record the exact upstream commit SHA used for each build.
- [ ] Build with `angelica_defconfig` using a pinned toolchain.
- [ ] Preserve the full build log and generated `.config`.
- [ ] Identify the original boot image, DTBO and vendor module set from the matching stock firmware.
- [ ] Confirm a recovery/restore path before any device test.

## Phase 1 — Inventory the MTK platform integration

- [ ] Record the exact Redmi 9C variant, firmware build fingerprint and vendor image version.
- [ ] Inventory MT6765 platform code, clocks, pinctrl, regulators, power/thermal, storage and interrupt-controller dependencies.
- [ ] Inventory device-tree sources, includes, bindings and generated DTBs/DTBOs.
- [ ] Inventory loadable kernel modules and their symbol/version dependencies.
- [ ] Record Android vendor-kernel interfaces (including relevant VINTF/vendor expectations).
- [ ] Separate upstream Linux 5.4 support from Xiaomi/MediaTek downstream-only code.

## Phase 2 — Port in small, reviewable groups

- [ ] Start from a clean Linux 5.4 base appropriate for the MTK platform; do not blindly copy the 4.9 tree over it.
- [ ] Port the minimum boot-critical SoC support first.
- [ ] Port device tree and bindings with schema/build checks where possible.
- [ ] Port storage, boot-critical regulators/clocks, interrupt and timer support.
- [ ] Port display, touch, audio, camera, connectivity, sensors and power management individually.
- [ ] Resolve API changes with small patches; document every downstream-only dependency.
- [ ] Keep each subsystem in a separate commit and retain build/test evidence.

## Phase 3 — Integration and validation

- [ ] Build the kernel and all required modules from a reproducible toolchain.
- [ ] Match module ABI, configuration, symbols and vendor expectations.
- [ ] Package boot/vendor_boot (if applicable) and DTBO using the exact target firmware layout.
- [ ] Verify image headers, offsets, page size, cmdline and ramdisk assumptions before testing.
- [ ] Test first with a recoverable boot method and a complete stock restore package available.
- [ ] Validate boot, ADB, display/touch, charging, battery, thermal, storage, Wi-Fi, Bluetooth, audio, camera, sensors and suspend/resume.
- [ ] Publish only artifacts with source revision, toolchain, config, checksums and test results.

## Current blockers

The repository currently has a build script for the official 4.9.190 baseline only. A compatible Linux 5.4 MT6765 BSP/device-tree/driver source set has not yet been identified or ported. Until that work is complete, there is no safe Linux 5.4 image to flash.
