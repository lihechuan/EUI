import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Column {
    id: control

    property var pages: []
    property string context: ""
    property int currentIndex: 0
    property var quickActions: []
    property bool collapsed: false

    readonly property var currentPage: visiblePages[currentIndex] || null
    readonly property var visiblePages: Array.isArray(pages) ? pages.filter(function(page) {
        return page && page.visible !== false && (!page.context || page.context === control.context)
    }) : []

    signal pageSelected(int index, var page)
    signal triggered(var command, var action)

    function invoke(action) {
        if (!enabled || !action || action.disabled || action.id === undefined)
            return false
        triggered(action.id, action)
        return true
    }

    function select(index) {
        if (!enabled || !Number.isInteger(index) || !visiblePages[index] || visiblePages[index].disabled)
            return false
        currentIndex = index
        pageSelected(index, currentPage)
        return true
    }

    spacing: 8
    width: 660

    onVisiblePagesChanged: if (!visiblePages[currentIndex] || visiblePages[currentIndex].disabled)
        currentIndex = visiblePages.findIndex(function(page) { return !page.disabled })

    Flow {
        spacing: 5
        width: control.width

        Repeater {
            model: Array.isArray(control.quickActions) ? control.quickActions : []

            Loader {
                property var command: modelData

                sourceComponent: commandButton
            }
        }
        Repeater {
            model: control.visiblePages

            EButton {
                size: EStyle.Small
                enabled: !modelData.disabled
                text: String(modelData.label || "")
                styleType: control.currentIndex === index ? EStyle.Primary : EStyle.Default

                onClicked: control.select(index)
                onDoubleClicked: control.collapsed = !control.collapsed
            }
        }
        EButton {
            size: EStyle.Small
            text: control.collapsed ? "⌄" : "⌃"

            onClicked: control.collapsed = !control.collapsed
        }
    }
    Flickable {
        clip: true
        width: control.width
        height: groups.implicitHeight + 8
        ScrollBar.horizontal: ScrollBar {}
        contentWidth: groups.implicitWidth
        boundsBehavior: Flickable.StopAtBounds
        visible: !control.collapsed && !!control.currentPage

        Row {
            id: groups

            spacing: 6

            Repeater {
                model: control.currentPage && Array.isArray(control.currentPage.groups)
                    ? control.currentPage.groups : []

                ERectangle {
                    id: group

                    readonly property var spec: modelData || ({})

                    radius: 6
                    height: 68
                    border.width: 1
                    width: Math.max(commands.implicitWidth, caption.implicitWidth) + 20

                    Row {
                        id: commands

                        y: 8
                        spacing: 4
                        anchors.horizontalCenter: parent.horizontalCenter

                        Repeater {
                            model: Array.isArray(group.spec.actions) ? group.spec.actions : []

                            Loader {
                                property var command: modelData

                                sourceComponent: commandButton
                            }
                        }
                    }
                    EText {
                        id: caption

                        font.pixelSize: 12
                        anchors.bottomMargin: 6
                        textFormat: Text.PlainText
                        anchors.bottom: parent.bottom
                        text: String(group.spec.label || "")
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: EPaletteManager.ThemePalette.textSecondary(ETheme.dark)
                    }
                }
            }
        }
    }
    Component {
        id: commandButton

        EButton {
            size: EStyle.Small
            checked: !!(command && command.checked)
            enabled: !!command && !command.disabled
            iconSource: command && command.icon || 0
            checkable: !!(command && command.checkable)
            text: String(command && command.label || "")

            onClicked: control.invoke(checkable ? Object.assign({}, command, {checked: checked}) : command)
        }
    }
}
