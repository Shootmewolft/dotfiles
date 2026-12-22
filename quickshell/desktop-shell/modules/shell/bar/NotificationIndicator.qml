import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root

    required property color color
    property real silentOpacity: 0.5
    readonly property int displayedLimit: 9
    readonly property int unread: Notifications.unread

    spacing: 3
    opacity: Notifications.silent ? silentOpacity : 1

    MaterialSymbol {
        text: Notifications.silent ? "notifications_off" : "notifications"
        iconSize: Appearance.font.pixelSize.larger
        color: root.color
    }

    StyledText {
        visible: root.unread > 0
        text: root.unread > root.displayedLimit ? `${root.displayedLimit}+` : root.unread
        font.pixelSize: Appearance.font.pixelSize.small
        color: root.color
    }
}
