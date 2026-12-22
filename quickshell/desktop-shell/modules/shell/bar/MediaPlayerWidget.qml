import qs
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets

Item {
    id: root

    property real textWidth: controls.implicitWidth
    readonly property MprisPlayer player: MprisController.activePlayer
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string title: {
        const cleanTitle = StringUtils.cleanMusicTitle(player?.trackTitle);
        return artist.length > 0 ? cleanTitle : StringUtils.cleanWebTitle(cleanTitle);
    }
    readonly property bool showControls: hoverHandler.hovered
    readonly property real progress: (player?.length ?? 0) > 0 ? Math.min(1, player.position / player.length) : 0
    readonly property real artSize: 26
    readonly property real contentOffset: -2
    readonly property real pausedOpacity: 0.55

    implicitWidth: artSize + textArea.anchors.leftMargin + textWidth
    implicitHeight: Appearance.sizes.baseBarHeight

    component FadeBehavior: Behavior {
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
    }

    Timer {
        running: root.playing
        interval: Config.options.resources.updateInterval
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    HoverHandler {
        id: hoverHandler
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton | Qt.BackButton | Qt.ForwardButton
        onPressed: event => {
            switch (event.button) {
            case Qt.LeftButton:
                GlobalStates.mediaControlsOpen = !GlobalStates.mediaControlsOpen;
                break;
            case Qt.MiddleButton:
                MprisController.togglePlaying();
                break;
            case Qt.BackButton:
                MprisController.previous();
                break;
            default:
                MprisController.next();
            }
        }
    }

    ClippingRectangle {
        id: art
        anchors {
            left: parent.left
            verticalCenter: parent.verticalCenter
            verticalCenterOffset: root.contentOffset
        }
        width: root.artSize
        height: root.artSize
        radius: 7
        color: Appearance.colors.colGlassBorder
        opacity: root.playing ? 1 : root.pausedOpacity

        FadeBehavior on opacity {}

        MaterialSymbol {
            anchors.centerIn: parent
            visible: artImage.status !== Image.Ready
            text: "music_note"
            fill: 1
            iconSize: Appearance.font.pixelSize.normal
            color: Appearance.colors.colOnLayer0
        }

        Image {
            id: artImage
            anchors.fill: parent
            source: root.player?.trackArtUrl ?? ""
            sourceSize: Qt.size(root.artSize * 2, root.artSize * 2)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }

    Item {
        id: textArea
        anchors {
            left: art.right
            leftMargin: 8
            right: parent.right
            top: parent.top
            bottom: parent.bottom
        }

        ColumnLayout {
            id: trackInfo
            anchors {
                left: parent.left
                right: parent.right
                verticalCenter: parent.verticalCenter
                verticalCenterOffset: root.contentOffset
            }
            spacing: -4
            opacity: root.showControls ? 0 : root.playing ? 1 : root.pausedOpacity

            FadeBehavior on opacity {}

            StyledText {
                Layout.fillWidth: true
                text: root.title
                elide: Text.ElideRight
                font.pixelSize: Appearance.font.pixelSize.small
                color: Appearance.colors.colOnLayer0
            }

            StyledText {
                Layout.fillWidth: true
                visible: root.artist.length > 0
                text: root.artist
                elide: Text.ElideRight
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colSubtext
            }
        }

        RowLayout {
            id: controls
            anchors {
                horizontalCenter: parent.horizontalCenter
                verticalCenter: parent.verticalCenter
                verticalCenterOffset: root.contentOffset
            }
            spacing: 4
            enabled: root.showControls
            opacity: root.showControls ? 1 : 0

            FadeBehavior on opacity {}

            BarIconButton {
                iconName: "skip_previous"
                enabled: MprisController.canGoPrevious
                onClicked: MprisController.previous()
            }

            BarIconButton {
                iconName: root.playing ? "pause" : "play_arrow"
                enabled: MprisController.canTogglePlaying
                onClicked: MprisController.togglePlaying()
            }

            BarIconButton {
                iconName: "skip_next"
                enabled: MprisController.canGoNext
                onClicked: MprisController.next()
            }
        }
    }

    Rectangle {
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            bottomMargin: 3
        }
        height: 2
        radius: 1
        color: Appearance.colors.colGlassBorder

        Rectangle {
            width: parent.width * root.progress
            height: parent.height
            radius: parent.radius
            color: Appearance.colors.colOnLayer0
            opacity: root.playing ? 1 : root.pausedOpacity
        }
    }
}
