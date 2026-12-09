// KDE Plasma 6 Glass Masaüstü & Panel Düzeni Betiği
// Çalıştırma: ./kur.sh --panel
//
// Güvenlik kuralları:
//  - Mevcut paneller, yeni düzen kurulabilirliği doğrulanmadan kaldırılmaz.
//  - İkinci çalıştırma panel çoğaltmaz; Glass düzeni zaten varsa yalnız duvar kağıdı/saat denetlenir.

var homeDir = "__HOME__";
var wallpaperUrl = homeUrl("/Pictures/Wallpapers/hummingbird-lily-clean.jpg");
var runToken = "__GLASS_PANEL_TOKEN__";
var backupPath = "__GLASS_PANEL_BACKUP__";

function homeUrl(suffix) {
    return "file://" + (homeDir + suffix).split("/").map(encodeURIComponent).join("/");
}

function completionWidget(panel) {
    var widgets = panel.widgets();
    for (var i = 0; i < widgets.length; i++) {
        if (widgetType(widgets[i]) === "org.kde.plasma.digitalclock") {
            return widgets[i];
        }
    }
    return null;
}

function markPanel(panel) {
    var clock = completionWidget(panel);
    clock.currentConfigGroup = ["General"];
    clock.writeConfig("glassPanelRun", runToken);
}

function widgetType(widget) {
    try {
        return widget && widget.type ? String(widget.type) : "";
    } catch (e) {
        return "";
    }
}

function panelWidgetTypes(panel) {
    var types = [];
    try {
        var widgets = panel.widgets();
        for (var i = 0; i < widgets.length; i++) {
            types.push(widgetType(widgets[i]));
        }
    } catch (e) {
        // Panel okunamadıysa boş liste döndür.
    }
    return types;
}

function containsType(types, type) {
    for (var i = 0; i < types.length; i++) {
        if (types[i] === type) {
            return true;
        }
    }
    return false;
}

function isGlassPanel(panel) {
    var types = panelWidgetTypes(panel);
    if (!containsType(types, "org.kde.plasma.systemtray") || !containsType(types, "org.kde.plasma.digitalclock")) {
        return false;
    }
    // Yalnız bu betiğin daha önce başarıyla kurduğu panel Glass sayılır.
    // Eski/jetonu olmayan bir paneli tahminle "zaten kurulu" kabul etmeyiz.
    var clock = completionWidget(panel);
    if (!clock) {
        return false;
    }
    clock.currentConfigGroup = ["General"];
    return clock.readConfig("glassPanelRun", "") !== "";
}

// 1) Masaüstü duvar kağıdı ve sağ üst Anurati Türkçe saat
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", wallpaperUrl);

    if (i === 0) {
        var hasClock = false;
        var wlist = d.widgets();
        for (var j = 0; j < wlist.length; j++) {
            if (widgetType(wlist[j]) === "org.kde.plasma.bettermodernclock") {
                hasClock = true;
                break;
            }
        }
        if (!hasClock) {
            var geom = (typeof screenGeometry === "function") ? screenGeometry(d.screen) : null;
            var screenW = (geom && geom.width > 0) ? geom.width : 1920;
            var clockW = Math.min(560, Math.max(360, screenW - 40));
            var rightMargin = Math.round(screenW * 0.125);
            var clockX = Math.max(20, screenW - clockW - rightMargin);
            var clock = d.addWidget("org.kde.plasma.bettermodernclock", clockX, 28, clockW, 145);
            if (clock) {
                clock.currentConfigGroup = ["Appearance"];
                clock.writeConfig("fontFamilyDay", "Anurati");
                clock.writeConfig("fontFamilyDate", "Poppins");
                clock.writeConfig("fontFamilyTime", "Poppins");
                clock.writeConfig("day_font_size", 56);
                clock.writeConfig("date_font_size", 16);
                clock.writeConfig("day_letter_spacing", 10);
                clock.writeConfig("date_letter_spacing", 4);
                clock.writeConfig("day_font_color", "#f5d8c8");
                clock.writeConfig("date_font_color", "#f5dcd0");
                clock.writeConfig("time_font_color", "#f5dcd0");
                clock.writeConfig("date_format", "dd MMMM yyyy");
                clock.writeConfig("show_day", true);
                clock.writeConfig("show_date", true);
                clock.writeConfig("show_time", false);
                clock.writeConfig("use_local_day_name", true);
                clock.writeConfig("use_local_date_name", true);
                clock.writeConfig("use_24_hour_format", true);
                clock.writeConfig("useSystemShadow", true);
            }
        }
    }
}

// 2) Mevcut Glass paneli varsa yeniden oluşturma
var oldPanels = panels();
var glassPanel = null;
for (var pIdx = 0; pIdx < oldPanels.length; pIdx++) {
    if (isGlassPanel(oldPanels[pIdx])) {
        glassPanel = oldPanels[pIdx];
        break;
    }
}

var result = "GLASS_PANEL_UNKNOWN";
if (glassPanel) {
    markPanel(glassPanel);
    print("Glass panel zaten kurulu; yeni panel oluşturulmadı.");
    result = "GLASS_PANEL_EXISTS";
} else {
    if (oldPanels.length && !backupPath) {
        throw new Error("Mevcut panel düzeninin yedeği bulunamadı.");
    }
    // Yeni paneli önce kur; temel bileşenler eklenemezse mevcut paneller korunur.
    var panel = new Panel();
    try {
        panel.location = "bottom";
        panel.height = 42;
        panel.floating = true;
        panel.opacity = "translucent";

        var requiredOk = true;

        // Sol: AppGrid Launcher (yoksa AndromedaLauncher / Kickoff)
        var launcher = panel.addWidget("dev.xarbit.appgrid.panel");
        if (!launcher) {
            launcher = panel.addWidget("AndromedaLauncher");
        }
        if (!launcher) {
            launcher = panel.addWidget("org.kde.plasma.kickoff");
        }
        if (!launcher) {
            requiredOk = false;
        } else {
            launcher.currentConfigGroup = ["General"];
            launcher.writeConfig("useCustomButtonImage", true);
            launcher.writeConfig("customButtonImage", "kt-start");
            launcher.writeConfig("startWithFavorites", true);
        }

        // Sol: Canlı Pastel Ses Görselleştirici + MPRIS + Senkronize Şarkı Sözleri
        var viz = panel.addWidget("luisbocanegra.audio.visualizer");
        if (viz) {
            viz.currentConfigGroup = ["General"];
            viz.writeConfig("visualizerStyle", 0);
            viz.writeConfig("barWidth", 3);
            viz.writeConfig("barGap", 5);
            viz.writeConfig("centeredBars", true);
            viz.writeConfig("roundedBars", true);
            viz.writeConfig("hideWhenIdle", false);
            viz.writeConfig("length", 190);
            viz.writeConfig("monstercat", true);
            viz.writeConfig("noiseReduction", 76);
            viz.writeConfig("framerate", 60);
            viz.writeConfig("barColors", JSON.stringify({
                enabled: true,
                lightness: 0.65,
                saturation: 0.65,
                alpha: 0.90,
                systemColor: "highlightColor",
                systemColorSet: "Window",
                custom: "#e5966a",
                list: ["#f6e0b5", "#f2c29b", "#e5966a", "#e0867a", "#d88ca8", "#b89cd8", "#a4c4e4"],
                reverseList: false,
                followColor: 0,
                saturationEnabled: false,
                lightnessEnabled: false,
                sourceType: 2,
                smoothGradient: true,
                colorsOrientation: 0,
                image: { source: "", fillMode: 2 },
                hueStart: 0,
                hueEnd: 360
            }));
        }

        // Sol esnek boşluk
        panel.addWidget("org.kde.plasma.panelspacer");

        // Orta: Fancy Tasks NG (Türkçe) — yoksa standart icontasks
        var tasks = panel.addWidget("io.github.daydve.fancytasksng");
        if (!tasks) {
            tasks = panel.addWidget("org.kde.plasma.icontasks");
        }
        if (!tasks) {
            requiredOk = false;
        }

        // Sağ esnek boşluk + kenar ayırıcı
        panel.addWidget("org.kde.plasma.panelspacer");
        panel.addWidget("org.kde.plasma.marginsseparator");

        // Sağ: Ev Klasörü hızlı açılır menü (opsiyonel)
        var homeFolder = panel.addWidget("org.kde.plasma.folder");
        if (homeFolder) {
            homeFolder.currentConfigGroup = ["General"];
            homeFolder.writeConfig("icon", "user-desktop-symbolic");
            homeFolder.writeConfig("labelMode", 1);
            homeFolder.writeConfig("labelText", "Masaüstü");
            homeFolder.writeConfig("url", homeUrl(""));
        }

        // Sağ: Sistem Tepsisi + Dijital Saat
        var tray = panel.addWidget("org.kde.plasma.systemtray");
        if (!tray) {
            requiredOk = false;
        }
        var dclock = panel.addWidget("org.kde.plasma.digitalclock");
        if (!dclock) {
            requiredOk = false;
        } else {
            dclock.currentConfigGroup = ["Appearance"];
            dclock.writeConfig("showDate", false);
        }

        if (!requiredOk) {
            throw new Error("Temel panel bileşenleri eklenemedi.");
        }
    } catch (error) {
        // Yeni panel temel bileşenlerle kurulamadı: onu kaldırmayı dene, ama
        // mevcut panellere dokunma ve başarısız sonucu açıkça bildir.
        try {
            panel.remove();
        } catch (removeError) {
            print("Yeni panel kaldırılamadı: " + removeError);
        }
        result = "GLASS_PANEL_FAILED";
        print("GLASS_PANEL_FAILED: " + error);
    }

    if (result === "GLASS_PANEL_UNKNOWN") {
        var removeFailures = 0;
        for (var pIdx = 0; pIdx < oldPanels.length; pIdx++) {
            try {
                if (oldPanels[pIdx].remove() === false) {
                    removeFailures++;
                }
            } catch (e) {
                removeFailures++;
            }
        }
        try {
            markPanel(panel);
        } catch (markError) {
            result = "GLASS_PANEL_FAILED";
            print("GLASS_PANEL_FAILED: panel işaretlenemedi: " + markError);
        }
        if (result === "GLASS_PANEL_UNKNOWN") {
            if (removeFailures > 0) {
                print("Glass panel kuruldu ancak eski panellerden " + removeFailures + " tanesi kaldırılamadı.");
                result = "GLASS_PANEL_PARTIAL";
            } else {
                print("Glass panel kuruldu.");
                result = "GLASS_PANEL_OK";
            }
        }
    }
}
result;
