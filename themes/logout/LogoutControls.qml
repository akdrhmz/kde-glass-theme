/*
    SPDX-FileCopyrightText: 2014 Aleix Pol Gonzalez <aleixpol@blue-systems.com>
    SPDX-FileCopyrightText: 2026 Kadir HAMZA (Glass Theme)

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts

import org.kde.plasma.components as PlasmaComponents
import org.kde.coreaddons as KCoreAddons
import org.kde.kirigami as Kirigami

import org.kde.plasma.private.sessions

Item {
    id: controls
    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Complementary
    anchors.fill: parent

    readonly property Item hostRoot: parent
    readonly property bool showAllOptions: sdtype === ShutdownType.ShutdownTypeDefault

    opacity: 0
    onHostRootChanged: {
        fadeIn.restart();
        cardScaleIn.restart();
    }

    NumberAnimation {
        id: fadeIn
        target: controls
        property: "opacity"
        from: 0
        to: 1
        duration: 240
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: cardScaleIn
        target: glassCard
        property: "scale"
        from: 0.94
        to: 1.0
        duration: 260
        easing.type: Easing.OutCubic
    }

    KCoreAddons.KUser {
        id: kuser
    }

    SessionsModel {
        id: otherSessionsModel
        includeUnusedSessions: false
        includeOwnSession: false
    }

    // Central frosted glass card
    Rectangle {
        id: glassCard
        anchors.centerIn: parent
        width: Math.min(parent.width - Kirigami.Units.gridUnit * 4, Math.max(cardLayout.implicitWidth + Kirigami.Units.gridUnit * 4, Kirigami.Units.gridUnit * 22))
        height: cardLayout.implicitHeight + Kirigami.Units.gridUnit * 3.5
        radius: 26
        color: Qt.rgba(22 / 255, 26 / 255, 34 / 255, 0.82)
        border.width: 1
        border.color: Qt.rgba(255 / 255, 255 / 255, 255 / 255, 0.16)

        // Prevent clicks inside card from cancelling
        MouseArea {
            anchors.fill: parent
        }

        // Subtle top glass specular reflection line
        Rectangle {
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                leftMargin: 32
                rightMargin: 32
                topMargin: 1
            }
            height: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0.30) }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        ColumnLayout {
            id: cardLayout
            anchors {
                fill: parent
                leftMargin: Kirigami.Units.gridUnit * 2
                rightMargin: Kirigami.Units.gridUnit * 2
                topMargin: Kirigami.Units.gridUnit * 1.75
                bottomMargin: Kirigami.Units.gridUnit * 1.75
            }
            spacing: Kirigami.Units.largeSpacing

            // Centered user avatar with active accent ring
            Rectangle {
                id: avatarRing
                readonly property color ac: Kirigami.Theme.highlightColor
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: Kirigami.Units.gridUnit * 5.6
                implicitHeight: Kirigami.Units.gridUnit * 5.6
                radius: width / 2
                color: Qt.rgba(ac.r, ac.g, ac.b, 0.10)
                border.width: 2
                border.color: Qt.rgba(ac.r, ac.g, ac.b, 0.72)

                Image {
                    id: userPhoto
                    anchors.fill: parent
                    anchors.margins: 4
                    source: kuser.faceIconUrl
                    fillMode: Image.PreserveAspectCrop
                    mipmap: true
                    visible: status === Image.Ready
                    layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software
                    layer.effect: Kirigami.ShadowedTexture {
                        radius: Math.min(userPhoto.width, userPhoto.height) / 2
                    }
                }

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: parent.width - 10
                    height: width
                    source: "user-identity"
                    visible: userPhoto.status !== Image.Ready
                }
            }

            // User display name
            PlasmaComponents.Label {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: kuser.fullName || kuser.loginName
                font.pointSize: Kirigami.Theme.defaultFont.pointSize + 4
                font.weight: Font.DemiBold
                color: "#f5f7fa"
                textFormat: Text.PlainText
            }

            // Countdown text & properly centered progress bar
            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing * 1.5
                visible: controls.hostRoot && controls.hostRoot.countingDown

                PlasmaComponents.Label {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
                    color: Qt.lighter(Kirigami.Theme.highlightColor, 1.35)
                    text: {
                        if (!controls.hostRoot) return "";
                        switch (sdtype) {
                            case ShutdownType.ShutdownTypeReboot:
                                return softwareUpdatePending
                                    ? i18ndp("plasma_shell_org.kde.plasma.desktop", "Installing software updates and restarting in 1 second", "Installing software updates and restarting in %1 seconds", controls.hostRoot.remainingTime)
                                    : i18ndp("plasma_shell_org.kde.plasma.desktop", "Restarting in 1 second", "Restarting in %1 seconds", controls.hostRoot.remainingTime);
                            case ShutdownType.ShutdownTypeNone:
                                return i18ndp("plasma_shell_org.kde.plasma.desktop", "Logging out in 1 second", "Logging out in %1 seconds", controls.hostRoot.remainingTime);
                            case ShutdownType.ShutdownTypeHalt:
                            default:
                                return softwareUpdatePending
                                    ? i18ndp("plasma_shell_org.kde.plasma.desktop", "Installing software updates and shutting down in 1 second", "Installing software updates and shutting down in %1 seconds", controls.hostRoot.remainingTime)
                                    : i18ndp("plasma_shell_org.kde.plasma.desktop", "Shutting down in 1 second", "Shutting down in %1 seconds", controls.hostRoot.remainingTime);
                        }
                    }
                    textFormat: Text.PlainText
                }

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillWidth: true
                    Layout.leftMargin: Kirigami.Units.gridUnit
                    Layout.rightMargin: Kirigami.Units.gridUnit
                    Layout.maximumWidth: 280
                    Layout.preferredHeight: 4
                    implicitHeight: 4
                    radius: 2
                    clip: true
                    color: Qt.rgba(1, 1, 1, 0.14)

                    Rectangle {
                        anchors {
                            left: parent.left
                            top: parent.top
                            bottom: parent.bottom
                        }
                        radius: 2
                        width: controls.hostRoot && controls.hostRoot.timeout > 0
                            ? parent.width * Math.max(0, Math.min(1, controls.hostRoot.remainingTime / controls.hostRoot.timeout))
                            : 0
                        color: Kirigami.Theme.highlightColor
                        Behavior on width {
                            NumberAnimation { duration: 950; easing.type: Easing.Linear }
                        }
                    }
                }
            }

            // Warnings
            PlasmaComponents.Label {
                font.pointSize: Kirigami.Theme.defaultFont.pointSize
                Layout.maximumWidth: Math.max(Kirigami.Units.gridUnit * 18, logoutButtonsRow.implicitWidth)
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.italic: true
                color: Qt.lighter(Kirigami.Theme.highlightColor, 1.35)
                text: i18ndp("plasma_shell_org.kde.plasma.desktop",
                             "One other user is currently logged in. If the computer is shut down or restarted, that user may lose work.",
                             "%1 other users are currently logged in. If the computer is shut down or restarted, those users may lose work.",
                             otherSessionsModel.count)
                textFormat: Text.PlainText
                visible: otherSessionsModel.count > 0 && (sdtype !== ShutdownType.ShutdownTypeNone || controls.showAllOptions)
            }

            PlasmaComponents.Label {
                font.pointSize: Kirigami.Theme.defaultFont.pointSize
                Layout.maximumWidth: Math.max(Kirigami.Units.gridUnit * 18, logoutButtonsRow.implicitWidth)
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.italic: true
                color: Qt.lighter(Kirigami.Theme.highlightColor, 1.35)
                text: isUefi
                    ? i18nd("plasma_shell_org.kde.plasma.desktop", "When restarted, the computer will enter UEFI firmware settings.")
                    : i18nd("plasma_shell_org.kde.plasma.desktop", "When restarted, the computer will enter the firmware setup screen.")
                textFormat: Text.PlainText
                visible: rebootToFirmwareSetup
            }

            PlasmaComponents.Label {
                font.pointSize: Kirigami.Theme.defaultFont.pointSize
                Layout.maximumWidth: Math.max(Kirigami.Units.gridUnit * 18, logoutButtonsRow.implicitWidth)
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.italic: true
                color: Qt.lighter(Kirigami.Theme.highlightColor, 1.35)
                text: i18nd("plasma_shell_org.kde.plasma.desktop", "When restarted, the computer will enter the boot loader menu.")
                textFormat: Text.PlainText
                visible: rebootToBootLoaderMenu
            }

            PlasmaComponents.Label {
                font.pointSize: Kirigami.Theme.defaultFont.pointSize
                Layout.maximumWidth: Math.max(Kirigami.Units.gridUnit * 18, logoutButtonsRow.implicitWidth)
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.italic: true
                color: Qt.lighter(Kirigami.Theme.highlightColor, 1.35)
                text: i18ndc("plasma_shell_org.kde.plasma.desktop", "%1 is a boot loader entry", "When restarted, the computer will switch to %1.", rebootToBootLoaderEntry)
                textFormat: Text.PlainText
                visible: rebootToBootLoaderEntry != ""
            }

            // Symmetric glass action buttons grid
            GridLayout {
                id: logoutButtonsRow

                readonly property int spacing: Kirigami.Units.largeSpacing
                rowSpacing: spacing
                columnSpacing: spacing
                uniformCellWidths: true
                uniformCellHeights: true

                Layout.topMargin: Kirigami.Units.smallSpacing
                Layout.alignment: Qt.AlignHCenter

                readonly property int buttonCount: visibleChildren.length
                readonly property real singleRowWidth: (Kirigami.Units.gridUnit * 8.5 * buttonCount) + (spacing * Math.max(0, buttonCount - 1))
                columns: singleRowWidth < (controls.width - Kirigami.Units.gridUnit * 8) ? Math.max(1, buttonCount) : Math.max(1, Math.ceil(buttonCount / 2))

                LogoutButton {
                    id: suspendButton
                    objectName: "suspendButton"
                    icon.name: "system-suspend"
                    text: controls.showAllOptions ? i18ndc("plasma_shell_org.kde.plasma.desktop", "Suspend to RAM", "Slee&p")
                                                  : i18ndc("plasma_shell_org.kde.plasma.desktop", "Suspend to RAM", "Slee&p Now")
                    onClicked: controls.hostRoot.sleepRequested()
                    KeyNavigation.left: cancelButton
                    KeyNavigation.right: hibernateButton.visible ? hibernateButton : (rebootButton.visible ? rebootButton : (shutdownButton.visible ? shutdownButton : (logoutButton.visible ? logoutButton : cancelButton)))
                    visible: spdMethods.SuspendState && controls.showAllOptions
                }

                LogoutButton {
                    id: hibernateButton
                    objectName: "hibernateButton"
                    icon.name: "system-suspend-hibernate"
                    text: controls.showAllOptions ? i18nd("plasma_shell_org.kde.plasma.desktop", "&Hibernate")
                                                  : i18nd("plasma_shell_org.kde.plasma.desktop", "&Hibernate Now")
                    onClicked: controls.hostRoot.hibernateRequested()
                    KeyNavigation.left: suspendButton.visible ? suspendButton : cancelButton
                    KeyNavigation.right: rebootButton.visible ? rebootButton : (shutdownButton.visible ? shutdownButton : (logoutButton.visible ? logoutButton : cancelButton))
                    visible: spdMethods.HibernateState && controls.showAllOptions
                }

                LogoutButton {
                    id: rebootButton
                    objectName: "rebootButton"
                    icon.name: softwareUpdatePending ? "system-reboot-update" : "system-reboot"
                    text: {
                        if (softwareUpdatePending) {
                            return i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button Keep short", "Install Updates and Restart")
                        }
                        return controls.showAllOptions ? i18nd("plasma_shell_org.kde.plasma.desktop", "&Restart")
                                                       : i18nd("plasma_shell_org.kde.plasma.desktop", "&Restart Now")
                    }
                    onClicked: {
                        if (softwareUpdatePending) {
                            controls.hostRoot.rebootUpdateRequested();
                        } else {
                            controls.hostRoot.rebootRequested();
                        }
                    }
                    KeyNavigation.left: hibernateButton.visible ? hibernateButton : (suspendButton.visible ? suspendButton : cancelButton)
                    KeyNavigation.right: rebootWithoutUpdatesButton.visible ? rebootWithoutUpdatesButton : (shutdownButton.visible ? shutdownButton : (logoutButton.visible ? logoutButton : cancelButton))
                    focus: sdtype === ShutdownType.ShutdownTypeReboot
                    visible: maysd && (sdtype === ShutdownType.ShutdownTypeReboot || controls.showAllOptions)
                }

                LogoutButton {
                    id: rebootWithoutUpdatesButton
                    objectName: "rebootWithoutUpdatesButton"
                    icon.name: "system-reboot"
                    text: controls.showAllOptions ? i18nd("plasma_shell_org.kde.plasma.desktop", "&Restart")
                                                  : i18nd("plasma_shell_org.kde.plasma.desktop", "&Restart Now")
                    onClicked: controls.hostRoot.rebootRequested()
                    KeyNavigation.left: rebootButton
                    KeyNavigation.right: shutdownButton.visible ? shutdownButton : (logoutButton.visible ? logoutButton : cancelButton)
                    visible: maysd && softwareUpdatePending && (sdtype === ShutdownType.ShutdownTypeReboot || controls.showAllOptions)
                }

                LogoutButton {
                    id: shutdownButton
                    objectName: "shutdownButton"
                    destructive: true
                    icon.name: softwareUpdatePending ? "system-shutdown-update" : "system-shutdown"
                    text: {
                        if (softwareUpdatePending) {
                            return i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button Keep short", "Install Updates and Shut Down")
                        }
                        return controls.showAllOptions ? i18nd("plasma_shell_org.kde.plasma.desktop", "&Shut Down")
                                                       : i18nd("plasma_shell_org.kde.plasma.desktop", "&Shut Down Now")
                    }
                    onClicked: {
                        if (softwareUpdatePending) {
                            controls.hostRoot.haltUpdateRequested();
                        } else {
                            controls.hostRoot.haltRequested();
                        }
                    }
                    KeyNavigation.left: rebootWithoutUpdatesButton.visible ? rebootWithoutUpdatesButton : (rebootButton.visible ? rebootButton : (hibernateButton.visible ? hibernateButton : (suspendButton.visible ? suspendButton : cancelButton)))
                    KeyNavigation.right: shutdownWithoutUpdatesButton.visible ? shutdownWithoutUpdatesButton : (logoutButton.visible ? logoutButton : cancelButton)
                    focus: sdtype === ShutdownType.ShutdownTypeHalt || controls.showAllOptions
                    visible: maysd && (sdtype === ShutdownType.ShutdownTypeHalt || controls.showAllOptions)
                }

                LogoutButton {
                    id: shutdownWithoutUpdatesButton
                    objectName: "shutdownWithoutUpdatesButton"
                    destructive: true
                    icon.name: "system-shutdown"
                    text: controls.showAllOptions ? i18nd("plasma_shell_org.kde.plasma.desktop", "&Shut Down")
                                                  : i18nd("plasma_shell_org.kde.plasma.desktop", "&Shut Down Now")
                    onClicked: controls.hostRoot.haltRequested()
                    KeyNavigation.left: shutdownButton
                    KeyNavigation.right: logoutButton.visible ? logoutButton : cancelButton
                    visible: maysd && softwareUpdatePending && (sdtype === ShutdownType.ShutdownTypeHalt || controls.showAllOptions)
                }

                LogoutButton {
                    id: logoutButton
                    objectName: "logoutButton"
                    icon.name: "system-log-out"
                    text: controls.showAllOptions ? i18nd("plasma_shell_org.kde.plasma.desktop", "&Log Out")
                                                  : i18nd("plasma_shell_org.kde.plasma.desktop", "&Log Out Now")
                    onClicked: controls.hostRoot.logoutRequested()
                    KeyNavigation.left: shutdownWithoutUpdatesButton.visible ? shutdownWithoutUpdatesButton : (shutdownButton.visible ? shutdownButton : (rebootWithoutUpdatesButton.visible ? rebootWithoutUpdatesButton : (rebootButton.visible ? rebootButton : (hibernateButton.visible ? hibernateButton : (suspendButton.visible ? suspendButton : cancelButton)))))
                    KeyNavigation.right: cancelButton
                    focus: sdtype === ShutdownType.ShutdownTypeNone
                    visible: canLogout && (sdtype === ShutdownType.ShutdownTypeNone || controls.showAllOptions)
                }

                LogoutButton {
                    id: cancelButton
                    objectName: "cancelButton"
                    icon.name: "dialog-cancel"
                    text: i18nd("plasma_shell_org.kde.plasma.desktop", "&Cancel")
                    onClicked: controls.hostRoot.cancelRequested()
                    KeyNavigation.left: logoutButton.visible ? logoutButton : (shutdownWithoutUpdatesButton.visible ? shutdownWithoutUpdatesButton : (shutdownButton.visible ? shutdownButton : (rebootWithoutUpdatesButton.visible ? rebootWithoutUpdatesButton : (rebootButton.visible ? rebootButton : (hibernateButton.visible ? hibernateButton : suspendButton)))))
                    KeyNavigation.right: suspendButton.visible ? suspendButton : (hibernateButton.visible ? hibernateButton : rebootButton)
                }
            }

            // Subtle Escape hint
            PlasmaComponents.Label {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 2
                text: "ESC"
                font.pointSize: Math.max(8, Kirigami.Theme.defaultFont.pointSize - 2)
                font.letterSpacing: 2
                color: Qt.rgba(238 / 255, 242 / 255, 246 / 255, 0.35)
                textFormat: Text.PlainText
            }
        }
    }
}
