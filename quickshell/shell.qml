import Quickshell
import QtQuick
import Quickshell.Io

ShellRoot {
    FontLoader {
        id: eaterFont
        source: "fonts/Eater-Regular.ttf"
    }

    Bar {}

    AppLauncher {}

    MusicPlayer {}
}
