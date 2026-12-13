# Ocypus Gamma A40 Digital — Linux LCD Driver

A Python-based driver and automated installer for controlling the LCD display on **Ocypus Gamma A40 Digital** (and **Ocypus Iota A40**) CPU coolers in Linux environments.

> **Upstream Credit:** This repository is a pre-merged, standalone distribution based on [moyunkz/ocypus-a40-digital-linux](https://github.com/moyunkz/ocypus-a40-digital-linux) with **Gamma A40 Digital** support ([PR #2](https://github.com/moyunkz/ocypus-a40-digital-linux/pull/2)) already integrated, plus an automated `install.sh` script safe for Wayland/SDDM desktops.

---

## ⚠️ Important Disclaimers

- **Hardware Compatibility**: Supports **Ocypus Gamma A40 Digital** and **Ocypus Iota A40** coolers. Other models are not tested and may not work.
- **Hardware Detection**: The device appears in `lsusb` as:
  ```text
  ID 1a2c:434d China Resource Semico Co., Ltd USB Gaming Keyboard
  Manufacturer: SEMICO
  Product: USB Gaming Keyboard
  ```
- **Use at Your Own Risk**: While the driver is designed to be safe, use it at your own discretion. Incorrect USB HID operations can potentially cause device instability.
- **Community Contribution**: This is a community-created project, not officially supported by Ocypus.

---

## Features

- **Pre-Merged Gamma A40 Protocol**: Ready out of the box with `--model gamma` support (no manual PR branch fetching required)
- **One-Command Automated Installer (`install.sh`)**: Automatically installs distro packages (`pacman`, `apt`, `dnf`, `zypper`), sets up safe `hidraw` permissions, detects your CPU sensor, and enables the systemd service
- **Wayland / SDDM Safe Udev Rule**: Targets only `SUBSYSTEM=="hidraw"` with `TAG+="uaccess"` so it never hijacks virtual input interfaces or freezes Wayland compositors after login
- **Auto CPU Sensor Detection**: Automatically selects `k10temp` (AMD) or `coretemp` (Intel), with manual override support
- **Dual Units**: Supports both Celsius (`°C`) and Fahrenheit (`°F`)
- **Systemd Integration**: Runs automatically on boot via `ocypus-lcd.service`

---

## Requirements

- Python 3.6+
- Linux operating system (Arch Linux, CachyOS, Debian/Ubuntu, Fedora, openSUSE, Proxmox)
- Dependencies:
  - `hidapi` (`python-hid` on Arch, `python3-hidapi` on Debian/openSUSE, `hidapi` on Fedora)
  - `psutil` (`python-psutil` / `python3-psutil`)

---

## Installation

### Option 1: One-Command Automated Setup (Recommended)

Clone the repository and run `install.sh`. Keep the cloned directory intact, as `ocypus-lcd.service` executes `ocypus-control.py` directly from this folder:

```bash
git clone [https://github.com/Famouzak/OCYPUS-GAMMA-A40.git](https://github.com/Famouzak/OCYPUS-GAMMA-A40.git) ~/OCYPUS-GAMMA-A40 && ~/OCYPUS-GAMMA-A40/install.sh
```

**Customizing Installer Options:**
You can pass CLI arguments to `install.sh` (or re-run it anytime to update the service configuration):

```bash
~/OCYPUS-GAMMA-A40/install.sh -u c -s k10temp -r 2.0
```

| Flag | Long Flag | Default | Description |
|------|-----------|---------|-------------|
| `-u` | `--unit` | `c` | Temperature unit (`c` for Celsius, `f` for Fahrenheit) |
| `-s` | `--sensor` | *auto* | Sensor name (`k10temp`, `coretemp`, `amdgpu`, etc.) |
| `-r` | `--rate` | `2.0` | Refresh interval in seconds |

---

### Option 2: Manual Installation

1. **Clone the repository:**
   ```bash
   git clone [https://github.com/Famouzak/OCYPUS-GAMMA-A40.git](https://github.com/Famouzak/OCYPUS-GAMMA-A40.git) ~/OCYPUS-GAMMA-A40
   cd ~/OCYPUS-GAMMA-A40
