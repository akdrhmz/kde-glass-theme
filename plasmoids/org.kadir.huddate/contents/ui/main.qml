import QtQuick

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    switchWidth: 260
    switchHeight: 90

    // Anurati yalnızca A-Z gliflerini içerdiğinden Türkçe gün adları Anurati uyumlu yazılır
    readonly property var dayNames: ["PAZAR", "PAZARTESI", "SALI", "CARSAMBA", "PERSEMBE", "CUMA", "CUMARTESI"]
    readonly property var monthNames: ["OCAK", "ŞUBAT", "MART", "NİSAN", "MAYIS", "HAZİRAN", "TEMMUZ", "AĞUSTOS", "EYLÜL", "EKİM", "KASIM", "ARALIK"]

    property date now: new Date()

    readonly property string dayString: root.dayNames[root.now.getDay()]
    readonly property string dateString: {
        const d = root.now.getDate();
        return (d < 10 ? "0" + d : "" + d) + " " + root.monthNames[root.now.getMonth()] + " " + root.now.getFullYear();
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    fullRepresentation: Item {
        implicitWidth: column.implicitWidth + 16
        implicitHeight: column.implicitHeight + 12

        Column {
            id: column
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: 4
            anchors.rightMargin: 8
            spacing: 4

            Item {
                id: dayContainer
                width: dayText.implicitWidth
                height: dayText.implicitHeight

                Text {
                    text: root.dayString
                    x: 1.5
                    y: 2
                    color: "#66101418"
                    font.family: "Anurati"
                    font.pixelSize: 60
                    font.letterSpacing: 6
                    renderType: Text.NativeRendering
                }

                Text {
                    id: dayText
                    text: root.dayString
                    color: "#f5d8c8"
                    font.family: "Anurati"
                    font.pixelSize: 60
                    font.letterSpacing: 6
                    renderType: Text.NativeRendering
                }
            }

            Item {
                width: dayContainer.width
                height: dateText.implicitHeight

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.horizontalCenterOffset: 1
                    y: 1.5
                    text: root.dateString
                    color: "#66101418"
                    font.family: "Inter"
                    font.pixelSize: 16
                    font.letterSpacing: 3.5
                    font.weight: Font.DemiBold
                }

                Text {
                    id: dateText
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.dateString
                    color: "#f5dcd0"
                    font.family: "Inter"
                    font.pixelSize: 16
                    font.letterSpacing: 3.5
                    font.weight: Font.DemiBold
                }
            }
        }
    }
}
