#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DEPS=false
INSTALL_LOGIN=false
INIT_MODE="koyu"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --deps|--tam) INSTALL_DEPS=true; shift ;;
        --login) INSTALL_LOGIN=true; shift ;;
        --hepsi|--all) INSTALL_DEPS=true; INSTALL_LOGIN=true; shift ;;
        --mod) INIT_MODE="${2:-koyu}"; shift 2 ;;
        -h|--help)
            cat <<EOF
KDE Plasma 6 Glass Tema Paketi Kurulum Betiği

Kullanım:
  ./kur.sh                     Yalnızca tema, plasmoid, tarayıcı ve KWin ayarlarını kurar
  ./kur.sh --deps              Ek olarak RPM paketleri (kvantum, cava, qt6-qtwebsockets-devel),
                               Fluent Orange simgeler, Bibata imleçler ve FancyTasksNG (TR) kurar
  ./kur.sh --login             Plasma Login giriş ekranı duvar kağıdını da ayarlar (sudo/pkexec)
  ./kur.sh --hepsi             Tümünü tek seferde kurar
  ./kur.sh --mod koyu|acik|alacakaranlik
EOF
            exit 0
            ;;
        *) echo "Bilinmeyen parametre: $1"; exit 1 ;;
    esac
done

echo "==> 1/7 Tema dosyaları kuruluyor..."
mkdir -p \
    "$HOME/.local/share/color-schemes" \
    "$HOME/.local/share/plasma/desktoptheme" \
    "$HOME/.local/share/plasma/look-and-feel" \
    "$HOME/.local/share/plasma/plasmoids" \
    "$HOME/.local/share/Kvantum" \
    "$HOME/.config/Kvantum" \
    "$HOME/.local/share/aurorae/themes" \
    "$HOME/.local/share/konsole" \
    "$HOME/.local/share/fonts" \
    "$HOME/.local/share/applications" \
    "$HOME/.local/bin" \
    "$HOME/Pictures/Wallpapers"

cp -a "$REPO_DIR/themes/color-schemes/." "$HOME/.local/share/color-schemes/"
cp -a "$REPO_DIR/themes/plasma/." "$HOME/.local/share/plasma/desktoptheme/"
cp -a "$REPO_DIR/themes/kvantum/." "$HOME/.local/share/Kvantum/"
cp -a "$REPO_DIR/themes/kvantum/." "$HOME/.config/Kvantum/"
cp -a "$REPO_DIR/themes/aurorae/." "$HOME/.local/share/aurorae/themes/"
cp -a "$REPO_DIR/themes/look-and-feel/." "$HOME/.local/share/plasma/look-and-feel/"
cp -a "$REPO_DIR/themes/konsole/." "$HOME/.local/share/konsole/"
cp -a "$REPO_DIR/fonts/." "$HOME/.local/share/fonts/"
cp -a "$REPO_DIR/wallpaper/hummingbird-lily-clean.jpg" "$HOME/Pictures/Wallpapers/hummingbird-lily-clean.jpg"

# Global temalardaki duvar kağıdı yolunu mevcut kullanıcı dizinine göre güncelle
for d in "$HOME/.local/share/plasma/look-and-feel"/org.kadir.glass*.desktop/contents/defaults; do
    sed -i "s|^Image=file://.*hummingbird-lily-clean.jpg|Image=file://$HOME/Pictures/Wallpapers/hummingbird-lily-clean.jpg|" "$d"
done

echo "==> 2/7 Plasmoidler kuruluyor (Kurve + MPRIS + Şarkı Sözleri, Saat)..."
cp -a "$REPO_DIR/plasmoids/." "$HOME/.local/share/plasma/plasmoids/"
chmod 700 "$HOME/.local/share/plasma/plasmoids/luisbocanegra.audio.visualizer/contents/ui/tools/commandMonitor" 2>/dev/null || true

echo "==> 3/7 tema-degistir aracı kuruluyor..."
install -m 755 "$REPO_DIR/bin/tema-degistir" "$HOME/.local/bin/tema-degistir"
sed "s|/home/kadir|$HOME|g" "$REPO_DIR/bin/tema-degistir.desktop" > "$HOME/.local/share/applications/tema-degistir.desktop"

echo "==> 4/7 Firefox & Edge tema uyumu kuruluyor..."
if [[ -d "$HOME/.mozilla/firefox" ]]; then
    for prof in "$HOME/.mozilla/firefox"/*.default-release; do
        [[ -d "$prof" ]] || continue
        mkdir -p "$prof/chrome"
        cp -a "$REPO_DIR/browsers/firefox/userChrome.css" "$prof/chrome/userChrome.css"
        cp -a "$REPO_DIR/browsers/firefox/user.js" "$prof/user.js"
    done
fi
if command -v microsoft-edge-beta >/dev/null 2>&1; then
    cp -a "$REPO_DIR/browsers/edge/microsoft-edge-beta.desktop" "$HOME/.local/share/applications/microsoft-edge-beta.desktop"
fi

echo "==> 5/7 KWin Blur ve Şarkı Sözleri Üstte Tut kuralları yazılıyor..."
kwriteconfig6 --file kwinrc --group Effect-blur --key BlurStrength 13
kwriteconfig6 --file kwinrc --group Effect-blur --key NoiseStrength 2

python3 - <<'PY'
import os, configparser
p = os.path.expanduser("~/.config/kwinrulesrc")
cfg = configparser.RawConfigParser()
cfg.optionxform = str
if os.path.exists(p):
    cfg.read(p, encoding="utf-8")
if not cfg.has_section("General"):
    cfg.add_section("General")
rules = [r for r in cfg.get("General", "rules", fallback="").strip().split(",") if r]
for rid in ["glass-lyrics-above-on", "glass-lyrics-above-off"]:
    if rid not in rules:
        rules.append(rid)
cfg.set("General", "count", str(len(rules)))
cfg.set("General", "rules", ",".join(rules))
cfg["glass-lyrics-above-on"] = {
    "Description": "Şarkı Sözleri Üstte Tut (Açık)",
    "above": "true",
    "aboverule": "2",
    "title": "Şarkı Sözleri [Üstte]",
    "titlematch": "2",
    "wmclass": "plasmashell",
    "wmclassmatch": "2",
}
cfg["glass-lyrics-above-off"] = {
    "Description": "Şarkı Sözleri Üstte Tut (Kapalı)",
    "above": "false",
    "aboverule": "2",
    "title": "^Şarkı Sözleri( —|$)",
    "titlematch": "3",
    "wmclass": "plasmashell",
    "wmclassmatch": "2",
}
with open(p, "w", encoding="utf-8") as f:
    cfg.write(f, space_around_delimiters=False)
PY

if $INSTALL_DEPS; then
    echo "==> 6/7 Sistem paketleri, Fluent Orange simgeler, Bibata imleçler ve FancyTasksNG (TR) kuruluyor..."
    if command -v dnf5 >/dev/null 2>&1; then
        pkexec dnf5 install -y kvantum cava qt6-qtwebsockets-devel python3-websockets
    fi
    if [[ ! -d "$HOME/.local/share/icons/Fluent-orange-dark" ]]; then
        rm -rf /tmp/Fluent-icon-theme
        git clone --depth 1 https://github.com/vinceliuice/Fluent-icon-theme.git /tmp/Fluent-icon-theme
        /tmp/Fluent-icon-theme/install.sh -d "$HOME/.local/share/icons" orange
        rm -rf /tmp/Fluent-icon-theme
    fi
    for c in Bibata-Modern-Classic Bibata-Modern-Ice; do
        if [[ ! -d "$HOME/.local/share/icons/$c" ]]; then
            curl -sL "https://github.com/ful1e5/Bibata_Cursor/releases/download/v2.0.7/${c}.tar.xz" -o "/tmp/${c}.tar.xz"
            tar -xf "/tmp/${c}.tar.xz" -C "$HOME/.local/share/icons/"
            rm -f "/tmp/${c}.tar.xz"
        fi
    done
    if [[ ! -d "$HOME/.local/share/plasma/plasmoids/io.github.daydve.fancytasksng" ]]; then
        rm -rf /tmp/FancyTasksNG-tr
        git clone --depth 1 -b tr https://github.com/akdrhmz/FancyTasksNG.git /tmp/FancyTasksNG-tr
        /tmp/FancyTasksNG-tr/tr-guncelle.sh
        rm -rf /tmp/FancyTasksNG-tr
    fi
fi

if $INSTALL_LOGIN; then
    echo "==> Plasma Login giriş ekranı duvar kağıdı ayarlanıyor..."
    pkexec bash -c "
        install -d -m 755 /usr/share/wallpapers/HummingbirdLily
        install -m 644 '$HOME/Pictures/Wallpapers/hummingbird-lily-clean.jpg' /usr/share/wallpapers/HummingbirdLily/hummingbird-lily-clean.jpg
        cat > /etc/plasmalogin.conf.d/10-glass-wallpaper.conf <<EOF
[Greeter]
WallpaperPlugin=org.kde.image

[Greeter][Wallpaper][org.kde.image][General]
Image=file:///usr/share/wallpapers/HummingbirdLily/hummingbird-lily-clean.jpg
PreviewImage=file:///usr/share/wallpapers/HummingbirdLily/hummingbird-lily-clean.jpg
EOF
        chmod 644 /etc/plasmalogin.conf.d/10-glass-wallpaper.conf
    "
fi

echo "==> 7/7 Önbellekler yenileniyor ve tema uygulanıyor ($INIT_MODE)..."
fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true
"$HOME/.local/bin/tema-degistir" "$INIT_MODE"
kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true
systemctl --user restart plasma-plasmashell.service || true

echo "==> Kurulum tamamlandı!"
