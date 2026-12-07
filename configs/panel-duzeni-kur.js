// KDE Plasma 6 Glass Masaüstü & Panel Düzeni Betiği
// Çalıştırma: qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(sed "s|__HOME__|$HOME|g" configs/panel-duzeni-kur.js)"

var homeDir = "__HOME__";
var wallpaperUrl = "file://" + homeDir + "/Pictures/Wallpapers/hummingbird-lily-clean.jpg";

// 1) Masaüstü duvar kağıdı ve sağ üst Anurati Türkçe saat
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", wallpaperUrl);

    // Ana ekranda (0) sağ üst BetterModernClock ekle (yoksa)
    if (i === 0) {
        var hasClock = false;
        var wlist = d.widgets();
        for (var j = 0; j < wlist.length; j++) {
            if (wlist[j].type === "org.kde.plasma.bettermodernclock") {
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

// 2) Mevcut alt panelleri temizleyip yeni Glass yüzen alt paneli kur
var oldPanels = panels();
for (var pIdx = 0; pIdx < oldPanels.length; pIdx++) {
    oldPanels[pIdx].remove();
}

var panel = new Panel();
panel.location = "bottom";
panel.height = 42;
panel.floating = true;
panel.opacity = "translucent";

// Sol: AppGrid Launcher (yoksa AndromedaLauncher / Kickoff)
var launcher = panel.addWidget("dev.xarbit.appgrid.panel");
if (!launcher) {
    launcher = panel.addWidget("AndromedaLauncher");
}
if (!launcher) {
    launcher = panel.addWidget("org.kde.plasma.kickoff");
}
if (launcher) {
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

// Sağ esnek boşluk + kenar ayırıcı
panel.addWidget("org.kde.plasma.panelspacer");
panel.addWidget("org.kde.plasma.marginsseparator");

// Sağ: Ev Klasörü hızlı açılır menü
var homeFolder = panel.addWidget("org.kde.plasma.folder");
if (homeFolder) {
    homeFolder.currentConfigGroup = ["General"];
    homeFolder.writeConfig("icon", "user-desktop-symbolic");
    homeFolder.writeConfig("labelMode", 1);
    homeFolder.writeConfig("labelText", "Masaüstü");
    homeFolder.writeConfig("url", "file://" + homeDir);
}

// Sağ: Sistem Tepsisi + Dijital Saat (sadece saat, sade görünüm)
panel.addWidget("org.kde.plasma.systemtray");
var dclock = panel.addWidget("org.kde.plasma.digitalclock");
if (dclock) {
    dclock.currentConfigGroup = ["Appearance"];
    dclock.writeConfig("showDate", false);
}
