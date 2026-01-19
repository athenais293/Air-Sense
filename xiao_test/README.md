This is a test PlatformIO project for Seeed XIAO nRF52840 (community board JSON).

Default env (tested & working):
  - `feather_nrf52840` (Adafruit Feather nRF52840) — used for build & development

Common commands (run in `xiao_test` folder):
  - Build: pio run
  - Build + verbose: pio run -v
  - Upload (use default env): pio run -t upload
  - Clean: pio run -t clean

If you want to target the **Seeed XIAO** specifically (advanced):
  - Make sure the custom board JSON exists in either:
    - `./boards/seeed_xiao_nrf52840.json` (project-local)
    - `%USERPROFILE%\.platformio\boards\seeed_xiao_nrf52840.json` (global)
  - Uncomment or set `upload_protocol` in `platformio.ini` for `seeed_xiao_nrf52840` depending on your programmer (e.g., `nrfutil` for DFU, `jlink` for SWD)
  - Use CLI or PlatformIO Home to build the env `seeed_xiao_nrf52840` once the board is recognized.

Notes and tips:
  - If `pio` is not found in your PATH, use the PlatformIO extension terminal or install core with `python -m pip install -U platformio`.
  - To avoid Windows encoding errors, set terminal to UTF-8 (PowerShell):
    - chcp 65001
    - $env:PYTHONUTF8 = "1"
    - $OutputEncoding = [System.Text.UTF8Encoding]::new()

USB DFU (recommended for XIAO over USB)
  1. Install the DFU tool (Adafruit wrapper):
     - python -m pip install --user adafruit-nrfutil
     - (or) python -m pip install --user nrfutil (Nordic's `nrfutil` also works)
  2. Plug the board in via USB and put it in DFU/bootloader mode (Seeed XIAO: follow Seeed docs if uncertain). If unsure, try: unplug → hold reset (or boot button) → plug → release.
  3. Check platform detects a device/port:
     - pio device list
     - On Windows, check Device Manager → Ports (COM & LPT) or USB devices.
  4. Upload using PlatformIO (default env `feather_nrf52840` is configured for adafruit-nrfutil):
     - pio run -e feather_nrf52840 -t upload -v
     - Or from PlatformIO Home → Project Tasks → xiao_test → feather_nrf52840 → Upload
  5. If the upload fails, paste the verbose output here and I’ll fix the upload flow.

Alternative: If DFU is unavailable, use a SWD debugger (J-Link/OpenOCD). Set `upload_protocol = jlink` in `platformio.ini` and connect the debugger to SWD pins.

If you want, plug the XIAO into USB now and paste the output of `pio device list` here — I’ll guide the DFU/upload live (or adjust config further).