import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

MouseArea {
    id: root

    readonly property var servers: DevServers.servers

    implicitWidth: contentRow.implicitWidth
    implicitHeight: Appearance.sizes.barHeight
    cursorShape: Qt.PointingHandCursor
    onClicked: popup.toggle()

    RowLayout {
        id: contentRow
        anchors.centerIn: parent
        spacing: 4

        MaterialSymbol {
            text: "dns"
            iconSize: Appearance.font.pixelSize.larger
            color: Appearance.colors.colOnLayer0
        }

        StyledText {
            text: root.servers.length === 1 ? `:${root.servers[0].port}` : root.servers.length
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colors.colOnLayer0
        }
    }

    DevServersPopup {
        id: popup
        hoverTarget: root
    }
}
