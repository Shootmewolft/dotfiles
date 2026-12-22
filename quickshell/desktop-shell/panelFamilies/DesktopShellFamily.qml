import QtQuick
import Quickshell

import qs.modules.common
import qs.modules.shell.background
import qs.modules.shell.bar
import qs.modules.shell.cheatsheet
import qs.modules.shell.dock
import qs.modules.shell.lock
import qs.modules.shell.mediaControls
import qs.modules.shell.notificationPopup
import qs.modules.shell.onScreenDisplay
import qs.modules.shell.overview
import qs.modules.shell.polkit
import qs.modules.shell.regionSelector
import qs.modules.shell.screenCorners
import qs.modules.shell.sessionScreen
import qs.modules.shell.sidebarLeft
import qs.modules.shell.sidebarRight
import qs.modules.shell.verticalBar
import qs.modules.shell.wallpaperSelector

Scope {
    PanelLoader { extraCondition: !Config.options.bar.vertical; component: Bar {} }
    PanelLoader { component: Background {} }
    PanelLoader { component: Cheatsheet {} }
    PanelLoader { extraCondition: Config.options.dock.enable; component: Dock {} }
    PanelLoader { component: Lock {} }
    PanelLoader { component: MediaControls {} }
    PanelLoader { component: NotificationPopup {} }
    PanelLoader { component: OnScreenDisplay {} }
    PanelLoader { component: Overview {} }
    PanelLoader { component: Polkit {} }
    PanelLoader { component: RegionSelector {} }
    PanelLoader { component: ScreenCorners {} }
    PanelLoader { component: SessionScreen {} }
    PanelLoader { component: SidebarLeft {} }
    PanelLoader { component: SidebarRight {} }
    PanelLoader { extraCondition: Config.options.bar.vertical; component: VerticalBar {} }
    PanelLoader { component: WallpaperSelector {} }
}
