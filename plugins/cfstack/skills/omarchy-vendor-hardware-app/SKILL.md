---
name: omarchy-vendor-hardware-app
description: >
  Build a native zero-dependency Rust hardware daemon, Hyprland per-app profile switcher, tiny GTK4 profile prompt,
  and Omarchy Quickshell/QML bar plugin for any laptop/hardware vendor (ASUS ROG, HP, Lenovo Legion/ThinkPad, Dell,
  Acer, Framework, MSI, Logitech, etc.) modeled on omarchy-rog, omarchy-hp, and omarchy-logi. Includes hardware
  probing, porting open-source protocol references, auto-detected OLED Care, CPU-Z style Info + Network tab,
  udev/tmpfiles non-root permissions, conflict masking, verification, and GitHub publishing under MIT.
  Triggers: omarchy hardware app, port vendor control center to rust, omarchy bar plugin for laptop,
  build omarchy-lenovo / omarchy-dell / omarchy-msi / omarchy-framework, vendor control daemon for omarchy.
---

# Build an Omarchy Vendor Hardware App (`omarchy-<vendor>`)

Create a lightweight (~500 KB), zero-dependency Rust hardware daemon + native Omarchy Quickshell/QML bar popup + tiny GTK4 profile prompt for a specific laptop or peripheral vendor, replacing heavy vendor apps (Armoury Crate, G-Helper, Omen Gaming Hub, Lenovo Vantage, Logi Options+, `asusd`, `rog-control-center`).

**Reference implementations** (by `cfarfan`, MIT licensed):
- `~/repositories/omarchy-rog` (`https://github.com/cfarfan/omarchy-rog`) — ASUS ROG (sysfs + `asus-armoury` + USB HID Aura RGB & Slash Lighting + 8-point fan curves + OLED Care + Info tab)
- `https://github.com/cfarfan/omarchy-hp` — HP laptops (`hp-wmi` + platform profiles + fan max + CPU/GPU tuning + 2-in-1 rotation + Info tab)
- `~/repositories/omarchy-logi` (`https://github.com/cfarfan/omarchy-logi`) — Logitech HID++ 2.0 mice/keyboards + `/dev/uinput` combo remapping

---

## 1. Probe Hardware & Pick an Open-Source Reference First

**Never guess HID packet bytes or sysfs paths from scratch.** Always do both:

1. **Inspect the live target machine** (read-only):
   ```bash
   cat /sys/class/dmi/id/sys_vendor /sys/class/dmi/id/product_name /sys/class/dmi/id/board_name
   ls /sys/devices/platform/ | grep -iE 'asus|hp|dell|lenovo|thinkpad|acer|msi|framework|cros'
   ls /sys/class/firmware-attributes/ /sys/class/leds/ /sys/class/power_supply/BAT*/
   for h in /sys/class/hwmon/hwmon*; do echo "$h: $(cat "$h/name" 2>/dev/null)"; done
   for h in /sys/class/hidraw/hidraw*; do echo "=== $h ==="; cat "$h/device/uevent"; done
   ```
2. **Check for conflicting daemons & udev auto-activators** before installing anything:
   ```bash
   find /etc/systemd/system /usr/lib/systemd/system /usr/lib/udev/rules.d -maxdepth 3 \
     -iname '*asus*' -o -iname '*supergfx*' -o -iname '*omen*' -o -iname '*legion*' -o -iname '*tlp*' 2>/dev/null
   ```
   > **Pitfall:** Daemons like `asusd` ship `/usr/lib/udev/rules.d/99-asusd.rules` that auto-start the service on boot via udev even if it is not `systemctl enable`d. In `install.sh`, stop and `systemctl mask` conflicting vendor daemons (with a `--skip-mask-*` opt-out and reversible `unmask` note in README).
3. **Read an open-source reference** for the vendor's exact HID/EC/sysfs protocol and credit it in `README.md`:
   - **ASUS ROG/TUF**: `seerge/g-helper` (`Aura.cs`), `asus-linux/asusctl` (`rog-slash`, `rog-aura`, `rog-platform`)
   - **HP / Omen / Envy**: Linux `hp-wmi` driver, `omen-fan`, `hp-omen-linux-module`
   - **Lenovo Legion / ThinkPad**: `LenovoLegionLinux`, `thinkpad_acpi`, `ideapad-laptop`
   - **Dell / Alienware**: `dell-laptop`, `dell-smm-hwmon`, `alienfx`
   - **MSI**: `msi-ec`, `mcontrolcenter`
   - **Acer**: `linuwu-sense`, `acer-wmi`
   - **Framework**: `ectool` / `cros_ec` sysfs
   - **Logitech**: `Solaar` / HID++ 2.0 spec

4. **Align with the user** on repo/plugin name (`omarchy-<vendor>`, plugin `cfarfan.<vendor>`) and feature scope before scaffolding.

---

## 2. Repository & Rust Daemon Architecture

Keep `Cargo.toml` at **zero external dependencies** so builds take ~3–4s and produce a ~500 KB stripped static-like binary:

```toml
[package]
name = "omarchy-<vendor>"
version = "0.1.0"
edition = "2024"
license = "MIT"

[dependencies]

[profile.release]
opt-level = "z"
lto = "fat"
codegen-units = 1
panic = "abort"
strip = true
```

### Standard Repository Layout
```text
omarchy-<vendor>/
├── Cargo.toml
├── LICENSE                          # MIT
├── README.md                        # Badges, Mermaid diagram, feature table, CLI, config, credits
├── .gitignore                       # /target, **/*.rs.bk, *.swp, __pycache__/, *.pyc
├── install.sh                       # User-run installer (sudo only for udev/tmpfiles/mask/modprobe)
├── src/
│   ├── main.rs                      # CLI + daemon loop + Hyprland listener + periodic sensor poll
│   ├── ipc.rs                       # Unix socket ($XDG_RUNTIME_DIR/omarchy-<vendor>.sock) + watch
│   ├── json.rs                      # Zero-dep JSON escape/extract helpers
│   ├── config.rs                    # Zero-dep TOML (~/.config/omarchy-<vendor>/config.toml) + regex matcher
│   ├── hyprland.rs                  # .socket2.sock activewindow>> listener + hyprctl clients -j
│   ├── sysfs.rs                     # Kernel sysfs: profiles, battery limit, fans, temps, vendor attrs
│   ├── sysinfo.rs                   # CPU-Z style Info + Network telemetry (reusable across all vendors)
│   ├── oled.rs                      # Auto-detected OLED Care (EDID check + hyprsunset + Hyprland Lua)
│   └── <vendor_hid>.rs              # Optional raw /dev/hidraw* HIDIOCSFEATURE driver(s)
├── gui/
│   └── omarchy-<vendor>-prompt      # Tiny non-resizable GTK4/Libadwaita create/rename profile dialog
├── plugin/cfarfan.<vendor>/
│   ├── manifest.json                # schemaVersion 1, bar-widget, right section
│   ├── i18n/en.json                 # All UI strings via Commons.Translations
│   └── BarWidget.qml                # Inline PopupCard driven by `omarchy-<vendor> watch`
├── systemd/
│   └── omarchy-<vendor>.service     # systemd --user unit (PartOf=graphical-session.target)
├── udev/
│   └── 60-omarchy-<vendor>.rules    # Must sort BEFORE 73-seat-late.rules for TAG+="uaccess"!
└── tmpfiles/
    └── omarchy-<vendor>.conf        # `z <sysfs-glob> 0664 root wheel -` for non-root sysfs writes
```

### Daemon Design Rules
- **Event-driven IPC**: expose `omarchy-<vendor> watch` streaming newline-delimited JSON on state changes; poll live sensors every ~3s **only while at least one watcher is connected**.
- **Physical vendor hotkey popup toggle**: include `popup_seq: u64` in `DaemonStatus` and a `toggle-popup` CLI command. In `BarWidget.qml`, whenever `popup_seq` increments, flip `root.popupOpen = !root.popupOpen`. Bind the vendor's special key (`XF86Launch1`, etc.) to `omarchy-<vendor> toggle-popup`.
- **Clean OSD notifications**: support `--notify` on cycle commands (`next-perf`, `next-aura`, etc.) inside Rust calling `notify-send -t 2000 ...` instead of fragile `awk`/`jq` one-liners in `bindings.lua`.
- **Re-apply fan curves after thermal profile changes**: many vendor kernel drivers (e.g. `asus-nb-wmi`) reset custom fan curves to auto when `platform_profile` changes; always re-apply profile fan curves *after* writing `platform_profile`.
- **HID LampArray unlock**: on modern Windows 11 RGB controllers (e.g. `0B05:19B6`), send `HIDIOCSFEATURE` autonomous-mode unlock packets (`0x46 0x01`, `0x36 0x01`) directly inside the Rust HID driver on open so no external Python udev helper is needed.

---

## 3. Standard Bar Plugin Tabs & UX

Read `/home/cfarfan/.gemini/config/skills/omarchy-make-plugin/SKILL.md` before writing QML.

### Required Tabs
1. **Power**: live telemetry strip (RPM / Battery %), Profile switcher + `⚙` inline Profiles Manager (`+ New` / `✎` / `✕` / Quick Add from Open App launching `omarchy-<vendor>-prompt`), Thermal profile pills, Battery Charge Limit (`60%` / `80%` / `100%`), GPU Mode if supported.
2. **Vendor Tabs** (only what the hardware supports): e.g. **Lights** (keyboard backlight, RGB, lid LED), **Tuning** (PPT/TDP/boost/overdrive), **Fans** (visual 8-bar interactive curve chart highlighting bars at/below live temp; hide preset/fine-tune grid when `Auto` is active), **Device** (2-in-1 posture/rotation).
3. **OLED** (**strictly conditional — hidden on non-OLED laptops!**):
   - Auto-detect in `src/oled.rs` by parsing `/sys/class/drm/card*-eDP-*/edid` for Samsung `ATNA*` / `OLED` / `AMOLED` panel descriptors (with known OLED board DMI fallback).
   - When `oled.available == false`, hide the tab completely from the tab bar.
   - Controls: **Flicker-Free Dim** (`30..100%` via `hyprsunset`), **Target Mode** (`decoration:dim_inactive`), **Refresh Rate** pills (e.g. `60Hz` / `240Hz`), **Bar Burn-in** (`Glassy` / `Hidden` / `Opaque` via `omarchy bar background`), and **Turn OLED Panel Off (DPMS)**.
4. **Info** (CPU-Z style + Network — always included):
   - **CPU**: model, `cores C / threads T`, live avg / max boost `GHz`, scaling governor.
   - **Memory**: Used / Total `GB` (`/proc/meminfo`).
   - **GPU & VRAM**: NVIDIA (`nvidia-smi` when dGPU active) with AMD (`amdgpu` + `mem_info_vram_*`) and Intel (`i915`/`xe`) fallback.
   - **Board / BIOS / Kernel**: `/sys/class/dmi/id/{board_name,bios_version,bios_date}`, `/proc/sys/kernel/osrelease`.
   - **Battery Health & Power Draw**: `energy_full`/`charge_full` vs `*_design` %, `cycle_count`, live `W` (`power_now` or `current_now * voltage_now`).
   - **Network**: SSID + interface + kernel driver (`wlo1 · iwlwifi`) and IPv4 + Wi-Fi signal/TX bitrate (`iw dev <iface> link`) or Ethernet link speed (`/sys/class/net/<iface>/speed`), skipping virtual/docker bridges when a physical NIC is up.
   - **Temp Unit (`°C` | `°F`)**: Always display explicit units (`°C` / `°F`, never bare `°`) across the bar label, header, fan curves, and limits, with a persisted `temp_unit = "c" | "f"` toggle in `config.toml` + clickable `°C | °F` pills in the **Info** tab (and clicking the header temps).
   - **Auto-expanding header**: Never split the popup header with fixed `0.62` / `0.38` width ratios — anchor `headerTitle` left-to-`headerTemps.left` with `rightMargin: Style.space(20)`, anchor `headerTemps` right, and compute `PopupCard.contentWidth` via `popup.fittedContentWidth(Math.max(Style.space(360), headerTitle.implicitWidth + Style.space(24) + headerTemps.implicitWidth + popup.padding * 2 + Style.space(8)))` so long model names and 3–4 digit temps always have breathing room and expand the popup automatically.

---

## 4. Battle-Tested Pitfalls (Never Repeat These!)

Every single item below was a real bug hit while building `omarchy-rog`, `omarchy-hp`, and `omarchy-logi`:

1. **`Commons.Color.popups.accent` DOES NOT EXIST!**
   - `Commons.Color.popups` only defines `background`, `text`, and `border`.
   - **Always use `Commons.Color.accent`** for active tab fills, borders, hover fills, and chart bars. Using `popups.accent` causes silent `Unable to assign [undefined] to QColor` and `TypeError: Cannot read property 'r' of undefined` errors.
2. **Omarchy runs Hyprland Lua (`hyprctl eval`), NOT legacy `hyprctl keyword`!**
   - `hyprctl keyword monitor ...` prints `unknown request` **and still exits with status 0**!
   - Always try `hyprctl eval` first (`hl.monitor({ output = "...", mode = "...@...", position = "auto", scale = ... })`, `hl.config({ decoration = { dim_inactive = true, dim_strength = 0.28 } })`, `hl.dsp.dpms("off", "...")`), fall back to `hyprctl keyword`, and **verify stdout is `"ok"` or empty** rather than trusting exit code `0`.
3. **Never split `hyprctl monitors -j` on `"id":` or `"name":`!**
   - Each monitor object contains `"activeWorkspace": { "id": 1, "name": "1" }`. Splitting on `"id":` truncates the chunk right before `"availableModes"`, making refresh-rate parsing miss `60Hz`.
   - Split on column-0 `"\n{"` instead.
4. **Conditional tabs break integer `activeTab` indices!**
   - Whenever any tab (like `OLED`) can be hidden, use `property string activeTabId: "power"` and `{ id: "...", label: ... }` objects in `tabList`, and reset `activeTabId = "power"` if the active tab becomes unavailable.
5. **Bar Burn-in (`omarchy bar background`) must read its current state!**
   - Don't make `Glassy | Hidden | Opaque` fire-and-forget buttons. Run a `Process` executing `omarchy bar background` (no args) whenever the popup opens, store `root.barBackground`, highlight the active pill, and update `root.barBackground` immediately on click.
6. **Non-root permissions: `60-` udev prefix + `systemd-tmpfiles`!**
   - Name HID udev rules `60-omarchy-<vendor>.rules` (must sort before `73-seat-late.rules` so `logind` applies `TAG+="uaccess"`).
   - Use `/etc/tmpfiles.d/omarchy-<vendor>.conf` (`z /sys/... 0664 root wheel -`) + `sudo systemd-tmpfiles --create` in `install.sh` so the daemon runs cleanly as `systemd --user` without root.
7. **Plugin validation alone is NOT enough — always run `omarchy agent look plugin` AND `omarchy-restart-shell`!**
   - `omarchy plugin validate <dir>` only checks manifest/JSON.
   - `omarchy agent look plugin <dir>` actually instantiates the QML in Quickshell and prints every runtime `QColor`/`TypeError` error. Require **0 problems** before committing.
   - `omarchy-shell shell reloadPlugins` can sometimes keep a stale QML instance in memory; run **`omarchy-restart-shell`** after updating an installed plugin to force a clean reload.
8. **QML UI safety & property collisions**:
   - Set `textFormat: Text.PlainText` on **every** `Text` element.
   - Sanitize any dynamic string passed to `tooltipText` (`String(s || "").replace(/[<>]/g, "")`).
   - Never name custom properties `state`, `visible`, `enabled`, `width`, or `opacity`.
   - Format numbers with `Commons.I18n.formatNumber(...)` and animations with `Style.duration(ms)`.
9. **Clean git commits**:
   - Include `__pycache__/` and `*.pyc` in `.gitignore` *before* running `python3 -m py_compile` on `gui/omarchy-<vendor>-prompt`.
   - Never commit `target/` or temporary scratch files.

---

## 5. Verification & Release Checklist

Before considering the app done (or pushing to GitHub under MIT):
- [ ] `cargo build --release` succeeds with **0 warnings**
- [ ] `bash -n install.sh` and `python3 -m py_compile gui/omarchy-<vendor>-prompt` succeed
- [ ] `omarchy plugin validate plugin/cfarfan.<vendor>` passes
- [ ] `omarchy agent look plugin <installed-or-repo-plugin-dir>` reports **0 problems**
- [ ] Live smoke test of `omarchy-<vendor> status` returns valid JSON with real hardware values, `sysinfo`, and accurate `oled.available`
- [ ] `install.sh` handles conflicting vendor daemons, udev/tmpfiles, optional Hyprland Fn-key bindings (managed `-- BEGIN omarchy-<vendor>` block), and systemd user unit
- [ ] `README.md` includes badges, Mermaid architecture diagram, hardware feature table, bar widget walkthrough, CLI table, TOML config example, troubleshooting, open-source credits, and MIT `LICENSE`
- [ ] Push to GitHub only when asked by the user
