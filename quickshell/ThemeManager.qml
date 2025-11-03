pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    property var colors: themes["sangue"]
    property var fontFamily: "Eater"
    property var themes: {
        "sangue": {
            "background": "#000000",
            "primary": "#9E0C21",
            "secondary": "#4F0610"
        }
    }
}
