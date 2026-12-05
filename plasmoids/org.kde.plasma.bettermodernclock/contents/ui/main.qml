import QtQml
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    // Dynamically switch between the system shadow and a clean background
    Plasmoid.backgroundHints: plasmoid.configuration.useSystemShadow ? (PlasmaCore.Types.ShadowBackground | PlasmaCore.Types.ConfigurableBackground) : PlasmaCore.Types.ConfigurableBackground

    // loading fonts
    FontLoader {
        id: font_anurati
        source: "../fonts/Anurati.otf"
    }
    FontLoader {
        id: font_poppins
        source: "../fonts/Poppins.ttf"
    }

    // setting preferred size
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {

        // Set a flexible layout that lets you resize the box on your desktop
        implicitWidth: 400
        implicitHeight: 200

        Layout.minimumWidth: 100
        Layout.minimumHeight: 50

        QtObject {
            id: clockConfig

            property bool use24HourFormat: plasmoid.configuration.use_24_hour_format
            property string timeCharacter: plasmoid.configuration.time_character
            property string dateFormat: plasmoid.configuration.date_format
            property string timeFormat: plasmoid.configuration.time_format
            property bool useLocalDayName: plasmoid.configuration.use_local_day_name
            property bool useLocalDateName: plasmoid.configuration.use_local_date_name

            readonly property string default24HourFormat: "hh:mm"
            readonly property string default12HourFormat: "hh:mm AP"

            function currentTimeFormat() {
                var customFormat = timeFormat ? timeFormat.trim() : ""
                return (customFormat && customFormat.length > 0) ? customFormat : (use24HourFormat ? default24HourFormat : default12HourFormat)
            }

            onUse24HourFormatChanged: clockTimer.updateClock()
            onTimeCharacterChanged: clockTimer.updateClock()
            onDateFormatChanged: clockTimer.updateClock()
            onUseLocalDayNameChanged: clockTimer.updateClock()
            onUseLocalDateNameChanged: clockTimer.updateClock()
            onTimeFormatChanged: clockTimer.updateClock()
        }

        // Self-aligning timer locked to the exact OS second/minute boundary
        Timer {
            id: clockTimer
            running: true
            repeat: true
            interval: 100

            function updateClock() {
                var curDate = new Date()
                var format = clockConfig.currentTimeFormat()
                var needsSeconds = /s{1,2}/.test(format)

                var formatted = ""
                try {
                    formatted = Qt.formatTime(curDate, format)
                } catch (e) {
                    formatted = ""
                }
                if (formatted === "") {
                    format = clockConfig.use24HourFormat ? clockConfig.default24HourFormat : clockConfig.default12HourFormat
                        needsSeconds = /s{1,2}/.test(format)
                        formatted = Qt.formatTime(curDate, format)
                }

                // Day name - localized or english (transliterate only when Anurati is active since Anurati lacks Turkish diacritics)
                var dayStr = clockConfig.useLocalDayName
                    ? curDate.toLocaleString(Qt.locale(), "dddd").toLocaleUpperCase()
                    : Qt.formatDate(curDate, "dddd").toUpperCase()
                if (plasmoid.configuration.fontFamilyDay === "Anurati") {
                    dayStr = dayStr.replace(/İ/g, "I").replace(/I/g, "I").replace(/Ş/g, "S").replace(/Ç/g, "C").replace(/Ğ/g, "G").replace(/Ö/g, "O").replace(/Ü/g, "U")
                }
                display_day.text = dayStr

                // Date - localized or english
                if (clockConfig.useLocalDateName) {
                    display_date.text = curDate.toLocaleString(Qt.locale(), clockConfig.dateFormat).toLocaleUpperCase()
                } else {
                    display_date.text = Qt.formatDate(curDate, clockConfig.dateFormat).toUpperCase()
                }

                display_time.text = clockConfig.timeCharacter + " " + formatted + " " + clockConfig.timeCharacter

                // Snap the next trigger to the exact .000ms boundary of the next second or minute
                var ms = curDate.getMilliseconds()
                if (needsSeconds) {
                    interval = Math.max(50, 1000 - ms)
                } else {
                    var secs = curDate.getSeconds()
                    interval = Math.max(100, (60 - secs) * 1000 - ms)
                }
            }

            onTriggered: updateClock()
            Component.onCompleted: updateClock()
        }

        // Main Content Container
        Item {
            id: container
            anchors.centerIn: parent
            width: parent.width
            height: parent.height

            // 1. The Day Name
            PlasmaComponents.Label {
                id: display_day
                visible: plasmoid.configuration.show_day
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
                horizontalAlignment: Text.AlignHCenter

                // FIX: Explicitly limit the height of the label to cut off the font padding
                // This forces the "container" to end where the letters end
                height: implicitHeight * 0.75

                font.pixelSize: plasmoid.configuration.day_font_size
                font.letterSpacing: plasmoid.configuration.day_letter_spacing
                font.family: plasmoid.configuration.fontFamilyDay || font_anurati.name
                color: plasmoid.configuration.day_font_color
                style: plasmoid.configuration.showDayOutline ? Text.Outline : Text.Normal
                styleColor: plasmoid.configuration.showDayOutline ? plasmoid.configuration.dayOutlineColor : "transparent"

                fontSizeMode: Text.Fit
                minimumPixelSize: 12
            }

            // 2. The Date
            PlasmaComponents.Label {
                id: display_date
                visible: plasmoid.configuration.show_date

                // FIX: Anchor to the bottom of the (now smaller) Day label
                // And use a more aggressive margin to pull it up
                anchors.top: display_day.bottom
                anchors.topMargin: -10

                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
                horizontalAlignment: Text.AlignHCenter

                font.pixelSize: plasmoid.configuration.date_font_size
                font.letterSpacing: plasmoid.configuration.date_letter_spacing
                font.family: plasmoid.configuration.fontFamilyDate || font_poppins.name
                color: plasmoid.configuration.date_font_color
                style: plasmoid.configuration.showDateOutline ? Text.Outline : Text.Normal
                styleColor: plasmoid.configuration.showDateOutline ? plasmoid.configuration.dateOutlineColor : "transparent"
            }

            // 3. The Time
            PlasmaComponents.Label {
                id: display_time
                visible: plasmoid.configuration.show_time
                // Anchor to the BOTTOM of the Date label
                anchors.top: display_date.bottom
                anchors.topMargin: 0
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
                horizontalAlignment: Text.AlignHCenter

                font.pixelSize: plasmoid.configuration.time_font_size
                font.family: plasmoid.configuration.fontFamilyTime || font_poppins.name
                color: plasmoid.configuration.time_font_color
                font.letterSpacing: plasmoid.configuration.time_letter_spacing
                style: plasmoid.configuration.showTimeOutline ? Text.Outline : Text.Normal
                styleColor: plasmoid.configuration.showTimeOutline ? plasmoid.configuration.timeOutlineColor : "transparent"
            }
        }
    }
}
