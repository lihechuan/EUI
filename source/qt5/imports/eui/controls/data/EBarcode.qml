import EUI 1.0
import QtQuick 2.15

Item {
    id: control

    property string value: ""
    property int barHeight: 92
    property int quietZone: 11
    property int moduleWidth: 2
    property bool showText: true
    property color barColor: "black"
    property string format: "EAN-13"
    property color backgroundColor: "white"

    readonly property bool valid: digits.length > 0
    readonly property string digits: normalize(value)
    readonly property int pixelWidth: Math.max(1, moduleWidth)
    readonly property int marginModules: Math.max(11, quietZone)
    readonly property string modules: valid ? encode(digits) : ""

    signal exported(bool success, string path)

    function exportImage(path) {
        if (!valid || !/\.png$/i.test(path) || !mark.visible || mark.width * mark.height > 16777216)
            return false
        return mark.grabToImage(function(result) {
            control.exported(result.saveToFile(path), path)
        })
    }

    function normalize(input) {
        const length = format === "EAN-13" ? 13 : format === "EAN-8" ? 8 : format === "UPC-A" ? 12 : 0
        if (!length || typeof input !== "string" || input.length < length - 1 || input.length > length
            || /[^0-9]/.test(input))
            return ""
        let sum = 0
        for (let i = 0; i < length - 1; ++i)
            sum += Number(input[i]) * ((length - i) % 2 ? 1 : 3)
        const withCheck = input.slice(0, length - 1) + (10 - sum % 10) % 10
        return input.length === length - 1 || input === withCheck ? withCheck : ""
    }

    function encode(code) {
        if (!code || code !== normalize(code))
            return ""
        if (format === "UPC-A")
            code = "0" + code
        const shortCode = format === "EAN-8"
        const half = shortCode ? 4 : 6
        const first = shortCode ? 0 : 1
        const left = ["0001101", "0011001", "0010011", "0111101", "0100011",
            "0110001", "0101111", "0111011", "0110111", "0001011"]
        const parity = shortCode ? "LLLL" : ["LLLLLL", "LLGLGG", "LLGGLG", "LLGGGL", "LGLLGG",
            "LGGLLG", "LGGGLL", "LGLGLG", "LGLGGL", "LGGLGL"][Number(code[0])]
        function invert(bits) {
            return bits.replace(/[01]/g, function(bit) { return bit === "0" ? "1" : "0" })
        }
        let pattern = "101"
        for (let i = 0; i < half; ++i) {
            const bits = left[Number(code[first + i])]
            pattern += parity[i] === "L" ? bits : invert(bits).split("").reverse().join("")
        }
        pattern += "01010"
        for (let i = first + half; i < code.length; ++i)
            pattern += invert(left[Number(code[i])])
        return pattern + "101"
    }

    implicitHeight: Math.max(1, barHeight) + (showText ? 22 : 0) + 8
    implicitWidth: ((format === "EAN-8" ? 67 : 95) + 2 * marginModules) * pixelWidth

    Rectangle {
        id: mark

        visible: control.valid
        anchors.centerIn: parent
        width: control.implicitWidth
        color: control.backgroundColor
        height: control.implicitHeight

        Repeater {
            model: control.modules.length

            Rectangle {
                y: 4
                color: control.barColor
                width: control.pixelWidth
                visible: control.modules[index] === "1"
                x: (control.marginModules + index) * control.pixelWidth
                height: Math.max(1, control.barHeight) + (control.showText
                    && (index < 3 || index >= control.modules.length - 3
                        || Math.abs(index - (control.modules.length - 1) / 2) <= 2) ? 6 : 0)
            }
        }
        EText {
            font.pixelSize: 14
            text: control.digits
            anchors.bottomMargin: 3
            color: control.barColor
            visible: control.showText
            anchors.bottom: parent.bottom
            font.family: EDefaultConfig.secondaryFontFamily
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
    EText {
        type: "danger"
        width: parent.width
        wrapMode: Text.Wrap
        visible: !control.valid
        anchors.centerIn: parent
        text: ELocale.texts.BarcodeInvalid
        horizontalAlignment: Text.AlignHCenter
    }
}
