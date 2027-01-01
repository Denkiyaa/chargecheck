import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

// One device: battery ring with the device icon, level and type below, details on hover.
Item {
    id: card
    required property var device
    readonly property string status: device?.state ?? "offline"
    readonly property bool hasLevel: typeof device?.level === "number"
    readonly property real level: hasLevel ? device.level : 0
    readonly property bool charging: status === "charging"
    readonly property bool connectedOnly: status === "connected" && !hasLevel
    readonly property color accent: connectedOnly ? "#adc4ff"
        : status === "offline" || !hasLevel ? "#8390a3"
        : charging ? "#85e9b5" : level <= 10 ? "#ff7b7b" : level <= 20 ? "#ffaf73" : "#adc4ff"
    width: 64; height: 82

    function stateText() {
        if (device?.detail) return device.detail;
        switch (status) {
        case "charging": return "Charging";
        case "discharging": return "On battery";
        case "full": return "Fully charged";
        case "idle": return "Not charging";
        case "connected": return "Connected";
        case "offline": return "Disconnected";
        default: return "Charge state unknown";
        }
    }
    function typeText() {
        return {mouse: "Mouse", keyboard: "Keyboard", headset: "Headset", headphones: "Earbuds", gamepad: "Controller",
                phone: "Phone", speaker: "Speaker", tablet: "Tablet"}[device?.kind] ?? "Device";
    }

    component Arc: ShapePath {
        id: arc
        property real sweep: 360
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        PathAngleArc { centerX: 23; centerY: 23; radiusX: 20; radiusY: 20; startAngle: -90; sweepAngle: arc.sweep }
    }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: "#ffffff"
        opacity: hover.hovered ? 0.07 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }
    Item {
        anchors.fill: parent
        // Stale = last reading of an idle/sleeping device, not live data.
        opacity: card.device?.stale ? 0.5 : 1

        Shape {
            id: ring
            anchors.horizontalCenter: parent.horizontalCenter
            y: 3; width: 46; height: 46
            preferredRendererType: Shape.CurveRenderer
            property real sweep: card.level * 3.6
            property color tint: card.accent
            Behavior on sweep { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
            Behavior on tint { ColorAnimation { duration: 300 } }

            // No level to show: a dotted ring, so it can't be mistaken for an empty battery.
            Arc {
                strokeWidth: card.connectedOnly ? 2 : 4
                strokeColor: card.connectedOnly ? "#80adc4ff" : "#1fffffff"
                strokeStyle: card.connectedOnly ? ShapePath.DashLine : ShapePath.SolidLine
                dashPattern: [0.1, 3.0416]
            }
            Arc {
                strokeWidth: 8; sweep: ring.sweep
                strokeColor: card.level > 0 ? Qt.alpha(ring.tint, 0.16) : "transparent"
            }
            Arc {
                strokeWidth: 4; sweep: ring.sweep
                strokeColor: card.level > 0 ? ring.tint : "transparent"
            }
        }
        Kirigami.Icon {
            anchors.centerIn: ring
            width: 22; height: 22
            source: card.device?.icon ?? "battery"
            color: card.accent
        }
        Rectangle {
            x: ring.x + 32; y: ring.y + 31
            visible: card.charging
            width: 17; height: 17; radius: 8.5
            color: "#85e9b5"; border { width: 2; color: "#1a212e" }
            Shape {
                id: bolt
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: "transparent"; fillColor: "#12291f"
                    PathPolyline {
                        path: [Qt.point(9.6, 3.6), Qt.point(5.4, 9.3), Qt.point(8.1, 9.3), Qt.point(7.4, 13.4),
                               Qt.point(11.6, 7.7), Qt.point(8.9, 7.7), Qt.point(9.6, 3.6)]
                    }
                }
                SequentialAnimation on opacity {
                    running: card.charging; loops: Animation.Infinite
                    NumberAnimation { from: 1; to: 0.35; duration: 1100; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.35; to: 1; duration: 1100; easing.type: Easing.InOutSine }
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter; y: 50
            text: card.connectedOnly ? "On" : !card.hasLevel ? "—" : (card.device.stale ? "~" : "") + card.level + "%"
            color: card.hasLevel && card.level > 20 && !card.charging ? "#eef2f8" : card.accent
            font { pixelSize: 13; weight: Font.DemiBold }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter; y: 66
            text: card.typeText()
            color: "#93a0b4"; font.pixelSize: 10
        }
    }
    HoverHandler { id: hover }
    Controls.ToolTip.visible: hover.hovered
    Controls.ToolTip.delay: 300
    Controls.ToolTip.text: (device?.name ?? "") + "\n" + stateText()
}
