pragma ComponentBehavior: Bound
import QtQuick

// The rounded panel holding one card per device.
Rectangle {
    id: strip
    property var devices: []
    property string message: ""

    implicitWidth: Math.max(160, devices.length * 68 + 16)
    implicitHeight: 94
    radius: 20
    border.color: "#2effffff"
    gradient: Gradient {
        GradientStop { position: 0; color: "#e6262f40" }
        GradientStop { position: 1; color: "#e6131924" }
    }
    Behavior on implicitWidth { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

    Row {
        anchors.centerIn: parent
        spacing: 4
        Repeater {
            // A count, not the list itself: cards survive a refresh, so rings animate to the new level.
            model: strip.devices.length
            delegate: DeviceCard {
                required property int index
                device: strip.devices[index] ?? null
            }
        }
    }
    Text {
        anchors.centerIn: parent
        width: parent.width - 24
        visible: strip.devices.length === 0
        text: strip.message || "No battery devices found"
        color: "#8390a3"; font.pixelSize: 12
        horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap
    }
}
