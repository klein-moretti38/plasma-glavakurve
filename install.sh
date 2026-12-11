#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APPLET_ID="com.shuaib.glavakurve"

if [[ "${1:-}" == "--uninstall" ]]; then
    echo "Removing GLavaKurve Visualizer..."
    systemctl --user disable --now glavakurve-bridge.service 2>/dev/null || true
    rm -f "$HOME/.config/systemd/user/glavakurve-bridge.service"
    rm -f "$HOME/.local/bin/glavakurve-bridge.py"
    systemctl --user daemon-reload
    kpackagetool6 --type Plasma/Applet --remove "$APPLET_ID" 2>/dev/null || true
    echo "Done. Restart Plasma if the widget is still cached."
    exit 0
fi

for cmd in cava python3 kpackagetool6 systemctl; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Missing required command: $cmd"
        echo "Install dependencies from README.md first, then re-run ./install.sh"
        exit 1
    fi
done

echo "Installing on-demand CAVA WebSocket bridge..."
install -Dm755 "$ROOT_DIR/bridge/glavakurve-bridge.py" "$HOME/.local/bin/glavakurve-bridge.py"
install -Dm644 "$ROOT_DIR/bridge/glavakurve-bridge.service" "$HOME/.config/systemd/user/glavakurve-bridge.service"

systemctl --user daemon-reload
systemctl --user enable --now glavakurve-bridge.service

echo "Installing Plasma 6 widget..."
if kpackagetool6 --type Plasma/Applet --list 2>/dev/null | grep -q "$APPLET_ID"; then
    kpackagetool6 --type Plasma/Applet --upgrade "$ROOT_DIR/package"
else
    kpackagetool6 --type Plasma/Applet --install "$ROOT_DIR/package"
fi

echo ""
echo "GLavaKurve Visualizer installed!"
echo "Right-click your desktop or panel -> Enter Edit Mode -> Add Widgets -> search 'GLavaKurve Visualizer'."
