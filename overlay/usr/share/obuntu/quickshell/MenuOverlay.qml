import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

// Native Omarchy Quattro-style Command Palette Overlay (Go... / <- Setup... / <- Install...)
// Supports instant AI handoff: prefix with "? <question>" or "! <command>" and press Enter!
PanelWindow {
    id: overlay
    required property var theme
    signal askAiRequested(string query)

    property bool open: false
    property string currentMenuId: "root"
    property string query: ""
    property int selectedIndex: 0
    property var menuData: ({})

    readonly property bool aiPrefixActive: overlay.query.trim().startsWith("?") || overlay.query.trim().startsWith("!")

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

    FileView {
        id: menuJsonFile
        path: "/usr/share/obuntu/menu/omarchy-menu.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                if (parsed && parsed.menus) overlay.menuData = parsed.menus;
            } catch (e) {}
        }
    }

    FileView {
        id: triggerFile
        path: "/tmp/obuntu-qs-menu.trigger"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const msg = JSON.parse(text());
                if (msg && msg.menu) {
                    if (overlay.open && overlay.currentMenuId === msg.menu) {
                        overlay.open = false;
                    } else {
                        overlay.currentMenuId = overlay.menuData[msg.menu] ? msg.menu : "root";
                        overlay.query = "";
                        overlay.selectedIndex = 0;
                        overlay.open = true;
                        searchInput.forceActiveFocus();
                    }
                }
            } catch (e) {}
        }
    }

    function currentNode() {
        return overlay.menuData[overlay.currentMenuId] || { title: "Go...", items: [] };
    }

    function filteredItems() {
        const q = overlay.query.trim();
        if (q.startsWith("?") || q.startsWith("!")) {
            return [{
                id: "__ai__",
                icon: q.startsWith("!") ? "!" : "✦",
                label: (q.startsWith("!") ? "AI Command: " : "Ask Local AI: ") + (q.slice(1).trim() || "...")
            }];
        }
        const node = currentNode();
        const items = node.items || [];
        const ql = q.toLowerCase();
        if (!ql) return items;
        const matches = [];
        for (const key in overlay.menuData) {
            const m = overlay.menuData[key];
            for (const it of (m.items || [])) {
                if ((it.label || "").toLowerCase().indexOf(ql) >= 0) {
                    matches.push(it);
                }
            }
        }
        return matches;
    }

    function activateItem(it) {
        if (overlay.aiPrefixActive || (it && it.id === "__ai__")) {
            const q = overlay.query.trim();
            overlay.open = false;
            overlay.askAiRequested(q);
            return;
        }
        if (!it) return;
        if (it.submenu && overlay.menuData[it.submenu]) {
            overlay.currentMenuId = it.submenu;
            overlay.query = "";
            overlay.selectedIndex = 0;
        } else if (it.action) {
            overlay.open = false;
            Quickshell.execDetached(["bash", "-lc", it.action]);
        }
    }

    function goBack() {
        const node = currentNode();
        if (overlay.query.length > 0) {
            overlay.query = "";
            overlay.selectedIndex = 0;
        } else if (node.parent) {
            overlay.currentMenuId = node.parent;
            overlay.selectedIndex = 0;
        } else {
            overlay.open = false;
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: overlay.open = false
    }

    // Crisp Omarchy Quattro obsidian card (thin 1px border, sharp 2px radius)
    Rectangle {
        id: card
        width: 340
        height: Math.min(540, 88 + Math.max(1, filteredItems().length) * 40)
        anchors.centerIn: parent
        radius: 2
        color: overlay.theme.bg
        border.color: overlay.aiPrefixActive ? overlay.theme.cyan : overlay.theme.border
        border.width: 1

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    visible: !!overlay.currentNode().parent
                    text: "←"
                    color: overlay.theme.muted
                    font.pixelSize: 13
                    MouseArea {
                        anchors.fill: parent
                        onClicked: overlay.goBack()
                    }
                }

                TextInput {
                    id: searchInput
                    Layout.fillWidth: true
                    text: overlay.query
                    color: overlay.theme.fg
                    font.family: "JetBrains Mono"
                    font.pixelSize: 14
                    clip: true
                    onTextChanged: {
                        overlay.query = text;
                        overlay.selectedIndex = 0;
                    }
                    Keys.onEscapePressed: overlay.open = false
                    Keys.onBackspacePressed: event => {
                        if (text.length === 0) {
                            overlay.goBack();
                            event.accepted = true;
                        } else {
                            event.accepted = false;
                        }
                    }
                    Keys.onUpPressed: {
                        const n = overlay.filteredItems().length;
                        if (n > 0) overlay.selectedIndex = (overlay.selectedIndex - 1 + n) % n;
                    }
                    Keys.onDownPressed: {
                        const n = overlay.filteredItems().length;
                        if (n > 0) overlay.selectedIndex = (overlay.selectedIndex + 1) % n;
                    }
                    Keys.onReturnPressed: overlay.activateItem(overlay.filteredItems()[overlay.selectedIndex])
                    Keys.onRightPressed: {
                        const it = overlay.filteredItems()[overlay.selectedIndex];
                        if (it && it.submenu) overlay.activateItem(it);
                    }
                    Keys.onLeftPressed: {
                        if (text.length === 0) overlay.goBack();
                    }

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: overlay.currentNode().title || "Go..."
                        color: overlay.theme.muted
                        font.family: "JetBrains Mono"
                        font.pixelSize: 14
                        visible: searchInput.text.length === 0
                    }
                }
            }

            ListView {
                id: listView
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 2
                model: overlay.filteredItems()
                currentIndex: overlay.selectedIndex

                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool isSelected: index === overlay.selectedIndex

                    width: listView.width
                    height: 36
                    radius: 2
                    color: isSelected ? overlay.theme.surface : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 10

                        Text {
                            text: modelData.icon || "•"
                            color: isSelected ? overlay.theme.cyan : overlay.theme.fg
                            font.family: "JetBrains Mono"
                            font.pixelSize: 14
                        }

                        Text {
                            Layout.fillWidth: true
                            text: modelData.label || ""
                            color: isSelected ? overlay.theme.cyan : overlay.theme.fg
                            font.family: "JetBrains Mono"
                            font.pixelSize: 14
                            elide: Text.ElideRight
                        }

                        Text {
                            visible: !!modelData.submenu
                            text: "›"
                            color: isSelected ? overlay.theme.cyan : overlay.theme.muted
                            font.pixelSize: 15
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: overlay.selectedIndex = index
                        onClicked: overlay.activateItem(modelData)
                    }
                }
            }

            // Ultra-subtle footer hint for inline AI
            Text {
                Layout.fillWidth: true
                text: "? ask AI   ! cmd   Super+A overlay"
                color: overlay.theme.muted
                font.family: "JetBrains Mono"
                font.pixelSize: 10
                horizontalAlignment: Text.AlignRight
            }
        }
    }
}
