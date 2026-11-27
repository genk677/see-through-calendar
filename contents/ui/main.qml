import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    property date viewDate: new Date()
    readonly property date today: new Date()
    property real bgOpacity: 0.15

    function cells() {
        var y = viewDate.getFullYear(), m = viewDate.getMonth()
        var first = new Date(y, m, 1)
        var offset = (first.getDay() - Qt.locale().firstDayOfWeek + 7) % 7
        var out = []
        for (var i = 0; i < 42; i++)
            out.push(new Date(y, m, 1 - offset + i))
            return out
    }

    function shiftMonth(delta) {
        viewDate = new Date(viewDate.getFullYear(), viewDate.getMonth() + delta, 1)
    }

    fullRepresentation: Item {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 16
        Layout.minimumHeight: Kirigami.Units.gridUnit * 16

        Rectangle {
            anchors.fill: parent
            radius: Kirigami.Units.gridUnit * 0.75
            color: Kirigami.Theme.backgroundColor
            opacity: root.bgOpacity
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.smallSpacing

            RowLayout {
                Layout.fillWidth: true
                PlasmaComponents.ToolButton {
                    icon.name: "go-previous"
                    onClicked: root.shiftMonth(-1)
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    font.bold: true
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.3
                    text: Qt.locale().monthName(root.viewDate.getMonth()) + " " + root.viewDate.getFullYear()
                    TapHandler { onTapped: root.viewDate = new Date() }
                }
                PlasmaComponents.ToolButton {
                    icon.name: "go-next"
                    onClicked: root.shiftMonth(1)
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 7
                columnSpacing: 0
                Repeater {
                    model: 7
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        opacity: 0.7
                        text: Qt.locale().dayName((Qt.locale().firstDayOfWeek + index) % 7, Locale.ShortFormat)
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 7
                rows: 6
                columnSpacing: 0
                rowSpacing: 0

                Repeater {
                    model: root.cells()
                    delegate: Item {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        readonly property bool inMonth: modelData.getMonth() === root.viewDate.getMonth()
                        readonly property bool isToday: modelData.toDateString() === root.today.toDateString()

                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.min(parent.width, parent.height) * 0.85
                            height: width
                            radius: width / 2
                            color: Kirigami.Theme.highlightColor
                            visible: isToday
                        }
                        PlasmaComponents.Label {
                            anchors.centerIn: parent
                            text: modelData.getDate()
                            opacity: inMonth ? 1 : 0.35
                            color: isToday ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                        }
                    }
                }
            }
        }
    }
}
