# KDE Plasma 6 Glass Tema Paketi (`Glass Koyu` / `Glass Açık` / `Glass Alacakaranlık`)

Fedora ve diğer KDE Plasma 6 dağıtımları için hazırlanmış, **yeni veya iş bilgisayarında tek komutla birebir aynı masaüstü görünümünü kuran** bütünleşik buzlu cam tema ve widget paketi.

---

## Yeni / İş Bilgisayarında Tek Komutla Kurulum (Fedora KDE Plasma 6)

```bash
git clone https://github.com/akdrhmz/kde-glass-theme.git
cd kde-glass-theme
./kur.sh --hepsi
```

> **Notlar:**
> - `--hepsi` çalıştırıldığında sistem paketleri (`kvantum`, `cava`, `qt6-qtwebsockets-devel`, `haruna`, `jetbrains-mono-fonts-all`, `plasma-applet-appgrid`) ve giriş ekranı duvar kağıdı için 1–2 kez yetkilendirme şifresi sorar.
> - Kurulum bittikten sonra **AppGrid Launcher** ve **Kvantum** tüm uygulamalarda tam otursun diye bir kez oturumu kapatıp açman (veya açık Dolphin/Konsole/tarayıcı pencerelerini yeniden başlatman) önerilir.
> - Başlangıç temasını farklı seçmek istersen: `./kur.sh --hepsi --mod alacakaranlik` (veya `acik` / `koyu`).

### Seçmeli Kurulum Bayrakları

| Komut | Ne Yapar? |
| :--- | :--- |
| `./kur.sh` | Yalnızca temalar, plasmoidler, fontlar, duvar kağıdı, tarayıcı uyumu ve KWin kurallarını kurar (`sudo` gerekmez) |
| `./kur.sh --deps` | RPM paketleri (`kvantum`, `cava`, `qt6-qtwebsockets-devel`, `jetbrains-mono-fonts-all`, `haruna`), **AppGrid Launcher** (`scujas/plasma-applet-appgrid` COPR), **Fluent Orange** simgeler, **Bibata Modern** imleçler, Flatpak tema uzantıları ve Türkçe **Fancy Tasks NG** kurar |
| `./kur.sh --panel` | Mevcut alt panelin yerine yüzen cam alt paneli (`AppGrid` + `Kurve Görselleştirici` + `Fancy Tasks NG` + `Ev Klasörü` + `Sistem Tepsisi` + `Saat`) ve sağ üst **Anurati Türkçe Saat** düzenini otomatik uygular |
| `./kur.sh --login` | `Plasma Login` giriş ekranı duvar kağıdını duvar kağıdınla eşitler |
| `./kur.sh --blur` | *(İsteğe bağlı)* **Better Blur DX** + Sistem Ayarları/Keşfet/KCalc/Firefox/Edge buzlu camı ve otomatik KWin güncelleme izleyicisi (`glass-blur`) |
| `./kur.sh --hepsi` | Ana paketin **tümünü** tek seferde kurar (`--blur` isteğe bağlıdır; birlikte kurmak için `./kur.sh --hepsi --blur`) |

---

## Paket İçeriği

### 1. 3 Genel Tema (*Sistem Ayarları → Renkler ve Temalar → Genel Tema*)
Önizleme kartlarıyla birlikte **Esinti** ve **Fedora** temalarının yanında görünür ve tek tıkla Kvantum dahil tüm arayüzü değiştirir:
- **Glass Koyu** (`org.kadir.glassdark.desktop`): Koyu buzlu cam alt panel + koyu buzlu cam uygulamalar (`kvantum-dark`, `GlassDark`, `Fluent-orange-dark`, `Bibata-Modern-Classic`)
- **Glass Açık** (`org.kadir.glasslight.desktop`): İnci buzlu cam alt panel + açık buzlu cam uygulamalar (`kvantum`, `GlassLight`, `Fluent-orange-light`, `Bibata-Modern-Ice`)
- **Glass Alacakaranlık** (`org.kadir.glasstwilight.desktop`): Windows tarzı **koyu buzlu cam alt panel + açık buzlu cam uygulamalar**

### 2. Tek Parça Cam Pencere & Arayüz (`Aurorae` + `Kvantum` + `Konsole`)
- **Yekpare Başlık + Pencere:** `Aurorae` (`GlassDark` `0.68` / `GlassLight` `0.76`) ve `Kvantum` (`GlassDark` / `Glass`) piksel piksel aynı ton ve şeffaflıkta, ayırıcı çizgisiz tek parça buzlu cam + dairesel pastel pencere düğmeleri.
- **Buzlu Cam Sağ Tık Menüleri & Konsole:** Açılır menüler (`reduce_menu_opacity=38/28`) ve Konsole (`0.68/0.76`, `JetBrains Mono`) Dolphin ile birebir aynı cam yoğunluğundadır.
- **KWin, KRunner & Kilit Ekranı:** `BlurStrength=13`, Alt+Tab `thumbnail_grid`, Spotlight tarzı ortalanmış KRunner ve kilit ekranı duvar kağıdı uyumu.

### 3. Panel & Masaüstü Widget'ları
- **AppGrid Launcher (`dev.xarbit.appgrid.panel`):** Modern ızgara başlatıcı — Fedora'da resmi [`scujas/plasma-applet-appgrid`](https://github.com/xarbit/plasma6-applet-appgrid) COPR deposundan kurulur *(alternatif olarak `AndromedaLauncher` ve `Menu 11 Next` de pakete dahildir; başlatıcıya sağ tık → **Alternatifleri Göster** ile geçiş yapılabilir)*.
- **Fancy Tasks NG (Türkçe):** Kendi GitHub forkundan ([`akdrhmz/FancyTasksNG` — `tr` dalı](https://github.com/akdrhmz/FancyTasksNG/tree/tr)) tam Türkçe olarak kurulur. İleride upstream güncelleme çekmek için:
  ```bash
  ~/Projeler/FancyTasksNG/tr-guncelle.sh --upstream --restart
  ```
- **Canlı Ses Görselleştirici + Medya Kontrolcüsü + Ayrı Şarkı Sözü Penceresi (`luisbocanegra.audio.visualizer`):**
  - Panelin solunda sıcak şeftali-pastel yuvarlatılmış çubuklarla canlı ses dalgası (`cava` + `qt6-qtwebsockets-devel`).
  - Tıklayınca Edge, Firefox, Spotify, Haruna vb. tüm MPRIS oynatıcıların kapak, başlık, süre ve kontrollerini gösteren buzlu cam medya kartı.
  - İsteğe bağlı ücretsiz `lrclib.net` senkronize şarkı sözleri (100 ms akıcı kaydırma, `-0.5s / +0.5s` ince senkron, satıra tıklayıp sarma) ve **KWin Wayland Üstte Tut** destekli **buzlu cam ayrı masaüstü penceresi**.
- **Sağ Üst Anurati Türkçe Saat (`org.kde.plasma.bettermodernclock`):** `Anurati` fontuyla şeftali tonlarında gün ve tarih (`CUMARTESİ / 05 ARALIK 2026`).

### 4. Tarayıcı & Flatpak Uyumu
- **Firefox:** `userChrome.css` ve `user.js` ile otomatik Koyu/Açık cam renk uyumu ve yerel KDE Dolphin dosya seçici.
- **Microsoft Edge Beta:** Yerel Wayland + GTK4 sistem teması uyumlu `.desktop` başlatıcısı.
- **GTK3/GTK4 & Flatpak:** `org.kde.KStyle.Kvantum//6.10` + `org.gtk.Gtk3theme.Breeze` ve kullanıcı `flatpak override` eşitlemesi.

---

## Hızlı Tema Geçişi

Sistem Ayarları → **Genel Tema** altından veya terminal / KRunner (**"Tema Değiştir"**) üzerinden:

```bash
tema-degistir koyu
tema-degistir acik
tema-degistir alacakaranlik
tema-degistir toggle
```

---

## Başka Bir Dağıtımda (Arch / Ubuntu / openSUSE) Kurulum

`./kur.sh --panel` tüm tema, plasmoid ve panel ayarlarını dağıtım bağımsız kurar. Yalnızca şu bağımlılıkları kendi paket yöneticinden kurman yeterlidir:
- `kvantum`, `cava`, `qt6-websockets` (QML modülü dahil), `python-websockets`, `jetbrains-mono` fontu
- **AppGrid Launcher:** [`xarbit/plasma6-applet-appgrid`](https://github.com/xarbit/plasma6-applet-appgrid)
- **Fluent Orange Simgeler:** [`vinceliuice/Fluent-icon-theme`](https://github.com/vinceliuice/Fluent-icon-theme) (`./install.sh orange`)
- **Bibata İmleçler:** [`ful1e5/Bibata_Cursor`](https://github.com/ful1e5/Bibata_Cursor/releases) (`Bibata-Modern-Classic` ve `Bibata-Modern-Ice`)
- **Fancy Tasks NG (Türkçe):** [`akdrhmz/FancyTasksNG` (`tr` dalı)](https://github.com/akdrhmz/FancyTasksNG/tree/tr)

---

## Yerel Değişiklikleri GitHub'a Yedekleme

```bash
./yedekle.sh
git add -A && git commit -m "Tema güncellemesi" && git push
```
