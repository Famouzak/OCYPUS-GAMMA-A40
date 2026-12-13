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
   ```

2. **Install dependencies:**
   - **Arch / CachyOS:**
     ```bash
     sudo pacman -S --needed python python-hid python-psutil
     ```
   - **Debian / Ubuntu:**
     ```bash
     sudo apt update && sudo apt install -y python3 python3-hidapi python3-psutil
     ```
   - **Fedora:**
     ```bash
     sudo dnf install -y python3 hidapi python3-psutil
     ```
   - **openSUSE:**
     ```bash
     sudo zypper install -y python3 python3-hidapi python3-psutil
     ```

3. **Make the script executable:**
   ```bash
   chmod +x ocypus-control.py
   ```

4. **Install and enable the systemd service:**
   ```bash
   sudo ./ocypus-control.py install-service -u c -s k10temp -r 2.0 --model gamma
   sudo systemctl daemon-reload
   sudo systemctl enable --now ocypus-lcd.service
   ```

---

## Usage

### Basic Commands

**List available Ocypus HID interfaces:**
```bash
sudo ./ocypus-control.py list
```

**Turn on temperature display (Gamma A40 Digital protocol):**
```bash
sudo ./ocypus-control.py on -s k10temp -u c --model gamma
```

**Turn on temperature display (Fahrenheit):**
```bash
sudo ./ocypus-control.py on -s k10temp -u f --model gamma
```

**Turn off/blank the display:**
```bash
sudo ./ocypus-control.py off --model gamma
```

### Advanced Options

**Specify a custom sensor (override auto-detection):**
```bash
sudo ./ocypus-control.py on -s "amdgpu" -u c --model gamma
```

**Set custom refresh rate (in seconds):**
```bash
sudo ./ocypus-control.py on -r 1.5 --model gamma
```

### Model Selection

| Model | Command | Description |
|-------|---------|-------------|
| GAMMA A40 DIGITAL | `--model gamma` | 64-byte reports, output reports, 3-digit temp, magic bytes (`0xff`) |
| Iota A40 | `--model iota` (default) | Original protocol: 65-byte reports, feature reports, 2-digit temp |

### Managing the Systemd Service

**Check service status:**
```bash
systemctl status ocypus-lcd.service
```

**View real-time service logs:**
```bash
journalctl -u ocypus-lcd.service -f
```

**Restart service after editing `/etc/systemd/system/ocypus-lcd.service`:**
```bash
sudo systemctl daemon-reload
sudo systemctl restart ocypus-lcd.service
```

**Remove service completely:**
```bash
sudo systemctl disable --now ocypus-lcd.service
sudo rm -f /etc/systemd/system/ocypus-lcd.service
sudo systemctl daemon-reload
```

---

## Command Reference

### Main Commands

| Command | Description |
|---------|-------------|
| `list` | List all detected Ocypus cooler HID interfaces |
| `on` | Turn on display and stream temperature |
| `off` | Turn off (blank) the display |
| `install-service` | Generate and install systemd unit for background operation |

### Options for `on`

| Option | Short | Default | Description |
|--------|-------|---------|-------------|
| `--unit` | `-u` | `c` | Temperature unit: `c` for Celsius, `f` for Fahrenheit |
| `--sensor` | `-s` | *auto* | Substring of `psutil` sensor to use (auto-detects based on CPU) |
| `--rate` | `-r` | `1.0` | Update interval in seconds |
| `--model` | `-m` | `iota` | Cooler model protocol: `gamma` or `iota` |

### Options for `install-service`

| Option | Default | Description |
|--------|---------|-------------|
| `--unit` | `c` | Temperature unit for the service |
| `--sensor` | *auto* | Sensor substring for the service (auto-detects) |
| `--rate` | `1.0` | Update interval for the service |
| `--model` | `iota` | Cooler model protocol (`gamma` required for Gamma A40) |
| `--name` | `ocypus-lcd` | Name for the systemd unit file |

---

## Technical Details

### Hardware Compatibility
- **Vendor ID**: `0x1a2c`
- **Product ID**: `0x434d`
- **Interface**: HID (Human Interface Device)

### Protocol Differences

| Parameter | Gamma | Iota (default) |
|-----------|-------|----------------|
| `REPORT_LENGTH` | 64 bytes | 65 bytes |
| Send Method | `write()` (Output Report) | `send_feature_report()` |
| Magic Bytes | `0xff` at positions 1, 2 | None |
| Temperature Format | 3 digits (hundreds, tens, ones) at bytes 3, 4, 5 | 2 digits (tens, ones) at bytes 5, 6 |
| Unit Flag | Not used (conversion done in software) | Byte 7 (`0x00`/`0x01`) |

### Sensor Auto-Detection
- **AMD processors** (`AuthenticAMD`): Uses `k10temp`
- **Intel processors** (`GenuineIntel`): Uses `coretemp`
- **Fallback / Other**: `acpi`, `amdgpu`, `nvme`, etc. (override via `-s` / `--sensor`)

---

## Troubleshooting

### Display Manager / Wayland Freezes After Login
Because the Semico controller (`1a2c:434d`) exposes virtual keyboard/mouse HID interfaces alongside `hidraw`, broad udev rules matching `SUBSYSTEMS=="usb"` with `GROUP="input"` can interfere with `systemd-logind` seat handover on Arch/Wayland setups.
- **Solution**: Ensure `/etc/udev/rules.d/99-ocypus-a40.rules` is removed and only `/etc/udev/rules.d/71-ocypus-a40.rules` (created by `install.sh`, matching `SUBSYSTEM=="hidraw"` with `TAG+="uaccess"`) is present.

### Permission Issues
```text
Error: No working Ocypus interface found
```
- **Solution**: Run manual tests with `sudo`, or run `./install.sh` so `71-ocypus-a40.rules` grants `uaccess` permissions to `/dev/hidraw*`.

### Sensor Not Found
```text
Sensor containing 'k10temp' not found
```
- **Solution**:
  1. List available sensors on your system:
     ```bash
     python3 -c "import psutil; print(list(psutil.sensors_temperatures().keys()))"
     ```
  2. Pass one of the listed names using `-s` (e.g., `-s coretemp` or `-s acpi`).

### Display Shows No Values / Blank Screen
- **Solution**: Ensure `--model gamma` is passed. Without `--model gamma`, the script defaults to the Iota protocol and the Gamma A40 LCD will remain blank.

---

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Original driver and architecture by [moyunkz/ocypus-a40-digital-linux](https://github.com/moyunkz/ocypus-a40-digital-linux)
- Gamma A40 Digital protocol support contributed in [Pull Request #2](https://github.com/moyunkz/ocypus-a40-digital-linux/pull/2)
- Uses `psutil` for cross-platform temperature monitoring and `hidapi` for direct USB HID communication