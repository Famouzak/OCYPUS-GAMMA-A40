#!/usr/bin/env bash
set -euo pipefail

# Default configuration (can be overridden via CLI arguments)
UNIT="c"
RATE="2.0"
SENSOR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -u|--unit)   UNIT="$2"; shift 2 ;;
    -s|--sensor) SENSOR="$2"; shift 2 ;;
    -r|--rate)   RATE="$2"; shift 2 ;;
    -h|--help)
      echo "Usage  : ./install.sh [-u c|f] [-s sensor] [-r seconds]"
      echo "Example: ./install.sh -u c -s k10temp -r 2.0"
      exit 0
      ;;
    *)
      echo "Unknown argument: $1"
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
CONTROL_SCRIPT="$SCRIPT_DIR/ocypus-control.py"

if [[ ! -f "$CONTROL_SCRIPT" ]]; then
  echo "[ERROR] ocypus-control.py not found in $SCRIPT_DIR"
  exit 1
fi

echo "==> [1/5] Installing system dependencies..."
if command -v pacman &>/dev/null; then
  sudo pacman -S --needed --noconfirm python python-hid python-psutil
elif command -v apt-get &>/dev/null; then
  sudo apt-get update
  sudo apt-get install -y python3 python3-hidapi python3-psutil
elif command -v dnf &>/dev/null; then
  sudo dnf install -y python3 hidapi python3-psutil
elif command -v zypper &>/dev/null; then
  sudo zypper install -y python3 python3-hidapi python3-psutil
else
  echo "[WARNING] Unrecognized package manager. Ensure python3, hidapi, and psutil are installed."
fi

echo "==> [2/5] Setting script execution permissions..."
chmod +x "$CONTROL_SCRIPT"

echo "==> [3/5] Setting up HIDRAW-specific udev rule (safe for Wayland/SDDM)..."
# Remove legacy rule if present to prevent conflicts with systemd-logind
sudo rm -f /etc/udev/rules.d/99-ocypus-a40.rules

sudo tee /etc/udev/rules.d/71-ocypus-a40.rules >/dev/null << 'UDEV'
# Ocypus Gamma A40 ARGB Digital - HIDRAW only
ACTION=="add|change", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="1a2c", ATTRS{idProduct}=="434d", TAG+="uaccess"
UDEV

sudo udevadm control --reload
sudo udevadm trigger --subsystem-match=hidraw --attr-match=idVendor=1a2c --attr-match=idProduct=434d

if [[ -z "$SENSOR" ]]; then
  echo "==> [4/5] Detecting CPU temperature sensor..."
  for hwmon in /sys/class/hwmon/hwmon*/name; do
    [[ -f "$hwmon" ]] || continue
    name="$(cat "$hwmon")"
    if [[ "$name" == "k10temp" || "$name" == "coretemp" ]]; then
      SENSOR="$name"
      break
    fi
  done
  SENSOR="${SENSOR:-k10temp}"
fi
echo "    Selected sensor: $SENSOR (Unit: ${UNIT^^}, Refresh: ${RATE}s)"

echo "==> [5/5] Installing and starting ocypus-lcd.service..."
sudo "$CONTROL_SCRIPT" install-service -u "$UNIT" -s "$SENSOR" -r "$RATE" --model gamma
sudo systemctl daemon-reload
sudo systemctl enable --now ocypus-lcd.service

echo ""
echo "Done! Current service status:"
systemctl is-active ocypus-lcd.service && systemctl status ocypus-lcd.service --no-pager -n 5
