import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

// Obuntu AI-First Obsidian Overlay (Super+A or ? / ! from Go... menu)
// Zero extra daemon RAM; invokes `obuntu-ai ask` on demand (local Ollama / OpenAI-compat / PII-redacted)
PanelWindow {
    id: aiOverlay
    required property var theme
    property bool open: false
    property bool loading: false
    property bool cmdMode: false
    property string query: ""
    property string answer: ""
    property string proposedCmd: ""
    property string backendLabel: "local"

    visible: open
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function openWithQuery(initial) {
        const q = (initial || "").trim();
        aiOverlay.answer = "";
        aiOverlay.proposedCmd = "";
        aiOverlay.loading = false;
        aiOverlay.query = q;
        aiOverlay.cmdMode = q.startsWith("!");
        aiOverlay.open = true;
        promptInput.text = q;
        promptInput.forceActiveFocus();
        if (q.length > 1) {
            submitQuery();
        }
    }

    function submitQuery() {
        let raw = promptInput.text.trim();
        if (!raw) return;
        aiOverlay.cmdMode = raw.startsWith("!");
        if (raw.startsWith("?") || raw.startsWith("!")) {
            raw = raw.slice(1).trim();
        }
        if (!raw) return;
        aiOverlay.loading = true;
        aiOverlay.answer = "Thinking locally (PII redacted)...";
        aiOverlay.proposedCmd = "";
        askProc.command = aiOverlay.cmdMode
            ? ["obuntu-ai", "ask", "--cmd", "--json", raw]
            : ["obuntu-ai", "ask", "--json", raw];
        askProc.running = true;
    }

    function runProposed() {
        if (!aiOverlay.proposedCmd) return;
        const c = aiOverlay.proposedCmd;
        aiOverlay.open = false;
        Quickshell.execDetached([
            "bash", "-lc",
            "footclient --app-id=obuntu-float --title='Obuntu AI Command' -- bash -lc " +
            JSON.stringify("echo '$ " + c + "'; echo; " + c + "; echo; read -rp 'Press Enter...'")
        ]);
    }

    function copyResult() {
        const txt = aiOverlay.proposedCmd || aiOverlay.answer;
        if (!txt) return;
        Quickshell.execDetached(["bash", "-lc", "printf %s " + JSON.stringify(txt) + " | wl-copy"]);
    }

    FileView {
        id: aiTrigger
        path: "/tmp/obuntu-qs-ai.trigger"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const msg = JSON.parse(text());
                if (aiOverlay.open && (!msg.query || msg.query.length === 0)) {
                    aiOverlay.open = false;
                } else {
                    aiOverlay.openWithQuery(msg.query || "");
                }
            } catch (e) {}
        }
    }

    Process {
        id: askProc
        stdout: StdioCollector {
            onStreamFinished: {
                aiOverlay.loading = false;
                try {
                    const res = JSON.parse(this.text.trim());
                    aiOverlay.backendLabel = res.backend || "local";
                    aiOverlay.answer = res.response || "";
                    aiOverlay.proposedCmd = res.command || "";
                } catch (e) {
                    aiOverlay.answer = this.text.trim() || "No response from local AI.";
                }
            }
        }
    }

    // Backdrop click closes overlay
    MouseArea {
        anchors.fill: parent
        onClicked: aiOverlay.open = false
    }

    Rectangle {
        id: card
        width: 580
        height: aiOverlay.answer.length > 0 ? Math.min(460, 128 + answerText.implicitHeight + (aiOverlay.proposedCmd ? 42 : 0)) : 84
        anchors.centerIn: parent
        radius: 2
        color: aiOverlay.theme.bg
        border.color: aiOverlay.theme.accent
        border.width: 1

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 8

            // Input bar
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: aiOverlay.loading ? "◌" : (aiOverlay.cmdMode ? "!" : "✦")
                    color: aiOverlay.theme.cyan
                    font.family: "JetBrains Mono"
                    font.pixelSize: 15
                    font.bold: true
                }

                TextInput {
                    id: promptInput
                    Layout.fillWidth: true
                    color: aiOverlay.theme.fg
                    font.family: "JetBrains Mono"
                    font.pixelSize: 13
                    clip: true
                    onTextChanged: aiOverlay.cmdMode = text.trim().startsWith("!")
                    Keys.onEscapePressed: aiOverlay.open = false
                    Keys.onReturnPressed: {
                        if (aiOverlay.proposedCmd && !aiOverlay.loading && text.trim() === aiOverlay.query) {
                            aiOverlay.runProposed();
                        } else {
                            aiOverlay.query = text.trim();
                            aiOverlay.submitQuery();
                        }
                    }

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: "Ask local AI...  (prefix ! for safe shell command)"
                        color: aiOverlay.theme.muted
                        font.family: "JetBrains Mono"
                        font.pixelSize: 13
                        visible: promptInput.text.length === 0
                    }
                }

                Text {
                    text: aiOverlay.backendLabel
                    color: aiOverlay.theme.muted
                    font.family: "JetBrains Mono"
                    font.pixelSize: 10
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: aiOverlay.theme.border
                visible: aiOverlay.answer.length > 0
            }

            // Response body
            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: aiOverlay.answer.length > 0
                contentHeight: answerText.implicitHeight
                clip: true

                Text {
                    id: answerText
                    width: parent.width
                    text: aiOverlay.answer
                    color: aiOverlay.theme.fg
                    font.family: "JetBrains Mono"
                    font.pixelSize: 12
                    wrapMode: Text.Wrap
                }
            }

            // Action footer (Safe command confirmation / Copy / Close)
            RowLayout {
                Layout.fillWidth: true
                visible: aiOverlay.answer.length > 0 && !aiOverlay.loading
                spacing: 12

                Text {
                    visible: aiOverlay.proposedCmd.length > 0
                    text: "[Run in Foot]"
                    color: aiOverlay.theme.green
                    font.family: "JetBrains Mono"
                    font.pixelSize: 11
                    font.bold: true
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: aiOverlay.runProposed()
                    }
                }

                Text {
                    text: "[Copy]"
                    color: aiOverlay.theme.cyan
                    font.family: "JetBrains Mono"
                    font.pixelSize: 11
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: aiOverlay.copyResult()
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "Esc to close"
                    color: aiOverlay.theme.muted
                    font.family: "JetBrains Mono"
                    font.pixelSize: 10
                }
            }
        }
    }
}
