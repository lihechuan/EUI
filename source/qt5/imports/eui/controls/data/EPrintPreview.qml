import EUI 1.0
import EUI.Private 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property int page: 1
    property real zoom: 0.6
    property string html: ""
    property string footer: ""
    property string header: ""
    property bool showToolbar: true

    readonly property alias pageImage: preview
    readonly property int pageCount: renderer.pages
    readonly property string errorString: renderer.error
    readonly property var content: ({html: html, header: header, footer: footer})

    signal failed(string message)
    signal exported(url destination)

    function setZoom(factor) {
        if (!Number.isFinite(factor) || factor < 0.25 || factor > 3)
            return false
        zoom = factor
        return true
    }

    function goToPage(number) {
        if (!Number.isInteger(number) || number < 1 || number > pageCount)
            return false
        page = number
        return true
    }

    function printTo(printerName) {
        if (!enabled || typeof printerName !== "string" || !printerName.trim())
            return false
        const data = Object.assign({}, content, {printer: printerName})
        return !!renderer.render(data, 1, 1, "").ok
    }

    function exportPdf(destination) {
        if (!enabled || !destination || !/\.pdf$/i.test(String(destination)))
            return false
        const result = renderer.render(content, 1, 1, destination)
        if (!result.ok) {
            failed(ELocale.texts.PrintFailure)
            return false
        }
        exported(destination)
        return true
    }

    function refresh() {
        const result = renderer.render(content, page, zoom, "")
        renderer.error = result.ok ? "" : ELocale.texts.PrintFailure
        renderer.pages = result.pages || 0
        preview.source = result.image || ""
        if (!result.ok) {
            failed(renderer.error)
            return false
        }
        if (page !== result.page)
            page = result.page
        scroll.contentY = 0
        scroll.contentX = 0
        return true
    }

    implicitWidth: 530
    implicitHeight: 420

    Component.onCompleted: timer.restart()
    onPageChanged: if (timer)
        timer.restart()
    onZoomChanged: if (timer)
        timer.restart()
    onContentChanged: if (timer)
        timer.restart()

    DocumentIO {
        id: renderer

        property int pages: 0
        property string error: ""
    }
    Timer {
        id: timer

        interval: 40

        onTriggered: control.refresh()
    }
    Row {
        id: toolbar

        spacing: 8
        visible: control.showToolbar

        EButtonGroup {
            size: EStyle.Small

            EButton {
                text: "‹"
                enabled: control.page > 1
                Accessible.name: ELocale.texts.Previous

                onClicked: control.goToPage(control.page - 1)
            }
            EButton {
                text: control.page + " / " + control.pageCount

                onClicked: control.goToPage(1)
            }
            EButton {
                text: "›"
                Accessible.name: ELocale.texts.Next
                enabled: control.page < control.pageCount

                onClicked: control.goToPage(control.page + 1)
            }
        }
        EButtonGroup {
            size: EStyle.Small

            EButton {
                text: "−"
                enabled: control.zoom > 0.25

                onClicked: control.setZoom(Math.max(0.25, control.zoom - 0.1))
            }
            EButton {
                text: Math.round(control.zoom * 100) + "%"

                onClicked: control.setZoom(Math.min(3, Math.max(0.25, (scroll.width - 24) / 794)))
            }
            EButton {
                text: "+"
                enabled: control.zoom < 3

                onClicked: control.setZoom(Math.min(3, control.zoom + 0.1))
            }
        }
    }
    Rectangle {
        radius: 5
        width: parent.width
        height: Math.max(0, control.height - y)
        color: ETheme.dark ? "#252832" : "#e2e7ef"
        y: toolbar.visible ? toolbar.height + 6 : 0

        Flickable {
            id: scroll

            clip: true
            anchors.fill: parent
            ScrollBar.vertical: ScrollBar {}
            ScrollBar.horizontal: ScrollBar {}
            boundsBehavior: Flickable.StopAtBounds
            contentWidth: Math.max(width, preview.width + 24)
            contentHeight: Math.max(height, preview.height + 24)

            Image {
                id: preview

                y: 12
                cache: false
                x: Math.round((scroll.contentWidth - width) / 2)
            }
        }
        EText {
            type: "danger"
            anchors.centerIn: parent
            visible: text.length > 0
            text: control.errorString
        }
    }
}
