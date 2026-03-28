# Zoro SDDM Theme

A custom SDDM login screen themed after **Roronoa Zoro** from *One Piece*, designed for **KDE Plasma 6**.

Features a dark green color palette inspired by Zoro's iconic look, katana decorations with a luminous glow effect, a Japanese-styled clock with kanji weekday, and the 三刀流 (Santoryuu) logo.

---

## Preview

> Add your own Zoro wallpaper to see the full effect — see [Installation](#installation).

![preview](preview.png)

---

## Features

- Dark green / gold / near-black color palette matching Zoro's aesthetic
- Decorative SVG katanas flanking the login panel with green glow
- 三刀流 (Santoryuu — Three Sword Style) logo above the login form
- Clock with kanji day of week (日月火水木金土) and neon green time display
- Animated action buttons (Sleep / Restart / Shutdown) with hover states
- Shutdown button turns red on hover as a safety visual cue
- Password field with green focus glow
- Multi-monitor support
- Virtual keyboard support
- Caps Lock indicator

---

## Requirements

| Requirement | Version |
|-------------|---------|
| SDDM | 0.21+ |
| KDE Plasma | 6.x |
| Qt | 6.x |
| `org.kde.breeze.components` | Installed with KDE Plasma |

Tested on **Fedora 43** with KDE Plasma 6.

---

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/cchaires/zoro-sddm.git
cd zoro-sddm
```

### 2. Run the install script

```bash
bash install.sh
```

This copies the theme to `/usr/share/sddm/themes/zoro-sddm/` (requires sudo).

### 3. Add your background image

The theme requires a Zoro wallpaper that **you must provide** (not included for copyright reasons).

Place it at:
```
/usr/share/sddm/themes/zoro-sddm/assets/background.jpg
```

Any resolution works. Recommended: 1920×1080 or higher. Suggested sources:
- [Wallhaven](https://wallhaven.cc) — search `roronoa zoro`
- [WallpaperFlare](https://www.wallpaperflare.com) — search `zoro one piece`
- [Pixiv](https://www.pixiv.net) — search `ロロノア・ゾロ 壁紙`

### 4. Activate the theme

**Option A — GUI:**
System Settings → Startup and Shutdown → Login Screen (SDDM) → select **Zoro SDDM** → Apply

**Option B — Terminal:**
```bash
sudo sed -i 's/^Current=.*/Current=zoro-sddm/' /etc/sddm.conf.d/kde_settings.conf
```

### 5. Test without rebooting

```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/zoro-sddm
```

---

## Manual Installation (without script)

```bash
sudo cp -r zoro-sddm /usr/share/sddm/themes/
sudo chmod -R 755 /usr/share/sddm/themes/zoro-sddm
```

---

## Color Palette

| Role | Color |
|------|-------|
| Primary green (hair) | `#28B61B` |
| Neon highlight | `#3DDC35` |
| Dark background | `#070F07` |
| Panel background | `#0D2B0D` |
| Gold (sword tsuba) | `#C9A84C` |
| Text | `#E8F5E8` |
| Error / shutdown hover | `#CC3333` |

---

## Customization

Edit `/usr/share/sddm/themes/zoro-sddm/theme.conf` to change colors or the background path:

```ini
[General]
background=assets/background.jpg   # path to wallpaper
fontSize=10                        # base font size
colorPrimary=#28B61B               # main green accent
colorGold=#C9A84C                  # gold accent (swords)
```

---

## Credits

- Theme design: [cchaires](https://github.com/cchaires)
- Built on top of `org.kde.breeze.components` (KDE Plasma, LGPL-2.0-or-later)
- `Background.qml` — © 2016 Boudhayan Gupta (LGPL-2.0-or-later)
- `KeyboardButton.qml` — © 2016 David Edmundson (LGPL-2.0-or-later)
- Roronoa Zoro is a character from *One Piece* by Eiichiro Oda / Shueisha

---

## License

GPL-3.0 — see [LICENSE](LICENSE)
