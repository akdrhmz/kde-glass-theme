# KDE Plasma 6 Glass Tema Paketi (`Glass Koyu` / `Glass Açık` / `Glass Alacakaranlık`)

Fedora ve diğer KDE Plasma 6 dağıtımları için hazırlanmış **bütünleşik buzlu cam tema ve widget paketi**. Tek komutla renk şemaları, paneller, plasmoidler, giriş/kapanış ekranları, simgeler, duvar kağıdı ve isteğe bağlı Better Blur DX kurulur; hem yeni kurulmuş bir makinede hem de mevcut Plasma 6 oturumunda aynı görünüm elde edilir.

**Sürüm:** `1.0.1` · **Gereksinimler:** KDE Plasma 6 (KWin 6) ve grafik oturum (Wayland önerilir). Fedora'da `dnf5`, diğer dağıtımlarda `apt`/`pacman`/`zypper` kullanılır. Root yetkisi yalnız paket kurulumu ile giriş ekranı adımında `sudo`/polkit ile istenir; geri kalan her şey kullanıcı ev dizinine kurulur ve `./yedekle.sh` ile yedeklenebilir.

---

## Tek Komutla Kurulum (Fedora KDE Plasma 6)

Sistem uygulamaları bulanıklığı (Better Blur DX) dahil **tam kurulum** için:

```bash
git clone https://github.com/akdrhmz/kde-glass-theme.git
cd kde-glass-theme
./kur.sh --hepsi --blur
```

*(Better Blur DX olmadan sadece ana tema + panel + giriş ekranı kurmak istersen `--blur` olmadan `./kur.sh --hepsi` çalıştırabilirsin.)*

> **Notlar:**
> - Kurulumdan önce `./kur.sh --kontrol` ile dağıtım, Plasma/KWin sürümü, oturum türü, zorunlu araçlar, greeter ve isteğe bağlı yetenekleri salt okunur olarak görebilirsin. `--kontrol` hiçbir dosya yazmaz, paket kurmaz veya servis başlatmaz; temel gereksinimler sağlanıyorsa `0`, eksikse `1`, kullanım hatasında `2` döner.
> - Kurulum normal kullanıcıyla ve grafik Plasma 6 oturumunda çalışır. Root, Plasma 5, SSH/TTY veya eksik zorunlu araç durumunda hiçbir dosya yazılmadan açıklayıcı hata verir.
> - Kurulum sırasında sistem paketleri (`kvantum`, `breeze-gtk`, `python3-pyqt6`, `cava`, `gettext`, `qt6-qtwebsockets-devel`, `haruna`, `jetbrains-mono-fonts-all`), giriş ekranı (`plasmalogin` veya `SDDM`) ve Better Blur DX için birkaç kez yetkilendirme şifresi sorar. İsteğe bağlı tek bir paket/indirme başarısız olursa ana tema kurulmaya devam eder.
> - `--login` adımı yalnız **etkin** giriş yöneticisini (`systemd` display-manager bilgisi) hedefler; Plasma Login/SDDM yoksa ana tema başarıyla sürer. Mevcut greeter ayarları yedeklenir; daemon yeniden başlatılmaz.
> - `--deps` ve `--blur` üçüncü taraf depoları kendiliğinden etkinleştirmez: AppGrid (COPR), Better Blur DX COPR'ı ve AUR kaynakları açık seçim gerektirir (`--blur-copr`); `--kontrol` elle kurulum komutunu gösterir.
> - Kurulum bittikten sonra **AppGrid Launcher**, **Kvantum** ve **Better Blur DX** tüm uygulamalarda tam otursun diye bir kez oturumu kapatıp açman önerilir.
> - Başlangıç temasını farklı seçmek istersen: `./kur.sh --hepsi --blur --mod alacakaranlik` (veya `acik` / `koyu`).

### Seçmeli Kurulum Bayrakları

| Komut | Ne Yapar? |
| :--- | :--- |
| `./kur.sh` | Yalnızca temalar, plasmoidler, kapatma/açılış (logout/splash) ekranları, fontlar, duvar kağıdı, tarayıcı uyumu ve KWin kurallarını kurar (`sudo` gerekmez) |
| `./kur.sh --kontrol` | Salt okunur teşhis: dağıtım/mimari, Plasma/KWin, Wayland/X11, D-Bus, zorunlu araçlar, greeter, shell override, Blur ve isteğe bağlı yetenekler |
| `./kur.sh --deps` | Profil paketlerini tek tek dener (Pardus/Debian/Kubuntu APT, Fedora DNF5, Arch pacman, openSUSE zypper), Fluent Orange simgeleri, Bibata imleçleri ve Türkçe Fancy Tasks NG'yi sabit commit'e bağlı olarak kurar. AppGrid COPR/AUR açık seçim gerektirir |
| `./kur.sh --panel` | Kullanıcı panel/Applets yedeği alıp yüzen cam alt paneli (`AppGrid` + `Kurve Görselleştirici` + `Fancy Tasks NG` + `Ev Klasörü` + `Sistem Tepsisi` + `Saat`) ve sağ üst **Anurati Türkçe Saat** düzenini uygular. Yeni panel önce kurulur; çekirdek bileşenler doğrulanamazsa eski panel korunur ve başarı bildirilmez. Başarı, panelin kendi jetonu + çekirdek bileşenleri `plasma-org.kde.plasma.desktop-appletsrc` içinde yapısal olarak denetlenerek doğrulanır |
| `./kur.sh --login` | Yalnız etkin giriş yöneticisini (`Plasma Login` veya `SDDM`) otomatik algılayıp duvar kağıdı, Glass teması, Kvantum, Fluent simge ve Bibata imleç ayarlarını eşitler; ayarlar yedeklenir, desteklenmeyen greeter'da atlanır |
| `./kur.sh --blur` | **Better Blur DX** + Sistem Ayarları (`kcmshell6` dahil) / Keşfet / Sistem Gözlemcisi / Bilgi Merkezi / Elisa / KCalc / Firefox / **GTK3 & GTK4/Libadwaita** buzlu camı ve otomatik KWin güncelleme izleyicisini (`glass-blur`) kurar. Chromium tabanlı tarayıcılar (Edge/Chrome/Brave/Vivaldi/Opera) Wayland'de opak bırakılır: menü ve eklenti balonlarını ana pencere alt yüzeyi olarak çizdikleri için pencere saydamlığı onları da saydam yapar. Tema Merkezi'ndeki **「Chromium tarayıcılarında cam görünüm — XWayland」** anahtarı açıldığında tarayıcı kısayolları `--ozone-platform=x11` ile başlatılır; Plasma oturumu Wayland kalırken pencere cam görünüm kazanır ve balonlar opak kalır (XWayland'de balonlar ayrı penceredir). Anahtar kapalıyken her şey Wayland'de çalışır. Tarayıcı opaklığı tek ayarla yönetilir: **Tarayıcılar (Firefox/Chromium)** slider'ı Firefox'u ve anahtar açıksa XWayland Chromium'u birlikte kapsar. **Hiçbir depo etkinleştirmez:** kurulu uyumlu paket veya doğrulanmış kaynak revizyonu kullanılır |
| `./kur.sh --blur-copr` | Aynı Blur adımı; Fedora COPR deposunu **yalnız bu açık seçimle** etkinleştirerek RPM kurar |
| `./kur.sh --hepsi` | Ana paketin tümünü tek seferde kurar (`--deps` + `--panel` + `--login`) |
| `./kur.sh --hepsi --blur` | Ana paket + **Better Blur DX** dahil her şeyi tam kurar |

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
- **Yeniden başlatma hatırlatıcısı (`glass-restart-check`):** Qt/Plasma paketleri açık oturum sırasında güncellendiğinde plasmashell hâlâ silinmiş (eski) kütüphanelerle çalışır ve yeni bir QML eklentisi yüklenirken çökebilir. 30 dakikalık kullanıcı timer'ı (`glass-restart-check.timer`) bunu `/proc/<pid>/maps` üzerinden tespit eder ve masaüstü bildirimiyle oturumu yeniden başlatmayı önerir (`glass-restart-check --test` ile denenebilir).
- **Logout shell kopyası (`glass-shell-guncelle`):** Kapatma ekranının Glass görünümü, sistem Plasma shell'inin doğrulanmış kopyasından hazırlanır. Kaynak yalnız sistem XDG veri yollarından seçilir; işaretsiz yabancı kullanıcı klasörü korunur, eski Glass kopyası yedeklenir. Aynı dosya sisteminde staging + `flock` ile eşzamanlılık koruması vardır; paket kurmaz, ağ kullanmaz, Plasma'yı yeniden başlatmaz. Kaynak güncellendiğinde sonraki grafik oturumda `glass-shell-refresh.service` (kullanıcı systemd yoksa autostart) ile bir kez yenilenir. Sorun olursa `glass-shell-guncelle --geri-don` yerel Glass kopyasını devre dışı bırakıp sistem shell'ine döner ve otomatik yenilemeyi durdurur. Eski yedekleri geri yüklemez (bayat bir Plasma kopyasını yeniden etkinleştirmemek için) ve yabancı kopyalara dokunmaz. Glass kopyasını tekrar etkinleştirmek için `glass-shell-guncelle` çalıştırılır.

Tüm kullanıcı yolları `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME` ve `XDG_CACHE_HOME` değerlerine uyar; özel XDG dizinleri kullanıyorsan hem Plasma hem kurucu aynı dosyaları görür.

---

## Sistem Uygulamaları Bulanıklığı & KWin Güncelleme Rehberi (`glass-blur`)

`./kur.sh --blur` ile kurulan **Better Blur DX**, KWin'in tam sürümüne bağlı (ABI eşleşmeli) bir eklentidir. Fedora'da `sudo dnf update` ile yeni bir `kwin` sürümü geldiğinde eklentinin uyumlu sürümle yenilenmesi gerekir.

### 1. Otomatik İzleyici Ne Yapar?
Kurulumla birlikte `glass-blur-watch.path` (etkin KWin binary'sini, oturuma göre `kwin_wayland` veya `kwin_x11` yolunu izler) ve `glass-blur-watch.service` kullanıcı servisi açılır:
- **COPR paketi yeni KWin ile uyumluysa:** Eklentiyi eşitler, efektin gerçekten yüklendiğini doğrular ve bildirim verir.
- **COPR geride kaldıysa:** Arka planda **kendiliğinden derleme yapmaz**; hareketli `main` dalını çekmez. Doğrulanmış bir sürüm yoksa görünümü bozmamak için **standart KWin Blur'a güvenli geçiş** yapar ve bildirim verir.
- **Efekt dosyası var ama yüklenmiyorsa:** GTK/Firefox şeffaflığı ve başarı kaydı yazılmaz; önceki ayarlar ve yerleşik Blur geri getirilir, durum "yeniden oturum bekliyor" olarak raporlanır.

### 2. KWin Güncellemesi Sonrası Yapılacaklar
Güncelleme sonrası bulanıklık standart moda düşerse veya bildirim alırsan tek komut yeterlidir:

```bash
glass-blur guncelle
```

Bu komut önce COPR deposundan yeni KWin'e uyumlu RPM paketini dener. COPR hazır değilse yalnız `GLASS_BLUR_REV` ile açıkça pinlenen ya da upstream README'sinde KWin sürümünü desteklediği doğrulanan bir etiketi kaynaktan derler; hareketli `main` dalını kullanmaz. Uyumlu sürüm yoksa standart Blur korunur. Derleme sonrası **oturumu kapatıp açman** gerekebilir.

### 3. İsteğe Bağlı: Derleme Bağımlılıklarını Hazırlama
Kaynaktan doğrulanmış derleme yapabilmek için gerekli paketleri kurmak istersen:

```bash
glass-blur derleme-hazirla
```

Bu komut yalnız derleme bağımlılıklarını kurar; arka planda kendiliğinden derleme başlatmaz.

### 4. Faydalı `glass-blur` Komutları

| Komut | Ne Yapar? |
| :--- | :--- |
| `glass-blur durum` | KWin sürümü/varyantı, COPR ABI uyumu, Qt6 eklenti kökü, canlı efekt ve systemd izleyici durumunu gösterir |
| `glass-blur guncelle` | KWin güncellemesi sonrası COPR veya doğrulanmış kaynak revizyonuyla yeniler; yoksa standart Blur'a döner |
| `glass-blur derleme-hazirla` | Kaynak derleme bağımlılıklarını (`kwin-devel`, `cmake`, `kf6-*-devel`) kurar |
| `glass-blur sinif-ekle <wmclass>` | Özel bir GTK/Flatpak uygulamasını Better Blur DX buzlu cam listesine ekler; ayrıca yönetilen `glass-blur-extra` KWin kuralıyla opaklık verilir (`sinif-cikar` ile kaldırılır). Opaklık Tema Merkezi > Pencere Opaklığı > **Ek cam uygulamaları** slider'larından ayarlanır (vars. %92/%88) |
| `glass-blur kur [--copr\|--kaynak]` | Better Blur DX + KWin kuralları + GTK/Firefox camı + izleyiciyi kurar. Varsayılan akış depo etkinleştirmez; COPR yalnız `--copr` ile açılır |
| `glass-blur kaldir` | Tüm Better Blur kurallarını ve izleyiciyi temizleyip standart KWin Blur'a döner |

Ayrıntılı uygulama listesi için: [`extras/better-blur/README.md`](extras/better-blur/README.md).

---

## Hızlı Tema Geçişi & Grafik Arayüz (**Glass Tema Merkezi**)

Uygulama menüsünden (AppGrid / KRunner) **"Glass Tema Merkezi"** aratarak (veya `glass-merkez`) tüm ayarları grafik arayüzden yönetebilirsin:
- **Tema & Duvar Kağıdı:** Canlı vurgu uyumlu `Glass Koyu` / `Glass Açık` / `Alacakaranlık` önizleme kartlarıyla tek tıkla geçiş, duvar kağıdı seçici ve **Masaüstü + Kilit + Giriş Ekranı (Plasma Login / SDDM)** tek tuşla eşitleme; **6 pastel vurgu rengi + duvar kağıdından canlı renk çekme, dinamik `Fluent Glass` klasör & Dolphin simgeleri, Kurve çubuk vurgu eşitleme, kilit ekranı ve isteğe bağlı şifresiz otomatik giriş ekranı (Polkit) eşitleme anahtarı**; **Sağ üst Anurati saat boyutu/renk/gizleme**; **Otomatik Gündüz/Gece tema zamanlayıcısı**; **Sistem Tepsisi (Tray) hızlı menüsü (`glass-merkez --tray`)**.
- **Buzlu Cam & Blur:** Canlı KWin / Better Blur DX / ABI durumu, tek tıkla kur/güncelle/kaldır, **Hafif / Dengeli / Yoğun Cam** hazır profilleri, **Kvantum + Aurorae eşzamanlı opaklık** dahil 3 gruplu hizalı kaydırıcılar (her satırda varsayılan değer ve tekil `↺` sıfırlama) ve **GTK3/GTK4 buzlu cam** aç/kapat anahtarı.
- **Uygulama Listesi:** Listede olmayan bir GTK/Flatpak uygulamasına buzlu cam eklemek için **"Pencereye Tıklayıp Seç"** aracı. Listeye eklenen sınıflar artık hem bulanıklaştırılır hem de Tema Merkezi'ndeki **Ek cam uygulamaları** opaklığıyla saydam yapılır; OnlyOffice (`ONLYOFFICE`) ve ArtCraft (`ai.storyteller.artcraft-launcher`) varsayılan örneklerdir.
- **Güncelleme & Bakım:** KWin sürüm uyumsuzluğu veya GitHub'da yeni Glass Tema sürümü çıktığında üst uyarı bandı + masaüstü bildirimi (`glass-update-check.timer`, yeni sürüm başına tek bildirim), tek tıkla **KWin Eşitle / Kaynaktan Derle / Otomatik Derleme Hazırla** (`kwin-devel`), **GitHub'dan Güncelle**, **Kapat/Yeniden Başlat onay ekranı anahtarı (`confirmLogout`) + tek tık "Onay Ekranını Önizle"**, **KDE Ayar Yedekleme**, **Standart KDE Breeze'e Güvenli Geri Dönüş** ve onaylı **Oturumu Kapat** seçenekleri.
- **Sistem Bağımlılıkları (otomatik tarama):** Bakım sayfası `glass-bagimlilik` aracını çağırarak **eksik RPM paketlerini, eksik QML modüllerini (kurulu plasmoidlerin `import org.kde.*` satırlarından) ve gerekli araçları** kendisi bulur; tablo "Eksik / Kurulu" olarak listelenir ve **Eksikleri Kur** düğmesi yalnız eksikleri `pkexec` + `dnf5` ile kurar. Tarama sisteme yazmaz, paket kurmaz.
- **Hazır profillerde etkin profil:** Cam yoğunluğu kartında **`Etkin: Dengeli Cam`** rozeti hangi profilin yürürlükte olduğunu yazar; etkin profil düğmesi dolu arka plan + kalın çerçeveyle ayrışır (değerler hazır profillerden birine uymuyorsa `Etkin: Özel ayarlar`).
- **Hakkında:** Sürüm (kurulu git sha), Plasma/KWin sürümleri, arayüz bileşenleri, **GitHub deposu**, **sorun bildir** ve **info@kadirhamza.com** bağlantıları, sürüm bilgisini panoya kopyalama.

Terminalden hızlı geçiş için:

```bash
tema-degistir koyu
tema-degistir acik
tema-degistir alacakaranlik
tema-degistir toggle
```

---

## Başka Bir Dağıtımda (Arch / Ubuntu / Kubuntu / openSUSE) Kurulum

`./kur.sh --hepsi` artık **Fedora (`dnf5`), Arch (`pacman`), Ubuntu/Kubuntu/Debian (`apt-get`) ve openSUSE (`zypper`)** paket yöneticilerini tek tek dener ve yalnız **etkin** Plasma Login / SDDM giriş yöneticisini hedefler. Paketlerin tamamı kurulamazsa ana tema yine de uygulanır. İsteğe bağlı manuel bağımlılık listesi:
- `kvantum`, `breeze-gtk`, `python3-pyqt6`, `cava`, `gettext`, `qt6-websockets` (QML modülü dahil), `python-websockets`, `jetbrains-mono` fontu (`Anurati` ve `Poppins` fontları pakete dahildir)
- **AppGrid Launcher:** [`xarbit/plasma6-applet-appgrid`](https://github.com/xarbit/plasma6-applet-appgrid) — Fedora COPR / Arch AUR kaynağı **açık seçim** gerektirir; `--deps` bunları kendiliğinden etkinleştirmez (`--kontrol` elle komutu gösterir)
- **Fluent Orange Simgeler:** [`vinceliuice/Fluent-icon-theme`](https://github.com/vinceliuice/Fluent-icon-theme) (`./install.sh orange`, kurulum anındaki commit kaydedilir)
- **Bibata İmleçler:** [`ful1e5/Bibata_Cursor`](https://github.com/ful1e5/Bibata_Cursor/releases) (`Bibata-Modern-Classic` ve `Bibata-Modern-Ice`, sabit v2.0.7)
- **Fancy Tasks NG (Türkçe):** [`akdrhmz/FancyTasksNG` (`tr` dalı)](https://github.com/akdrhmz/FancyTasksNG/tree/tr), kurulum anındaki commit'e sabitlenir

---

## Yerel Değişiklikleri GitHub'a Yedekleme

```bash
./yedekle.sh
git add -A && git commit -m "Tema güncellemesi" && git push
```

---

## Lisans & Katkı

Bu depo herkese açıktır: **kurup kullanabilir, kendi sistemine uyarlayabilir, çatalayabilirsin.** Ticari yeniden dağıtım/satış için önce [`info@kadirhamza.com`](mailto:info@kadirhamza.com) ile iletişime geç.

- Hata ve öneriler: [GitHub Issues](https://github.com/akdrhmz/kde-glass-theme/issues)
- Paket içindeki üçüncü taraf bileşenler (Better Blur DX — `xarblu/kwin-effects-better-blur-dx`, AppGrid, Fluent ikonlar, Bibata imleçler, Fancy Tasks NG, KDE Plasma bileşenleri) kendi lisansları altındadır.
- Garanti verilmez: kurulum öncesi `./yedekle.sh` ile ayarlarını yedekle.

---

## Sürümleme

Sürüm numarası kökteki [`VERSION`](VERSION) dosyasında tutulur ve **SemVer** kuralıyla artırılır:

| Artırım | Ne zaman? | Örnek |
| :--- | :--- | :--- |
| **patch** (`x.y.Z`) | Hata düzeltmesi, metin/çeviri, küçük görsel rötuş | `1.0.0 → 1.0.1` |
| **minor** (`x.Y.0`) | Yeni özellik, yeni ekran/düğme — geriye uyumlu | `1.0.1 → 1.1.0` |
| **major** (`X.0.0`) | Kurulum/yapılandırma biçimini bozan değişiklik | `1.1.0 → 2.0.0` |

```bash
./surum-artir.sh patch            # yalnız VERSION dosyasını artırır
./surum-artir.sh minor --commit "Yeni özellik: ..."   # artırıp commit eder
```

- `kur.sh` bu dosyayı `~/.local/state/glass-theme/version` konumuna kopyalar; Glass Tema Merkezi sürümü **başlıkta, Hakkında sayfasında ve güncelleme kartında** yalnız numara olarak (`1.0.0`) gösterir.
- `glass-guncelleme-kontrol` GitHub'daki `VERSION` dosyasını okuyup yeni sürüm bildirimini numarayla verir (`Glass Tema güncellemesi mevcut (1.1.0)`).
- Commit takibi ayrıca sürer: güncelleme gerekip gerekmediği git commit karşılaştırmasıyla belirlenir; sürüm numarası yalnız okunabilirlik ve iletişim içindir.
