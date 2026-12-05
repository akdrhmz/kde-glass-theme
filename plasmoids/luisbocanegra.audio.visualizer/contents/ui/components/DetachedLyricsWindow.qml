import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents

PlasmaCore.Window {
    id: win

    required property var controller
    property bool pinnedOnTop: true
    property bool alignMode: false
    property int fontScale: 0

    title: {
        const pinTag = pinnedOnTop ? " [Üstte]" : "";
        return (controller && controller.trackTitle)
            ? ("Şarkı Sözleri" + pinTag + " — " + controller.trackTitle)
            : ("Şarkı Sözleri" + pinTag);
    }
    width: 420
    height: 520
    minimumWidth: 320
    minimumHeight: 280
    visible: false
    backgroundHints: PlasmaCore.Window.StandardBackground
    flags: Qt.Window | Qt.FramelessWindowHint | (pinnedOnTop ? Qt.WindowStaysOnTopHint : 0)

    onVisibleChanged: {
        if (visible && controller) {
            controller.lyricsRequested = true;
            controller.requestFreshPosition();
        }
    }

    mainItem: Item {
        id: rootItem
        implicitWidth: 400
        implicitHeight: 500
        width: win.width - win.leftPadding - win.rightPadding
        height: win.height - win.topPadding - win.bottomPadding

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.smallSpacing
            spacing: Kirigami.Units.smallSpacing

            // Draggable header bar: Track info + Pin + Close
            Item {
                Layout.fillWidth: true
                implicitHeight: headerRow.implicitHeight

                DragHandler {
                    target: null
                    onActiveChanged: {
                        if (active) win.startSystemMove();
                    }
                }

                RowLayout {
                    id: headerRow
                    anchors.fill: parent
                    spacing: Kirigami.Units.smallSpacing

                    Rectangle {
                        Layout.preferredWidth: 42
                        Layout.preferredHeight: 42
                        radius: 8
                        color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.10)
                        clip: true

                        Image {
                            id: miniArt
                            anchors.fill: parent
                            source: controller ? controller.trackArt : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            visible: status === Image.Ready
                        }
                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: 22
                            height: 22
                            source: "view-media-lyrics"
                            visible: miniArt.status !== Image.Ready
                            opacity: 0.75
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: controller && controller.trackTitle ? controller.trackTitle : "Şarkı Sözleri"
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: controller && controller.trackArtist ? controller.trackArtist : (controller ? controller.playerIdentity : "")
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                            opacity: 0.72
                            elide: Text.ElideRight
                        }
                    }

                    PlasmaComponents.ToolButton {
                        icon.name: "window-pin"
                        checkable: true
                        checked: win.pinnedOnTop
                        PlasmaComponents.ToolTip.text: win.pinnedOnTop ? "Üstte sabitleme açık (kapat)" : "Diğer pencerelerin üstünde tut"
                        PlasmaComponents.ToolTip.visible: hovered
                        onClicked: win.pinnedOnTop = !win.pinnedOnTop
                    }

                    PlasmaComponents.ToolButton {
                        icon.name: "window-close"
                        PlasmaComponents.ToolTip.text: "Kapat"
                        PlasmaComponents.ToolTip.visible: hovered
                        onClicked: win.close()
                    }
                }
            }

            // Sync offset, Version switcher, Align mode & Font size bar
            RowLayout {
                Layout.fillWidth: true
                spacing: 2

                PlasmaComponents.ToolButton {
                    text: "-2s"
                    font.pointSize: Kirigami.Theme.smallFont.pointSize - 0.5
                    PlasmaComponents.ToolTip.text: "Sözleri 2 sn geriye al"
                    PlasmaComponents.ToolTip.visible: hovered
                    onClicked: controller.nudgeOffset(-2.0)
                }
                PlasmaComponents.ToolButton {
                    text: "-0.5s"
                    font.pointSize: Kirigami.Theme.smallFont.pointSize - 0.5
                    PlasmaComponents.ToolTip.text: "Sözleri 0.5 sn geriye al"
                    PlasmaComponents.ToolTip.visible: hovered
                    onClicked: controller.nudgeOffset(-0.5)
                }
                PlasmaComponents.ToolButton {
                    text: (controller && controller.lyricOffsetSec !== 0)
                          ? ((controller.lyricOffsetSec > 0 ? "+" : "") + controller.lyricOffsetSec.toFixed(1) + "s")
                          : "0s"
                    font.pointSize: Kirigami.Theme.smallFont.pointSize - 0.5
                    PlasmaComponents.ToolTip.text: "Senkron kaymasını sıfırla (0s)"
                    PlasmaComponents.ToolTip.visible: hovered
                    onClicked: controller.lyricOffsetSec = 0.0
                }
                PlasmaComponents.ToolButton {
                    text: "+0.5s"
                    font.pointSize: Kirigami.Theme.smallFont.pointSize - 0.5
                    PlasmaComponents.ToolTip.text: "Sözleri 0.5 sn ileri al"
                    PlasmaComponents.ToolTip.visible: hovered
                    onClicked: controller.nudgeOffset(0.5)
                }
                PlasmaComponents.ToolButton {
                    text: "+2s"
                    font.pointSize: Kirigami.Theme.smallFont.pointSize - 0.5
                    PlasmaComponents.ToolTip.text: "Sözleri 2 sn ileri al"
                    PlasmaComponents.ToolTip.visible: hovered
                    onClicked: controller.nudgeOffset(2.0)
                }

                Item { Layout.fillWidth: true }

                PlasmaComponents.ToolButton {
                    text: "A-"
                    font.pointSize: Kirigami.Theme.smallFont.pointSize - 0.5
                    enabled: win.fontScale > -2
                    onClicked: win.fontScale -= 1
                }
                PlasmaComponents.ToolButton {
                    text: "A+"
                    font.pointSize: Kirigami.Theme.smallFont.pointSize - 0.5
                    enabled: win.fontScale < 5
                    onClicked: win.fontScale += 1
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                PlasmaComponents.ToolButton {
                    text: win.alignMode ? "Satıra Tıkla…" : "Hizala"
                    icon.name: "crosshairs"
                    checkable: true
                    checked: win.alignMode
                    font.pointSize: Kirigami.Theme.smallFont.pointSize - 0.5
                    PlasmaComponents.ToolTip.text: "Açıkken o an söylenen satıra tıkla (veya herhangi bir satıra sağ tıkla) → tüm şarkıyı o saniyeye kilitle"
                    PlasmaComponents.ToolTip.visible: hovered
                    onClicked: win.alignMode = !win.alignMode
                }

                Item { Layout.fillWidth: true }

                RowLayout {
                    spacing: 2
                    visible: controller && controller.lyricCandidates && controller.lyricCandidates.length > 1

                    PlasmaComponents.ToolButton {
                        icon.name: "go-previous"
                        PlasmaComponents.ToolTip.text: "Önceki söz sürümü"
                        PlasmaComponents.ToolTip.visible: hovered
                        onClicked: controller.prevCandidate()
                    }
                    PlasmaComponents.Label {
                        text: controller ? ((controller.candidateIndex + 1) + "/" + controller.lyricCandidates.length) : ""
                        font.pointSize: Kirigami.Theme.smallFont.pointSize - 0.5
                        opacity: 0.72
                    }
                    PlasmaComponents.ToolButton {
                        icon.name: "go-next"
                        PlasmaComponents.ToolTip.text: "Sonraki söz sürümü"
                        PlasmaComponents.ToolTip.visible: hovered
                        onClicked: controller.nextCandidate()
                    }
                }
            }

            Kirigami.Separator {
                Layout.fillWidth: true
                opacity: 0.30
            }

            // Smooth Apple Music / Spotify-style scrolling synced lyrics
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                PlasmaComponents.Label {
                    anchors.centerIn: parent
                    width: parent.width - 28
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: controller ? controller.lyricsStatus : ""
                    visible: controller && controller.lyricsStatus.length > 0
                    opacity: 0.72
                }

                ListView {
                    id: winLyricsList
                    anchors.fill: parent
                    spacing: 12
                    clip: true
                    visible: controller && controller.syncedLines.length > 0
                    model: controller ? controller.syncedLines : []
                    currentIndex: controller ? controller.activeLyricIndex : -1
                    highlightRangeMode: ListView.StrictlyEnforceRange
                    preferredHighlightBegin: height * 0.36
                    preferredHighlightEnd: height * 0.56
                    highlightMoveDuration: 280
                    highlightMoveVelocity: -1

                    delegate: Item {
                        required property int index
                        required property var modelData
                        readonly property bool isActive: controller && index === controller.activeLyricIndex
                        width: winLyricsList.width
                        height: lyricLbl.implicitHeight + 8

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mouse => {
                                if (!controller) return;
                                if (mouse.button === Qt.RightButton || win.alignMode) {
                                    controller.alignToLine(modelData.timeSec);
                                    win.alignMode = false;
                                } else {
                                    controller.seekToUsec(modelData.timeSec * 1000000);
                                }
                            }
                        }

                        PlasmaComponents.Label {
                            id: lyricLbl
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 12
                            anchors.horizontalCenter: parent.horizontalCenter
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.Wrap
                            text: modelData.text
                            font.bold: isActive
                            font.pointSize: (isActive ? (Kirigami.Theme.defaultFont.pointSize + 3) : (Kirigami.Theme.defaultFont.pointSize + 0.5)) + win.fontScale
                            color: isActive ? Kirigami.Theme.highlightColor : Kirigami.Theme.textColor
                            opacity: isActive ? 1.0 : 0.48
                            Behavior on opacity { NumberAnimation { duration: 220 } }
                        }
                    }
                }

                PlasmaComponents.ScrollView {
                    anchors.fill: parent
                    visible: controller && controller.plainLyrics.length > 0
                    PlasmaComponents.Label {
                        width: parent.width - 16
                        text: controller ? controller.plainLyrics : ""
                        wrapMode: Text.Wrap
                        horizontalAlignment: Text.AlignHCenter
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1 + win.fontScale
                        opacity: 0.88
                    }
                }
            }

            Kirigami.Separator {
                Layout.fillWidth: true
                opacity: 0.30
            }

            // Bottom mini playback bar + resize corner grip
            RowLayout {
                Layout.fillWidth: true
                spacing: 4
                visible: controller && controller.hasPlayer

                PlasmaComponents.ToolButton {
                    icon.name: "media-skip-backward"
                    enabled: controller && controller.player && controller.player.canGoPrevious
                    onClicked: controller.player.Previous()
                }
                PlasmaComponents.ToolButton {
                    icon.name: (controller && controller.isPlaying) ? "media-playback-pause" : "media-playback-start"
                    enabled: controller && controller.player && (controller.isPlaying ? controller.player.canPause : controller.player.canPlay)
                    onClicked: controller.player.PlayPause()
                }
                PlasmaComponents.ToolButton {
                    icon.name: "media-skip-forward"
                    enabled: controller && controller.player && controller.player.canGoNext
                    onClicked: controller.player.Next()
                }

                PlasmaComponents.Label {
                    text: controller ? controller.formatTime(controller.displayPosition) : "0:00"
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                    opacity: 0.72
                }

                PlasmaComponents.Slider {
                    id: winSeek
                    Layout.fillWidth: true
                    from: 0
                    to: controller && controller.trackLength > 0 ? controller.trackLength : 1
                    value: controller ? controller.displayPosition : 0
                    enabled: controller && controller.player && controller.player.canSeek && controller.trackLength > 0
                    onPressedChanged: {
                        if (!controller) return;
                        controller.seeking = pressed;
                        if (!pressed) controller.seekToUsec(value);
                    }
                }

                PlasmaComponents.Label {
                    text: controller ? controller.formatTime(controller.trackLength) : "0:00"
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                    opacity: 0.72
                }
            }
        }

        // Bottom-right corner resize handle
        MouseArea {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            width: 16
            height: 16
            cursorShape: Qt.SizeFDiagCursor
            onPressed: win.startSystemResize(Qt.RightEdge | Qt.BottomEdge)
        }
    }
}
