import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

ClickPopup {
    id: root

    property int armedPort: 0
    readonly property int confirmationTimeout: 3000

    onOpenChanged: {
        armedPort = 0;
        if (open) DevServers.refresh();
    }

    function requestStop(server) {
        if (root.armedPort !== server.port) {
            root.armedPort = server.port;
            return;
        }
        root.armedPort = 0;
        DevServers.stop(server);
    }

    function formatUptime(minutes) {
        const hours = Math.floor(minutes / 60);
        const days = Math.floor(hours / 24);
        if (days > 0) return `${days}d ${hours % 24}h`;
        return hours > 0 ? `${hours}h ${minutes % 60}m` : `${minutes}m`;
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 8

        Timer {
            interval: root.confirmationTimeout
            running: root.armedPort !== 0
            onTriggered: root.armedPort = 0
        }

        StyledPopupHeaderRow {
            icon: "dns"
            label: Translation.tr("Dev servers")
        }

        StyledText {
            visible: DevServers.servers.length === 0
            text: Translation.tr("Nothing running")
            color: Appearance.colors.colSubtext
        }

        Repeater {
            model: DevServers.servers

            RowLayout {
                id: serverRow
                required property var modelData
                readonly property bool armed: root.armedPort === modelData.port
                Layout.fillWidth: true
                spacing: 12

                StyledText {
                    text: `:${serverRow.modelData.port}`
                    font.weight: Font.DemiBold
                    color: Appearance.colors.colOnSurfaceVariant
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: -2

                    StyledText {
                        text: [serverRow.modelData.project, serverRow.modelData.package].filter(Boolean).join(" / ")
                        color: Appearance.colors.colOnSurfaceVariant
                    }

                    StyledText {
                        text: serverRow.armed ? Translation.tr("Click again to stop") : `${serverRow.modelData.framework} • ${serverRow.modelData.memoryMb} MB • ${root.formatUptime(serverRow.modelData.uptimeMinutes)}`
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: serverRow.armed ? Appearance.colors.colError : Appearance.colors.colSubtext
                    }
                }

                RowLayout {
                    Layout.fillWidth: false
                    spacing: 2

                    BarIconButton {
                        iconName: "open_in_new"
                        onClicked: {
                            DevServers.openInBrowser(serverRow.modelData);
                            root.open = false;
                        }
                    }

                    BarIconButton {
                        iconName: "stop_circle"
                        iconColor: serverRow.armed ? Appearance.colors.colError : Appearance.colors.colOnLayer0
                        onClicked: root.requestStop(serverRow.modelData)
                    }
                }
            }
        }
    }
}
