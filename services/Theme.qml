import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons

// The plugin receives theme updates from Omarchy. Standalone uses the very same
// singleton loaders; periodic reload handles replacement of the theme symlink.
Item {
    property bool standalone: false
    FileView {
        id: colors
        path: Commons.Color.currentThemePath + "/colors.toml"
        printErrors: false
        onLoaded: Commons.Color.loadColors(text())
    }
    FileView {
        id: surfaces
        path: Commons.Color.currentThemePath + "/shell.toml"
        printErrors: false
        onLoaded: Commons.Color.loadShell(text())
        onLoadFailed: Commons.Color.loadShell("")
    }
    Timer {
        interval: 2500
        repeat: true
        running: standalone
        onTriggered: {
            colors.reload();
            surfaces.reload();
        }
    }
}
