import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: bar
    required property var theme
    required property var diagState
    required property var monState

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: 34
    color: "transparent"

    property string clockText: Qt.formatDateTime(new Date(), "ddd dd MMM  HH:mm")
    property string netText: "Net"
    property string volText: "Vol"
    property string batText: ""
    property bool dictateActive: false

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            bar.clockText = Qt.formatDateTime(new Date(), "ddd dd MMM  HH:mm");
            statusProc.running = true;
        }
    }

    Process {
        id: statusProc
        command: ["bash", "-lc", "
            vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk '{if($3==\"[MUTED]\") print \"MUTE\"; else printf \"%d%%\", $2*100}');
            net=$(nmcli -t -f TYPE,STATE,CONNECTION dev 2>/dev/null | awk -F: '$2==\"connected\"{print $3; exit}');
            bat=$(cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -n1);
            dic=$(test -f /tmp/obuntu-dictate.pid && echo 1 || echo 0);
            printf '%s|%s|%s|%s' \"${vol:-—}\" \"${net:-Offline}\" \"${bat:-}\" \"$dic\"
        "]
        stdout: SplitParser {
            onRead: data => {
                const parts = data.trim().split("|");
                if (parts.length >= 4) {
                    bar.volText = parts[0];
                    bar.netText = parts[1];
                    bar.batText = parts[2] ? (parts[2] + "%") : "";
                    bar.dictateActive = parts[3] === "1";
                }
            }
        }
    }

    function runCmd(cmd) {
        Quickshell.execDetached(["bash", "-lc", cmd]);
    }

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        anchors.topMargin: 4
        radius: 8
        color: bar.theme.bg
        border.color: bar.theme.border
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 8

            // LEFT: Omarchy / Obuntu Unified Menu + Workspaces
            Rectangle {
                implicitHeight: 22
                implicitWidth: menuLbl.implicitWidth + 14
                radius: 5
                color: menuMa.containsMouse ? bar.theme.accent : bar.theme.surface
                Text {
                    id: menuLbl
                    anchors.centerIn: parent
                    text: "◈ Obuntu"
                    color: menuMa.containsMouse ? bar.theme.bg : bar.theme.accent
                    font.pixelSize: 12
                    font.bold: true
                }
                MouseArea {
                    id: menuMa
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: bar.runCmd("obuntu-menu")
                }
            }

            // Workspaces 1..10
            Row {
                spacing: 4
                Repeater {
                    model: 10
                    delegate: Rectangle {
                        readonly property int wsId: index + 1
                        readonly property bool isFocused: Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === wsId
                        implicitWidth: isFocused ? 24 : 18
                        implicitHeight: 20
                        radius: 4
                        color: isFocused ? bar.theme.accent : bar.theme.surface
                        Text {
                            anchors.centerIn: parent
                            text: wsId === 10 ? "0" : wsId.toString()
                            color: isFocused ? bar.theme.bg : bar.theme.muted
                            font.pixelSize: 11
                            font.bold: isFocused
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: Hyprland.dispatch("workspace " + wsId)
                        }
                    }
                }
            }

            // Quick Actions button (Super+Ctrl+Alt+Space)
            Rectangle {
                implicitHeight: 22
                implicitWidth: qaLbl.implicitWidth + 12
                radius: 5
                color: qaMa.containsMouse ? bar.theme.accent2 : bar.theme.surface
                Text {
                    id: qaLbl
                    anchors.centerIn: parent
                    text: "⚡ Quick"
                    color: qaMa.containsMouse ? bar.theme.bg : bar.theme.fg
                    font.pixelSize: 11
                }
                MouseArea {
                    id: qaMa
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: bar.runCmd("obuntu-quick-actions")
                }
            }

            Item { Layout.fillWidth: true }

            // CENTRE: Clock + Instant Update / CE+ Status + Dictation Pill
            Row {
                spacing: 8

                Rectangle {
                    visible: bar.dictateActive
                    implicitHeight: 22
                    implicitWidth: dicLbl.implicitWidth + 12
                    radius: 5
                    color: bar.theme.red
                    Text {
                        id: dicLbl
                        anchors.centerIn: parent
                        text: "● DICTATING"
                        color: bar.theme.bg
                        font.pixelSize: 11
                        font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: bar.runCmd("obuntu-dictate stop")
                    }
                }

                Rectangle {
                    implicitHeight: 22
                    implicitWidth: clkLbl.implicitWidth + 16
                    radius: 5
                    color: bar.theme.surface
                    Text {
                        id: clkLbl
                        anchors.centerIn: parent
                        text: bar.clockText
                        color: bar.theme.fg
                        font.pixelSize: 12
                        font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: bar.runCmd("obuntu-menu utilities")
                    }
                }

                // CE+ & Instant Updates indicator
                Rectangle {
                    implicitHeight: 22
                    implicitWidth: ceLbl.implicitWidth + 12
                    radius: 5
                    color: (bar.diagState.pending_security || 0) > 0 ? bar.theme.yellow : bar.theme.surface
                    Text {
                        id: ceLbl
                        anchors.centerIn: parent
                        text: (bar.diagState.pending_security || 0) > 0
                            ? ("↑ " + bar.diagState.pending_security + " Sec")
                            : ("🛡 CE+ " + (bar.diagState.ce_status || "OK"))
                        color: (bar.diagState.pending_security || 0) > 0 ? bar.theme.bg : bar.theme.green
                        font.pixelSize: 11
                        font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: bar.runCmd("obuntu-security")
                    }
                }
            }

            Item { Layout.fillWidth: true }

            // RIGHT: Live RAM Monitor + AI Diagnostics + Audio + Network + Battery + Power
            Row {
                spacing: 6

                Rectangle {
                    implicitHeight: 22
                    implicitWidth: ramLbl.implicitWidth + 12
                    radius: 5
                    color: (bar.monState.memory && bar.monState.memory.used_pct >= 85) ? bar.theme.red : bar.theme.surface
                    Text {
                        id: ramLbl
                        anchors.centerIn: parent
                        text: "RAM " + Math.round((bar.monState.memory && bar.monState.memory.used_pct) || 0) + "%"
                        color: (bar.monState.memory && bar.monState.memory.used_pct >= 85) ? bar.theme.bg : bar.theme.muted
                        font.pixelSize: 11
                        font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: bar.runCmd("obuntu-setup mem")
                    }
                }

                Rectangle {
                    implicitHeight: 22
                    implicitWidth: aiLbl.implicitWidth + 12
                    radius: 5
                    color: aiMa.containsMouse ? bar.theme.accent2 : bar.theme.surface
                    Text {
                        id: aiLbl
                        anchors.centerIn: parent
                        text: "✦ AI Diag"
                        color: aiMa.containsMouse ? bar.theme.bg : bar.theme.cyan
                        font.pixelSize: 11
                        font.bold: true
                    }
                    MouseArea {
                        id: aiMa
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: bar.runCmd("obuntu-diag --interactive")
                    }
                }

                Rectangle {
                    implicitHeight: 22
                    implicitWidth: volLbl.implicitWidth + 12
                    radius: 5
                    color: bar.theme.surface
                    Text {
                        id: volLbl
                        anchors.centerIn: parent
                        text: "🔊 " + bar.volText
                        color: bar.theme.fg
                        font.pixelSize: 11
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: bar.runCmd("obuntu-setup audio")
                    }
                }

                Rectangle {
                    implicitHeight: 22
                    implicitWidth: netLbl.implicitWidth + 12
                    radius: 5
                    color: bar.theme.surface
                    Text {
                        id: netLbl
                        anchors.centerIn: parent
                        text: "🌐 " + bar.netText
                        color: bar.theme.fg
                        font.pixelSize: 11
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: bar.runCmd("obuntu-setup network")
                    }
                }

                Rectangle {
                    visible: bar.batText !== ""
                    implicitHeight: 22
                    implicitWidth: batLbl.implicitWidth + 12
                    radius: 5
                    color: bar.theme.surface
                    Text {
                        id: batLbl
                        anchors.centerIn: parent
                        text: "⚡ " + bar.batText
                        color: bar.theme.green
                        font.pixelSize: 11
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: bar.runCmd("obuntu-setup power")
                    }
                }

                Rectangle {
                    implicitHeight: 22
                    implicitWidth: pwrLbl.implicitWidth + 12
                    radius: 5
                    color: pwrMa.containsMouse ? bar.theme.red : bar.theme.surface
                    Text {
                        id: pwrLbl
                        anchors.centerIn: parent
                        text: "⏻"
                        color: pwrMa.containsMouse ? bar.theme.bg : bar.theme.fg
                        font.pixelSize: 12
                    }
                    MouseArea {
                        id: pwrMa
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: bar.runCmd("obuntu-menu system")
                    }
                }
            }
        }
    }
}
