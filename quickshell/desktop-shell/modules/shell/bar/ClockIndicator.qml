import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

MouseArea {
    id: root

    property bool showDate: true

    implicitWidth: contentColumn.implicitWidth
    implicitHeight: Appearance.sizes.barHeight
    cursorShape: Qt.PointingHandCursor
    onClicked: popup.toggle()

    ColumnLayout {
        id: contentColumn
        anchors.centerIn: parent
        spacing: -4

        StyledText {
            Layout.alignment: Qt.AlignRight
            text: DateTime.time
            font.pixelSize: Appearance.font.pixelSize.small
            font.weight: Font.DemiBold
            color: Appearance.colors.colOnLayer0
        }

        StyledText {
            Layout.alignment: Qt.AlignRight
            visible: root.showDate
            text: DateTime.longDate
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
        }
    }

    CalendarPopup {
        id: popup
        hoverTarget: root
    }
}
