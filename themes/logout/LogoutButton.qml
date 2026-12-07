/*
    SPDX-FileCopyrightText: 2016 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2026 Kadir HAMZA (Glass Theme)

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts

import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

import "timer.js" as AutoTriggerTimer

PlasmaComponents3.AbstractButton {
    id: root

    property color accentTint: Kirigami.Theme.highlightColor
    property bool destructive: false
    readonly property bool isHighlighted: root.hovered || root.activeFocus

    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Complementary

    Layout.alignment: Qt.AlignVCenter
    Layout.preferredWidth: Kirigami.Units.gridUnit * 8.5
    Layout.preferredHeight: Kirigami.Units.gridUnit * 7.2
    Layout.fillWidth: true
    hoverEnabled: true

    implicitWidth: Kirigami.Units.gridUnit * 8.5
    implicitHeight: Kirigami.Units.gridUnit * 7.2

    leftPadding: Kirigami.Units.largeSpacing
    rightPadding: Kirigami.Units.largeSpacing
    topPadding: Kirigami.Units.largeSpacing
    bottomPadding: Kirigami.Units.largeSpacing

    icon.width: Kirigami.Units.iconSizes.large
    icon.height: Kirigami.Units.iconSizes.large

    Kirigami.MnemonicData.enabled: root.enabled && root.visible
    Kirigami.MnemonicData.controlType: Kirigami.MnemonicData.SecondaryControl
    Kirigami.MnemonicData.label: root.text

    Shortcut {
        enabled: !(RegExp(/\&[^\&]/).test(root.text))
        sequence: root.Kirigami.MnemonicData.sequence
        onActivated: root.animateClick()
    }

    scale: root.down ? 0.96 : (root.isHighlighted ? 1.03 : 1.0)
    Behavior on scale {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    background: Rectangle {
        id: tileBg
        radius: 18
        color: {
            if (root.down) {
                return root.destructive
                    ? Qt.rgba(218 / 255, 68 / 255, 83 / 255, 0.28)
                    : Qt.rgba(root.accentTint.r, root.accentTint.g, root.accentTint.b, 0.24);
            }
            if (root.isHighlighted) {
                return root.destructive
                    ? Qt.rgba(218 / 255, 68 / 255, 83 / 255, 0.18)
                    : Qt.rgba(root.accentTint.r, root.accentTint.g, root.accentTint.b, 0.15);
            }
            return Qt.rgba(255 / 255, 255 / 255, 255 / 255, 0.05);
        }
        border.width: root.isHighlighted ? 1.5 : 1
        border.color: {
            if (root.isHighlighted) {
                return root.destructive
                    ? Qt.rgba(235 / 255, 95 / 255, 110 / 255, 0.78)
                    : Qt.rgba(root.accentTint.r, root.accentTint.g, root.accentTint.b, 0.78);
            }
            return Qt.rgba(255 / 255, 255 / 255, 255 / 255, 0.12);
        }

        Behavior on color {
            ColorAnimation { duration: 150; easing.type: Easing.OutQuad }
        }
        Behavior on border.color {
            ColorAnimation { duration: 150; easing.type: Easing.OutQuad }
        }

        // Subtle glass specular top highlight
        Rectangle {
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                leftMargin: 16
                rightMargin: 16
                topMargin: 1
            }
            height: 1
            radius: 1
            color: Qt.rgba(1, 1, 1, root.isHighlighted ? 0.28 : 0.12)
        }
    }

    contentItem: ColumnLayout {
        spacing: Kirigami.Units.smallSpacing * 1.5

        Item {
            Layout.fillHeight: true
        }

        Kirigami.Icon {
            Layout.alignment: Qt.AlignHCenter
            source: root.icon.name
            implicitWidth: root.icon.width
            implicitHeight: root.icon.height
            active: root.isHighlighted
        }

        PlasmaComponents3.Label {
            id: labelItem
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: true
            text: root.Kirigami.MnemonicData.richTextLabel
            textFormat: Text.StyledText
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
            font.pointSize: Kirigami.Theme.defaultFont.pointSize
            font.weight: root.isHighlighted ? Font.DemiBold : Font.Normal
            color: root.isHighlighted ? "#ffffff" : Qt.rgba(238 / 255, 242 / 255, 246 / 255, 0.88)
        }

        Item {
            Layout.fillHeight: true
        }
    }

    Keys.onPressed: (event) => {
        AutoTriggerTimer.cancelAutoTrigger();
        event.accepted = false;
    }

    Keys.onEnterPressed: clicked()
    Keys.onReturnPressed: clicked()
}
