import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io
import "."

PanelWindow {
    id: root

    property string songTitle: ""
    property string artist: ""
    property real position: 0
    property real length: 100
    property bool isPlaying: false
    property var visualizerBars: []

    anchors {
        bottom: true
    }

    margins.bottom: 16

    implicitWidth: 666
    implicitHeight: 200

    exclusiveZone: 0

    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell-audio"

    color: Utils.withOpacity(ThemeManager.colors.background, 0.75)

    Component.onCompleted: {
        let bars = [];
        for (let i = 0; i < 50; i++) {
            bars.push(0.05);
        }
        root.visualizerBars = bars;
    }

    Process {
        id: cavaReader
        command: ["sh", "-c", "cava -p ~/.config/cava/config_widget 2>/dev/null | while IFS= read -r line; do echo \"$line\"; done"]
        running: true
        property int lineCount: 0

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: data => {
                cavaReader.lineCount++;

                const values = data.trim().split(';');
                if (values.length > 0) {
                    let bars = [];
                    for (let i = 0; i < 50; i++) {
                        if (i < values.length && values[i] !== '') {
                            const val = parseInt(values[i]);
                            if (!isNaN(val)) {
                                const normalized = Math.min(Math.max(val / 100, 0.05), 1.0);
                                bars.push(normalized);
                            } else {
                                bars.push(0.05);
                            }
                        } else {
                            bars.push(0.05);
                        }
                    }
                    root.visualizerBars = bars;
                }
            }
        }

        stderr: SplitParser {
            onRead: data => {
                console.log("Audio/Cava stderr:", data);
            }
        }

        onRunningChanged: {
            if (!running) {
                console.log("Audio: Cava stopped (processed " + lineCount + " lines), restarting in 3s...");
                lineCount = 0;
                restartCavaTimer.start();
            }
        }
    }

    Timer {
        id: restartCavaTimer
        interval: 3000
        running: false
        repeat: false
        onTriggered: {
            console.log("Audio: Restarting cava...");
            cavaReader.running = true;
        }
    }

    Process {
        id: mediaReader
        command: ["playerctl", "metadata", "--format", "{{title}}|{{artist}}|{{position}}|{{mpris:length}}|{{status}}"]
        running: false
        property string output: ""

        stdout: SplitParser {
            onRead: data => {
                mediaReader.output = data.trim();
            }
        }

        onRunningChanged: {
            if (!running && output) {
                const parts = output.split('|');
                if (parts.length >= 5) {
                    root.songTitle = parts[0] || "Unknown";
                    root.artist = parts[1] || "Unknown Artist";
                    root.position = parseInt(parts[2]) / 1000000 || 0;
                    root.length = parseInt(parts[3]) / 1000000 || 100;
                    root.isPlaying = parts[4] === "Playing";
                }
                output = "";
            }
        }
    }

    Process {
        id: playerctl
        running: false
    }

    Timer {
        interval: 500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            mediaReader.running = true;
        }
    }

    Column {
        anchors.fill: parent
        padding: 4

        Row {
            anchors {
                left: parent.left
                right: parent.right
                margins: 16
            }
            height: parent.height - musicInfo.height - 8
            spacing: 3

            Repeater {
                model: root.visualizerBars

                Rectangle {
                    width: (parent.width - (49 * parent.spacing)) / 50
                    height: parent.height * modelData
                    anchors.bottom: parent.bottom

                    color: ThemeManager.colors.primary
                    opacity: root.isPlaying ? 0.95 : 0.15

                    Behavior on height {
                        NumberAnimation {
                            duration: 50
                            easing.type: Easing.OutCubic
                        }
                    }

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 400
                        }
                    }
                }
            }
        }

        FlexboxLayout {
            id: musicInfo
            width: parent.width - 8
            justifyContent: FlexboxLayout.JustifyCenter
            alignItems: FlexboxLayout.AlignCenter
            gap: 32

            Image {
                source: root.isPlaying ? "/home/feyli/dotfiles/images/pause" : "/home/feyli/dotfiles/images/play"

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        playerctl.command = ["playerctl", "play-pause"];
                        playerctl.running = true;
                    }
                }
            }

            Text {
                color: ThemeManager.colors.primary
                font {
                    family: ThemeManager.fontFamily
                    pixelSize: 14
                }
                text: `${root.songTitle} - ${root.artist}`
            }

            Text {
                color: ThemeManager.colors.primary
                font {
                    family: ThemeManager.fontFamily
                    pixelSize: 14
                }
                text: `${root.formatTime(root.position)} / ${root.formatTime(root.length)}`
            }
        }
    }

    function formatTime(seconds) {
        const totalSeconds = Math.floor(seconds);
        const minutes = Math.floor(totalSeconds / 60);
        const remainingSeconds = totalSeconds % 60;
        const formattedTime = `${minutes.toString().padStart(2, '0')}:${remainingSeconds.toString().padStart(2, '0')}`;
        return formattedTime;
    }

    Border {
        commonBorderWidth: 2
        borderColor: ThemeManager.colors.secondary
        zValue: -1
    }

    Border {
        commonBorderWidth: 4
        borderColor: ThemeManager.colors.primary
        zValue: -2
    }
}
