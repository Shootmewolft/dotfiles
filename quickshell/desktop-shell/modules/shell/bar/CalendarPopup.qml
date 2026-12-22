import qs.modules.common
import qs.modules.common.widgets
import qs.modules.shell.sidebarRight.calendar
import qs.services
import QtQuick
import QtQuick.Layouts

ClickPopup {
    id: root

    readonly property int visibleTaskLimit: 5
    readonly property var pendingTasks: Todo.list
        .map((task, index) => ({ content: task.content, index }))
        .filter(task => !Todo.list[task.index].done)

    onOpenChanged: if (open) calendarLoader.item.showCurrentMonth()

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 8

        Connections {
            target: DateTime
            function onLongDateChanged() {
                calendarLoader.active = false;
                calendarLoader.active = true;
            }
        }

        Loader {
            id: calendarLoader
            sourceComponent: Item {
                implicitWidth: calendar.width
                implicitHeight: calendar.implicitHeight

                function showCurrentMonth() {
                    calendar.monthShift = 0;
                }

                CalendarWidget {
                    id: calendar
                }
            }
        }

        StyledPopupHeaderRow {
            icon: "checklist"
            label: root.pendingTasks.length > 0 ? Translation.tr("To Do") : Translation.tr("No pending tasks")
        }

        Repeater {
            model: root.pendingTasks.slice(0, root.visibleTaskLimit)

            RowLayout {
                id: taskRow
                required property var modelData
                Layout.fillWidth: true
                Layout.maximumWidth: calendarLoader.implicitWidth
                spacing: 4

                BarIconButton {
                    iconName: "radio_button_unchecked"
                    onClicked: Todo.markDone(taskRow.modelData.index)
                }

                StyledText {
                    Layout.fillWidth: true
                    text: taskRow.modelData.content
                    elide: Text.ElideRight
                    color: Appearance.colors.colOnSurfaceVariant
                }
            }
        }

        StyledText {
            visible: root.pendingTasks.length > root.visibleTaskLimit
            text: Translation.tr("... and %1 more").arg(root.pendingTasks.length - root.visibleTaskLimit)
            color: Appearance.colors.colSubtext
        }

        StyledPopupValueRow {
            Layout.fillWidth: true
            icon: "timelapse"
            label: Translation.tr("System uptime:")
            value: DateTime.uptime
        }
    }
}
