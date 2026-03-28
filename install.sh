#!/usr/bin/env bash
# Zoro SDDM Theme — Install Script
# Tested on Fedora 43 with KDE Plasma 6 / SDDM 0.21

set -e

THEME_NAME="zoro-sddm"
THEME_DIR="/usr/share/sddm/themes/${THEME_NAME}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Installing ${THEME_NAME} to ${THEME_DIR}"

# Copy theme files
sudo cp -r "${SCRIPT_DIR}" "${THEME_DIR}"
sudo chmod -R 755 "${THEME_DIR}"

echo "==> Theme installed."
echo ""
echo "Next steps:"
echo "  1. Place your Zoro wallpaper at:"
echo "       ${THEME_DIR}/assets/background.jpg"
echo "       (any resolution, JPG or PNG renamed to background.jpg)"
echo ""
echo "  2. Activate the theme — choose one:"
echo "       A) GUI: System Settings → Startup and Shutdown → Login Screen → select 'Zoro SDDM' → Apply"
echo "       B) Manual: sudo sed -i 's/^Current=.*/Current=${THEME_NAME}/' /etc/sddm.conf.d/kde_settings.conf"
echo ""
echo "  3. Test without rebooting:"
echo "       sddm-greeter-qt6 --test-mode --theme ${THEME_DIR}"
echo ""
echo "Done!"
