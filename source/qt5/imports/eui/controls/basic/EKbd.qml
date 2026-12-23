import EUI 1.0
import QtQuick 2.15

Row {
    id: control

    property string sequence: ""
    property bool macOS: Qt.platform.os === "osx"

    readonly property var keys: labels()

    function labels() {
        const symbols = {Ctrl: "⌘", Shift: "⇧", Alt: "⌥", Meta: "⌃", Return: "↩", Escape: "⎋"}
        const parts = sequence.trim().split("+").map(function(part) { return part.trim() })
        if (sequence.trim().slice(-1) === "+")
            parts[parts.length - 1] = "+"
        return parts.filter(function(part) { return part.length }).map(function(part) {
            return control.macOS && Object.prototype.hasOwnProperty.call(symbols, part) ? symbols[part] : part
        })
    }

    spacing: 4
    Accessible.name: sequence
    Accessible.role: Accessible.StaticText

    Repeater {
        model: control.keys
        delegate: ERectangle {
            radius: 4
            height: 24
            border.width: 1
            width: Math.max(24, label.implicitWidth + 12)

            EText {
                id: label

                text: modelData
                size: EStyle.Small
                anchors.centerIn: parent
                textFormat: Text.PlainText
            }
        }
    }
}
