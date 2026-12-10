import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    function test_dragRightEdge() {
        const window = createTemporaryObject(windowComponent, null)
        verify(window !== null)
        verify(waitForRendering(window.contentItem))
        const start = Qt.rect(window.x, window.y, window.width, window.height)
        mousePress(window.contentItem, window.width - 3, window.height / 2)
        tryCompare(window, "width", window.maximumWidth)
        compare(window.x, start.x)
        compare(window.y, start.y)
        compare(window.height, start.height)
    }

    when: windowShown
    name: "WindowsResize"

    Component {
        id: windowComponent

        EApplicationWindow {
            x: 40
            y: 40
            width: 320
            height: 300
            visible: true
            maximumWidth: 480
            flags: Qt.Window | Qt.FramelessWindowHint
        }
    }
}
