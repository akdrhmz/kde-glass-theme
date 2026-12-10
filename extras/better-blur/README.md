# Opsiyonel Modül: Glass Better Blur DX (`better-blur`)

Bu modül **tamamen isteğe bağlıdır** — varsayılan `./kur.sh` veya `./kur.sh --hepsi` ile kurulmaz.

KDE Plasma 6'da **Dolphin, Konsole, Kate, Ark** gibi klasik Qt Widgets uygulamaları Kvantum üzerinden doğrudan buzlu cam olur; ancak **Sistem Ayarları, Keşfet, Sistem Gözlemcisi, Bilgi Merkezi, Elisa** gibi QML/Kirigami uygulamaları, **KCalc**'ın stil uygulanmış ekranı ve **Firefox / Edge** tarayıcıları standart KWin bulanıklaştırmasını kullanmaz.

Bu modül **`kwin-effects-better-blur-dx`** + güvenli KWin pencere kurallarıyla bu uygulamaları da görsel kaliteyi bozmadan buzlu cama kavuşturur ve **KWin güncellendiğinde otomatik kontrol/yenileme** sağlar.

## Kurulum (Seçimli)

```bash
./kur.sh --blur          # depo etkinleştirmez: kurulu paket veya doğrulanmış kaynak revizyonu
./kur.sh --blur-copr     # Fedora COPR deposunu yalnız bu açık seçimle etkinleştirir
# veya doğrudan:
./extras/better-blur/glass-blur kur [--copr|--kaynak]
```

Varsayılan `glass-blur kur` akışı **hiçbir depo etkinleştirmez**. COPR yalnız `--copr` (veya `./kur.sh --blur-copr`) ile açılır; aksi halde uyumlu kaynak revizyonu aranır, bulunamazsa standart KWin Blur korunur.

## Yönetim Komutları

| Komut | Ne Yapar? |
| :--- | :--- |
| `glass-blur kur [--copr\|--kaynak]` | Better Blur DX (COPR, doğrulanmış kaynak revizyonu), KWin kuralları, Firefox cam üst barı ve systemd KWin izleyiciyi kurar. Varsayılan akış depo etkinleştirmez; COPR yalnız `--copr` ile açılır. Kaynak derleme geçici `DESTDIR` dizinine kurulur, `.so` çıktısı doğrulanmadan canlı eklenti değiştirilmez |
| `glass-blur durum` | KWin sürümü/varyantı, COPR ABI uyumu, Qt6 eklenti kökü, canlı efekt ve izleyici durumunu gösterir |
| `glass-blur guncelle` | KWin güncellendiğinde önce kurulu COPR paketini dener. Gerekirse COPR paketini yeniler veya doğrulanmış kaynak revizyonunu derler. Efekt yüklenemezse standart Blur'a döner |
| `glass-blur derleme-hazirla` | Fedora'da `kdecoration-devel` (CMake `KDecoration3`) dahil eksik derleme paketlerini kurar |
| `glass-blur sinif-ekle <wmclass>` | Özel bir GTK/Flatpak uygulamasını Better Blur DX listesine ekler (`sinif-cikar` ile kaldırılır) |
| `glass-blur kaldir` | Tüm kuralları, izleyiciyi, GTK blur katmanını ve Firefox CSS ekini temizleyip standart KWin Blur'a döner |

## Kapsanan ve Hariç Tutulan Uygulamalar

- **Sistem uygulamaları (aktif `%80`, pasif `%74` + force blur):** Sistem Ayarları (`systemsettings`), tekil ayar modülleri (`kcmshell6`), Keşfet (`org.kde.discover`), Sistem Gözlemcisi (`org.kde.plasma-systemmonitor`), Bilgi Merkezi (`org.kde.kinfocenter`), Hoş Geldiniz (`org.kde.plasma-welcome`), Elisa (`org.kde.elisa`), KCalc (`org.kde.kcalc`).
- **Tarayıcılar (aktif `%94`, pasif `%88` + force blur):** Firefox (+ yarı saydam cam üst sekme/adres çubuğu) ve Microsoft Edge Beta — web sayfaları ve videolar bozulmadan hafif cam hissi verir.
- **GTK3 & GTK4 / Libadwaita uygulamaları (CSS arka plan saydamlığı + force blur):** Flatseal, Bottles, Extension Manager, Mission Center, Resources, GNOME Disks, Nautilus, Text Editor, Calculator, GIMP, Inkscape, LibreOffice, Pavucontrol vb. — pencere opaklığını düşürmeden yalnızca arka planı buzlu cam yapar (metin/simgeler `%100` net kalır) ve dış CSD gölge halelerini temizler. Listede olmayan herhangi bir GTK/Flatpak uygulaması için: `glass-blur sinif-ekle <wmclass>`.
- **Kvantum'a bırakılanlar (çifte saydamlık yok):** Dolphin, Konsole, Kate, Ark, Partition Manager.
- **Hariç tutulanlar (görüntü bozulmasın diye):** Haruna, Gwenview, Okular, Spectacle.

## KWin Güncelleme Otomasyonu

`glass-blur-watch.path` (etkin KWin binary'sini, oturuma göre `kwin_wayland` veya `kwin_x11` yolunu izler) + `glass-blur-watch.service` oturum servisi arka planda çalışır:
- KWin güncellendiğinde yeni sürüm ile `kwin-effects-better-blur-dx` uyumluysa otomatik eşitler, **efektin gerçekten yüklendiğini doğrular** ve bildirim verir.
- COPR geride kaldıysa **kendiliğinden derleme yapmaz** ve hareketli `main` dalını çekmez; yalnız açıkça pinlenen (`GLASS_BLUR_REV`) veya upstream README'sinde KWin sürümünü desteklediği doğrulanan revizyonlar derlenebilir.
- Uyumlu sürüm yoksa masaüstünde blur tamamen kaybolmasın diye **geçici olarak standart KWin Blur'a güvenli dönüş** yapar ve seni bildirimle uyarır.
- Eklenti dosyası bulunup efekt yüklenemezse GTK/Firefox şeffaflığı ve başarı kaydı yazılmaz; önceki ayarlar ve yerleşik Blur geri getirilir.

`./kur.sh --blur` ve `glass-blur kur` kurulu uyumlu RPM paketini kullanabilir veya kaynaktan derleyebilir. COPR deposunu etkinleştirmek için açıkça `glass-blur kur --copr` seçilir.
