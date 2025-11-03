import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import QtQuick.Controls
import Quickshell.Io
import "."

PanelWindow {
    id: root

    Process {
        id: appLauncherWatcher
        running: true
        command: ["sh", "-c", "while true; do if [ -f /tmp/quickshell-applauncher.sock ]; then echo toggle; while [ -f /tmp/quickshell-applauncher.sock ]; do sleep 0.05; done; fi; sleep 0.1; done"]

        stdout: SplitParser {
            onRead: line => {
                if (line === "toggle") {
                    root.visible = !root.visible;
                }
            }
        }
    }

    property int hoveredIndex: -1
    property int selectedIndex: 0
    property var initialApps: []
    property var currentApps: []

    visible: false

    implicitWidth: 400
    implicitHeight: content.height

    anchors {
        top: true
    }

    margins.top: 16

    exclusiveZone: 0

    color: Utils.withOpacity(ThemeManager.colors.background, 0.85)

    focusable: true

    onVisibleChanged: {
        if (visible) {
            selectedIndex = 0;
            hoveredIndex = -1;
            searchInput.forceActiveFocus();
            searchInput.clear();
            loadApps();
        }
    }

    Process {
        id: appLoader
        running: false  // Don't auto-start, we'll trigger it manually
        command: [Quickshell.env("HOME") + "/.config/quickshell/scripts/list-apps.sh"]

        stdout: SplitParser {
            onRead: data => {
                const lines = data.split('\n');
                for (const line of lines) {
                    if (line.trim().length === 0)
                        continue;
                    const parts = line.split('|');
                    if (parts.length >= 4) {
                        root.initialApps.push({
                            appName: parts[0],
                            appDescription: parts[1],
                            appIcon: parts[2],
                            appCommand: parts[3]
                        });
                    }
                }
            }
        }

        onRunningChanged: {
            if (!running) {
                appLoader.running = false;
                root.currentApps = root.initialApps;
            }
        }
    }

    function loadApps() {
        root.initialApps = [];
        root.currentApps = [];
        appLoader.running = true;
    }

    Component.onCompleted: {
        loadApps();
    }

    Column {
        id: content

        anchors {
            left: parent.left
            right: parent.right
            margins: 4
        }

        TextInput {
            id: searchInput
            width: parent.width
            font.pixelSize: 14
            padding: 8
            selectByMouse: true
            cursorVisible: false
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            focus: true
            text: ""
            color: ThemeManager.colors.primary
            font {
                family: ThemeManager.fontFamily
            }

            Keys.onEscapePressed: root.requestClose()

            Keys.onUpPressed: {
                root.hoveredIndex = -1;
                if (root.selectedIndex === -1) {
                    root.selectedIndex = root.currentApps.length - 1;
                } else if (root.selectedIndex > 0) {
                    root.selectedIndex--;
                }
                appsView.positionViewAtIndex(root.selectedIndex, ListView.Contain);
            }

            Keys.onDownPressed: {
                root.hoveredIndex = -1;
                if (root.selectedIndex === -1) {
                    root.selectedIndex = 0;
                } else if (root.selectedIndex < root.currentApps.length - 1) {
                    root.selectedIndex++;
                }
                appsView.positionViewAtIndex(root.selectedIndex, ListView.Contain);
            }

            Keys.onReturnPressed: {
                if (root.selectedIndex >= 0 && root.selectedIndex < root.currentApps.length) {
                    launchApp(root.currentApps[root.selectedIndex].appCommand);
                }
            }

            Keys.onEnterPressed: {
                if (root.selectedIndex >= 0 && root.selectedIndex < root.currentApps.length) {
                    launchApp(root.currentApps[root.selectedIndex].appCommand);
                }
            }

            onTextChanged: {
                root.currentApps = fuzzyQuery(searchInput.text);
            }
        }

        Item {
            implicitWidth: parent.width
            height: 315

            ListView {
                id: appsView

                anchors.fill: parent
                anchors.margins: 6
                anchors.bottomMargin: 10

                flickableDirection: Flickable.VerticalFlick
                boundsBehavior: Flickable.DragOverBounds
                maximumFlickVelocity: 3500
                clip: true

                spacing: 8

                model: root.currentApps

                delegate: Item {
                    implicitWidth: parent.width
                    implicitHeight: 28 + 12

                    FlexboxLayout {
                        id: flexboxLayout
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        anchors.topMargin: 6
                        anchors.bottomMargin: 6
                        gap: 12

                        Image {
                            source: "/home/feyli/dotfiles/images/simbolo" + (index % 6 + 1) + (isSelected(index) ? "-black" : "")
                        }

                        Text {
                            text: modelData.appName
                            color: isSelected(index) ? ThemeManager.colors.background : ThemeManager.colors.primary
                            font {
                                family: ThemeManager.fontFamily
                                pixelSize: 14
                            }
                        }
                    }

                    Border {
                        borderColor: ThemeManager.colors.primary
                        commonBorderWidth: 2

                        color: Utils.withOpacity(isSelected(index) ? ThemeManager.colors.primary : ThemeManager.colors.background, 0.75)
                    }

                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: {
                            root.hoveredIndex = index;
                        }
                        onExited: {
                            root.hoveredIndex = -1;
                        }
                        onClicked: {
                            launchApp(modelData.appCommand);
                        }
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            }
        }
    }

    function isSelected(index) {
        return (index == selectedIndex) || (index == hoveredIndex);
    }

    function launchApp(command) {
        root.requestClose();

        Qt.callLater(() => {
            Quickshell.execDetached(["sh", "-c", command + " &"]);
        });
    }

    function requestClose() {
        visible = false;
    }

    function fuzzyQuery(search: string): var {
        return Fuzzy.go(search, root.initialApps, {
            all: true,
            keys: ["appName", "appCommand"]
        }).map(r => {
            return r.obj;
        });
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
