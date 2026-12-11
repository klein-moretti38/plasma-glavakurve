import QtQuick
import QtQuick.Layouts
import QtWebSockets
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    signal frameReceived(var values)

    preferredRepresentation: fullRepresentation

    Plasmoid.backgroundHints: Plasmoid.configuration.transparentBg
        ? (PlasmaCore.Types.NoBackground | PlasmaCore.Types.ConfigurableBackground)
        : (PlasmaCore.Types.DefaultBackground | PlasmaCore.Types.ConfigurableBackground)

    readonly property bool inHorizontalPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
    readonly property bool inVerticalPanel: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    function sendBridgeConfig() {
        if (socket.status !== WebSocket.Open) return
        const payload = JSON.stringify({
            bars: Plasmoid.configuration.barCount,
            fps: Plasmoid.configuration.fpsLimit,
            sensitivity: Plasmoid.configuration.sensitivity,
            monstercat: Plasmoid.configuration.monstercat
        })
        socket.sendTextMessage(payload)
    }

    Timer {
        id: configSyncTimer
        interval: 250
        repeat: false
        onTriggered: root.sendBridgeConfig()
    }

    Connections {
        target: Plasmoid.configuration
        function onBarCountChanged() { configSyncTimer.restart() }
        function onFpsLimitChanged() { configSyncTimer.restart() }
        function onSensitivityChanged() { configSyncTimer.restart() }
        function onMonstercatChanged() { configSyncTimer.restart() }
    }

    WebSocket {
        id: socket
        url: "ws://127.0.0.1:18432"
        active: true

        onStatusChanged: {
            if (socket.status === WebSocket.Open) {
                root.sendBridgeConfig()
            }
        }

        onTextMessageReceived: (message) => {
            if (!message) return
            const parts = message.split(";")
            const raw = new Array(parts.length)
            for (let i = 0; i < parts.length; i++) {
                const v = parseInt(parts[i], 10)
                raw[i] = isNaN(v) ? 0 : (v / 1000.0)
            }

            if (Plasmoid.configuration.mirrorHorizontal && raw.length > 2) {
                const half = Math.floor(raw.length / 2)
                const mirrored = new Array(half * 2)
                for (let i = 0; i < half; i++) {
                    mirrored[half - 1 - i] = raw[i]
                    mirrored[half + i] = raw[i]
                }
                root.frameReceived(mirrored)
            } else {
                root.frameReceived(raw)
            }
        }
    }

    Timer {
        id: reconnectTimer
        interval: 2500
        repeat: true
        running: socket.status !== WebSocket.Open
        onTriggered: {
            socket.active = false
            socket.active = true
        }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: root.inHorizontalPanel ? 100 : 140
        Layout.minimumHeight: root.inHorizontalPanel ? 24 : 80
        Layout.preferredWidth: root.inHorizontalPanel
            ? Plasmoid.configuration.panelWidth
            : (root.inVerticalPanel ? 48 : 420)
        Layout.preferredHeight: root.inHorizontalPanel
            ? 36
            : (root.inVerticalPanel ? 180 : 160)
        Layout.fillWidth: !root.inHorizontalPanel
        Layout.fillHeight: !root.inVerticalPanel

        VisualizerCanvas {
            id: vizCanvas
            anchors.fill: parent
            visualStyle: Plasmoid.configuration.visualStyle
            colorMode: Plasmoid.configuration.colorMode
            primaryColor: Plasmoid.configuration.primaryColor
            secondaryColor: Plasmoid.configuration.secondaryColor
            barSpacing: Plasmoid.configuration.barSpacing
            showPeaks: Plasmoid.configuration.showPeaks
            connected: socket.status === WebSocket.Open
        }

        Connections {
            target: root
            function onFrameReceived(values) {
                vizCanvas.pushFrame(values)
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            cursorShape: Plasmoid.configuration.clickToCycle ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: {
                if (Plasmoid.configuration.clickToCycle) {
                    Plasmoid.configuration.visualStyle = (Plasmoid.configuration.visualStyle + 1) % 5
                }
            }
        }
    }
}
