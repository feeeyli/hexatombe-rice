import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import "."

PanelWindow {
    id: root

    anchors {
        left: true
    }

    implicitWidth: content.width
    implicitHeight: content.height

    property var currentTime: ["04", "13"]
    property var currentDate: ["02", "11"]

    margins {
        left: 8
    }

    color: ThemeManager.colors.background

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: {
            const now = new Date();

            root.currentTime = [String(now.getHours()).padStart(2, '0'), String(now.getMinutes()).padStart(2, '0')];
            root.currentDate = [String(now.getDate()).padStart(2, '0'), String(now.getMonth()).padStart(2, '0')];
        }
    }

    Column {
        id: content
        padding: 4 + 6
        topPadding: 4 + 12
        bottomPadding: 4 + 12
        spacing: 16

        Column {
            spacing: 6

            Repeater {
                model: Hyprland.workspaces

                Rectangle {
                    width: 28
                    height: 28
                    color: "transparent"

                    Image {
                        anchors.centerIn: parent
                        opacity: modelData.active ? 1 : 0.5

                        source: "/home/feyli/dotfiles/images/simbolo" + ((modelData.id - 1) % 6 + 1)
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Hyprland.dispatch("workspace " + modelData.id)

                        hoverEnabled: true
                        onEntered: label.visible = true
                        onExited: label.visible = false
                    }

                    Rectangle {
                        id: label
                        visible: false

                        anchors.fill: parent
                        color: "#80000000"

                        Text {
                            text: modelData.id
                            font {
                                family: ThemeManager.fontFamily
                                pixelSize: 28
                            }
                            color: ThemeManager.colors.primary
                            anchors.centerIn: parent
                        }
                    }
                }
            }
        }

        Column {
            FlexboxLayout {
                direction: FlexboxLayout.Column
                alignItems: FlexboxLayout.AlignCenter
                gap: -18
                height: 65

                Text {
                    color: ThemeManager.colors.primary
                    font {
                        family: ThemeManager.fontFamily
                        pixelSize: 24
                    }
                    text: root.currentTime[0]
                    horizontalAlignment: Text.AlignHCenter
                }

                Text {
                    color: ThemeManager.colors.primary
                    font {
                        family: ThemeManager.fontFamily
                        pixelSize: 20
                    }
                    text: root.currentTime[1]
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            Item {
                height: 40
                width: 28

                Text {
                    color: ThemeManager.colors.primary
                    font {
                        family: ThemeManager.fontFamily
                        pixelSize: 15
                    }
                    text: root.currentDate[0]
                }

                Text {
                    anchors.right: parent.right
                    color: ThemeManager.colors.primary
                    font {
                        family: ThemeManager.fontFamily
                        pixelSize: 15
                    }
                    text: root.currentDate[1]
                    y: 10
                }
            }
        }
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
