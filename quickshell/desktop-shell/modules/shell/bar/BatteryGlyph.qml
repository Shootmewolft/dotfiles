import qs.modules.common
import qs.modules.common.functions
import QtQuick

Item {
    id: root

    required property real level
    required property color color
    property real bodyWidth: 25
    property real bodyHeight: 13
    property real inset: 2.5

    readonly property color shellColor: ColorUtils.applyAlpha(root.color, 0.5)

    implicitWidth: bodyWidth + terminal.width + terminal.anchors.leftMargin
    implicitHeight: bodyHeight

    Rectangle {
        id: body
        width: root.bodyWidth
        height: root.bodyHeight
        radius: 4.5
        color: "transparent"
        border.width: 1
        border.color: root.shellColor

        Rectangle {
            readonly property real availableWidth: body.width - root.inset * 2
            x: root.inset
            y: root.inset
            width: Math.max(radius * 2, availableWidth * Math.min(1, root.level))
            height: body.height - root.inset * 2
            radius: 2.5
            color: root.color

            Behavior on width {
                animation: Appearance.animation.elementMove.numberAnimation.createObject(this)
            }
        }
    }

    Rectangle {
        id: terminal
        anchors {
            left: body.right
            leftMargin: 1
            verticalCenter: body.verticalCenter
        }
        width: 2
        height: 5
        radius: 1
        color: root.shellColor
    }
}
