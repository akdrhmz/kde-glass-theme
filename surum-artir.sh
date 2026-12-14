#!/usr/bin/env bash
# surum-artir.sh — Glass Tema sürüm numarasını semver kuralına göre artırır.
#
# Kural (README "Sürümleme" bölümü):
#   patch : hata düzeltme, metin/çeviri, küçük görsel rötuş            (1.0.0 -> 1.0.1)
#   minor : yeni özellik veya yeni ekran/düğme, geriye uyumlu          (1.0.1 -> 1.1.0)
#   major : kurulum/yapılandırma biçimini bozan değişiklik             (1.1.0 -> 2.0.0)
#
# Kullanım:
#   ./surum-artir.sh patch|minor|major [--commit "mesaj"]
#
# Sürüm yalnız VERSION dosyasında tutulur; kur.sh bu dosyayı
# ~/.local/state/glass-theme/version konumuna kopyalar, uygulama oradan okur.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
VERSION_FILE="$REPO_DIR/VERSION"

level="${1:-}"
shift || true
commit_msg=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --commit) commit_msg="${2:-}"; shift 2 ;;
        *) echo "Bilinmeyen argüman: $1" >&2; exit 2 ;;
    esac
done

case "$level" in
    patch|minor|major) ;;
    *) echo "Kullanım: $0 patch|minor|major [--commit \"mesaj\"]" >&2; exit 2 ;;
esac

[[ -f "$VERSION_FILE" ]] || { echo "HATA: $VERSION_FILE yok." >&2; exit 1; }
current="$(tr -d '[:space:]' < "$VERSION_FILE")"
if [[ ! "$current" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]]; then
    echo "HATA: VERSION içeriği semver değil: $current" >&2
    exit 1
fi
major="${BASH_REMATCH[1]}"; minor="${BASH_REMATCH[2]}"; patch="${BASH_REMATCH[3]}"

case "$level" in
    patch) patch=$((patch + 1)) ;;
    minor) minor=$((minor + 1)); patch=0 ;;
    major) major=$((major + 1)); minor=0; patch=0 ;;
esac

new="$major.$minor.$patch"
printf '%s\n' "$new" > "$VERSION_FILE"
echo "Sürüm: $current -> $new ($level)"

if [[ -n "$commit_msg" ]]; then
    local_name="$(git -C "$REPO_DIR" config user.name 2>/dev/null || true)"
    local_mail="$(git -C "$REPO_DIR" config user.email 2>/dev/null || true)"
    git -C "$REPO_DIR" add VERSION
    git -C "$REPO_DIR" \
        -c "user.name=${local_name:-Glass Tema}" \
        -c "user.email=${local_mail:-glass-theme@localhost}" \
        commit -q -m "$commit_msg

Sürüm: $new"
    echo "Commit atıldı. Yayınlamak için: git push"
fi
