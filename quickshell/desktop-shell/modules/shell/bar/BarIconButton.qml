import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import QtQuick

RippleButton {
    id: root

    required property string iconName
    property color iconColor: Appearance.colors.colOnLayer0
    readonly property real disabledOpacity: 0.35

    implicitWidth: 26
    implicitHeight: 26
    buttonRadius: Appearance.rounding.full
    opacity: enabled ? 1 : disabledOpacity
    colBackground: ColorUtils.transparentize(Appearance.colors.colLayer1Hover, 1)
    colBackgroundHover: Appearance.colors.colLayer1Hover
    colRipple: Appearance.colors.colLayer1Active

    contentItem: MaterialSymbol {
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.iconName
        fill: 1
        iconSize: Appearance.font.pixelSize.larger
        color: root.iconColor
    }
}
