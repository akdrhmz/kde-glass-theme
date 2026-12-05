# KDE Plasma 6 Glass Tema Paketi (`Glass Koyu` / `Glass Açık` / `Glass Alacakaranlık`)

Fedora / KDE Plasma 6 için tek parça buzlu cam pencere dekorasyonu, Kvantum şeffaf-blurlu arayüz, canlı ses görselleştirici + MPRIS medya oynatıcı & senkronize şarkı sözleri penceresi, tarayıcı uyumu ve tek komutluk kurulum paketi.

## Neler İçerir?

- **3 Genel Tema (Sistem Ayarları → Renkler ve Temalar → Genel Tema):**
  - **Glass Koyu** (`org.kadir.glassdark.desktop`): Koyu buzlu cam panel + koyu buzlu cam pencereler (`kvantum-dark`, `GlassDark`, `Fluent-orange-dark`, `Bibata-Modern-Classic`).
  - **Glass Açık** (`org.kadir.glasslight.desktop`): İnci buzlu cam panel + açık buzlu cam pencereler (`kvantum`, `GlassLight`, `Fluent-orange-light`, `Bibata-Modern-Ice`).
  - **Glass Alacakaranlık** (`org.kadir.glasstwilight.desktop`): Windows tarzı koyu buzlu cam alt panel + açık buzlu cam pencereler.
- **Tek Parça Cam Pencere & Pastel Düğmeler (`Aurorae` + `Kvantum`):**
  - Başlık barı (`0.68` / `0.76`) ve pencere gövdesi piksel piksel aynı opaklık ve tonda, ayırıcı çizgisiz yekpare buzlu cam + dairesel pastel pencere düğmeleri.
  - Buzlu cam sağ tık ve açılır menüler, Dolphin & Konsole tam uyumu.
- **Canlı Ses Görselleştirici + Medya Kontrolcüsü + Ayrı Şarkı Sözü Penceresi:**
  - `luisbocanegra.audio.visualizer` (Kurve / CAVA) tabanlı, pastel şeftali yuvarlatılmış çubuklu görselleştirici.
  - Tıklayınca Edge, Firefox, Haruna vb. tüm MPRIS oynatıcıların kapak, başlık, süre ve kontrollerini gösteren medya kartı.
  - İsteğe bağlı ücretsiz `lrclib.net` senkronize şarkı sözleri (100 ms akıcı kaydırma, `-0.5s / +0.5s` ince senkron, satıra tıklayıp sarma) ve KWin Wayland **Üstte Tut** destekli **buzlu cam ayrı masaüstü penceresi**.
- **Tarayıcı & Sistem Uyumu:**
  - Firefox `userChrome.css` + `user.js` (otomatik koyu/açık + KDE dosya seçici), Edge Beta Wayland/GTK4 uyumu, GTK3/GTK4 + Flatpak eşitleme.
  - `Anurati` fontlu sağ üst saat widget'ı ve `Plasma Login` duvar kağıdı desteği.
  - Türkçe **Fancy Tasks NG** forku: [`akdrhmz/FancyTasksNG` (`tr` dalı)](https://github.com/akdrhmz/FancyTasksNG/tree/tr).

## Kurulum

```bash
git clone https://github.com/akdrhmz/kde-glass-theme.git
cd kde-glass-theme

# Yalnızca temalar, plasmoidler, tarayıcı ve KWin ayarları:
./kur.sh

# Temiz bir Fedora 45 kurulumunda tüm bağımlılıklar + simgeler + imleçler + Plasma Login dahil:
./kur.sh --hepsi
```

## Hızlı Tema Geçişi

Sistem Ayarları → **Genel Tema** altından seçebilir veya terminal/KRunner üzerinden kullanabilirsin:

```bash
tema-degistir koyu
tema-degistir acik
tema-degistir alacakaranlik
tema-degistir toggle
```

## Yerel Değişiklikleri Depoya Aktarma

```bash
./yedekle.sh
git status
```
