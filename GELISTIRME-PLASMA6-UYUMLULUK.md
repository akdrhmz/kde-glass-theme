# KDE Glass Theme · Plasma 6 uyumluluk çalışması

Bu dosya OpenCode içinde DeepSeek V4.1 Flash 1017 için uygulama görevidir. Repo kökünden çalış. Kullanılabilecek istek:

> GELISTIRME-PLASMA6-UYUMLULUK.md dosyasını oku. Mevcut değişikliklerimi koru. Aşamaları sırayla uygula, her aşamanın kabul ölçütlerini çalıştırabildiğin kontrollerle doğrula ve sonucu dosya yolları, test komutları ve kalan ortam testleriyle raporla.

## Hedef ve sınırlar

Plasma 6 çalışan bir Linux oturumunda Glass ana teması kurulabilsin. Eksik isteğe bağlı özellikler açıkça raporlansın ve ana tema çalışmaya devam etsin. Hedef dağıtımlar Pardus, Debian 13, Plasma 6 kullanan Kubuntu/Ubuntu türevleri, Fedora KDE, Arch ve openSUSE. Pardus 25.2 Server üzerine sonradan eklenen minimal Plasma 6, kurucunun eksik masaüstü bileşenleriyle nasıl davrandığını sınamak için verilen varsayımsal bir örnektir. Kullanıcının mevcut kurulumu veya erişilebilir bir test makinesi olarak varsayma. Bu senaryonun gerçek oturum testi, uygun bir VM hazırlanabilirse doğrulanabilir. Wayland ve X11'i oturum bazında ayrı değerlendir. Bilinmeyen dağıtımda kullanıcı düzeyi temel işlemler, gerekli araçlar varsa kullanılabilsin. Paket önerileri doğrulanabilen dağıtımlarla sınırlı kalsın.

Plasma 5, Plasma'sız sistem ve GUI oturumu olmayan SSH/TTY için açıklayıcı teşhis ve güvenli çıkış sağla. Bu çalışmanın kapsamı tema kurucusu ve ona bağlı mevcut entegrasyonlar. Plasma portu, KDE kurulumu, paket deposu değiştirme, dağıtım yükseltme, ses altyapısı veya giriş yöneticisi değiştirme, yeni tasarım ve genel kod temizliği kapsam dışı. Var olan Türkçe CLI seçenekleri, tema modları, paket kimlikleri ve kullanıcı ayarları için geriye uyumluluğu koru. Üretim makinesinde kurulum, panel uygulama, greeter değişikliği veya oturum yeniden başlatma ile test yapma. Bunları VM veya ayrı test hesabında doğrula.

## Depo taramasında bulunanlar

Başlangıç noktası `ac1334e`. Satırlar bu revizyona göre. Çalışmaya başlamadan önce `git status --short` ile mevcut değişiklikleri gör.

| Öncelik ve konum | Gözlem ve etkisi |
| --- | --- |
| P0 · [kur.sh](kur.sh#L11) | Sürüm, grafik oturum, EUID ve temel araç kontrolü yapılmadan dosyalar yazılıyor. Eksik `--mod` argümanı `shift 2` ile kesiliyor. Geçersiz mod ise kurulumun sonuna kadar ulaşabiliyor. |
| P0 · [kur.sh](kur.sh#L78) | Sabit kaynak dizininden bütün Plasma shell paketi kopyalanıyor. Yerel hedef sahipliği kontrol edilmeden siliniyor. Başarısız kopya veya güncel olmayan yerel shell, logout dışındaki içerikleri de etkileyebilir. |
| P0 · [kur.sh](kur.sh#L260) | Paket yöneticisi yalnız komut varlığıyla seçiliyor. `pkexec` veya auth agent olmayan minimal sistemler için yol yok. APT, pacman ve zypper hataları yutuluyor; Fedora dalı `set -e` ile kurulumu kesebiliyor. Bir eksik isteğe bağlı paket tek toplu işlemi bozabiliyor. Paketler dosya yazımlarından sonra ele alınıyor. |
| P0 · [kur.sh](kur.sh#L278) | İsteğe bağlı Fluent, Bibata ve FancyTasksNG indirmeleri ortak sabit geçici yollar kullanıyor. Ağ/indirme hatası ana kurulum akışını kesebiliyor. Flatpak dalı varsayılan bir KDE runtime dalı tahmin ediyor ve tüm kullanıcı uygulamalarına override uyguluyor. |
| P0 · [kur.sh](kur.sh#L313), [glass-login-uygula](bin/glass-login-uygula#L204) | `--login` ana tema uygulanmadan çalışıyor. Yetki iptali kurulumu yarıda kesebilir. Otomatik greeter seçiminde kurulu komut/dizin etkin yöneticiyle karıştırılabilir. Root aşaması sistem temalarını ve bazı greeter dosyalarını değiştiriyor. |
| P0 · [panel-duzeni-kur.js](configs/panel-duzeni-kur.js#L60), [kur.sh](kur.sh#L324) | Mevcut paneller kaldırılıyor. AppGrid/FancyTasksNG her dağıtımda bulunmayabilir. Sabit bekleme ve yutulan D-Bus hataları, bozuk veya eksik panel oluşsa da başarı çıktısına yol açabilir. |
| P1 · [tema-degistir](bin/tema-degistir#L118) | Kvantum, Fluent ve Bibata ayarları kurulu oldukları doğrulanmadan seçiliyor. Renk uygulama hatası gizleniyor. Dekorasyon aracı Fedora tipi `/usr/libexec` yoluna bağlı. Qt6 D-Bus keşfi kurucu ve birden fazla yardımcıda tekrarlanıyor. |
| P1 · [kur.sh](kur.sh#L137), [Kurve QML](plasmoids/luisbocanegra.audio.visualizer/contents/ui/components/ProcessMonitorFallback.qml) | PipeWire parçaları koşulsuz kopyalanıp hizmet yeniden başlatılmaya çalışılıyor. Kurve'nin CAVA girdisi ile QML WebSockets ve Python WebSockets fallback bağımlılıkları ayrı doğrulanmalı. PulseAudio'da PipeWire kuralı etkisiz. |
| P1 · [glass-blur](extras/better-blur/glass-blur#L119), [kaynak derleme](extras/better-blur/glass-blur#L346) | RPM/Fedora ve `kwin_wayland` öncelikli, Qt6 ve CMake yolları sabit. Derleme hareketli upstream dalını çekiyor. Bazı fonksiyonlar `if` içinde çağrılıyor; Bash bu bağlamda `errexit` davranışını bastırabildiği için kritik komutlar açık dönüş kontrolü gerektiriyor. |
| P1 · [glass-blur](extras/better-blur/glass-blur#L423), [izleyici](extras/better-blur/systemd/glass-blur-watch.path), [Tema Merkezi](bin/glass-merkez#L1833) | Efekt yüklemesi doğrulanmadan Blur ayarları, GTK/Firefox CSS ve durum kaydı yazılıyor. İzleyici yalnız sabit Wayland binary yolunu izliyor; otomatik derleme ortak geçici log yoluna yazıyor. Merkez ayrıca Fedora tipi geliştirme dosyası kontrolü yapıyor. |
| P1 · [kur.sh](kur.sh#L88), [masaüstü başlatıcısı](bin/glass-merkez.desktop), [systemd birimleri](extras/systemd) | HOME metni sed, JS ve Desktop Entry gibi farklı biçimlere doğrudan gömülüyor. Boşluk ve özel karakterler ile özel XDG yollarında kurucu, başlatıcı, timer ve yardımcılar ayrışabilir. |

Pardus'un resmî 25.2 duyurusu Server ve Debian 13.5 tabanı için kanıt sağlar. Kurulu Plasma ile depodaki paketlerin gerçek durumu hedef makinede ölçülmeli. Tarama sırasında Better Blur DX upstream README'si 6.5–6.7 listeliyor, X11 için güncel kaynakta `-DBBDX_X11=ON` istiyor ve KWin sürümüne tam eşleşme gerektiğini belirtiyor. Bu liste zamanla değişir. Debian 13 veya Pardus'ta tema desteğini Better Blur DX desteğine bağlama.

## 1 · Ön kontrol ve salt okunur teşhis

- Argümanları başta doğrula. `--help` her ortamda çalışsın. `--kontrol` tek başına çalışan, paket kurmayan, dosya yazmayan ve servis başlatmayan teşhis olsun. Kurulumla birlikte verilirse kullanım hatası dönsün.
- Plasma sürümünü ilgili `plasmashell` üzerinden ölç. Çıktıyı ve komut başarısını doğrula. Plasma 5, eksik/okunamayan sürüm, root, eksik zorunlu araç ve grafik Plasma oturumu bulunmaması ilk dosya yazımından önce anlaşılır biçimde bildirilsin. Oturum değerlendirmesinde kullanıcı D-Bus, Plasma servis sahipliği ve oturum bilgisi birlikte kullanılsın. Teşhis TTY/SSH'de de rapor üretsin.
- Distro için `/etc/os-release` içindeki ID ve ID_LIKE değerlerini esas al ve paket yöneticisinin gerçekten kullanılabildiğini kontrol et. Plasma veya Qt sürümünü bu kimlikten türetme. KF6 araçları, Qt6 yardımcıları ve D-Bus çağrıları için mevcut kopyaları gözden geçir. Minimal sistemde PATH dışında paketle gelen Qt6 araçlarını da doğrulanmış keşif yollarıyla bul.
- Teşhis dağıtım, mimari, Plasma, KWin, aktif Wayland/X11 ve kullanıcı D-Bus durumunu; zorunlu komutları; Qt6 Kvantum, PyQt6, CAVA, QML ve Python WebSockets, ses sunucusu/backend, simge ve imleç teması, greeter, kullanıcı systemd, shell override ve Blur durumunu göstersin. Dosya varlığı, çalışabilirlik ve aktiflik farklı durumlar. Paket adlarını hedef profilden göster, bilinmeyen yerde eksik yeteneğin adını yaz.
- Komut sözleşmesi için önerilen dönüşler: 0 temel gereksinimler sağlanıyor, 1 temel gereksinim eksik/uyumsuz, 2 kullanım hatası. İsteğe bağlı eksikler rapora girsin ve temel sağlık kodunu değiştirmesin. `glass-blur kontrol` mevcut izleyici işidir ve değişiklik yapabilir. Teşhis için salt okunur Blur sorgusu kullan.

## 2 · Temel kurulum ve isteğe bağlı adımlar

- Ana temanın gerçekten kullandığı komutları çağrı zincirinden çıkar. Gerekli ile isteğe bağlıyı ayır. Paket profillerini Pardus/Debian/Kubuntu için APT, Fedora için DNF/DNF5, Arch için pacman ve openSUSE için zypper üzerinden doğrula. Depo adayı olmayan paketi ayrı raporla. Arch'ta yalnız paket veritabanı güncelleyerek kısmi yükseltme oluşturma. Salt okunur/immutable sistemde manuel kurulum yolunu göster.
- Tema kurulumu normal kullanıcıyla çalışsın. Yetki yükseltmeyi yalnız istenen paket ve greeter işlemi için kullan. Grafik yetkilendirme mevcutsa mevcut yolu koru, minimal sistem için uygun terminal yolu veya elle çalıştırılacak açık komut öner. İptal ve hata durumlarını ayrı raporla. COPR/AUR gibi kaynakları etkinleştirmek ayrı ve açık bir seçim gerektirsin.
- Temel hazırlığı önce yap. Paket/indirme ve asset doğrulamasını ilgili yazımdan önce tamamla. İsteğe bağlı paket, ağ, Flatpak, GTK, ikon, imleç veya uygulama yoksa ilgili özelliği atla veya var olan kullanılabilir ayarı koru. Yalnız kurulduğu doğrulanan temayı seç. Haruna, AppGrid ve Flatpak ana temayı engellemesin. İndirme için `mktemp`, açık hata kontrolü ve temizleme kullan. Kullanıcı düzeyi çalıştırılan uzaktaki kurulum kodunu doğrulanabilir sürüme bağla. Global Flatpak override ve sahte runtime dalı tahminini uyumluluk gereksinimi sayma.
- `--panel` öncesi kullanıcı düzenini yedekle, gerekli eklenti kimliklerini kontrol et ve mevcut paneli kaldırmadan yeni düzenin kurulabilirliğini doğrula. AppGrid veya FancyTasksNG yoksa mevcut uyumlu yerleşik alternatif ya da paneli pas geçme yolu seç. İkinci çalıştırma panel çoğaltmamalı. D-Bus hazır oluşunu sınırlı süreyle kontrol et. Sistem genelinde veya GUI yokken Plasma yeniden başlatma yapma.
- Etkin giriş yöneticisini güvenilir servis bilgisiyle çöz. `--login` yalnız desteklenen ve etkin greeter'a çalışsın. SDDM/Plasma Login yoksa ana tema başarıyla sürsün. Mevcut greeter ayarlarını koru, gerekli yedeği al ve açıkça seçilmedikçe Polkit otomatik eşitleme kurma. Mevcut greeter daemon'unu yeniden başlatma. `--hepsi` ve diğer eski seçeneklerin anlamını yardım metninde koru.
- PipeWire parçalarını yalnız uygun ses sunucusu ve özellik için kur. CAVA'nın aktif backend ile giriş alabildiğini doğrula; PulseAudio veya sessiz sistemde tema çalışsın. Kullanıcı systemd yöneticisine erişilemiyorsa ilgili timer/izleyici atlanmalı. Kişisel yapılandırma, KDE araçları, başlatıcılar ve yeni yardımcılar aynı etkin kullanıcı dizinlerini kullanmalı. XDG yolu değişikliği yapıyorsan mevcut HOME tabanlı kurulum ve taşıma davranışını kapsayan test ekle.
- Sonuçta ana kurulum ve istenen her isteğe bağlı adımın durumu görülsün. Örneğin tema uygulanmış, Blur atlanmış ve greeter yetkisi iptal edilmiş olabilir. Mevcut Tema Merkezi ve zamanlı tema bu davranışla uyumlu kalsın. Gerekli komut hatalarını topluca `|| true` ile örtme.

## 3 · Logout shell kopyasının güvenli yenilenmesi

- Önce hedef Plasma sürümlerinin desteklediği bir logout tema mekanizması varsa doğrula. Tam kopya gerekiyorsa sistem XDG veri arama yollarından gerçek shell kaynağını bul; kullanıcı override'ını kaynak olarak seçme.
- Kullanıcının etkin yerel shell'ini sahiplik kaydı olmadan değiştirme. Önceki kurucudan kalma işaretsiz klasörü yalnız doğrulanabilir Glass içeriğiyle ayırt edebiliyorsan yedekli taşı; belirsizse koru ve uyar. Paket dışına bakan sembolik bağlar kullanma.
- Kaynak sürümü/içerik kimliği ve Glass logout içeriği değiştiğinde yeni ağacı aynı dosya sistemindeki staging dizininde hazırla ve doğrula. Eski kopyanın yedeğini ve değişim anındaki hata için geri dönüşü tut. Aynı anda gelen iki yenileme birbirine müdahale etmesin. Kaynak yoksa veya yeni ağaç geçersizse kullanıcı klasörüne dokunma; Glass'a ait bayat override için güvenli upstream'e dönme yolunu tanımla.
- Bir defalık yeniden kurulumla sınırlama. Kurulum ve sonraki grafik oturumda sürüm kontrolü olsun, kullanıcı systemd yoksa hafif kullanıcı oturum mekanizması kullanılabilsin. Yenileme paket kurmasın, ağ kullanmasın veya canlı Plasma'yı yeniden başlatmasın. Shell zaten yüklenmişse değişikliğin sonraki oturumda görünme durumunu bildir.

## 4 · Better Blur DX taşınabilirliği

- Aktif oturumun KWin binary'sini esas al. X11 ve Wayland paketleri birlikte kuruluysa doğru varyantı seç. Sürümle beraber mümkün olduğunda dağıtım paket revizyonunu ve mimariyi kaydet. KWin çalışma sürümü ve diskteki paket geçici olarak farklıysa yeniden oturum bekleme durumu üret.
- Qt6 plugin kökünü `qtpaths6 --plugin-dir` ya da eşdeğer doğrulanmış Qt6 sorgusundan çöz. CMake/KDEInstallDirs ile gerçek kurulum çıktısını teyit et. Kullanıcı dizinine dosya kopyalamak tek başına KWin'in onu tarayacağı anlamına gelmez. Plugin/KCM yollarını, staging çıktısını ve oturumda görünürlüğü ayrı doğrula. Uygun olmayan hostta standart Blur ile sürdür.
- APT ve pacman derleme bağımlılıklarını seçilen upstream revizyonunun CMake gereksinimleri ve gerçek depo adaylarıyla karşılaştır. Fedora RPM eşleşmesini ve openSUSE yolunu aynı yetenek kontrolüne bağla. COPR yalnız uygun Fedora hedefine, ilgili oturum varyantına ve açık seçime bağlı olsun. Pacman'da AUR paketini resmî paket gibi yükleme.
- Hareketli `main` yerine doğrulanmış sürüm/commit ve KWin varyant eşleşmesi kullan. Eski Plasma/KWin sürümünde doğrulanmış revizyon yoksa standart Blur'a dön. Mevcut upstream'in X11 CMake seçeneğini seçilen revizyonda doğrula. Derleme işlemlerinde açık hata kontrolü, özel çalışma dizini ve kilitleme kullan. Staging tamamlanmadan çalışan eklentiye dokunma.
- Eklenti dosyası ile başarılı efekt yüklemesini ayır. Aktif efekt doğrulanmadan kalıcı GTK/Firefox şeffaflığı veya başarı kaydı oluşturma. Yükleme başarısızlığında veya ABI uyumsuzluğunda önceki ayarları ve uygulanabilir yerleşik Blur'u geri getir. KWin'in yeniden oturum gerektirdiği durum açıkça bekliyor olarak gösterilsin.
- İzleyici gerçek KWin yolu veya güvenli paket/sürüm kontrolü ile çalışsın. Arka plan kontrolü root veya paket deposu değişikliği istemesin, hareketli upstream'i kendiliğinden derlemesin ve eşzamanlı manuel işlemi bozmasın. Tema Merkezi durum ve derleme yolu için CLI ile aynı kaynağı kullansın. Mevcut `glass-blur durum|kur|kontrol|guncelle|kaldir|derleme-hazirla` çağrılarını koru.

## Kabul ve test matrisi

| Senaryo | Beklenen sonuç |
| --- | --- |
| Varsayımsal VM senaryosu · Pardus 25.2 Server + sonradan kurulan minimal Plasma 6, önce Wayland, varsa ayrıca X11 | Kurulu Plasma ve etkin oturum tespit edilir. SDDM/Plasma Login, auth agent, AppGrid ve diğer ekstralar teker teker yokken teşhis çalışır. Gerekli araçlar varsa temel tema uygulanır. Sistem greeter ve paket kaynakları korunur. |
| Debian 13; Plasma 6 kullanan bir Kubuntu; Fedora KDE; Arch; openSUSE | Profil ve paket adayı uygun. Ana tema ve üç mod çalışır. Mevcut panel, başka tema ve XDG ayarları korunur. Blur ve greeter için dağıtım/oturum bazında ayrı sonuç kaydedilir. |
| Debian 12 veya Kubuntu 24.04 üzerinde Plasma 5; KDE'siz Pardus Server; root; SSH/TTY | Teşhis açıklayıcı. Kurulum çalıştırıldığında HOME, yapılandırma, paket ve servis durumu değişmez. |
| Eksik komut veya paket, yetki iptali, ağ yok, yanlış parametre, Qt5/Qt6 birlikte, özel karakterli HOME | Yanlış veya yarım işlem raporlanır; ilgili olmayan özellikler etkilenmez. `--help` ve `--kontrol` çalışır. |
| PipeWire, PulseAudio ve ses sunucusu yok; kullanıcı systemd yok | Visualizer ve ses düzenlemesi uygun duruma göre çalışır/atlanır. Ana kurulum tamamlanır. |
| Mevcut özel shell, eski Glass shell, kaynak Plasma güncellemesi ve kopya hatası | Kişisel override korunur. Glass kopyası bir kez yenilenir. Kesinti sonrası önceki sağlam yapı veya sistem shell'i erişilebilir kalır. Lock screen ve logout greeter ayrı sınanır. |
| Uyumlu Blur, uyumsuz KWin revizyonu, derleme/configure hatası, dosya var ama efekt yüklenmiyor | Durum doğru raporlanır, standart Blur/önceki görünüm korunur veya geri yüklenir. Doğrulanmış eklenti için KWin yükseltmesi sonrasında yeniden oturum senaryosu test edilir. |
| Kurulumu tekrarlama, yarıda kesme ve iki eşzamanlı yenileme | Kullanıcı dosyaları korunur. Yinelenen panel/kural/unit oluşmaz. Bir sonraki çalışma toparlanabilir. |

Önce Bash sözdizimi, değişen Python dosyaları için AST/derleme, ShellCheck ve `git diff --check`. Ardından geçici HOME/XDG ve sahte komutlar ile ön kontrol, exit kodu, paket profili, başarısızlık ve tekrar koşularını doğrula. `--kontrol`, `--help` ve reddedilen kurulum yollarında geçici dosya ağacının ve sahte paket/D-Bus/systemd çağrı kayıtlarının yazım yapılmadığını göstermesini sağla. Gerçek oturum, QML, KWin efekt yüklemesi, panel, ses yakalama ve greeter sonuçları VM/ayrı test hesabındaki testlere bağlı. Rapor her dağıtım ve özellik için kanıtı, test edilmeyenleri ve kalan elle doğrulamaları içersin. README ile `--help` metnini uygulanan davranışa göre güncelle.

Bu ön taramada Fedora çalışma ortamında kurucu ve yardımcılar için Bash/Python sözdizimi, temel Bash giriş noktalarında `shellcheck --severity=error` ve `./kur.sh --help` geçti. Tema kurulumu, Pardus VM, gerçek KWin efekt yüklemesi ve greeter testi bu taramada çalıştırılmadı.

## Başvuru kaynakları

- [Pardus güncel sürüm](https://www.pardus.org.tr/surumler/) · [25.2 sürüm notları](https://pardus.org.tr/en/pardus-25-2-release-notes/) · [Pardus paket izleyici](https://tracker.pardus.org.tr/)
- [Debian 13 Plasma Workspace kaynak paketi](https://packages.debian.org/tr/source/trixie/plasma-workspace)
- [Better Blur DX upstream, destek ve derleme](https://github.com/xarblu/kwin-effects-better-blur-dx#supported-plasma-releases)
