#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/glass-theme"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"

INSTALL_DEPS=false
INSTALL_PANEL=false
INSTALL_LOGIN=false
INSTALL_BLUR=false
BLUR_MODE=""
CHECK_ONLY=false
MODE_GIVEN=false
INIT_MODE="koyu"
MAIN_FAILED=false

say() { printf '==> %s\n' "$*"; }
warn() { printf 'UYARI: %s\n' "$*" >&2; }
fail() { printf 'HATA: %s\n' "$*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }

usage() {
    cat <<'EOF'
KDE Plasma 6 Glass Tema Paketi Kurulum Betiği

Kullanım:
  ./kur.sh                     Temalar, plasmoidler, tarayıcı, kilit ekranı ve KWin ayarlarını kurar
  ./kur.sh --kontrol           Salt okunur teşhis: sürüm, oturum, araçlar, profil ve isteğe bağlı yetenekler
  ./kur.sh --deps              Paketleri ve isteğe bağlı varlıkları (AppGrid hariç) kurar
  ./kur.sh --panel             Yüzen cam alt paneli ve masaüstü düzenini uygular (kullanıcı yedeği alınır)
  ./kur.sh --login             Etkin Plasma Login/SDDM giriş ekranını Glass ile eşitler (pkexec)
  ./kur.sh --blur              (İsteğe bağlı) Better Blur DX + QML/Firefox camı + KWin izleyicisi
  ./kur.sh --blur-copr         Aynı Blur adımı; Fedora COPR deposunu YALNIZ bu açık seçimle etkinleştirir
  ./kur.sh --hepsi             --deps + --panel + --login birlikte (--blur dahil değildir)
  ./kur.sh --mod koyu|acik|alacakaranlik
  ./kur.sh --help              Bu metni gösterir

Notlar:
  - --kontrol tek başına kullanılır; kurulum seçenekleriyle birleştirilemez.
  - Grafik Plasma 6 oturumu yoksa, root iseniz veya zorunlu araçlar eksikse kurulum
    hiçbir dosya yazmadan durur. --kontrol bu durumlarda da rapor üretir.
  - Dönüş kodları: 0 temel gereksinimler sağlanıyor, 1 eksik/uyumsuz, 2 kullanım hatası.
  - AppGrid (COPR) ve FancyTasksNG gibi üçüncü taraf depolar otomatik etkinleştirilmez;
    --kontrol çıktısı elle kurulum komutunu gösterir.
  - --blur hiçbir depo etkinleştirmez: mevcut uyumlu paket veya doğrulanmış kaynak
    revizyonu kullanılır. Fedora COPR'ını açıkça istiyorsan --blur-copr kullan.
EOF
}

usage_error() {
    printf 'Kullanım hatası: %s\n\n' "$*" >&2
    usage >&2
    exit 2
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --deps|--tam) INSTALL_DEPS=true; shift ;;
        --panel) INSTALL_PANEL=true; shift ;;
        --login) INSTALL_LOGIN=true; shift ;;
        --blur) INSTALL_BLUR=true; shift ;;
        --blur-copr) INSTALL_BLUR=true; BLUR_MODE="--copr"; shift ;;
        --hepsi|--all) INSTALL_DEPS=true; INSTALL_PANEL=true; INSTALL_LOGIN=true; shift ;;
        --kontrol|--check) CHECK_ONLY=true; shift ;;
        --mod)
            [[ $# -ge 2 && -n "${2:-}" ]] || usage_error "--mod için değer gerekli (koyu|acik|alacakaranlik)."
            INIT_MODE="$2"
            MODE_GIVEN=true
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *) usage_error "Bilinmeyen parametre: $1" ;;
    esac
done

case "$INIT_MODE" in
    koyu|dark|glass-dark|GlassDark|acik|açık|light|glass-light|GlassLight|alacakaranlik|alacakaranlık|twilight|karma|windows|glass-twilight) ;;
    *) usage_error "Geçersiz tema modu: $INIT_MODE" ;;
esac

if $CHECK_ONLY && { $INSTALL_DEPS || $INSTALL_PANEL || $INSTALL_LOGIN || $INSTALL_BLUR || $MODE_GIVEN; }; then
    usage_error "--kontrol tek başına kullanılmalı; --deps/--panel/--login/--blur/--mod ile birleştirilemez."
fi

# ---------------------------------------------------------------------------
# Ortam teşhisi (salt okunur)
# ---------------------------------------------------------------------------

osr() {
    local key="$1" line
    line="$(grep -m1 -E "^${key}=" /etc/os-release 2>/dev/null || true)"
    line="${line#*=}"
    line="${line%\"}"
    line="${line#\"}"
    printf '%s' "$line"
}

detect_distro() {
    DISTRO_ID="$(osr ID)"
    DISTRO_LIKE="$(osr ID_LIKE)"
    DISTRO_NAME="$(osr PRETTY_NAME)"
    [[ -n "$DISTRO_NAME" ]] || DISTRO_NAME="${DISTRO_ID:-bilinmeyen}"
    ARCH="$(uname -m 2>/dev/null || echo bilinmeyen)"
}

detect_pm() {
    PM=""
    if have dnf5; then PM=dnf5
    elif have dnf; then PM=dnf
    elif have pacman; then PM=pacman
    elif have apt-get; then PM=apt-get
    elif have zypper; then PM=zypper
    fi
}

plasmashell_running() {
    ps -u "$(id -u)" -o comm= 2>/dev/null | grep -qx 'plasmashell'
}

detect_session() {
    local dirs
    IS_ROOT=false
    [[ "${EUID:-$(id -u)}" -eq 0 ]] && IS_ROOT=true

    HAS_USER_DBUS=false
    if have busctl && busctl --user list >/dev/null 2>&1; then
        HAS_USER_DBUS=true
    fi

    SESSION_KIND="none"
    if [[ -n "${WAYLAND_DISPLAY:-}" || "${XDG_SESSION_TYPE:-}" == "wayland" ]]; then
        SESSION_KIND="wayland"
    elif [[ -n "${DISPLAY:-}" || "${XDG_SESSION_TYPE:-}" == "x11" ]]; then
        SESSION_KIND="x11"
    fi

    PLASMA_SERVICE=false
    if $HAS_USER_DBUS; then
        if busctl --user list 2>/dev/null | awk '{print $1}' | grep -qx 'org.kde.plasmashell'; then
            PLASMA_SERVICE=true
        fi
    fi

    PLASMA_PROC=false
    plasmashell_running && PLASMA_PROC=true

    GRAPHICAL_PLASMA=false
    if [[ "$SESSION_KIND" != "none" ]] && { $PLASMA_SERVICE || $PLASMA_PROC; }; then
        GRAPHICAL_PLASMA=true
    fi
}

qt_version() (
    local probe_dir
    probe_dir="$(mktemp -d)" || return 1
    trap 'rm -rf -- "$probe_dir"' EXIT
    XDG_CACHE_HOME="$probe_dir/cache" XDG_CONFIG_HOME="$probe_dir/config" \
        QT_QPA_PLATFORM=offscreen "$1" --version
)

detect_plasma() {
    PLASMA_VERSION=""
    PLASMA_MAJOR=""
    local out
    if out="$(qt_version plasmashell 2>/dev/null)"; then
        PLASMA_VERSION="$(printf '%s\n' "$out" | awk '{print $NF}' | head -n1)"
        PLASMA_MAJOR="${PLASMA_VERSION%%.*}"
    fi
}

detect_kwin() {
    KWIN_BIN=""
    if [[ "$SESSION_KIND" == "wayland" ]] && have kwin_wayland; then
        KWIN_BIN="kwin_wayland"
    elif [[ "$SESSION_KIND" == "x11" ]] && have kwin_x11; then
        KWIN_BIN="kwin_x11"
    elif have kwin_wayland; then
        KWIN_BIN="kwin_wayland"
    elif have kwin_x11; then
        KWIN_BIN="kwin_x11"
    fi

    KWIN_VERSION=""
    if [[ -n "$KWIN_BIN" ]]; then
        KWIN_VERSION="$(qt_version "$KWIN_BIN" 2>/dev/null | awk '{print $NF}' | head -n1 || true)"
    fi
    if [[ -z "$KWIN_VERSION" ]] && have rpm; then
        KWIN_VERSION="$(rpm -q --qf '%{VERSION}' kwin 2>/dev/null || true)"
    fi
    [[ -n "$KWIN_VERSION" ]] || KWIN_VERSION="bilinmiyor"

    KWIN_PKG=""
    if have rpm; then
        KWIN_PKG="$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}' kwin 2>/dev/null || true)"
    fi
}

REQUIRED_TOOLS=(plasmashell kwriteconfig6 kreadconfig6 plasma-apply-colorscheme plasma-apply-desktoptheme kbuildsycoca6 python3 fc-cache install sed cp mkdir timeout)
MISSING_TOOLS=()

detect_tools() {
    MISSING_TOOLS=()
    local t
    for t in "${REQUIRED_TOOLS[@]}"; do
        have "$t" || MISSING_TOOLS+=("$t")
    done
}

qt_plugin_root() {
    local p=""
    if have qtpaths6; then
        p="$(qtpaths6 --plugin-dir 2>/dev/null || true)"
    fi
    if [[ -z "$p" ]]; then
        local c
        for c in /usr/lib64/qt6/plugins /usr/lib/qt6/plugins /usr/lib/x86_64-linux-gnu/qt6/plugins; do
            [[ -d "$c" ]] && { p="$c"; break; }
        done
    fi
    printf '%s' "$p"
}

audio_backend() {
    local server=""
    if have pactl; then
        server="$(LC_ALL=C timeout 3s pactl info 2>/dev/null | awk -F': ' '/Server Name/{print $2; exit}' || true)"
    fi
    if [[ -z "$server" ]] && have pw-cli && timeout 3s pw-cli info 0 >/dev/null 2>&1; then
        server="PipeWire"
    fi
    printf '%s' "${server:-yok}"
}

is_pipewire() {
    [[ "$(audio_backend)" == *PipeWire* ]]
}

pkg_profile_names() {
    case "$PM" in
        dnf5|dnf)
            printf '%s' "kvantum breeze-gtk python3-pyqt6 cava gettext qt6-qtwebsockets-devel python3-websockets jetbrains-mono-fonts-all haruna"
            ;;
        apt-get)
            printf '%s' "qt6-style-kvantum breeze-gtk-theme python3-pyqt6 cava gettext qml6-module-qtwebsockets python3-websockets fonts-jetbrains-mono haruna"
            ;;
        pacman)
            printf '%s' "kvantum breeze-gtk python-pyqt6 cava gettext qt6-websockets python-websockets ttf-jetbrains-mono haruna"
            ;;
        zypper)
            printf '%s' "kvantum-manager kvantum-qt6 breeze6-gtk python3-qt6 cava gettext-runtime qt6-websockets-imports python3-websockets jetbrains-mono-fonts haruna"
            ;;
        *)
            printf '%s' ""
            ;;
    esac
}

pkg_repo_hint() {
    case "$PM" in
        dnf5|dnf)
            printf '%s' "AppGrid: sudo dnf5 copr enable -y scujas/plasma-applet-appgrid && sudo dnf5 install plasma-applet-appgrid (COPR açık seçim gerektirir) · Better Blur DX COPR yalnız --blur-copr ile açılır"
            ;;
        pacman)
            printf '%s' "AppGrid: AUR paketi resmî depoda değildir; açıkça seçersen AUR yardımcınla kur. Better Blur DX depo etkinleştirmez."
            ;;
        *)
            printf '%s' "AppGrid bu profilde depo adayı değildir; atlanır. Better Blur DX depo etkinleştirmez."
            ;;
    esac
}

display_manager() {
    local unit
    systemctl is-active --quiet display-manager.service || return 0
    unit="$(systemctl show --property=Id --value display-manager.service)" || return 0
    printf '%s' "${unit%.service}"
}

greeter_state() {
    local dm
    dm="$(display_manager)"
    if [[ -z "$dm" ]]; then
        printf '%s' "etkin değil / tespit edilemedi"
        return
    fi
    printf '%s' "$dm"
}

blur_state() {
    local root so genabled active
    root="$(qt_plugin_root)"
    so="$root/kwin/effects/plugins/better_blur_dx.so"
    genabled="$(kreadconfig6 --file kwinrc --group Plugins --key better_blur_dxEnabled 2>/dev/null || echo false)"
    active=""
    if $HAS_USER_DBUS; then
        active="$(busctl --user get-property org.kde.KWin /Effects org.kde.kwin.Effects loadedEffects 2>/dev/null || true)"
    fi
    if [[ -f "$so" || -f "$HOME/.local/lib/qt6/plugins/kwin/effects/plugins/better_blur_dx.so" ]]; then
        printf '%s' "eklenti var, ayar=$genabled"
    else
        printf '%s' "eklenti yok, ayar=$genabled"
    fi
    if [[ "$active" == *better_blur_dx* ]]; then
        printf '%s' ", canlı yüklü"
    elif [[ -n "$active" ]]; then
        printf '%s' ", canlı yüklü değil"
    fi
}

shell_override_state() {
    local dst="$DATA_HOME/plasma/shells/org.kde.plasma.desktop"
    if [[ ! -e "$dst" ]]; then
        printf '%s' "yok"
    elif [[ -f "$dst/.glass-managed" ]]; then
        printf '%s' "Glass tarafından yönetiliyor"
    else
        printf '%s' "işaretsiz yerel kopya (korunacak)"
    fi
}

print_diagnostics() {
    local t missing=false
    printf '\n==> Glass teşhis (salt okunur)\n'
    printf '  Dağıtım        : %s [ID=%s ID_LIKE=%s]\n' "$DISTRO_NAME" "${DISTRO_ID:-?}" "${DISTRO_LIKE:-}"
    printf '  Mimari         : %s\n' "$ARCH"
    if [[ -n "$PM" ]]; then
        printf '  Paket yönetici : %s (kullanılabilir)\n' "$PM"
    else
        printf '  Paket yönetici : bulunamadı\n'
    fi
    printf '  Kullanıcı      : %s (UID %s)%s\n' "$(id -un 2>/dev/null || echo '?')" "${EUID:-$(id -u)}" "$($IS_ROOT && echo ' · root')"
    if [[ -n "$PLASMA_VERSION" ]]; then
        printf '  Plasma         : %s (plasmashell)\n' "$PLASMA_VERSION"
    else
        printf '  Plasma         : sürüm okunamadı (plasmashell --version başarısız)\n'
    fi
    if [[ -n "$KWIN_PKG" ]]; then
        printf '  KWin           : %s [%s]\n' "$KWIN_VERSION" "$KWIN_PKG"
    else
        printf '  KWin           : %s\n' "$KWIN_VERSION"
    fi
    printf '  Oturum         : %s · kullanıcı D-Bus %s · Plasma servisi %s · grafik Plasma %s\n' \
        "$SESSION_KIND" \
        "$($HAS_USER_DBUS && echo var || echo yok)" \
        "$($PLASMA_SERVICE && echo var || echo yok)" \
        "$($GRAPHICAL_PLASMA && echo evet || echo hayır)"
    printf '  Giriş yönetici : %s\n' "$(greeter_state)"
    printf '  Kullanıcı sd   : %s\n' "$(systemctl --user show-environment >/dev/null 2>&1 && echo var || echo yok)"
    printf '  Shell override : %s\n' "$(shell_override_state)"
    printf '  Blur           : %s\n' "$(blur_state)"
    printf '  Ses sunucusu   : %s\n' "$(audio_backend)"

    printf '  Zorunlu araçlar: '
    missing=false
    for t in "${REQUIRED_TOOLS[@]}"; do
        if have "$t"; then printf '%s✓ ' "$t"; else printf '%s✗ ' "$t"; missing=true; fi
    done
    printf '\n'
    if $missing; then
        printf '    Eksik: %s\n' "${MISSING_TOOLS[*]}"
    fi

    printf '  Paket profili  : %s\n' "$(pkg_profile_names || true)"
    printf '  Depo notu      : %s\n' "$(pkg_repo_hint)"

    printf '  İsteğe bağlı yetenekler:\n'
    if [[ -d "$DATA_HOME/Kvantum/Glass" || -d /usr/share/Kvantum/Glass ]] || have kvantummanager; then
        printf '    - Qt6 Kvantum      : var\n'
    else
        printf '    - Qt6 Kvantum      : eksik (Glass pencere stili yerine Breeze kullanılır)\n'
    fi
    if python3 -c 'import PyQt6' >/dev/null 2>&1; then
        printf '    - PyQt6            : var\n'
    else
        printf '    - PyQt6            : eksik (Glass Tema Merkezi çalışmaz)\n'
    fi
    if have cava; then
        printf '    - CAVA             : var\n'
    else
        printf '    - CAVA             : eksik (ses görselleştirici çalışmaz)\n'
    fi
    local qml_dir=""
    if have qtpaths6; then
        qml_dir="$(qtpaths6 --query QT_INSTALL_QML 2>/dev/null || true)"
    fi
    if [[ -n "$qml_dir" && -d "$qml_dir/QtWebSockets" ]]; then
        printf '    - QML WebSockets   : var\n'
    else
        printf '    - QML WebSockets   : eksik (Kurve WebSocket kanalı kullanılamaz)\n'
    fi
    if python3 -c 'import websockets' >/dev/null 2>&1; then
        printf '    - Python websockets: var\n'
    else
        printf '    - Python websockets: eksik (Kurve yedek kanalı kullanılamaz)\n'
    fi
    local icon_theme cursor_theme
    icon_theme="$(kreadconfig6 --file kdeglobals --group Icons --key Theme 2>/dev/null || true)"
    cursor_theme="$(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme 2>/dev/null || true)"
    if [[ -n "$icon_theme" ]] && { [[ -d "$DATA_HOME/icons/$icon_theme" ]] || [[ -d "/usr/share/icons/$icon_theme" ]]; }; then
        printf '    - Simge teması     : %s (kurulu)\n' "$icon_theme"
    else
        printf '    - Simge teması     : %s (bulunamadı)\n' "${icon_theme:-ayarlı değil}"
    fi
    if [[ -n "$cursor_theme" ]] && { [[ -d "$DATA_HOME/icons/$cursor_theme" ]] || [[ -d "/usr/share/icons/$cursor_theme" ]]; }; then
        printf '    - İmleç teması     : %s (kurulu)\n' "$cursor_theme"
    else
        printf '    - İmleç teması     : %s (bulunamadı)\n' "${cursor_theme:-ayarlı değil}"
    fi
    printf '\n'
}

base_health_problems() {
    local problems=()
    $IS_ROOT && problems+=("root olarak çalıştırılıyor; kurulum normal kullanıcıyla yapılmalı")
    if [[ -z "$PLASMA_VERSION" ]]; then
        problems+=("Plasma sürümü okunamadı")
    elif [[ "$PLASMA_MAJOR" != "6" ]]; then
        problems+=("Plasma 6 gerekli (bulunan: $PLASMA_VERSION)")
    fi
    if ! $GRAPHICAL_PLASMA; then
        problems+=("grafik Plasma oturumu bulunamadı (SSH/TTY veya Plasma çalışmıyor)")
    fi
    if [[ ${#MISSING_TOOLS[@]} -gt 0 ]]; then
        problems+=("eksik zorunlu araçlar: ${MISSING_TOOLS[*]}")
    fi
    if [[ ${#problems[@]} -gt 0 ]]; then
        printf '%s\n' "${problems[@]}"
    fi
}

detect_distro
detect_pm
detect_session
detect_plasma
detect_kwin
detect_tools

if $CHECK_ONLY; then
    print_diagnostics
    mapfile -t BASE_PROBLEMS < <(base_health_problems)
    if [[ ${#BASE_PROBLEMS[@]} -gt 0 ]]; then
        printf 'Temel gereksinimler sağlanmıyor:\n' >&2
        printf '  - %s\n' "${BASE_PROBLEMS[@]}" >&2
        exit 1
    fi
    printf 'Temel gereksinimler sağlanıyor.\n'
    exit 0
fi

# ---------------------------------------------------------------------------
# Kurulum öncesi doğrulama: hiçbir dosya yazılmadan
# ---------------------------------------------------------------------------

mapfile -t BASE_PROBLEMS < <(base_health_problems)
if [[ ${#BASE_PROBLEMS[@]} -gt 0 ]]; then
    print_diagnostics
    fail "Kurulum başlatılmadı; hiçbir dosya yazılmadı."
    printf '  - %s\n' "${BASE_PROBLEMS[@]}" >&2
    exit 1
fi

for asset in themes/color-schemes themes/plasma themes/kvantum themes/aurorae \
    themes/look-and-feel themes/konsole themes/logout fonts plasmoids wallpaper \
    bin/tema-degistir bin/glass-login-uygula bin/glass-merkez bin/glass-tema-esitle bin/glass-secim-renk configs/panel-duzeni-kur.js VERSION; do
    if [[ ! -e "$REPO_DIR/$asset" ]]; then
        fail "Depo varlığı eksik: $asset"
        exit 1
    fi
done

mkdir -p "$STATE_DIR/backups"

SUMMARY=()
record() { SUMMARY+=("$1: $2"); }

# ---------------------------------------------------------------------------
# Paketler ve isteğe bağlı varlıklar (dosya yazımından önce)
# ---------------------------------------------------------------------------

run_priv() {
    local printable="$*"
    if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
        "$@"
    elif $GRAPHICAL_PLASMA && have pkexec; then
        pkexec "$@"
    elif have sudo; then
        sudo "$@"
    elif have pkexec; then
        pkexec "$@"
    else
        fail "Yetki yükseltme aracı yok (pkexec/sudo). Elle çalıştır: $printable"
        return 127
    fi
}

pkg_installed() {
    local pkg="$1"
    case "$PM" in
        dnf5|dnf|zypper) have rpm && rpm -q "$pkg" >/dev/null 2>&1 ;;
        pacman) have pacman && pacman -Q "$pkg" >/dev/null 2>&1 ;;
        apt-get) have dpkg && dpkg -s "$pkg" >/dev/null 2>&1 ;;
        *) return 1 ;;
    esac
}

pkg_install_one() {
    local pkg="$1"
    case "$PM" in
        dnf5|dnf) run_priv "$PM" install -y "$pkg" ;;
        pacman) run_priv pacman -S --needed --noconfirm "$pkg" ;;
        apt-get) run_priv apt-get install -y "$pkg" ;;
        zypper) run_priv zypper --non-interactive install --no-recommends "$pkg" ;;
        *) return 1 ;;
    esac
}

install_packages() {
    if [[ -z "$PM" ]]; then
        warn "Paket yöneticisi bulunamadı; --deps atlandı."
        record "paketler" "atlandı (paket yöneticisi yok)"
        return 0
    fi

    local pkgs=()
    read -r -a pkgs <<< "$(pkg_profile_names)"
    if [[ ${#pkgs[@]} -eq 0 ]]; then
        warn "Bu dağıtım için doğrulanmış paket profili yok; --deps atlandı."
        record "paketler" "atlandı (profil yok)"
        return 0
    fi

    say "Sistem paketleri tek tek deneniyor ($PM): ${pkgs[*]}"
    if [[ "$PM" == "apt-get" ]]; then
        run_priv apt-get update || warn "apt-get update başarısız; mevcut indeksle devam ediliyor."
    fi

    local ok=0 failed=() pkg
    for pkg in "${pkgs[@]}"; do
        if pkg_installed "$pkg"; then
            ok=$((ok + 1))
            continue
        fi
        if pkg_install_one "$pkg" >>"$STATE_DIR/backups/deps.log" 2>&1; then
            ok=$((ok + 1))
        else
            failed+=("$pkg")
        fi
    done

    if [[ ${#failed[@]} -gt 0 ]]; then
        warn "Kurulamayan isteğe bağlı paketler: ${failed[*]}"
        record "paketler" "$ok kuruldu/mevcut, ${#failed[@]} başarısız"
    else
        record "paketler" "$ok paket kuruldu/mevcut"
    fi
    info_repo_choice
}

info_repo_choice() {
    if [[ "$PM" == "dnf5" || "$PM" == "dnf" ]]; then
        say "AppGrid üçüncü taraf COPR deposundadır; otomatik etkinleştirilmedi."
        printf '    İstersen: %s\n' "$(pkg_repo_hint)"
    fi
}

resolve_remote_sha() {
    local url="$1" ref="${2:-HEAD}"
    git ls-remote "$url" "$ref" 2>/dev/null | awk 'NR==1 {print $1}'
}

clone_at_sha() {
    local url="$1" sha="$2" dir="$3"
    [[ -n "$sha" ]] || return 1
    git clone --quiet --no-checkout "$url" "$dir" || return 1
    git -C "$dir" checkout --quiet --detach "$sha"
}

install_optional_assets() {
    local tmp
    tmp="$(mktemp -d "${TMPDIR:-/tmp}/glass-deps.XXXXXX")" || { warn "Geçici dizin oluşturulamadı; isteğe bağlı varlıklar atlandı."; return 0; }
    trap 'rm -rf "$tmp"' RETURN

    # Fluent Orange simgeler: uzak kodu sabit commit'e bağla
    if [[ ! -d "$DATA_HOME/icons/Fluent-orange-dark" ]]; then
        if have git; then
            local sha
            sha="$(resolve_remote_sha https://github.com/vinceliuice/Fluent-icon-theme.git HEAD || true)"
            if [[ -n "$sha" ]] && clone_at_sha https://github.com/vinceliuice/Fluent-icon-theme.git "$sha" "$tmp/fluent"; then
                if [[ -x "$tmp/fluent/install.sh" ]]; then
                    if "$tmp/fluent/install.sh" -d "$DATA_HOME/icons" orange >>"$STATE_DIR/backups/deps.log" 2>&1; then
                        record "Fluent simgeler" "kuruldu ($sha)"
                    else
                        warn "Fluent simge kurulumu başarısız; atlandı."
                    fi
                fi
            else
                warn "Fluent simge kaynağı doğrulanamadı; atlandı."
            fi
        else
            warn "git yok; Fluent simgeler atlandı."
        fi
    else
        record "Fluent simgeler" "zaten kurulu"
    fi

    # Bibata imleçler: sabit sürüm, mktemp ve temizlik
    local c
    for c in Bibata-Modern-Classic Bibata-Modern-Ice; do
        if [[ -d "$DATA_HOME/icons/$c" ]]; then
            continue
        fi
        if have curl && have tar; then
            if curl -fL --retry 2 --connect-timeout 15 \
                "https://github.com/ful1e5/Bibata_Cursor/releases/download/v2.0.7/${c}.tar.xz" \
                -o "$tmp/${c}.tar.xz" >>"$STATE_DIR/backups/deps.log" 2>&1 &&
                tar -xf "$tmp/${c}.tar.xz" -C "$DATA_HOME/icons/" >>"$STATE_DIR/backups/deps.log" 2>&1 &&
                [[ -d "$DATA_HOME/icons/$c" ]]; then
                :
            else
                warn "Bibata imleç indirilemedi: $c"
            fi
        else
            warn "curl/tar yok; Bibata imleçler atlandı."
        fi
    done

    # FancyTasksNG (TR): sabit commit
    if [[ ! -d "$DATA_HOME/plasma/plasmoids/io.github.daydve.fancytasksng" ]]; then
        if have git; then
            local fsha
            fsha="$(resolve_remote_sha https://github.com/akdrhmz/FancyTasksNG.git refs/heads/tr || true)"
            if [[ -n "$fsha" ]] && clone_at_sha https://github.com/akdrhmz/FancyTasksNG.git "$fsha" "$tmp/fancy"; then
                if [[ -x "$tmp/fancy/tr-guncelle.sh" ]]; then
                    if "$tmp/fancy/tr-guncelle.sh" >>"$STATE_DIR/backups/deps.log" 2>&1; then
                        record "FancyTasksNG" "kuruldu ($fsha)"
                    else
                        warn "FancyTasksNG kurulumu başarısız; atlandı."
                    fi
                fi
            else
                warn "FancyTasksNG kaynağı doğrulanamadı; atlandı."
            fi
        else
            warn "git yok; FancyTasksNG atlandı."
        fi
    else
        record "FancyTasksNG" "zaten kurulu"
    fi

    # Flatpak: yalnız mevcut KDE runtime dalları; sahte dal ve global override yok
    if have flatpak; then
        local branches br installed=0
        branches="$(flatpak list --runtime --columns=application,branch 2>/dev/null | awk '$1 == "org.kde.Platform" {print $2}' | sort -u || true)"
        if [[ -n "$branches" ]]; then
            while IFS= read -r br; do
                [[ -n "$br" ]] || continue
                if flatpak install -y --noninteractive flathub "org.kde.KStyle.Kvantum//${br}" >>"$STATE_DIR/backups/deps.log" 2>&1; then
                    installed=$((installed + 1))
                else
                    warn "Flatpak Kvantum runtime kurulamadı: $br"
                fi
            done <<< "$branches"
            record "Flatpak Kvantum" "$installed runtime"
        else
            warn "Flatpak org.kde.Platform runtime bulunamadı; Flatpak tema uzantısı atlandı."
            record "Flatpak Kvantum" "atlandı"
        fi
        flatpak install -y --noninteractive flathub org.gtk.Gtk3theme.Breeze >>"$STATE_DIR/backups/deps.log" 2>&1 || \
            warn "Flatpak Breeze GTK teması kurulamadı; atlandı."
    fi
}

if $INSTALL_DEPS; then
    install_packages
    install_optional_assets
else
    record "paketler" "istenmedi"
fi

# ---------------------------------------------------------------------------
# 1) Tema, font, Konsole ve duvar kağıdı dosyaları
# ---------------------------------------------------------------------------

say "1/8 Tema, font, Konsole ve duvar kağıdı dosyaları kuruluyor..."
mkdir -p \
    "$DATA_HOME/color-schemes" \
    "$DATA_HOME/plasma/desktoptheme" \
    "$DATA_HOME/plasma/look-and-feel" \
    "$DATA_HOME/plasma/plasmoids" \
    "$DATA_HOME/Kvantum" \
    "$CONFIG_HOME/Kvantum" \
    "$CONFIG_HOME/gtk-3.0" \
    "$CONFIG_HOME/gtk-4.0" \
    "$DATA_HOME/aurorae/themes" \
    "$DATA_HOME/konsole" \
    "$DATA_HOME/fonts" \
    "$DATA_HOME/applications" \
    "$HOME/.local/bin" \
    "$HOME/Pictures/Wallpapers"

cp -a "$REPO_DIR/themes/color-schemes/." "$DATA_HOME/color-schemes/"
cp -a "$REPO_DIR/themes/plasma/." "$DATA_HOME/plasma/desktoptheme/"
cp -a "$REPO_DIR/themes/kvantum/." "$DATA_HOME/Kvantum/"
cp -a "$REPO_DIR/themes/kvantum/." "$CONFIG_HOME/Kvantum/"
if [[ -d "$REPO_DIR/themes/gtk/gtk-3.0" ]]; then
    cp -a "$REPO_DIR/themes/gtk/gtk-3.0/." "$CONFIG_HOME/gtk-3.0/"
fi
if [[ -d "$REPO_DIR/themes/gtk/gtk-4.0" ]]; then
    cp -a "$REPO_DIR/themes/gtk/gtk-4.0/." "$CONFIG_HOME/gtk-4.0/"
fi
cp -a "$REPO_DIR/themes/aurorae/." "$DATA_HOME/aurorae/themes/"
cp -a "$REPO_DIR/themes/look-and-feel/." "$DATA_HOME/plasma/look-and-feel/"
cp -a "$REPO_DIR/themes/konsole/." "$DATA_HOME/konsole/"
cp -a "$REPO_DIR/fonts/." "$DATA_HOME/fonts/"
if [[ -f "$REPO_DIR/wallpaper/hummingbird-lily-clean.jpg" ]]; then
    cp -a "$REPO_DIR/wallpaper/hummingbird-lily-clean.jpg" "$HOME/Pictures/Wallpapers/hummingbird-lily-clean.jpg"
else
    warn "Duvar kağıdı kaynağı bulunamadı; mevcut duvar kağıdı korunuyor."
fi

# Logout shell kopyası: güvenli, sürüm kontrollü yenileme
install -d -m 755 "$DATA_HOME/glass-theme/logout"
cp -a "$REPO_DIR/themes/logout/." "$DATA_HOME/glass-theme/logout/"
SHELL_REFRESH="$REPO_DIR/bin/glass-shell-guncelle"
if [[ -x "$SHELL_REFRESH" ]]; then
    if "$SHELL_REFRESH" --sessiz; then
        record "logout shell" "yenilendi/korundu"
    else
        case $? in
            3) record "logout shell" "atlandı" ;;
            *) record "logout shell" "BAŞARISIZ" ;;
        esac
    fi
else
    warn "glass-shell-guncelle bulunamadı; logout shell yenilenmedi."
    record "logout shell" "atlandı (araç yok)"
fi

for d in "$DATA_HOME/plasma/look-and-feel"/org.kadir.glass*.desktop/contents/defaults; do
    [[ -f "$d" ]] || continue
    sed -i "s|^Image=file://.*hummingbird-lily-clean.jpg|Image=file://$HOME/Pictures/Wallpapers/hummingbird-lily-clean.jpg|" "$d"
done
for s in "$DATA_HOME/plasma/look-and-feel"/org.kadir.glass*.desktop/contents/splash/Splash.qml; do
    [[ -f "$s" ]] || continue
    sed -i "s|source: \"file://[^\"]*\"|source: \"file://$HOME/Pictures/Wallpapers/hummingbird-lily-clean.jpg\"|" "$s"
done

# ---------------------------------------------------------------------------
# 2) Plasmoidler
# ---------------------------------------------------------------------------

say "2/8 Plasmoidler kuruluyor (Kurve+MPRIS+Sözler, BetterModernClock, Andromeda, Menu11...)..."
cp -a "$REPO_DIR/plasmoids/." "$DATA_HOME/plasma/plasmoids/"
chmod 700 "$DATA_HOME/plasma/plasmoids/luisbocanegra.audio.visualizer/contents/ui/tools/commandMonitor" 2>/dev/null || true

# ---------------------------------------------------------------------------
# 3) Yardımcı betikler, systemd birimleri ve entegrasyonlar
# ---------------------------------------------------------------------------

say "3/8 tema-degistir, glass-login-uygula, güncelleme denetleyici ve Glass Tema Merkezi kuruluyor..."
install -m 755 "$REPO_DIR/bin/tema-degistir" "$HOME/.local/bin/tema-degistir"
install -m 755 "$REPO_DIR/bin/glass-login-uygula" "$HOME/.local/bin/glass-login-uygula"
install -m 755 "$REPO_DIR/bin/glass-merkez" "$HOME/.local/bin/glass-merkez"
for tool in glass-guncelleme-kontrol glass-restart-check glass-zamanli-tema glass-duvarkagidi-esitle glass-simge-renk glass-shell-guncelle glass-bagimlilik glass-tema-esitle glass-secim-renk; do
    if [[ -f "$REPO_DIR/bin/$tool" ]]; then
        install -m 755 "$REPO_DIR/bin/$tool" "$HOME/.local/bin/$tool"
    fi
done
if [[ -f "$REPO_DIR/extras/better-blur/glass-blur" ]]; then
    install -m 755 "$REPO_DIR/extras/better-blur/glass-blur" "$HOME/.local/bin/glass-blur"
    install -d -m 755 "$DATA_HOME/glass-blur/systemd"
    cp -a "$REPO_DIR/extras/better-blur/systemd/." "$DATA_HOME/glass-blur/systemd/"
fi
sed -e "s|__HOME__|$HOME|g" -e "s|/home/kadir|$HOME|g" "$REPO_DIR/bin/tema-degistir.desktop" > "$DATA_HOME/applications/tema-degistir.desktop"
sed -e "s|__HOME__|$HOME|g" -e "s|/home/kadir|$HOME|g" "$REPO_DIR/bin/glass-merkez.desktop" > "$DATA_HOME/applications/glass-merkez.desktop"

if [[ -d "$REPO_DIR/icons" ]]; then
    install -d -m 755 "$HOME/.local/share/icons/hicolor/scalable/apps"
    if [[ ! -f "$HOME/.local/share/icons/hicolor/index.theme" && -f /usr/share/icons/hicolor/index.theme ]]; then
        install -m 644 /usr/share/icons/hicolor/index.theme "$HOME/.local/share/icons/hicolor/index.theme"
    fi
    for icon in glass-merkez tema-degistir; do
        install -m 644 "$REPO_DIR/icons/${icon}.svg" "$HOME/.local/share/icons/hicolor/scalable/apps/${icon}.svg"
        for s in 512 256 128 64 32; do
            install -d -m 755 "$HOME/.local/share/icons/hicolor/${s}x${s}/apps"
            install -m 644 "$REPO_DIR/icons/png/${icon}-${s}.png" "$HOME/.local/share/icons/hicolor/${s}x${s}/apps/${icon}.png"
        done
    done
    command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true
fi

echo "$REPO_DIR" > "$STATE_DIR/repo-path"
if [[ -d "$REPO_DIR/.git" ]]; then
    git -C "$REPO_DIR" rev-parse HEAD > "$STATE_DIR/sha" 2>/dev/null || true
fi
if [[ -f "$REPO_DIR/VERSION" ]]; then
    install -m 644 "$REPO_DIR/VERSION" "$STATE_DIR/version"
fi

USER_SYSTEMD=false
if systemctl --user show-environment >/dev/null 2>&1; then
    USER_SYSTEMD=true
fi

if [[ -d "$REPO_DIR/extras/systemd" ]]; then
    mkdir -p "$CONFIG_HOME/systemd/user"
    for unit in glass-update-check.service glass-update-check.timer \
        glass-restart-check.service glass-restart-check.timer \
        glass-daynight.service glass-daynight.timer \
        glass-wallpaper-watch.path glass-wallpaper-watch.service \
        glass-shell-refresh.service; do
        [[ -f "$REPO_DIR/extras/systemd/$unit" ]] && cp -a "$REPO_DIR/extras/systemd/$unit" "$CONFIG_HOME/systemd/user/"
    done
    if $USER_SYSTEMD; then
        systemctl --user daemon-reload >/dev/null 2>&1 || true
        systemctl --user enable --now glass-update-check.timer >/dev/null 2>&1 || true
        systemctl --user enable --now glass-restart-check.timer >/dev/null 2>&1 || true
        if systemctl --user enable glass-shell-refresh.service >/dev/null 2>&1; then
            rm -f -- "$CONFIG_HOME/autostart/glass-shell-refresh.desktop"
            record "kullanıcı systemd" "birimler kuruldu"
        else
            USER_SYSTEMD_SHELL_FALLBACK=true
        fi
    fi
    if ! $USER_SYSTEMD || ${USER_SYSTEMD_SHELL_FALLBACK:-false}; then
        # Kullanıcı systemd yoksa hafif oturum mekanizması: autostart
        mkdir -p "$CONFIG_HOME/autostart"
        python3 - "$CONFIG_HOME/autostart/glass-shell-refresh.desktop" "$HOME/.local/bin/glass-shell-guncelle" <<'PY_DESKTOP'
import sys
from pathlib import Path

path, command = sys.argv[1:]
command = "".join("\\" + char if char in '\\"$`' else char for char in command)
command = command.replace("%", "%%").replace("\\", "\\\\")
Path(path).write_text(f"""[Desktop Entry]
Type=Application
Name=Glass Shell Refresh
Comment=Glass logout shell kopyasını kaynak sürümüyle eşitler
Exec="{command}" --sessiz
Terminal=false
NoDisplay=true
X-KDE-autostart-after=panel
""")
PY_DESKTOP
        record "logout otomatik yenileme" "autostart"
    fi
fi

probe_cava_input() {
    local method="$1" config frame
    config="$(mktemp)" || return 1
    if ! cat > "$config" <<EOF
[general]
bars = 2
framerate = 10
[input]
method = $method
source = auto
[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
EOF
    then
        rm -f -- "$config"
        return 1
    fi
    frame="$(timeout -k 1s 3s cava -p "$config" 2>/dev/null | head -n1 || true)"
    rm -f -- "$config"
    [[ "$frame" =~ ^[0-9]+\;[0-9]+\;?$ ]]
}

if have cava && is_pipewire && { probe_cava_input pipewire || probe_cava_input pulse; }; then
    if [[ -d "$REPO_DIR/extras/pipewire" ]]; then
        mkdir -p "$CONFIG_HOME/pipewire/client.conf.d" "$CONFIG_HOME/pipewire/pipewire-pulse.conf.d"
        cp -a "$REPO_DIR/extras/pipewire/client-51-cava-virtual.conf" "$CONFIG_HOME/pipewire/client.conf.d/51-cava-virtual.conf"
        cp -a "$REPO_DIR/extras/pipewire/pulse-51-cava-virtual.conf" "$CONFIG_HOME/pipewire/pipewire-pulse.conf.d/51-cava-virtual.conf"
        if $USER_SYSTEMD; then
            systemctl --user try-restart pipewire-pulse.service >/dev/null 2>&1 || warn "pipewire-pulse yeniden başlatılamadı; kural sonraki oturumda etkin."
        fi
        record "PipeWire kuralı" "kuruldu"
    fi
else
    record "PipeWire kuralı" "atlandı ($(audio_backend); CAVA girdisi veya PipeWire doğrulanamadı)"
fi

if [[ -d "$REPO_DIR/extras/login-sync" ]]; then
    mkdir -p "$DATA_HOME/glass-theme/login-sync"
    cp -a "$REPO_DIR/extras/login-sync/." "$DATA_HOME/glass-theme/login-sync/"
fi

# ---------------------------------------------------------------------------
# 4) Firefox & Edge
# ---------------------------------------------------------------------------

say "4/8 Firefox & Edge tema uyumu kuruluyor..."
mkdir -p "$DATA_HOME/glass-blur"
cp -a "$REPO_DIR/browsers/firefox/userChrome.css" "$DATA_HOME/glass-blur/firefox-opaque-userChrome.css"
if [[ -f "$REPO_DIR/extras/better-blur/firefox-glass-userChrome.css" ]]; then
    cp -a "$REPO_DIR/extras/better-blur/firefox-glass-userChrome.css" "$DATA_HOME/glass-blur/firefox-glass-userChrome.css"
fi

FF_CSS_SRC="$REPO_DIR/browsers/firefox/userChrome.css"
if [[ "$(kreadconfig6 --file kwinrc --group Plugins --key better_blur_dxEnabled 2>/dev/null || echo false)" == "true" ]]; then
    BRW_ACT="$(kreadconfig6 --file kwinrulesrc --group glass-blur-browsers --key opacityactive 2>/dev/null || echo 100)"
    BRW_INACT="$(kreadconfig6 --file kwinrulesrc --group glass-blur-browsers --key opacityinactive 2>/dev/null || echo 100)"
    if [[ -n "$BRW_ACT" && -n "$BRW_INACT" ]] && (( BRW_ACT < 100 || BRW_INACT < 100 )) && [[ -f "$REPO_DIR/extras/better-blur/firefox-glass-userChrome.css" ]]; then
        FF_CSS_SRC="$REPO_DIR/extras/better-blur/firefox-glass-userChrome.css"
    fi
fi

FF_FOUND=0
declare -A SEEN_FF_PROFS=()
for ff_base in "$HOME/.mozilla/firefox" "$CONFIG_HOME/mozilla/firefox" "$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox"; do
    [[ -d "$ff_base" ]] || continue
    for prof in "$ff_base"/*.default-release "$ff_base"/*.default "$ff_base"/*.default-beta "$ff_base"/*.dev-edition-default; do
        [[ -d "$prof" ]] || continue
        real_prof="$(realpath "$prof" 2>/dev/null || echo "$prof")"
        [[ -n "${SEEN_FF_PROFS[$real_prof]:-}" ]] && continue
        SEEN_FF_PROFS["$real_prof"]=1
        mkdir -p "$real_prof/chrome"
        cp -a "$FF_CSS_SRC" "$real_prof/chrome/userChrome.css"
        cp -a "$REPO_DIR/browsers/firefox/user.js" "$real_prof/user.js"
        FF_FOUND=$((FF_FOUND + 1))
    done
done
if [[ $FF_FOUND -eq 0 ]]; then
    record "Firefox" "profil bulunamadı (atlandı)"
else
    record "Firefox" "$FF_FOUND profil"
fi

if [[ -f "$STATE_DIR/accent.json" && -x "$HOME/.local/bin/glass-simge-renk" ]]; then
    python3 - "$STATE_DIR/accent.json" "$CONFIG_HOME" <<'PY' 2>/dev/null || true
import json, re, sys
from pathlib import Path
d = json.load(open(sys.argv[1], encoding="utf-8"))
config_home = Path(sys.argv[2])
dk, lt = d.get("dark", ""), d.get("light", "")
if dk.startswith("#") and lt.startswith("#"):
    home = Path.home()
    seen = set()
    for base in (home / ".mozilla/firefox", config_home / "mozilla/firefox", home / ".var/app/org.mozilla.firefox/.mozilla/firefox"):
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
if have microsoft-edge-beta; then
    EDGE_DEST="$DATA_HOME/applications/microsoft-edge-beta.desktop"
    if [[ -f "$STATE_DIR/chromium-xwayland" ]]; then
        # XWayland cam modu etkinse mevcut başlatıcıyı Wayland'e geri ezme; temiz X11 bayraklarını koru.
        [[ -f "$EDGE_DEST" ]] || cp -a "$REPO_DIR/browsers/edge/microsoft-edge-beta.desktop" "$EDGE_DEST"
        python3 - "$EDGE_DEST" <<'PY' 2>/dev/null || true
import re, sys
from pathlib import Path
p = Path(sys.argv[1])
txt = p.read_text(encoding="utf-8", errors="ignore")
out = []
for ln in txt.splitlines():
    if ln.startswith("Exec="):
        ln = re.sub(r"\s+--gtk-version=\d+", "", ln)
        ln = re.sub(r",?WaylandWindowDecorations,?", lambda m: "," if (m.group(0).startswith(",") and m.group(0).endswith(",")) else "", ln)
        ln = re.sub(r"\s+--enable-features=UseOzonePlatform(?=\s|$)", "", ln)
        ln = re.sub(r"\s+--enable-features=(?=\s|$)", "", ln)
        if "--ozone-platform=" in ln:
            ln = re.sub(r"--ozone-platform=\S+", "--ozone-platform=x11", ln)
        elif "--ozone-platform-hint=" in ln:
            ln = re.sub(r"--ozone-platform-hint=\S+", "--ozone-platform=x11", ln)
        else:
            parts = ln[5:].strip().split(None, 1)
            if parts:
                ln = f"Exec={parts[0]} --ozone-platform=x11" + (f" {parts[1]}" if len(parts) > 1 else "")
    out.append(ln)
p.write_text("\n".join(out) + "\n", encoding="utf-8")
PY
        record "Edge" "XWayland başlatıcı korundu/temizlendi"
    else
        cp -a "$REPO_DIR/browsers/edge/microsoft-edge-beta.desktop" "$EDGE_DEST"
        record "Edge" "başlatıcı kuruldu"
    fi
else
    record "Edge" "kurulu değil (atlandı)"
fi

# ---------------------------------------------------------------------------
# 5) KWin, KRunner ve kilit ekranı ayarları
# ---------------------------------------------------------------------------

say "5/8 KWin (Blur, Alt+Tab, Şarkı Sözleri Üstte Tut), KRunner ve Kilit Ekranı ayarlanıyor..."
CUR_BLUR_STR="$(kreadconfig6 --file kwinrc --group Effect-blur --key BlurStrength 2>/dev/null || true)"
CUR_NOISE_STR="$(kreadconfig6 --file kwinrc --group Effect-blur --key NoiseStrength 2>/dev/null || true)"
kwriteconfig6 --file kwinrc --group Effect-blur --key BlurStrength "${CUR_BLUR_STR:-15}"
kwriteconfig6 --file kwinrc --group Effect-blur --key NoiseStrength "${CUR_NOISE_STR:-3}"
kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper false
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

python3 - "$CONFIG_HOME/kwinrulesrc" <<'PY'
import os, sys, configparser
p = sys.argv[1]
os.makedirs(os.path.dirname(p), exist_ok=True)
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

# ---------------------------------------------------------------------------
# 6) Ana tema uygulanır (giriş/panel/blur'dan önce)
# ---------------------------------------------------------------------------

say "6/8 Önbellekler yenileniyor ve tema uygulanıyor ($INIT_MODE)..."
fc-cache -f "$DATA_HOME/fonts" >/dev/null 2>&1 || warn "fc-cache başarısız; fontlar sonraki oturumda etkinleşebilir."
if "$HOME/.local/bin/tema-degistir" "$INIT_MODE"; then
    record "ana tema" "uygulandı ($INIT_MODE)"
else
    MAIN_FAILED=true
    fail "Ana tema uygulanamadı; isteğe bağlı adımlar yine de denenecek."
    record "ana tema" "BAŞARISIZ"
fi
kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
# Kurulu cihazda Better Blur DX zaten etkinse yükseltme sonrası KWin kurallarını (popup koruması dahil) otomatik tazele
if [[ "$(kreadconfig6 --file kwinrc --group Plugins --key better_blur_dxEnabled 2>/dev/null || echo false)" == "true" ]] && [[ -x "$HOME/.local/bin/glass-blur" ]]; then
    "$HOME/.local/bin/glass-blur" kurallar-yenile >/dev/null 2>&1 || true
fi
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true

# ---------------------------------------------------------------------------
# 7) Panel (isteğe bağlı)
# ---------------------------------------------------------------------------

qdbus_bin() {
    if have qdbus6; then command -v qdbus6
    elif have qdbus-qt6; then command -v qdbus-qt6
    elif have qdbus; then command -v qdbus
    fi
}

panel_layout_ok() {
    local file="$1" token="$2" expect_single="${3:-1}"
    python3 - "$file" "$token" "$expect_single" <<'PY'
import re
import sys

path, token, expect_single = sys.argv[1:4]
try:
    text = open(path, encoding="utf-8", errors="ignore").read()
except OSError:
    sys.exit(1)

containment_plugin = {}
widgets = {}
has_token = set()
cur = None
applet = None
for raw in text.splitlines():
    line = raw.strip()
    if line.startswith("["):
        m = re.match(r"^\[Containments\]\[(\d+)\](?:\[Applets\]\[(\d+)\])?", line)
        if m:
            cur = m.group(1)
            if re.fullmatch(r"\[Containments\]\[\d+\]", line):
                applet = None
            elif re.fullmatch(r"\[Containments\]\[\d+\]\[Applets\]\[\d+\]", line):
                applet = m.group(2)
            elif re.match(r"^\[Containments\]\[\d+\]\[Applets\]\[\d+\]", line):
                pass
            else:
                applet = None
        elif line.startswith("[Containments]"):
            applet = None
        continue
    if cur is None or "=" not in line or line.startswith("#"):
        continue
    key, value = line.split("=", 1)
    key, value = key.strip(), value.strip()
    if applet is not None:
        if key == "plugin":
            widgets.setdefault(cur, set()).add(value)
        elif key == "glassPanelRun" and value == token:
            has_token.add(cur)
    elif key == "plugin":
        containment_plugin[cur] = value

panels = {cid for cid, plug in containment_plugin.items() if plug == "org.kde.panel"}
# Jeton yalnız bu kurulumun oluşturduğu panelde bulunur; eski panelin
# systemtray kaydı kanıt sayılmaz.
token_panels = panels & has_token
if len(token_panels) != 1:
    sys.exit(1)
if expect_single == "1" and len(panels) != 1:
    sys.exit(1)
pid = next(iter(token_panels))
ws = widgets.get(pid, set())
needed = {
    "org.kde.plasma.systemtray",
    "org.kde.plasma.digitalclock",
}
if not needed.issubset(ws):
    sys.exit(1)
launchers = {"dev.xarbit.appgrid.panel", "AndromedaLauncher", "org.kde.plasma.kickoff"}
tasks = {"io.github.daydve.fancytasksng", "org.kde.plasma.icontasks"}
if not (ws & launchers) or not (ws & tasks):
    sys.exit(1)
sys.exit(0)
PY
}

apply_panel() {
    local qdbus out
    qdbus="$(qdbus_bin || true)"
    if [[ -z "$qdbus" ]]; then
        warn "qdbus bulunamadı; panel atlandı (ana tema etkilenmedi)."
        record "panel" "atlandı (qdbus yok)"
        return 1
    fi
    if ! $GRAPHICAL_PLASMA; then
        warn "Grafik Plasma oturumu yok; panel atlandı."
        record "panel" "atlandı (grafik oturum yok)"
        return 1
    fi

    local appletsrc="${XDG_CONFIG_HOME:-$CONFIG_HOME}/plasma-org.kde.plasma.desktop-appletsrc"
    local backup=""
    if [[ -f "$appletsrc" ]]; then
        if ! backup="$(mktemp "$STATE_DIR/backups/appletsrc.XXXXXX.bak")" || ! cp -a -- "$appletsrc" "$backup"; then
            record "panel" "atlandı (yedek alınamadı)"
            return 1
        fi
        record "panel yedeği" "$STATE_DIR/backups"
    fi

    local i ready=false
    for i in {1..50}; do
        if timeout 1s "$qdbus" org.kde.plasmashell /PlasmaShell >/dev/null 2>&1; then
            ready=true
            break
        fi
        sleep 0.1
    done
    if ! $ready; then
        warn "Plasma D-Bus servisi hazır değil; panel atlandı."
        record "panel" "atlandı (D-Bus hazır değil)"
        return 1
    fi

    local script token
    token="$(date +%s%N)-$$-$RANDOM"
    if ! script="$(python3 - "$REPO_DIR/configs/panel-duzeni-kur.js" "$HOME" "$token" "$backup" <<'PY_JS'
import json
import sys
from pathlib import Path

path, home, token, backup = sys.argv[1:]
script = Path(path).read_text()
print(script.replace('"__HOME__"', json.dumps(home))
            .replace('"__GLASS_PANEL_TOKEN__"', json.dumps(token))
            .replace('"__GLASS_PANEL_BACKUP__"', json.dumps(backup)))
PY_JS
    )"; then
        record "panel" "BAŞARISIZ (betik hazırlanamadı)"
        return 1
    fi
    if ! out="$(timeout 15s "$qdbus" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$script" 2>&1)"; then
        warn "Panel betiği uygulanamadı."
        record "panel" "BAŞARISIZ (betik hatası)"
        return 1
    fi
    if grep -Eq 'GLASS_PANEL_(FAILED|PARTIAL|UNKNOWN)' <<< "$out"; then
        warn "Panel betiği yeni düzeni doğrulayamadı: $(tr '\n' ' ' <<< "$out")"
        record "panel" "BAŞARISIZ (betik doğrulaması)"
        return 1
    fi

    # Jeton tek başına yeterli değil: jetonlu panelde çekirdek bileşenler bulunmalı.
    # Yeni panel kurulduysa tek panel kalmalı; mevcut Glass panel korunduysa
    # kullanıcının ek panelleri dokunulmadan bırakılır.
    local expect_single=1
    if grep -q 'GLASS_PANEL_EXISTS' <<< "$out"; then
        expect_single=0
    fi
    for i in {1..50}; do
        if [[ -f "$appletsrc" ]] && panel_layout_ok "$appletsrc" "$token" "$expect_single"; then
            record "panel" "uygulandı veya mevcut Glass panel doğrulandı"
            return 0
        fi
        sleep 0.1
    done
    warn "Panel betiği çalıştı ancak yeni panel yapısal olarak doğrulanamadı."
    record "panel" "doğrulanamadı"
    return 1
}

if $INSTALL_PANEL; then
    say "7/8 Yüzen cam alt panel ve masaüstü düzeni uygulanıyor..."
    apply_panel || true
else
    say "7/8 Panel adımı istenmedi."
    record "panel" "istenmedi"
fi

# ---------------------------------------------------------------------------
# 8) Giriş ekranı (isteğe bağlı, ana temadan sonra)
# ---------------------------------------------------------------------------

if $INSTALL_LOGIN; then
    say "8/8 Etkin giriş ekranı (Plasma Login/SDDM) eşitleniyor..."
    if "$HOME/.local/bin/glass-login-uygula" --mod "$INIT_MODE"; then
        record "giriş ekranı" "uygulandı"
    else
        case $? in
            3) record "giriş ekranı" "atlandı (etkin desteklenen greeter yok)" ;;
            126) record "giriş ekranı" "iptal edildi" ;;
            *) record "giriş ekranı" "BAŞARISIZ" ;;
        esac
    fi
else
    say "8/8 Giriş ekranı adımı istenmedi."
    record "giriş ekranı" "istenmedi"
fi

# Better Blur DX en son, isteğe bağlı
if $INSTALL_BLUR; then
    if [[ -x "$REPO_DIR/extras/better-blur/glass-blur" ]]; then
        say "Better Blur DX + QML/Tarayıcı camı kuruluyor (isteğe bağlı)..."
        if "$REPO_DIR/extras/better-blur/glass-blur" kur ${BLUR_MODE:+"$BLUR_MODE"}; then
            record "Better Blur DX" "kuruldu"
        else
            warn "Better Blur DX kurulamadı; standart Blur ve ana tema korundu."
            record "Better Blur DX" "atlandı (destek yok/hata)"
        fi
    else
        warn "glass-blur bulunamadı; Blur adımı atlandı."
        record "Better Blur DX" "atlandı (araç yok)"
    fi
else
    record "Better Blur DX" "istenmedi"
fi

printf '\n==> Kurulum özeti\n'
if [[ ${#SUMMARY[@]} -eq 0 ]]; then
    printf '  (adım kaydı yok)\n'
else
    printf '  %s\n' "${SUMMARY[@]}"
fi
printf '\n==> Kurulum tamamlandı! (Tema değiştirmek için: tema-degistir koyu|acik|alacakaranlik)\n'
printf '    Ayrıntılı teşhis: ./kur.sh --kontrol\n'

if $MAIN_FAILED; then
    exit 1
fi
exit 0
