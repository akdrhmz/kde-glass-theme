import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import "./components"

ColumnLayout {
    id: root
    Layout.minimumWidth: Kirigami.Units.gridUnit * 22
    Layout.maximumWidth: Kirigami.Units.gridUnit * 24
    Layout.preferredWidth: Kirigami.Units.gridUnit * 23
    Layout.minimumHeight: contentCol.implicitHeight + Kirigami.Units.largeSpacing * 2
    Layout.preferredHeight: contentCol.implicitHeight + Kirigami.Units.largeSpacing * 2

    property string cavaVersion: ""
    property bool showLyrics: false
    property bool alignMode: false
    property bool showDiagnostics: cava.hasError

    readonly property var ctrl: lyricsController

    onVisibleChanged: {
        if (visible && ctrl) {
            ctrl.requestFreshPosition();
            if (showLyrics) {
                ctrl.lyricsRequested = true;
                ctrl.fetchLyrics(false);
            }
        }
    }

    onShowLyricsChanged: {
        if (showLyrics && ctrl) {
            ctrl.lyricsRequested = true;
            ctrl.requestFreshPosition();
            ctrl.fetchLyrics(false);
        }
    }

    ColumnLayout {
        id: contentCol
        Layout.fillWidth: true
        Layout.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.mediumSpacing

        // Header: source pills
        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Flickable {
                Layout.fillWidth: true
                implicitHeight: sourceRow.implicitHeight
                contentWidth: sourceRow.implicitWidth
                clip: true

                Row {
                    id: sourceRow
                    spacing: 6

                    Repeater {
                        model: mprisModel
                        delegate: PlasmaComponents.ToolButton {
                            required property int index
                            required property string identity
                            required property string iconName
                            text: identity || "Oynatıcı"
                            icon.name: iconName || "audio-x-generic"
                            checked: mprisModel.currentIndex === index
                            checkable: true
                            flat: !checked
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                            onClicked: {
                                if (mprisModel.currentIndex === index && ctrl.player && ctrl.player.canRaise) {
                                    ctrl.player.Raise();
                                } else {
                                    mprisModel.currentIndex = index;
                                }
                            }
                        }
                    }

                    PlasmaComponents.Label {
                        visible: mprisModel.rowCount() === 0
                        text: "Medya Oynatıcı"
                        font.bold: true
                        opacity: 0.8
                    }
                }
            }

            PlasmaComponents.ToolButton {
                visible: ctrl.hasPlayer && ctrl.player.canRaise
                icon.name: "window-new"
                PlasmaComponents.ToolTip.text: "Uygulamayı öne getir"
                PlasmaComponents.ToolTip.visible: hovered
                onClicked: ctrl.player.Raise()
            }
        }

        // Media card (cover art + track/artist)
        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.largeSpacing
            visible: ctrl.hasPlayer

            Rectangle {
                Layout.preferredWidth: 74
                Layout.preferredHeight: 74
                radius: 10
                color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.08)
                clip: true

                Image {
                    id: artImg
                    anchors.fill: parent
                    source: ctrl.trackArt
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    smooth: true
                    visible: status === Image.Ready
                }

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: 36
                    height: 36
                    source: ctrl.player && ctrl.player.iconName ? ctrl.player.iconName : "media-optical-audio"
                    visible: artImg.status !== Image.Ready
                    opacity: 0.75
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3

                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: ctrl.trackTitle || ctrl.playerIdentity
                    font.bold: true
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
                    elide: Text.ElideRight
                    maximumLineCount: 2
                    wrapMode: Text.Wrap
                }

                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    visible: ctrl.trackArtist.length > 0
                    text: ctrl.trackArtist
                    opacity: 0.78
                    elide: Text.ElideRight
                }

                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    visible: ctrl.trackAlbum.length > 0 && ctrl.trackAlbum !== ctrl.trackTitle
                    text: ctrl.trackAlbum
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                    opacity: 0.58
                    elide: Text.ElideRight
                }
            }
        }

        // Empty state
        ColumnLayout {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.smallSpacing
            Layout.bottomMargin: Kirigami.Units.smallSpacing
            spacing: 4
            visible: !ctrl.hasPlayer

            Kirigami.Icon {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                source: "audio-headphones"
                opacity: 0.6
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: "Şu an çalan medya yok"
                font.bold: true
                opacity: 0.85
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: "Tarayıcıda veya oynatıcıda müzik/video açtığında kontroller burada görünür."
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                wrapMode: Text.Wrap
                opacity: 0.62
            }
        }

        // Progress slider
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            visible: ctrl.hasPlayer && ctrl.trackLength > 0

            PlasmaComponents.Slider {
                id: seekSlider
                Layout.fillWidth: true
                from: 0
                to: ctrl.trackLength
                value: ctrl.displayPosition
                enabled: ctrl.hasPlayer && ctrl.player.canSeek
                onPressedChanged: {
                    ctrl.seeking = pressed;
                    if (!pressed) {
                        ctrl.seekToUsec(value);
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                PlasmaComponents.Label {
                    text: ctrl.formatTime(seekSlider.pressed ? seekSlider.value : ctrl.displayPosition)
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                    opacity: 0.68
                }
                Item { Layout.fillWidth: true }
                PlasmaComponents.Label {
                    text: ctrl.formatTime(ctrl.trackLength)
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                    opacity: 0.68
                }
            }
        }

        // Playback controls
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Kirigami.Units.largeSpacing
            visible: ctrl.hasPlayer

            PlasmaComponents.ToolButton {
                icon.name: "media-skip-backward"
                icon.width: Kirigami.Units.iconSizes.medium
                icon.height: Kirigami.Units.iconSizes.medium
                enabled: ctrl.player && ctrl.player.canGoPrevious
                PlasmaComponents.ToolTip.text: "Önceki"
                PlasmaComponents.ToolTip.visible: hovered
                onClicked: ctrl.player.Previous()
            }

            PlasmaComponents.Button {
                implicitWidth: 46
                implicitHeight: 46
                icon.name: ctrl.isPlaying ? "media-playback-pause" : "media-playback-start"
                enabled: ctrl.player && (ctrl.isPlaying ? ctrl.player.canPause : ctrl.player.canPlay)
                highlighted: true
                PlasmaComponents.ToolTip.text: ctrl.isPlaying ? "Duraklat" : "Oynat"
                PlasmaComponents.ToolTip.visible: hovered
                onClicked: ctrl.player.PlayPause()
            }

            PlasmaComponents.ToolButton {
                icon.name: "media-skip-forward"
                icon.width: Kirigami.Units.iconSizes.medium
                icon.height: Kirigami.Units.iconSizes.medium
                enabled: ctrl.player && ctrl.player.canGoNext
                PlasmaComponents.ToolTip.text: "Sonraki"
                PlasmaComponents.ToolTip.visible: hovered
                onClicked: ctrl.player.Next()
            }
        }

        // Inline smooth synced Lyrics panel + Detach button + Sync offset
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 220
            visible: root.showLyrics
            radius: 10
            color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.05)
            border.width: 1
            border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.08)
            clip: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 6
                spacing: 4

                // Lyrics mini toolbar: Sync offset + Version switcher + Align + Open in floating window
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    PlasmaComponents.ToolButton {
                        text: "-2s"
                        font.pointSize: Kirigami.Theme.smallFont.pointSize - 1
                        onClicked: ctrl.nudgeOffset(-2.0)
                    }
                    PlasmaComponents.ToolButton {
                        text: "-0.5"
                        font.pointSize: Kirigami.Theme.smallFont.pointSize - 1
                        onClicked: ctrl.nudgeOffset(-0.5)
                    }
                    PlasmaComponents.ToolButton {
                        text: ctrl.lyricOffsetSec !== 0
                              ? ((ctrl.lyricOffsetSec > 0 ? "+" : "") + ctrl.lyricOffsetSec.toFixed(1) + "s")
                              : "0s"
                        font.pointSize: Kirigami.Theme.smallFont.pointSize - 1
                        PlasmaComponents.ToolTip.text: "Senkron kaymasını sıfırla"
                        PlasmaComponents.ToolTip.visible: hovered
                        onClicked: ctrl.lyricOffsetSec = 0.0
                    }
                    PlasmaComponents.ToolButton {
                        text: "+0.5"
                        font.pointSize: Kirigami.Theme.smallFont.pointSize - 1
                        onClicked: ctrl.nudgeOffset(0.5)
                    }
                    PlasmaComponents.ToolButton {
                        text: "+2s"
                        font.pointSize: Kirigami.Theme.smallFont.pointSize - 1
                        onClicked: ctrl.nudgeOffset(2.0)
                    }

                    Item { Layout.fillWidth: true }

                    PlasmaComponents.ToolButton {
                        icon.name: "window-duplicate"
                        PlasmaComponents.ToolTip.text: "Ayrı buzlu cam pencerede aç"
                        PlasmaComponents.ToolTip.visible: hovered
                        onClicked: main.openDetachedLyrics()
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    PlasmaComponents.ToolButton {
                        text: root.alignMode ? "Satıra Tıkla…" : "Hizala"
                        icon.name: "crosshairs"
                        checkable: true
                        checked: root.alignMode
                        font.pointSize: Kirigami.Theme.smallFont.pointSize - 1
                        PlasmaComponents.ToolTip.text: "Açıkken söylenen satıra tıkla (veya satıra sağ tıkla) → senkronla"
                        PlasmaComponents.ToolTip.visible: hovered
                        onClicked: root.alignMode = !root.alignMode
                    }

                    Item { Layout.fillWidth: true }

                    RowLayout {
                        spacing: 1
                        visible: ctrl.lyricCandidates && ctrl.lyricCandidates.length > 1

                        PlasmaComponents.ToolButton {
                            icon.name: "go-previous"
                            onClicked: ctrl.prevCandidate()
                        }
                        PlasmaComponents.Label {
                            text: (ctrl.candidateIndex + 1) + "/" + ctrl.lyricCandidates.length
                            font.pointSize: Kirigami.Theme.smallFont.pointSize - 1
                            opacity: 0.72
                        }
                        PlasmaComponents.ToolButton {
                            icon.name: "go-next"
                            onClicked: ctrl.nextCandidate()
                        }
                    }
                }

                // Scrolling lyrics area
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        width: parent.width - 16
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        text: ctrl.lyricsStatus
                        visible: ctrl.lyricsStatus.length > 0
                        opacity: 0.72
                    }

                    ListView {
                        id: lyricsListView
                        anchors.fill: parent
                        spacing: 7
                        clip: true
                        visible: ctrl.syncedLines.length > 0
                        model: ctrl.syncedLines
                        currentIndex: ctrl.activeLyricIndex
                        highlightRangeMode: ListView.StrictlyEnforceRange
                        preferredHighlightBegin: height * 0.35
                        preferredHighlightEnd: height * 0.55
                        highlightMoveDuration: 260
                        highlightMoveVelocity: -1

                        delegate: Item {
                            required property int index
                            required property var modelData
                            readonly property bool isActive: index === ctrl.activeLyricIndex
                            width: lyricsListView.width
                            height: lineLbl.implicitHeight + 4

                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                onClicked: mouse => {
                                    if (mouse.button === Qt.RightButton || root.alignMode) {
                                        ctrl.alignToLine(modelData.timeSec);
                                        root.alignMode = false;
                                    } else {
                                        ctrl.seekToUsec(modelData.timeSec * 1000000);
                                    }
                                }
                            }

                            PlasmaComponents.Label {
                                id: lineLbl
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 8
                                anchors.horizontalCenter: parent.horizontalCenter
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.Wrap
                                text: modelData.text
                                font.bold: isActive
                                font.pointSize: isActive ? Kirigami.Theme.defaultFont.pointSize + 1.5 : Kirigami.Theme.smallFont.pointSize + 0.5
                                color: isActive ? Kirigami.Theme.highlightColor : Kirigami.Theme.textColor
                                opacity: isActive ? 1.0 : 0.48
                                Behavior on opacity { NumberAnimation { duration: 200 } }
                            }
                        }
                    }

                    PlasmaComponents.ScrollView {
                        anchors.fill: parent
                        visible: ctrl.plainLyrics.length > 0
                        PlasmaComponents.Label {
                            width: parent.width - 12
                            text: ctrl.plainLyrics
                            wrapMode: Text.Wrap
                            horizontalAlignment: Text.AlignHCenter
                            opacity: 0.85
                        }
                    }
                }
            }
        }

        // Bottom utility strip
        Kirigami.Separator {
            Layout.fillWidth: true
            opacity: 0.45
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            PlasmaComponents.ToolButton {
                text: "Sözler"
                icon.name: "view-media-lyrics"
                checkable: true
                checked: root.showLyrics
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                onClicked: root.showLyrics = !root.showLyrics
            }

            PlasmaComponents.ToolButton {
                visible: detachedLyricsWin.visible
                text: "Pencereyi Kapat"
                icon.name: "window-close"
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                onClicked: detachedLyricsWin.close()
            }

            Item { Layout.fillWidth: true }

            PlasmaComponents.ToolButton {
                text: cava.running ? "Dalga Durdur" : "Dalga Başlat"
                icon.name: "waveform-symbolic"
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                onClicked: {
                    if (cava.running) cava.stop();
                    else cava.start();
                }
            }

            PlasmaComponents.ToolButton {
                icon.name: "dialog-information"
                checkable: true
                checked: root.showDiagnostics
                PlasmaComponents.ToolTip.text: "CAVA teknik durumu"
                PlasmaComponents.ToolTip.visible: hovered
                onClicked: root.showDiagnostics = !root.showDiagnostics
            }
        }

        // Collapsible CAVA diagnostics
        ColumnLayout {
            Layout.fillWidth: true
            visible: root.showDiagnostics || cava.hasError
            spacing: 4

            PlasmaComponents.Label {
                Layout.fillWidth: true
                visible: cava.hasError
                text: "CAVA hatası: " + cava.error
                color: Kirigami.Theme.negativeTextColor
                wrapMode: Text.Wrap
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: "Durum: " + (cava.running ? "Çalışıyor" : "Durduruldu")
                    + " • Sürüm: " + Plasmoid.metaData.version
                    + (root.cavaVersion ? " • " + root.cavaVersion : "")
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                opacity: 0.65
                wrapMode: Text.Wrap
            }
        }
    }

    RunCommand {
        id: runCommand
    }
    Connections {
        target: runCommand
        function onExited(cmd, exitCode, exitStatus, stdout, stderr) {
            if (exitCode !== 0) return;
            if (cmd === "cava -v") {
                root.cavaVersion = stdout.trim();
            }
        }
    }
    Component.onCompleted: {
        runCommand.run("cava -v");
        if (ctrl) ctrl.requestFreshPosition();
    }
}
