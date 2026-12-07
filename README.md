# KDE Plasma 6 Glass Tema Paketi (`Glass Koyu` / `Glass Açık` / `Glass Alacakaranlık`)

Fedora ve diğer KDE Plasma 6 dağıtımları için hazırlanmış, **yeni veya iş bilgisayarında tek komutla birebir aynı masaüstü görünümünü kuran** bütünleşik buzlu cam tema ve widget paketi.

---

## Yeni / İş Bilgisayarında Tek Komutla Kurulum (Fedora KDE Plasma 6)

Sistem uygulamaları bulanıklığı (Better Blur DX) dahil **birebir tam kurulum** için:

```bash
git clone https://github.com/akdrhmz/kde-glass-theme.git
cd kde-glass-theme
./kur.sh --hepsi --blur
```

*(Better Blur DX olmadan sadece ana tema + panel + giriş ekranı kurmak istersen `--blur` olmadan `./kur.sh --hepsi` çalıştırabilirsin.)*

> **Notlar:**
> - Kurulum sırasında sistem paketleri (`kvantum`, `breeze-gtk`, `python3-pyqt6`, `cava`, `gettext`, `qt6-qtwebsockets-devel`, `haruna`, `jetbrains-mono-fonts-all`, `plasma-applet-appgrid`), giriş ekranı (`plasmalogin` veya `SDDM`) ve Better Blur DX için birkaç kez yetkilendirme şifresi sorar.
> - `--login` adımı sistemde aktif giriş yöneticisini (**Plasma Login** veya **SDDM**) otomatik algılar; Fedora 44+/45'te `plasmalogin`, Arch/Kubuntu/openSUSE/Fedora 43'te `SDDM` (Breeze Blur + Glass tema eşitlemesi) yapılandırır.
> - Kurulum bittikten sonra **AppGrid Launcher**, **Kvantum** ve **Better Blur DX** tüm uygulamalarda tam otursun diye bir kez oturumu kapatıp açman önerilir.
> - Başlangıç temasını farklı seçmek istersen: `./kur.sh --hepsi --blur --mod alacakaranlik` (veya `acik` / `koyu`).

### Seçmeli Kurulum Bayrakları

| Komut | Ne Yapar? |
| :--- | :--- |
| `./kur.sh` | Yalnızca temalar, plasmoidler, kapatma/açılış (logout/splash) ekranları, fontlar, duvar kağıdı, tarayıcı uyumu ve KWin kurallarını kurar (`sudo` gerekmez) |
| `./kur.sh --deps` | RPM paketleri (`kvantum`, `breeze-gtk`, `cava`, `gettext`, `qt6-qtwebsockets-devel`, `jetbrains-mono-fonts-all`, `haruna`), **AppGrid Launcher** (`scujas/plasma-applet-appgrid` COPR), **Fluent Orange** simgeler, **Bibata Modern** imleçler, Flatpak tema uzantıları ve Türkçe **Fancy Tasks NG** kurar |
| `./kur.sh --panel` | Mevcut alt panelin yerine yüzen cam alt paneli (`AppGrid` + `Kurve Görselleştirici` + `Fancy Tasks NG` + `Ev Klasörü` + `Sistem Tepsisi` + `Saat`) ve sağ üst **Anurati Türkçe Saat** düzenini otomatik uygular |
| `./kur.sh --login` | Aktif giriş yöneticisini (`Plasma Login` veya `SDDM`) otomatik algılayıp duvar kağıdı, Glass teması, Kvantum, Fluent simge ve Bibata imleç ayarlarını eşitler |
| `./kur.sh --blur` | **Better Blur DX** + Sistem Ayarları (`kcmshell6` dahil) / Keşfet / Sistem Gözlemcisi / Bilgi Merkezi / Elisa / KCalc / Firefox / Edge / **GTK3 & GTK4/Libadwaita** buzlu camı ve otomatik KWin güncelleme izleyicisini (`glass-blur`) kurar |
| `./kur.sh --hepsi` | Ana paketin tümünü tek seferde kurar (`--deps` + `--panel` + `--login`) |
| `./kur.sh --hepsi --blur` | Ana paket + **Better Blur DX** dahil her şeyi birebir kurar |

---

## Paket İçeriği

### 1. 3 Genel Tema (*Sistem Ayarları → Renkler ve Temalar → Genel Tema*)
Önizleme kartlarıyla birlikte **Esinti** ve **Fedora** temalarının yanında görünür ve tek tıkla Kvantum dahil tüm arayüzü değiştirir:
- **Glass Koyu** (`org.kadir.glassdark.desktop`): Koyu buzlu cam alt panel + koyu buzlu cam uygulamalar (`kvantum-dark`, `GlassDark`, `Fluent-orange-dark`, `Bibata-Modern-Classic`)
- **Glass Açık** (`org.kadir.glasslight.desktop`): İnci buzlu cam alt panel + açık buzlu cam uygulamalar (`kvantum`, `GlassLight`, `Fluent-orange-light`, `Bibata-Modern-Ice`)
- **Glass Alacakaranlık** (`org.kadir.glasstwilight.desktop`): Windows tarzı **koyu buzlu cam alt panel + açık buzlu cam uygulamalar** (dinamik `ColorScheme-Text` adaptif panel/tepsi simgeleri ve yüksek kontrastlı `GlassLight` Konsole şemasıyla)

### 2. Tek Parça Cam Pencere & Arayüz (`Aurorae` + `Kvantum` + `Konsole`)
- **Yekpare Başlık + Pencere:** `Aurorae` (`GlassDark` `0.68` / `GlassLight` `0.76`) ve `Kvantum` (`GlassDark` / `Glass` / `GlassLight`) piksel piksel aynı ton ve şeffaflıkta, ayırıcı çizgisiz tek parça buzlu cam + dairesel pastel pencere düğmeleri.
- **Dinamik Uçtan Uca Vurgu Senkronu (`glass-simge-renk` & `glass-login-uygula`):** Seçili pastel vurgu rengi veya Bing duvar kağıdından çekilen renk; **Kvantum** (`.kvconfig` + `.svg`), **Plasma masaüstü teması (`glass-dark` / `glass-light`)**, dinamik **`Fluent-glass-*` klasör & Dolphin simgeleri**, **Logout/Onay ekranı**, **Açılış (Splash) ekranları**, **Kilit & Giriş ekranı (Plasma Login / SDDM)**, **Firefox `userChrome.css`** ve isteğe bağlı **Kurve ses görselleştirici çubuklarına** otomatik eşitlenir.
- **Buzlu Cam Sağ Tık Menüleri & Konsole:** Açılır menüler (`reduce_menu_opacity=38/28`) ve Konsole (`0.68/0.84`, `JetBrains Mono`) Dolphin ile uyumlu cam yoğunluğunda ve açık modda yüksek okunabilirliktedir.
- **KWin, KRunner & Kilit Ekranı:** `BlurStrength=15`, `NoiseStrength=3`, Alt+Tab `thumbnail_grid`, Spotlight tarzı ortalanmış KRunner ve kilit ekranı duvar kağıdı uyumu.

### 3. Panel & Masaüstü Widget'ları
- **AppGrid Launcher (`dev.xarbit.appgrid.panel`):** Modern ızgara başlatıcı — Fedora'da resmi [`scujas/plasma-applet-appgrid`](https://github.com/xarbit/plasma6-applet-appgrid) COPR deposundan kurulur *(alternatif olarak `AndromedaLauncher` ve `Menu 11 Next` de pakete dahildir; başlatıcıya sağ tık → **Alternatifleri Göster** ile geçiş yapılabilir)*.
- **Fancy Tasks NG (Türkçe):** Kendi GitHub forkundan ([`akdrhmz/FancyTasksNG` — `tr` dalı](https://github.com/akdrhmz/FancyTasksNG/tree/tr)) tam Türkçe olarak kurulur. İleride upstream güncelleme çekmek için:
  ```bash
  ~/Projeler/FancyTasksNG/tr-guncelle.sh --upstream --restart
  ```
- **Canlı Ses Görselleştirici + Medya Kontrolcüsü + Ayrı Şarkı Sözü Penceresi (`luisbocanegra.audio.visualizer`):**
  - Panelin solunda sıcak şeftali-pastel gökkuşağı veya aktif vurgu rengiyle uyumlu yuvarlatılmış çubuklarla canlı ses dalgası (`cava` + `qt6-qtwebsockets-devel`; PipeWire `node.virtual=true` kuralı ile tepsideki sahte mikrofon uyarısı susturulur).
  - Tıklayınca Edge, Firefox, Spotify, Haruna ve canlı radyo yayınları (`INT64_MAX` süre uyumlu) dahil tüm MPRIS oynatıcıların kapak, başlık, süre ve kontrollerini gösteren buzlu cam medya kartı.
  - İsteğe bağlı ücretsiz `lrclib.net` senkronize şarkı sözleri (100 ms akıcı kaydırma, `-0.5s / +0.5s` ince senkron, satıra tıklayıp sarma) ve **KWin Wayland Üstte Tut** destekli **buzlu cam ayrı masaüstü penceresi**.
- **Sağ Üst Anurati Türkçe Saat (`org.kde.plasma.bettermodernclock`):** `Anurati` + `Poppins` fontlarıyla şeftali tonlarında gün ve tarih (`CUMARTESİ / 05 ARALIK 2026`), ekran çözünürlüğüne ve ölçeğine göre sağ üste dinamik yerleşir.

### 4. Tarayıcı, Giriş/Çıkış/Açılış Ekranı & Flatpak Uyumu
- **Glass Giriş (`Plasma Login` & `SDDM`), Kilit, Açılış (`Splash`) ve Kapatma (`Logout`) Ekranları:** Aynı duvar kağıdı, buzlu cam kartlar ve eksiksiz Fluent Orange sistem simgeleri. Hem yeni `plasmalogin` (Fedora 44/45+) hem de `SDDM` (Arch, Kubuntu, openSUSE vb.) otomatik desteklenir. Duvar kağıdını değiştirdiğinde giriş + kilit + splash ekranlarını tek komutla eşitlemek için:
  ```bash
  glass-login-uygula --mod koyu   # veya: glass-login-uygula --dm sddm /yol/yeni-duvarkagidi.jpg
  ```
- **Firefox:** `userChrome.css` ve `user.js` ile otomatik Koyu/Açık cam renk uyumu ve yerel KDE Dolphin dosya seçici.
- **Microsoft Edge Beta:** Yerel Wayland + GTK4 sistem teması uyumlu `.desktop` başlatıcısı.
- **GTK3, GTK4 & Libadwaita + Flatpak:** `themes/gtk/` altındaki Glass Koyu/Açık CSS katmanı (şeftali vurgu, yuvarlatılmış çerçeve, Aurorae ile birebir pastel dairesel pencere düğmeleri) `tema-degistir` ile otomatik değişir; Better Blur DX aktifken yalnızca arka planı yarı saydam buzlu cam yapan `-blur.css` katmanı otomatik devreye girer (`~/.config/gtk-{3,4}.0` üzerinden Flatpak uygulamalarıyla da uyumludur).

---

## Sistem Uygulamaları Bulanıklığı & KWin Güncelleme Rehberi (`glass-blur`)

`./kur.sh --blur` ile kurulan **Better Blur DX**, KWin'in tam sürümüne bağlı (ABI eşleşmeli) bir eklentidir. Fedora'da `sudo dnf update` ile yeni bir `kwin` sürümü geldiğinde eklentinin uyumlu sürümle yenilenmesi gerekir.

### 1. Otomatik İzleyici Ne Yapar?
Kurulumla birlikte `glass-blur-watch.path` (`/usr/bin/kwin_wayland` dosyasını izler) ve `glass-blur-watch.service` kullanıcı servisi otomatik açılır:
- **COPR paketi yeni KWin ile uyumlu geldiyse:** Eklentiyi otomatik eşitler ve bildirim verir.
- **Derleme başlıkları (`kwin-devel`, `cmake`) kuruluysa ve COPR geride kaldıysa:** `~/.local` altına **şifresiz otomatik yeniden derler**; bir sonraki oturum açılışında aktif olur.
- **İkisi de henüz hazır değilse:** Masaüstünde bulanıklık tamamen bozulmasın diye **geçici olarak standart KWin Blur'a güvenli geçiş yapar** ve sana bildirimle haber verir.

### 2. KWin Güncellemesi Sonrası Yapılacaklar
Güncelleme sonrası bulanıklık standart moda düşerse veya bildirim alırsan tek komut yeterlidir:

```bash
glass-blur guncelle
```

Bu komut önce COPR deposundan yeni KWin'e uyumlu RPM paketini dener; COPR henüz hazır değilse eksik derleme paketlerini (`kwin-devel`, `cmake`, `kf6-*-devel`) kurup eklentiyi otomatik olarak kaynaktan `~/.local` altına derler. Ardından **oturumu kapatıp açman** (veya yeniden başlatman) yeterlidir.

### 3. İsteğe Bağlı: KWin Güncellemelerinde Hiç Müdahale Etmeden Otomatik Derleme
KWin her güncellendiğinde arka planda şifresiz otomatik yeniden derleme yapılmasını istersen, bir kez şunu çalıştırman yeterlidir:

```bash
glass-blur derleme-hazirla
```

### 4. Faydalı `glass-blur` Komutları

| Komut | Ne Yapar? |
| :--- | :--- |
| `glass-blur durum` | Kurulu KWin sürümünü, COPR/kaynak ABI uyumunu, aktif blur efektini ve systemd izleyici durumunu gösterir |
| `glass-blur guncelle` | KWin güncellemesi sonrası COPR veya kaynaktan Better Blur DX'i yeniler |
| `glass-blur derleme-hazirla` | Otomatik arka plan derlemesi için `kwin-devel` / `cmake` / `kf6-*-devel` paketlerini kurar |
| `glass-blur sinif-ekle <wmclass>` | Özel bir GTK/Flatpak uygulamasını Better Blur DX buzlu cam listesine ekler (`sinif-cikar` ile kaldırılır) |
| `glass-blur kur [--copr\|--kaynak]` | Better Blur DX + KWin kuralları + GTK/Firefox camı + izleyiciyi kurar |
| `glass-blur kaldir` | Tüm Better Blur kurallarını ve izleyiciyi temizleyip standart KWin Blur'a döner |

Ayrıntılı uygulama listesi için: [`extras/better-blur/README.md`](extras/better-blur/README.md).

---

## Hızlı Tema Geçişi & Grafik Arayüz (**Glass Tema Merkezi**)

Uygulama menüsünden (AppGrid / KRunner) **"Glass Tema Merkezi"** aratarak (veya `glass-merkez`) tüm ayarları grafik arayüzden yönetebilirsin:
- **Tema & Duvar Kağıdı:** Canlı vurgu uyumlu `Glass Koyu` / `Glass Açık` / `Alacakaranlık` önizleme kartlarıyla tek tıkla geçiş, duvar kağıdı seçici ve **Masaüstü + Kilit + Giriş Ekranı (Plasma Login / SDDM)** tek tuşla eşitleme; **6 pastel vurgu rengi + duvar kağıdından canlı renk çekme, dinamik `Fluent Glass` klasör & Dolphin simgeleri, Kurve çubuk vurgu eşitleme, kilit ekranı ve isteğe bağlı şifresiz otomatik giriş ekranı (Polkit) eşitleme anahtarı**; **Sağ üst Anurati saat boyutu/renk/gizleme**; **Otomatik Gündüz/Gece tema zamanlayıcısı**; **Sistem Tepsisi (Tray) hızlı menüsü (`glass-merkez --tray`)**.
- **Buzlu Cam & Blur:** Canlı KWin / Better Blur DX / ABI durumu, tek tıkla kur/güncelle/kaldır, **Hafif / Dengeli / Yoğun Cam** hazır profilleri, **Kvantum + Aurorae eşzamanlı opaklık** dahil 3 gruplu hizalı kaydırıcılar (her satırda varsayılan değer ve tekil `↺` sıfırlama) ve **GTK3/GTK4 buzlu cam** aç/kapat anahtarı.
- **Uygulama Listesi:** Listede olmayan bir GTK/Flatpak uygulamasına buzlu cam eklemek için **"Pencereye Tıklayıp Seç"** aracı.
- **Güncelleme & Bakım:** KWin sürüm uyumsuzluğu veya GitHub'da yeni Glass Tema sürümü çıktığında üst uyarı bandı + masaüstü bildirimi (`glass-update-check.timer`, yeni sürüm başına tek bildirim), tek tıkla **KWin Eşitle / Kaynaktan Derle / Otomatik Derleme Hazırla** (`kwin-devel`), **GitHub'dan Güncelle**, **Kapat/Yeniden Başlat onay ekranı anahtarı (`confirmLogout`) + tek tık "Onay Ekranını Önizle"**, **KDE Ayar Yedekleme**, **Standart KDE Breeze'e Güvenli Geri Dönüş** ve onaylı **Oturumu Kapat** seçenekleri.

Terminalden hızlı geçiş için:

```bash
tema-degistir koyu
tema-degistir acik
tema-degistir alacakaranlik
tema-degistir toggle
```

---

## Başka Bir Dağıtımda (Arch / Ubuntu / Kubuntu / openSUSE) Kurulum

`./kur.sh --hepsi` artık **Fedora (`dnf5`), Arch (`pacman`), Ubuntu/Kubuntu/Debian (`apt-get`) ve openSUSE (`zypper`)** paket yöneticilerini ve **Plasma Login / SDDM** giriş yöneticilerini otomatik algılayıp kurar. İsteğe bağlı manuel bağımlılık listesi:
- `kvantum`, `breeze-gtk`, `python3-pyqt6`, `cava`, `gettext`, `qt6-websockets` (QML modülü dahil), `python-websockets`, `jetbrains-mono` fontu (`Anurati` ve `Poppins` fontları pakete dahildir)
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
