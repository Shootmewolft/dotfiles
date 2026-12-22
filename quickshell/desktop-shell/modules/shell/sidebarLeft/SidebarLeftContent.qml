import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.shell.sidebarLeft.todo
import qs.modules.shell.sidebarLeft.notes
import qs.modules.shell.sidebarRight.pomodoro
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Qt.labs.synchronizer

Item {
    id: root
    required property var scopeRoot
    property int sidebarPadding: 10
    anchors.fill: parent
    property bool translatorEnabled: Config.options.sidebar.translator.enable
    property bool todoEnabled: Config.options.sidebar.todo.enable
    property bool pomodoroEnabled: Config.options.sidebar.pomodoro.enable
    property bool notesEnabled: Config.options.sidebar.notes.enable
    property var tabButtonList: [
        ...(root.translatorEnabled ? [{"icon": "translate", "name": Translation.tr("Translator")}] : []),
        ...(root.todoEnabled ? [{"icon": "checklist", "name": Translation.tr("To Do")}] : []),
        ...(root.pomodoroEnabled ? [{"icon": "search_activity", "name": Translation.tr("Pomodoro")}] : []),
        ...(root.notesEnabled ? [{"icon": "edit_note", "name": Translation.tr("Notes")}] : [])
    ]
    property int tabCount: swipeView.count

    function focusActiveItem() {
        swipeView.currentItem.forceActiveFocus()
    }

    Keys.onPressed: (event) => {
        if (event.modifiers === Qt.ControlModifier) {
            if (event.key === Qt.Key_PageDown) {
                swipeView.incrementCurrentIndex()
                event.accepted = true;
            }
            else if (event.key === Qt.Key_PageUp) {
                swipeView.decrementCurrentIndex()
                event.accepted = true;
            }
        }
    }

    ColumnLayout {
        anchors {
            fill: parent
            margins: sidebarPadding
        }
        spacing: sidebarPadding

        Toolbar {
            visible: tabButtonList.length > 0
            Layout.alignment: Qt.AlignHCenter
            enableShadow: false
            ToolbarTabBar {
                id: tabBar
                Layout.alignment: Qt.AlignHCenter
                tabButtonList: root.tabButtonList
                currentIndex: swipeView.currentIndex
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitWidth: swipeView.implicitWidth
            implicitHeight: swipeView.implicitHeight
            radius: Appearance.rounding.normal
            color: Appearance.colors.colLayer1

            SwipeView { // Content pages
                id: swipeView
                anchors.fill: parent
                spacing: 10
                currentIndex: tabBar.currentIndex

                clip: true
                layer.enabled: true
                layer.effect: OpacityMask {
                    maskSource: Rectangle {
                        width: swipeView.width
                        height: swipeView.height
                        radius: Appearance.rounding.small
                    }
                }

                contentChildren: [
                    ...(root.translatorEnabled ? [translator.createObject()] : []),
                    ...(root.todoEnabled ? [todo.createObject()] : []),
                    ...(root.pomodoroEnabled ? [pomodoro.createObject()] : []),
                    ...(root.notesEnabled ? [notes.createObject()] : []),
                    ...(root.tabButtonList.length === 0 ? [placeholder.createObject()] : []),
                ]
            }
        }

        Component {
            id: translator
            Translator {}
        }
        Component {
            id: todo
            TodoWidget {}
        }
        Component {
            id: pomodoro
            PomodoroWidget {}
        }
        Component {
            id: notes
            NotesWidget {}
        }
        Component {
            id: placeholder
            Item {
                StyledText {
                    anchors.centerIn: parent
                    text: Translation.tr("Enjoy your empty sidebar...")
                    color: Appearance.colors.colSubtext
                }
            }
        }
    }
}