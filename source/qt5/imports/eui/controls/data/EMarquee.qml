import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property int gap: 40
    property real speed: 48
    property string text: ""
    property bool paused: false
    property bool pauseOnHover: true

    readonly property bool running: movement.running && !movement.paused
    readonly property bool overflowing: label.implicitWidth > availableWidth && availableWidth > 0

    clip: true
    hoverEnabled: true
    implicitWidth: 280
    implicitHeight: label.implicitHeight
    font.pixelSize: EDefaultConfig.controlFontPixelSize(EStyle.Medium)
    contentItem: Item {
        clip: true

        Row {
            id: strip

            spacing: Math.max(0, control.gap)

            EText {
                id: label

                font: control.font
                text: control.text
                textFormat: Text.PlainText
            }
            EText {
                font: control.font
                text: control.text
                textFormat: Text.PlainText
                visible: control.overflowing
            }
        }
    }

    onOverflowingChanged: if (!overflowing)
        strip.x = 0
    onTextChanged: if (movement.running)
        movement.restart()

    NumberAnimation {
        id: movement

        from: 0
        property: "x"
        target: strip
        loops: Animation.Infinite
        to: -label.implicitWidth - strip.spacing
        running: control.visible && control.overflowing && control.speed > 0
        paused: running && (control.paused || control.hovered && control.pauseOnHover)
        duration: Math.min(2147483647, Math.max(1, -to * 1000 / Math.max(control.speed, 0.01)))
    }
}
