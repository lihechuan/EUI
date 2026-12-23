import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property url source
    property bool movable: true
    property real aspectRatio: 0

    readonly property alias cropRect: stage.selection
    readonly property alias rotationAngle: stage.angle
    readonly property bool ready: image.status === Image.Ready && image.sourceSize.width > 0 && image.sourceSize.height > 0
    readonly property rect sourceRect: Qt.rect(Math.round(cropRect.x * image.sourceSize.width),
        Math.round(cropRect.y * image.sourceSize.height),
        Math.round((cropRect.x + cropRect.width) * image.sourceSize.width) - Math.round(cropRect.x * image.sourceSize.width),
        Math.round((cropRect.y + cropRect.height) * image.sourceSize.height) - Math.round(cropRect.y * image.sourceSize.height))

    signal cropChanged(rect area)
    signal cropped(rect sourceRect)
    signal exported(bool success, string path)

    function reset() {
        stage.angle = 0
        setCrop(Qt.rect(0, 0, 1, 1))
    }

    function rotate(degrees) {
        if (!Number.isInteger(degrees) || degrees % 90 !== 0)
            return false
        stage.angle = ((stage.angle + degrees) % 360 + 360) % 360
        return true
    }

    function zoom(factor) {
        if (!isFinite(factor) || factor <= 0)
            return false
        const w = cropRect.width / factor
        const h = cropRect.height / factor
        return setCrop(Qt.rect(cropRect.x + (cropRect.width - w) / 2,
            cropRect.y + (cropRect.height - h) / 2, w, h))
    }

    function exportImage(path, callback) {
        const w = stage.angle % 180 ? sourceRect.height : sourceRect.width
        const h = stage.angle % 180 ? sourceRect.width : sourceRect.height
        if (!ready || !enabled || !w || !h || !output.width || !output.height
                || typeof path !== "string" || !path.length || w * h > 16777216)
            return false
        const selection = sourceRect
        return output.grabToImage(function(result) {
            if (!control)
                return
            const ok = result.saveToFile(path)
            control.exported(ok, path)
            if (typeof callback === "function")
                callback(ok, selection)
        }, Qt.size(w, h))
    }

    function setCrop(area) {
        if (!area || !isFinite(area.x) || !isFinite(area.y) || !isFinite(area.width) || !isFinite(area.height)
                || area.width <= 0 || area.height <= 0)
            return false
        let w = Math.min(1, Math.max(ready ? 1 / image.sourceSize.width : 0.001, area.width))
        let h = Math.min(1, Math.max(ready ? 1 / image.sourceSize.height : 0.001, area.height))
        if (ready && isFinite(aspectRatio) && aspectRatio > 0) {
            const ratio = aspectRatio * image.sourceSize.height / image.sourceSize.width
            w = Math.min(w, h * ratio)
            h = w / ratio
            if (w * image.sourceSize.width < 1 || h * image.sourceSize.height < 1)
                return false
        }
        stage.selection = Qt.rect(Math.max(0, Math.min(1 - w, area.x + (Math.min(1, area.width) - w) / 2)),
            Math.max(0, Math.min(1 - h, area.y + (Math.min(1, area.height) - h) / 2)), w, h)
        cropChanged(stage.selection)
        return true
    }

    clip: true
    implicitWidth: 360
    implicitHeight: 260
    background: ERectangle {
        radius: 6
        border.width: 1
    }

    onSourceChanged: reset()
    onAspectRatioChanged: setCrop(cropRect)
    onReadyChanged: if (ready)
        setCrop(cropRect)

    Item {
        id: stage

        property int angle: 0
        property rect selection: Qt.rect(0, 0, 1, 1)

        readonly property real maxWidth: angle % 180 ? control.height : control.width
        readonly property real maxHeight: angle % 180 ? control.width : control.height
        readonly property real ratio: control.ready ? image.sourceSize.width / image.sourceSize.height : 1

        rotation: angle
        height: width / ratio
        anchors.centerIn: parent
        width: Math.max(0, Math.min(maxWidth - 16, (maxHeight - 16) * ratio))

        Image {
            id: image

            anchors.fill: parent
            source: control.source
        }
        Item {
            id: box

            visible: control.ready
            x: stage.selection.x * stage.width
            y: stage.selection.y * stage.height
            width: stage.selection.width * stage.width
            height: stage.selection.height * stage.height

            Rectangle {
                border.width: 2
                anchors.fill: parent
                color: "transparent"
                border.color: EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
            }
            MouseArea {
                id: drag

                property point first
                property rect initial

                anchors.fill: parent
                enabled: control.movable
                cursorShape: Qt.SizeAllCursor

                onReleased: control.cropped(control.sourceRect)
                onPressed: function(mouse) {
                    first = mapToItem(stage, mouse.x, mouse.y)
                    initial = stage.selection
                }
                onPositionChanged: function(mouse) {
                    if (!pressed || !stage.width || !stage.height)
                        return
                    const p = mapToItem(stage, mouse.x, mouse.y)
                    control.setCrop(Qt.rect(initial.x + (p.x - first.x) / stage.width,
                        initial.y + (p.y - first.y) / stage.height, initial.width, initial.height))
                }
            }
            Rectangle {
                radius: 7
                width: 14
                height: 14
                x: box.width - 7
                y: box.height - 7
                color: EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)

                MouseArea {
                    property rect initial

                    anchors.fill: parent
                    cursorShape: Qt.SizeFDiagCursor

                    onPressed: initial = stage.selection
                    onReleased: control.cropped(control.sourceRect)
                    onPositionChanged: function(mouse) {
                        if (!pressed)
                            return
                        const p = mapToItem(stage, mouse.x, mouse.y)
                        let w = Math.min(1 - initial.x, p.x / stage.width - initial.x)
                        let h = Math.min(1 - initial.y, p.y / stage.height - initial.y)
                        if (control.aspectRatio > 0) {
                            const ratio = control.aspectRatio / stage.ratio
                            w = Math.min(w, h * ratio)
                            h = w / ratio
                        }
                        control.setCrop(Qt.rect(initial.x, initial.y, w, h))
                    }
                }
            }
        }
    }
    Item {
        id: output

        clip: true
        x: control.width + 1
        width: stage.angle % 180 ? box.height : box.width
        height: stage.angle % 180 ? box.width : box.height

        Item {
            width: box.width
            height: box.height
            rotation: stage.angle
            anchors.centerIn: parent

            Image {
                x: -box.x
                y: -box.y
                width: stage.width
                height: stage.height
                source: image.source
            }
        }
    }
}
