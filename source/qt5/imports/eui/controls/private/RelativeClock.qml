pragma Singleton

import QtQuick 2.15

Timer {
    property real now: Date.now()

    repeat: true
    running: true
    interval: 15000

    onTriggered: now = Date.now()
}
