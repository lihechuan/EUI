import EUI 1.0
import EUI.Private 1.0
import QtQuick 2.15
import QtWebEngine 1.10
import QtQuick.Controls 2.15

Item {
    id: control

    property int page: 1
    property real zoom: 1
    property url source: ""
    property bool showToolbar: true

    readonly property bool valid: localSource()
    readonly property alias viewer: reader.item
    readonly property alias pageCount: pages.count
    readonly property alias matchedPages: pages.matches
    readonly property bool nativeReader: pages.supported
    readonly property bool ready: !!viewer && pages.loaded && !pages.error
    readonly property string errorString: pages.error || (source.toString() && !valid ? ELocale.texts.PdfLocal : "")

    signal loaded()
    signal failed(string message)

    function localSource() {
        return /^file:\/\/\/[^?#]+\.pdf$/i.test(source.toString())
    }

    function setZoom(factor) {
        if (!Number.isFinite(factor) || factor < 0.25 || factor > 5)
            return false
        zoom = factor
        return true
    }

    function reveal() {
        if (nativeReader && viewer && pageCount > 0) {
            viewer.forceLayout()
            viewer.positionViewAtIndex(Math.max(0, Math.min(pageCount, page) - 1), ListView.Beginning)
        }
    }

    function goToPage(number) {
        if (!valid || !Number.isInteger(number) || number < 1 || (nativeReader && number > pageCount))
            return false
        if (page === number)
            reveal()
        else
            page = number
        return true
    }

    function reload() {
        pages.count = 0
        pages.query = ""
        pages.matches = []
        pages.error = ""
        pages.loaded = false
        page = 1
        if (!nativeReader)
            return
        pages.count = pages.open(localSource() ? source : "")
        if (!localSource())
            return
        if (pageCount < 1) {
            pages.error = ELocale.texts.PdfReadError
            failed(pages.error)
            return
        }
        pages.loaded = true
        loaded()
    }

    function find(text) {
        if (!ready || typeof text !== "string")
            return false
        if (!nativeReader) {
            viewer.findText(text)
            return true
        }
        if (text !== pages.query) {
            pages.matches = pages.search(text)
            pages.query = text
            pages.matchIndex = -1
        }
        if (!matchedPages.length)
            return !text
        pages.matchIndex = (pages.matchIndex + 1) % matchedPages.length
        return goToPage(matchedPages[pages.matchIndex])
    }

    implicitWidth: 640
    implicitHeight: 420

    onSourceChanged: if (pages && pages.initialized)
        reload()
    Component.onCompleted: {
        pages.initialized = true
        reload()
    }
    onZoomChanged: if (pages && nativeReader)
        Qt.callLater(reveal)
    onPageChanged: if (pages && pages.initialized && !pages.scrolling) {
        if (nativeReader)
            Qt.callLater(reveal)
        else if (viewer) {
            pages.loaded = false
            reader.sourceComponent = null
            reader.sourceComponent = browser
        }
    }

    PdfPages {
        id: pages

        property int count: 0
        property var matches: []
        property string error: ""
        property string query: ""
        property bool loaded: false
        property int matchIndex: -1
        property bool scrolling: false
        property bool initialized: false
    }
    Row {
        id: toolbar

        spacing: 6
        width: parent.width
        visible: control.showToolbar

        ESpinBox {
            from: 1
            width: 104
            value: control.page
            enabled: control.ready
            to: control.nativeReader ? Math.max(1, control.pageCount) : 99999

            onValueModified: control.goToPage(value)
        }
        EText {
            id: total

            visible: control.nativeReader
            text: "/ " + control.pageCount
            anchors.verticalCenter: parent.verticalCenter
        }
        EButtonGroup {
            id: scaleButtons

            EButton {
                text: "−"

                onClicked: control.setZoom(Math.max(0.25, control.zoom - 0.25))
            }
            EButton {
                text: Math.round(control.zoom * 100) + "%"

                onClicked: control.setZoom(1)
            }
            EButton {
                text: "+"

                onClicked: control.setZoom(Math.min(5, control.zoom + 0.25))
            }
        }
        EInput {
            clearable: true
            enabled: control.ready
            placeholderText: ELocale.texts.Search
            width: Math.max(0, toolbar.width - x)

            onCleared: control.find("")
            onAccepted: control.find(text)
        }
    }
    Loader {
        id: reader

        anchors.fill: parent
        anchors.topMargin: toolbar.visible ? toolbar.height + 8 : 0
        sourceComponent: control.nativeReader ? nativePages : browser
        active: control.valid && (control.visible || status === Loader.Ready)
    }
    Component {
        id: nativePages

        ListView {
            id: list

            readonly property real pageWidth: Math.max(1, (width - 24) * Math.max(0.25, Math.min(5, control.zoom)))

            clip: true
            spacing: 12
            model: control.pageCount
            ScrollBar.vertical: ScrollBar {}
            ScrollBar.horizontal: ScrollBar {}
            boundsBehavior: Flickable.StopAtBounds
            contentWidth: Math.max(width, pageWidth + 24)
            flickableDirection: Flickable.AutoFlickIfNeeded
            delegate: Rectangle {
                id: paper

                readonly property size points: pages.size(index + 1)

                color: "white"
                width: list.pageWidth
                x: (list.contentWidth - width) / 2
                border.width: control.matchedPages.indexOf(index + 1) >= 0 ? 3 : 0
                border.color: EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
                height: points.width > 0 ? Math.ceil(width * points.height / points.width) : width * 1.4

                Image {
                    cache: false
                    anchors.fill: parent
                    anchors.margins: paper.border.width
                    source: pages.image(index + 1, Math.ceil(paper.width))
                }
            }

            Component.onCompleted: Qt.callLater(control.reveal)
            onMovementEnded: {
                const row = indexAt(contentWidth / 2, contentY + Math.min(height * 0.2, 32))
                if (row >= 0) {
                    pages.scrolling = true
                    control.page = row + 1
                    pages.scrolling = false
                }
            }
        }
    }
    Component {
        id: browser

        WebEngineView {
            settings.pluginsEnabled: true
            settings.pdfViewerEnabled: true
            settings.javascriptCanOpenWindows: false
            settings.localContentCanAccessRemoteUrls: false
            zoomFactor: Math.min(5, Math.max(0.25, control.zoom))
            url: control.valid ? control.source.toString() + "#page=" + Math.max(1, control.page) : "about:blank"

            onLoadingChanged: function(request) {
                if (request.status === WebEngineView.LoadStartedStatus) {
                    pages.loaded = false
                    pages.error = ""
                } else if (request.status === WebEngineView.LoadFailedStatus) {
                    pages.error = request.errorString || ELocale.texts.PdfLocal
                    control.failed(pages.error)
                } else if (request.status === WebEngineView.LoadSucceededStatus) {
                    pages.loaded = true
                    control.loaded()
                }
            }
        }
    }
    EText {
        width: parent.width
        wrapMode: Text.Wrap
        anchors.centerIn: parent
        textFormat: Text.PlainText
        horizontalAlignment: Text.AlignHCenter
        visible: !control.valid || !!pages.error
        text: control.errorString || ELocale.texts.PdfLocal
    }
}
