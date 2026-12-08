#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DEPS=false
INSTALL_PANEL=false
INSTALL_LOGIN=false
INSTALL_BLUR=false
INIT_MODE="koyu"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --deps|--tam) INSTALL_DEPS=true; shift ;;
        --panel) INSTALL_PANEL=true; shift ;;
        --login) INSTALL_LOGIN=true; shift ;;
        --blur) INSTALL_BLUR=true; shift ;;
        --hepsi|--all) INSTALL_DEPS=true; INSTALL_PANEL=true; INSTALL_LOGIN=true; shift ;;
        --mod) INIT_MODE="${2:-koyu}"; shift 2 ;;
        -h|--help)
            cat <<EOF
KDE Plasma 6 Glass Tema Paketi Kurulum Betiği

Kullanım:
  ./kur.sh                     Temalar, plasmoidler, tarayıcı, kilit ekranı ve KWin ayarlarını kurar
  ./kur.sh --deps              Fedora paketleri (kvantum, breeze-gtk, cava, qt6-qtwebsockets-devel, haruna,
                               jetbrains-mono-fonts-all), AppGrid (COPR), Fluent Orange simgeler,
                               Bibata imleçler, Flatpak tema uzantıları ve FancyTasksNG (TR) kurar
  ./kur.sh --panel             Yüzen cam alt paneli (AppGrid + Görselleştirici + FancyTasksNG +
                               Ev Klasörü + Tepsi + Saat) ve sağ üst Anurati saati otomatik dizer
  ./kur.sh --login             Plasma Login giriş ekranı duvar kağıdını ve Glass temasını ayarlar (sudo/pkexec)
  ./kur.sh --blur              (İsteğe bağlı) Better Blur DX + QML sistem uygulamaları/Firefox/Edge camı + KWin güncelleme izleyicisi
  ./kur.sh --hepsi             Ana paketin TÜMÜNÜ tek seferde kurar (--blur dahil değildir; istersen --hepsi --blur kullan)
  ./kur.sh --mod koyu|acik|alacakaranlik
EOF
            exit 0
            ;;
        *) echo "Bilinmeyen parametre: $1"; exit 1 ;;
    esac
done

echo "==> 1/8 Tema, font, Konsole ve duvar kağıdı dosyaları kuruluyor..."
mkdir -p \
    "$HOME/.local/share/color-schemes" \
    "$HOME/.local/share/plasma/desktoptheme" \
    "$HOME/.local/share/plasma/look-and-feel" \
    "$HOME/.local/share/plasma/plasmoids" \
    "$HOME/.local/share/Kvantum" \
    "$HOME/.config/Kvantum" \
    "$HOME/.config/gtk-3.0" \
    "$HOME/.config/gtk-4.0" \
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
if [[ -d "$REPO_DIR/themes/gtk/gtk-3.0" ]]; then
    cp -a "$REPO_DIR/themes/gtk/gtk-3.0/." "$HOME/.config/gtk-3.0/"
fi
if [[ -d "$REPO_DIR/themes/gtk/gtk-4.0" ]]; then
    cp -a "$REPO_DIR/themes/gtk/gtk-4.0/." "$HOME/.config/gtk-4.0/"
fi
cp -a "$REPO_DIR/themes/aurorae/." "$HOME/.local/share/aurorae/themes/"
cp -a "$REPO_DIR/themes/look-and-feel/." "$HOME/.local/share/plasma/look-and-feel/"
cp -a "$REPO_DIR/themes/konsole/." "$HOME/.local/share/konsole/"
cp -a "$REPO_DIR/fonts/." "$HOME/.local/share/fonts/"
cp -a "$REPO_DIR/wallpaper/hummingbird-lily-clean.jpg" "$HOME/Pictures/Wallpapers/hummingbird-lily-clean.jpg"

# Glass Kapat / Yeniden Başlat / Uyku ekranı (ksmserver-logout-greeter)
# NOT: KF6 KPackage path-traversal güvenliği paket dışına bakan sembolik bağları
# reddeder (lockscreen vb. dizinler symlink olursa kscreenlocker bozulur).
# Bu nedenle sistem shell paketi gerçek kopya (cp -aL) olarak aktarılır.
SHELL_SRC="/usr/share/plasma/shells/org.kde.plasma.desktop"
SHELL_DST="$HOME/.local/share/plasma/shells/org.kde.plasma.desktop"
if [[ -d "$SHELL_SRC/contents" && -d "$REPO_DIR/themes/logout" ]]; then
    rm -rf "$SHELL_DST"
    mkdir -p "$HOME/.local/share/plasma/shells"
    cp -aL "$SHELL_SRC" "$SHELL_DST"
    rm -rf "$SHELL_DST/contents/logout"
    cp -a "$REPO_DIR/themes/logout" "$SHELL_DST/contents/logout"
fi

for d in "$HOME/.local/share/plasma/look-and-feel"/org.kadir.glass*.desktop/contents/defaults; do
    sed -i "s|^Image=file://.*hummingbird-lily-clean.jpg|Image=file://$HOME/Pictures/Wallpapers/hummingbird-lily-clean.jpg|" "$d"
done
for s in "$HOME/.local/share/plasma/look-and-feel"/org.kadir.glass*.desktop/contents/splash/Splash.qml; do
    [[ -f "$s" ]] || continue
    sed -i "s|source: \"file://[^\"]*\"|source: \"file://$HOME/Pictures/Wallpapers/hummingbird-lily-clean.jpg\"|" "$s"
done

echo "==> 2/8 Plasmoidler kuruluyor (Kurve+MPRIS+Sözler, BetterModernClock, Andromeda, Menu11...)..."
cp -a "$REPO_DIR/plasmoids/." "$HOME/.local/share/plasma/plasmoids/"
chmod 700 "$HOME/.local/share/plasma/plasmoids/luisbocanegra.audio.visualizer/contents/ui/tools/commandMonitor" 2>/dev/null || true

echo "==> 3/8 tema-degistir, glass-login-uygula, güncelleme denetleyici ve Glass Tema Merkezi kuruluyor..."
install -m 755 "$REPO_DIR/bin/tema-degistir" "$HOME/.local/bin/tema-degistir"
install -m 755 "$REPO_DIR/bin/glass-login-uygula" "$HOME/.local/bin/glass-login-uygula"
install -m 755 "$REPO_DIR/bin/glass-merkez" "$HOME/.local/bin/glass-merkez"
if [[ -f "$REPO_DIR/bin/glass-guncelleme-kontrol" ]]; then
    install -m 755 "$REPO_DIR/bin/glass-guncelleme-kontrol" "$HOME/.local/bin/glass-guncelleme-kontrol"
fi
if [[ -f "$REPO_DIR/bin/glass-zamanli-tema" ]]; then
    install -m 755 "$REPO_DIR/bin/glass-zamanli-tema" "$HOME/.local/bin/glass-zamanli-tema"
fi
if [[ -f "$REPO_DIR/bin/glass-duvarkagidi-esitle" ]]; then
    install -m 755 "$REPO_DIR/bin/glass-duvarkagidi-esitle" "$HOME/.local/bin/glass-duvarkagidi-esitle"
fi
if [[ -f "$REPO_DIR/bin/glass-simge-renk" ]]; then
    install -m 755 "$REPO_DIR/bin/glass-simge-renk" "$HOME/.local/bin/glass-simge-renk"
fi
if [[ -f "$REPO_DIR/extras/better-blur/glass-blur" ]]; then
    install -m 755 "$REPO_DIR/extras/better-blur/glass-blur" "$HOME/.local/bin/glass-blur"
fi
sed -e "s|__HOME__|$HOME|g" -e "s|/home/kadir|$HOME|g" "$REPO_DIR/bin/tema-degistir.desktop" > "$HOME/.local/share/applications/tema-degistir.desktop"
sed -e "s|__HOME__|$HOME|g" -e "s|/home/kadir|$HOME|g" "$REPO_DIR/bin/glass-merkez.desktop" > "$HOME/.local/share/applications/glass-merkez.desktop"

mkdir -p "$HOME/.local/state/glass-theme" "$HOME/.config/systemd/user"
echo "$REPO_DIR" > "$HOME/.local/state/glass-theme/repo-path"
if [[ -d "$REPO_DIR/.git" ]]; then
    git -C "$REPO_DIR" rev-parse HEAD > "$HOME/.local/state/glass-theme/version" 2>/dev/null || true
fi
if [[ -d "$REPO_DIR/extras/systemd" ]]; then
    cp -a "$REPO_DIR/extras/systemd/glass-update-check.service" "$HOME/.config/systemd/user/"
    cp -a "$REPO_DIR/extras/systemd/glass-update-check.timer" "$HOME/.config/systemd/user/"
    cp -a "$REPO_DIR/extras/systemd/glass-daynight.service" "$HOME/.config/systemd/user/" 2>/dev/null || true
    cp -a "$REPO_DIR/extras/systemd/glass-daynight.timer" "$HOME/.config/systemd/user/" 2>/dev/null || true
    cp -a "$REPO_DIR/extras/systemd/glass-wallpaper-watch.path" "$HOME/.config/systemd/user/" 2>/dev/null || true
    cp -a "$REPO_DIR/extras/systemd/glass-wallpaper-watch.service" "$HOME/.config/systemd/user/" 2>/dev/null || true
    systemctl --user daemon-reload >/dev/null 2>&1 || true
    systemctl --user enable --now glass-update-check.timer >/dev/null 2>&1 || true
fi
if [[ -d "$REPO_DIR/extras/pipewire" ]]; then
    mkdir -p "$HOME/.config/pipewire/client.conf.d" "$HOME/.config/pipewire/pipewire-pulse.conf.d"
    cp -a "$REPO_DIR/extras/pipewire/client-51-cava-virtual.conf" "$HOME/.config/pipewire/client.conf.d/51-cava-virtual.conf"
    cp -a "$REPO_DIR/extras/pipewire/pulse-51-cava-virtual.conf" "$HOME/.config/pipewire/pipewire-pulse.conf.d/51-cava-virtual.conf"
    systemctl --user try-restart pipewire-pulse.service >/dev/null 2>&1 || true
fi
if [[ -d "$REPO_DIR/extras/login-sync" ]]; then
    mkdir -p "$HOME/.local/share/glass-theme/login-sync"
    cp -a "$REPO_DIR/extras/login-sync/." "$HOME/.local/share/glass-theme/login-sync/"
fi

echo "==> 4/8 Firefox & Edge tema uyumu kuruluyor..."
mkdir -p "$HOME/.local/share/glass-blur"
cp -a "$REPO_DIR/browsers/firefox/userChrome.css" "$HOME/.local/share/glass-blur/firefox-opaque-userChrome.css"
if [[ -f "$REPO_DIR/extras/better-blur/firefox-glass-userChrome.css" ]]; then
    cp -a "$REPO_DIR/extras/better-blur/firefox-glass-userChrome.css" "$HOME/.local/share/glass-blur/firefox-glass-userChrome.css"
fi
FF_CSS_SRC="$REPO_DIR/browsers/firefox/userChrome.css"
if [[ "$(kreadconfig6 --file kwinrc --group Plugins --key better_blur_dxEnabled 2>/dev/null || echo false)" == "true" ]]; then
    BRW_ACT="$(kreadconfig6 --file kwinrulesrc --group glass-blur-browsers --key opacityactive 2>/dev/null || echo 100)"
    BRW_INACT="$(kreadconfig6 --file kwinrulesrc --group glass-blur-browsers --key opacityinactive 2>/dev/null || echo 100)"
    if [[ -n "$BRW_ACT" && -n "$BRW_INACT" ]] && (( BRW_ACT < 100 || BRW_INACT < 100 )) && [[ -f "$REPO_DIR/extras/better-blur/firefox-glass-userChrome.css" ]]; then
        FF_CSS_SRC="$REPO_DIR/extras/better-blur/firefox-glass-userChrome.css"
    fi
fi
declare -A SEEN_FF_PROFS=()
for ff_base in "$HOME/.mozilla/firefox" "$HOME/.config/mozilla/firefox" "$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox"; do
    [[ -d "$ff_base" ]] || continue
    for prof in "$ff_base"/*.default-release "$ff_base"/*.default "$ff_base"/*.default-beta "$ff_base"/*.dev-edition-default; do
        [[ -d "$prof" ]] || continue
        real_prof="$(realpath "$prof" 2>/dev/null || echo "$prof")"
        [[ -n "${SEEN_FF_PROFS[$real_prof]:-}" ]] && continue
        SEEN_FF_PROFS["$real_prof"]=1
        mkdir -p "$real_prof/chrome"
        cp -a "$FF_CSS_SRC" "$real_prof/chrome/userChrome.css"
        cp -a "$REPO_DIR/browsers/firefox/user.js" "$real_prof/user.js"
    done
done
if [[ -f "$HOME/.local/state/glass-theme/accent.json" && -x "$HOME/.local/bin/glass-simge-renk" ]]; then
    python3 - "$HOME/.local/state/glass-theme/accent.json" <<'PY' 2>/dev/null || true
import json, re, sys
from pathlib import Path
d = json.load(open(sys.argv[1], encoding="utf-8"))
dk, lt = d.get("dark", ""), d.get("light", "")
if dk.startswith("#") and lt.startswith("#"):
    home = Path.home()
    seen = set()
    for base in (home / ".mozilla/firefox", home / ".config/mozilla/firefox", home / ".var/app/org.mozilla.firefox/.mozilla/firefox"):
        if not base.is_dir():
            continue
        for css in base.glob("*/chrome/userChrome.css"):
            real = css.resolve()
            if real in seen or not css.is_file():
                continue
            seen.add(real)
            txt = css.read_text(encoding="utf-8", errors="ignore")
            idx = 0
            def repl(m):
                global idx
                idx += 1
                return f"{m.group(1)}{lt if idx == 1 else dk};"
            new_txt = re.sub(r"(--glass-accent\s*:\s*)#[0-9a-fA-F]{3,8}\s*;", repl, txt)
            if new_txt != txt:
                css.write_text(new_txt, encoding="utf-8")
PY
fi
if command -v microsoft-edge-beta >/dev/null 2>&1; then
    cp -a "$REPO_DIR/browsers/edge/microsoft-edge-beta.desktop" "$HOME/.local/share/applications/microsoft-edge-beta.desktop"
fi

echo "==> 5/8 KWin (Blur, Alt+Tab, Şarkı Sözleri Üstte Tut), KRunner ve Kilit Ekranı ayarlanıyor..."
kwriteconfig6 --file kwinrc --group Effect-blur --key BlurStrength 15
kwriteconfig6 --file kwinrc --group Effect-blur --key NoiseStrength 3
if [[ "$(kreadconfig6 --file kwinrc --group Plugins --key better_blur_dxEnabled 2>/dev/null || echo false)" == "true" ]]; then
    kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled false
else
    kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled true
fi
kwriteconfig6 --file kwinrc --group Plugins --key contrastEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key kwin4_effect_translucencyEnabled true
kwriteconfig6 --file kwinrc --group TabBox --key LayoutName "thumbnail_grid"
kwriteconfig6 --file krunnerrc --group General --key FreeFloating true
kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file://$HOME/Pictures/Wallpapers/hummingbird-lily-clean.jpg"

python3 - <<'PY'
import os, configparser
p = os.path.expanduser("~/.config/kwinrulesrc")
cfg = configparser.RawConfigParser()
cfg.optionxform = str
if os.path.exists(p):
    cfg.read(p, encoding="utf-8")
if not cfg.has_section("General"):
    cfg.add_section("General")
order_key = "Order" if cfg.has_option("General", "Order") else "rules"
rules = [r for r in cfg.get("General", order_key, fallback="").strip().split(",") if r]
for rid in ["glass-lyrics-above-on", "glass-lyrics-above-off"]:
    if rid not in rules:
        rules.append(rid)
cfg.set("General", order_key, ",".join(rules))
if order_key == "rules":
    cfg.set("General", "count", str(len(rules)))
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
    echo "==> 6/8 Sistem paketleri, AppGrid, Fluent Orange simgeler, Bibata imleçler, Flatpak ve FancyTasksNG (TR) kuruluyor..."
    if command -v dnf5 >/dev/null 2>&1; then
        pkexec bash -c '
            dnf5 copr enable -y scujas/plasma-applet-appgrid || true
            dnf5 install -y kvantum breeze-gtk python3-pyqt6 cava gettext qt6-qtwebsockets-devel python3-websockets jetbrains-mono-fonts-all haruna plasma-applet-appgrid || \
            dnf5 install -y kvantum breeze-gtk python3-pyqt6 cava gettext qt6-qtwebsockets-devel python3-websockets jetbrains-mono-fonts-all haruna
        '
    elif command -v pacman >/dev/null 2>&1; then
        pkexec pacman -S --needed --noconfirm kvantum breeze-gtk python-pyqt6 cava gettext qt6-websockets python-websockets ttf-jetbrains-mono haruna || true
    elif command -v apt-get >/dev/null 2>&1; then
        pkexec bash -c '
            apt-get update &&
            apt-get install -y qt6-style-kvantum breeze-gtk-theme python3-pyqt6 cava gettext qml6-module-qtwebsockets python3-websockets fonts-jetbrains-mono haruna
        ' || true
    elif command -v zypper >/dev/null 2>&1; then
        pkexec zypper --non-interactive install --no-recommends kvantum-manager kvantum-qt6 breeze6-gtk python3-qt6 cava gettext-runtime qt6-websockets-imports python3-websockets jetbrains-mono-fonts haruna || true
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
    if command -v flatpak >/dev/null 2>&1; then
        KDE_BRANCHES="$(flatpak list --runtime --columns=application,branch 2>/dev/null | awk '$1 == "org.kde.Platform" {print $2}' | sort -u || true)"
        [[ -n "$KDE_BRANCHES" ]] || KDE_BRANCHES="6.10"
        for br in $KDE_BRANCHES; do
            flatpak install -y --noninteractive flathub "org.kde.KStyle.Kvantum//${br}" 2>/dev/null || true
        done
        flatpak install -y --noninteractive flathub org.gtk.Gtk3theme.Breeze 2>/dev/null || true
        flatpak override --user \
            --filesystem=xdg-config/Kvantum:ro \
            --filesystem=xdg-config/gtk-3.0:ro \
            --filesystem=xdg-config/gtk-4.0:ro \
            --filesystem=xdg-data/icons:ro \
            --filesystem=/usr/share/icons:ro || true
    fi
fi

if $INSTALL_LOGIN; then
    echo "==> Plasma Login giriş ekranı duvar kağıdı ve Glass teması ayarlanıyor..."
    "$HOME/.local/bin/glass-login-uygula" --mod "$INIT_MODE"
fi

echo "==> 7/8 Önbellekler yenileniyor ve tema uygulanıyor ($INIT_MODE)..."
fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true
"$HOME/.local/bin/tema-degistir" "$INIT_MODE"
kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true

if $INSTALL_PANEL; then
    echo "==> 8/8 Yüzen cam alt panel ve masaüstü düzeni uygulanıyor..."
    systemctl --user restart plasma-plasmashell.service || true
    sleep 3
    SCRIPT_CONTENT="$(sed "s|__HOME__|$HOME|g" "$REPO_DIR/configs/panel-duzeni-kur.js")"
    if command -v qdbus6 >/dev/null 2>&1; then
        qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$SCRIPT_CONTENT" || true
    elif command -v qdbus-qt6 >/dev/null 2>&1; then
        qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$SCRIPT_CONTENT" || true
    elif command -v qdbus >/dev/null 2>&1; then
        qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$SCRIPT_CONTENT" || true
    fi
    systemctl --user restart plasma-plasmashell.service || true
else
    echo "==> 8/8 Plasma yeniden başlatılıyor..."
    systemctl --user restart plasma-plasmashell.service || true
fi

if $INSTALL_BLUR && [[ -x "$REPO_DIR/extras/better-blur/glass-blur" ]]; then
    echo "==> Opsiyonel Better Blur DX + QML/Tarayıcı camı kuruluyor..."
    "$REPO_DIR/extras/better-blur/glass-blur" kur
fi

echo "==> Kurulum tamamlandı! (Tema değiştirmek için: tema-degistir koyu|acik|alacakaranlik)"
