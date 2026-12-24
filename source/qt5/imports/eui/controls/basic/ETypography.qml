import EUI 1.0
import QtQuick 2.15

EText {
    property int level: 0

    wrapMode: Text.Wrap
    font.bold: level > 0
    lineHeight: level > 0 ? 1 : 1.2
    font.pixelSize: level > 0 ? [32, 28, 24, 20, 18, 16][Math.min(6, level) - 1]
        : EDefaultConfig.controlFontPixelSize(size)
}
