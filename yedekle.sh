#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Sistemdeki güncel Glass tema ve plasmoid dosyaları depoya aktarılıyor..."
cp -a "$HOME/.local/share/color-schemes/GlassDark.colors" "$REPO_DIR/themes/color-schemes/"
cp -a "$HOME/.local/share/color-schemes/GlassLight.colors" "$REPO_DIR/themes/color-schemes/"
rm -rf "$REPO_DIR/themes/plasma/glass-dark" "$REPO_DIR/themes/plasma/glass-light"
cp -a "$HOME/.local/share/plasma/desktoptheme/glass-dark" "$REPO_DIR/themes/plasma/"
cp -a "$HOME/.local/share/plasma/desktoptheme/glass-light" "$REPO_DIR/themes/plasma/"
rm -rf "$REPO_DIR/themes/kvantum/Glass" "$REPO_DIR/themes/kvantum/GlassLight" "$REPO_DIR/themes/kvantum/GlassDark"
cp -a "$HOME/.local/share/Kvantum/Glass" "$REPO_DIR/themes/kvantum/"
cp -a "$HOME/.local/share/Kvantum/GlassLight" "$REPO_DIR/themes/kvantum/"
cp -a "$HOME/.local/share/Kvantum/GlassDark" "$REPO_DIR/themes/kvantum/"
rm -rf "$REPO_DIR/themes/aurorae/GlassDark" "$REPO_DIR/themes/aurorae/GlassLight"
cp -a "$HOME/.local/share/aurorae/themes/GlassDark" "$REPO_DIR/themes/aurorae/"
cp -a "$HOME/.local/share/aurorae/themes/GlassLight" "$REPO_DIR/themes/aurorae/"
for d in org.kadir.glassdark.desktop org.kadir.glasslight.desktop org.kadir.glasstwilight.desktop; do
    rm -rf "$REPO_DIR/themes/look-and-feel/$d"
    cp -a "$HOME/.local/share/plasma/look-and-feel/$d" "$REPO_DIR/themes/look-and-feel/"
    if [[ -f "$REPO_DIR/themes/look-and-feel/$d/contents/defaults" ]]; then
        sed -i "s|$HOME|__HOME__|g" "$REPO_DIR/themes/look-and-feel/$d/contents/defaults"
    fi
done
cp -a "$HOME/.local/share/konsole"/Glass*.{profile,colorscheme} "$REPO_DIR/themes/konsole/"
if [[ -d "$HOME/.config/gtk-3.0" ]]; then
    mkdir -p "$REPO_DIR/themes/gtk/gtk-3.0"
    for f in glass-dark.css glass-light.css glass-dark-blur.css glass-light-blur.css; do
        [[ -f "$HOME/.config/gtk-3.0/$f" ]] && cp -a "$HOME/.config/gtk-3.0/$f" "$REPO_DIR/themes/gtk/gtk-3.0/"
    done
fi
if [[ -d "$HOME/.config/gtk-4.0" ]]; then
    mkdir -p "$REPO_DIR/themes/gtk/gtk-4.0"
    for f in glass-dark.css glass-light.css glass-dark-blur.css glass-light-blur.css; do
        [[ -f "$HOME/.config/gtk-4.0/$f" ]] && cp -a "$HOME/.config/gtk-4.0/$f" "$REPO_DIR/themes/gtk/gtk-4.0/"
    done
fi
rm -rf "$REPO_DIR/plasmoids/luisbocanegra.audio.visualizer"
cp -a "$HOME/.local/share/plasma/plasmoids/luisbocanegra.audio.visualizer" "$REPO_DIR/plasmoids/"
cp -a "$HOME/.local/bin/tema-degistir" "$REPO_DIR/bin/tema-degistir"
sed "s|$HOME|__HOME__|g" "$HOME/.local/share/applications/tema-degistir.desktop" > "$REPO_DIR/bin/tema-degistir.desktop"
if [[ -f "$HOME/.local/bin/glass-login-uygula" ]]; then
    cp -a "$HOME/.local/bin/glass-login-uygula" "$REPO_DIR/bin/glass-login-uygula"
fi
if [[ -f "$HOME/.local/bin/glass-merkez" ]]; then
    cp -a "$HOME/.local/bin/glass-merkez" "$REPO_DIR/bin/glass-merkez"
fi
if [[ -f "$HOME/.local/bin/glass-guncelleme-kontrol" ]]; then
    cp -a "$HOME/.local/bin/glass-guncelleme-kontrol" "$REPO_DIR/bin/glass-guncelleme-kontrol"
fi
if [[ -f "$HOME/.local/bin/glass-zamanli-tema" ]]; then
    cp -a "$HOME/.local/bin/glass-zamanli-tema" "$REPO_DIR/bin/glass-zamanli-tema"
fi
if [[ -f "$HOME/.local/bin/glass-duvarkagidi-esitle" ]]; then
    cp -a "$HOME/.local/bin/glass-duvarkagidi-esitle" "$REPO_DIR/bin/glass-duvarkagidi-esitle"
fi
if [[ -f "$HOME/.local/bin/glass-simge-renk" ]]; then
    cp -a "$HOME/.local/bin/glass-simge-renk" "$REPO_DIR/bin/glass-simge-renk"
fi
if [[ -f "$HOME/.local/share/applications/glass-merkez.desktop" ]]; then
    sed "s|$HOME|__HOME__|g" "$HOME/.local/share/applications/glass-merkez.desktop" > "$REPO_DIR/bin/glass-merkez.desktop"
fi
if [[ -f "$HOME/.local/bin/glass-blur" ]]; then
    cp -a "$HOME/.local/bin/glass-blur" "$REPO_DIR/extras/better-blur/glass-blur"
fi
if [[ -d "$HOME/.local/share/plasma/shells/org.kde.plasma.desktop/contents/logout" ]]; then
    rm -rf "$REPO_DIR/themes/logout"
    cp -a "$HOME/.local/share/plasma/shells/org.kde.plasma.desktop/contents/logout" "$REPO_DIR/themes/logout"
fi

echo "==> Yedekleme tamamlandı! Değişiklikleri görmek için: git status"
