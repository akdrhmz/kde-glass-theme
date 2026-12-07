/*
    SPDX-FileCopyrightText: 2026 Kadir HAMZA (Glass Theme)

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Effects
import org.kde.kirigami as Kirigami

Rectangle {
    id: root
    color: "#0c1016"

    property int stage

    onStageChanged: {
        if (stage == 2) {
            introAnimation.running = true;
        } else if (stage == 5) {
            outroAnimation.running = true;
        }
    }

    // Blurred desktop wallpaper backdrop
    Image {
        id: wallpaperBg
        anchors.fill: parent
        source: "file:///usr/share/wallpapers/HummingbirdLily/hummingbird-lily-clean.jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: wallpaperBg
        visible: wallpaperBg.status === Image.Ready
        blurEnabled: true
        blurMax: 64
        blur: 0.78
        saturation: 0.08
        brightness: -0.18
    }

    // Dark smoked-glass vignette overlay
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(10 / 255, 14 / 255, 20 / 255, 0.56) }
            GradientStop { position: 0.5; color: Qt.rgba(14 / 255, 18 / 255, 26 / 255, 0.44) }
            GradientStop { position: 1.0; color: Qt.rgba(8 / 255, 11 / 255, 16 / 255, 0.68) }
        }
    }

    // Central frosted glass badge
    Item {
        id: content
        anchors.fill: parent
        opacity: 0

        Rectangle {
            id: glassCard
            anchors.centerIn: parent
            width: Kirigami.Units.gridUnit * 17
            height: Kirigami.Units.gridUnit * 14
            radius: 26
            color: Qt.rgba(20 / 255, 24 / 255, 32 / 255, 0.66)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.16)

            // Top specular highlight
            Rectangle {
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                    leftMargin: 28
                    rightMargin: 28
                    topMargin: 1
                }
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0.36) }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }

            // Warm accent halo + Plasma logo
            Item {
                id: logoHolder
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    top: parent.top
                    topMargin: Kirigami.Units.gridUnit * 2.4
                }
                width: Kirigami.Units.gridUnit * 5.2
                height: width

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    readonly property color ac: Kirigami.Theme.highlightColor
                    color: Qt.rgba(ac.r, ac.g, ac.b, 0.14)
                    border.width: 1.5
                    border.color: Qt.rgba(ac.r, ac.g, ac.b, 0.55)
                }

                // Rotating orbital glass ring
                Canvas {
                    id: orbitalRing
                    anchors.fill: parent
                    anchors.margins: -6
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();
                        ctx.lineWidth = 2.5;
                        ctx.lineCap = "round";
                        ctx.strokeStyle = Kirigami.Theme.highlightColor.toString();
                        ctx.beginPath();
                        ctx.arc(width / 2, height / 2, width / 2 - 3, -Math.PI / 2, Math.PI * 0.15);
                        ctx.stroke();
                    }
                    RotationAnimator on rotation {
                        from: 0
                        to: 360
                        duration: 1400
                        loops: Animation.Infinite
                        running: Kirigami.Units.longDuration > 1
                    }
                }

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.gridUnit * 3.0
                    height: width
                    source: "start-here-kde-plasma"
                    color: "#f5e6dc"
                }
            }

            Text {
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    top: logoHolder.bottom
                    topMargin: Kirigami.Units.gridUnit * 1.4
                }
                text: "PLASMA GLASS"
                color: "#f2e7df"
                font.pointSize: Kirigami.Theme.defaultFont.pointSize + 2
                font.weight: Font.DemiBold
                font.letterSpacing: 4
                textFormat: Text.PlainText
            }

            // Stage progress bar
            Rectangle {
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    bottom: parent.bottom
                    bottomMargin: Kirigami.Units.gridUnit * 1.6
                }
                width: parent.width * 0.62
                height: 4
                radius: 2
                color: Qt.rgba(1, 1, 1, 0.12)

                Rectangle {
                    height: parent.height
                    radius: 2
                    width: parent.width * Math.max(0.12, Math.min(1.0, root.stage / 6.0))
                    color: Kirigami.Theme.highlightColor
                    Behavior on width {
                        NumberAnimation {
                            duration: 280
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
        }
    }

    OpacityAnimator {
        id: introAnimation
        running: false
        target: content
        from: 0
        to: 1
        duration: 420
        easing.type: Easing.OutCubic
    }

    OpacityAnimator {
        id: outroAnimation
        running: false
        target: content
        from: 1
        to: 0
        duration: 260
        easing.type: Easing.InQuad
    }
}
