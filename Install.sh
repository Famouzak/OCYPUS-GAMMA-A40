cat << 'EOF' > install.sh
#!/usr/bin/env bash
set -euo pipefail

# Default konfigurasi (bisa di-override lewat argumen CLI)
UNIT="c"
RATE="2.0"
SENSOR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -u|--unit)   UNIT="$2"; shift 2 ;;
    -s|--sensor) SENSOR="$2"; shift 2 ;;
    -r|--rate)   RATE="$2"; shift 2 ;;
    -h|--help)
      echo "Penggunaan: ./install.sh [-u c|f] [-s sensor] [-r detik]"
      echo "Contoh    : ./install.sh -u c -s k10temp -r 2.0"
      exit 0
      ;;
    *)
      echo "Argumen tidak dikenal: $1"
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
CONTROL_SCRIPT="$SCRIPT_DIR/ocypus-control.py"

if [[ ! -f "$CONTROL_SCRIPT" ]]; then
  echo "[ERROR] File ocypus-control.py tidak ditemukan di $SCRIPT_DIR"
  exit 1
fi

echo "==> [1/5] Menginstall dependensi sistem..."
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
  echo "[WARNING] Package manager tidak dikenali. Pastikan python3, hidapi, dan psutil sudah terpasang."
fi

echo "==> [2/5] Mengatur permission eksekusi skrip..."
chmod +x "$CONTROL_SCRIPT"

echo "==> [3/5] Mengatur udev rule khusus HIDRAW (aman untuk Wayland/SDDM)..."
# Hapus rule lama jika ada agar tidak bentrok dengan systemd-logind
sudo rm -f /etc/udev/rules.d/99-ocypus-a40.rules

sudo tee /etc/udev/rules.d/71-ocypus-a40.rules >/dev/null << 'UDEV'
# Ocypus Gamma A40 ARGB Digital - HIDRAW only
ACTION=="add|change", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="1a2c", ATTRS{idProduct}=="434d", TAG+="uaccess"
UDEV

sudo udevadm control --reload
sudo udevadm trigger --subsystem-match=hidraw --attr-match=idVendor=1a2c --attr-match=idProduct=434d

if [[ -z "$SENSOR" ]]; then
  echo "==> [4/5] Mendeteksi sensor suhu CPU..."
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
echo "    Sensor terpilih: $SENSOR (Unit: ${UNIT^^}, Refresh: ${RATE}s)"

echo "==> [5/5] Memasang dan menjalankan ocypus-lcd.service..."
sudo "$CONTROL_SCRIPT" install-service -u "$UNIT" -s "$SENSOR" -r "$RATE" --model gamma
sudo systemctl daemon-reload
sudo systemctl enable --now ocypus-lcd.service

echo ""
echo "Selesai! Status service saat ini:"
systemctl is-active ocypus-lcd.service && systemctl status ocypus-lcd.service --no-pager -n 5
EOF
chmod +x install.sh
