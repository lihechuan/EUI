import EUI 1.0
import QtQuick 2.15

EText {
    id: control

    property real lineSpacing: 1

    readonly property bool alignLine: !!reference && metrics.height < reference.height
    readonly property var reference: Qt.platform.os === "windows"
        && font.family === "Microsoft YaHei UI" ? GalleryStyle.windowsLines[font.pixelSize] : null

    bottomPadding: -topPadding
    topPadding: alignLine ? reference.ascent - metrics.ascent : 0
    lineHeight: lineSpacing * (alignLine ? reference.height / Math.ceil(metrics.height) : 1)

    FontMetrics {
        id: metrics

        font: control.font
    }
}
