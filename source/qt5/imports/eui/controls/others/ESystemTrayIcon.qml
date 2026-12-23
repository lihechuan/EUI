import EUI 1.0
import QtQuick 2.15
import QtQml 2.15
import Qt.labs.platform 1.1 as Platform

Item {
    id: control

    property var actions: []
    property bool active: false
    property url iconSource: ""
    property string toolTip: ""

    readonly property bool shown: available && nativeIcon.item.visible
    readonly property bool available: !!nativeIcon.item && nativeIcon.item.available
    readonly property bool supportsMessages: available && nativeIcon.item.supportsMessages

    signal messageClicked()
    signal triggered(var id)
    signal activated(int reason)

    function invoke(index) {
        if (!enabled || !Array.isArray(actions) || !Number.isInteger(index)
            || !actions[index] || actions[index].disabled || actions[index].separator)
            return false
        triggered(actions[index].id)
        return true
    }

    function showMessage(title, message, duration) {
        if (!shown || !supportsMessages || !message || !Number.isInteger(duration) || duration < 0)
            return false
        nativeIcon.item.showMessage(title, message, Platform.SystemTrayIcon.Information, duration)
        return true
    }

    visible: false

    Loader {
        id: nativeIcon

        active: Qt.platform.pluginName !== "offscreen" && Qt.platform.pluginName !== "minimal"
            && Qt.platform.os !== "wasm" && Qt.platform.os !== "android" && Qt.platform.os !== "ios"
        sourceComponent: Platform.SystemTrayIcon {
            id: tray

            tooltip: control.toolTip
            icon.source: control.iconSource
            visible: control.enabled && control.active && available && control.iconSource.toString().length > 0
            menu: Platform.Menu {
                id: menu

                Instantiator {
                    model: Array.isArray(control.actions) ? control.actions : []
                    delegate: Platform.MenuItem {
                        enabled: !!modelData && !modelData.disabled
                        separator: !!(modelData && modelData.separator)
                        text: String(modelData && modelData.label || "")

                        onTriggered: control.invoke(index)
                    }

                    onObjectRemoved: function(index, object) { menu.removeItem(object) }
                    onObjectAdded: function(index, object) { menu.insertItem(index, object) }
                }
            }

            onMessageClicked: control.messageClicked()
            onActivated: function(reason) { control.activated(reason) }
        }
    }
}
