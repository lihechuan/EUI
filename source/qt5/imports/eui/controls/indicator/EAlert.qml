import EUI 1.0
import "../config/EControlConfig.js" as EControlConfig
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property string title: ""
    property int iconSource: 0
    property bool center: false
    property bool closable: true
    property bool showIcon: true
    property string closeText: ""
    property string description: ""
    property string effect: "light"
    property int styleType: EStyle.Info
    property Component iconComponent: null
    property Component titleComponent: null
    property Component descriptionComponent: null

    readonly property bool darkEffect: effect === "dark"
    readonly property color accentColor: EPaletteManager.StatePalette.computeEffectiveTextColor(
        EPaletteManager.createStateObject(this, EStyle.TextColor)
            .setDark(ETheme.dark)
            .setEnabled(control.enabled)
            .setTextButton(!control.darkEffect)
            .setComponentStyle(control.styleType)
    )

    signal closed()

    padding: 16
    implicitWidth: 400
    bottomPadding: padding + (dismissButton.stacked ? dismissButton.height + 6 : 0)
    rightPadding: closable && !dismissButton.stacked ? dismissButton.width + 20 : padding
    implicitHeight: Math.max(40, contentColumn.implicitHeight + topPadding + bottomPadding)
    background: ERectangle {
        radius: 4
        color: EPaletteManager.StatePalette.computeBackgroundColor(
            EPaletteManager.createStateObject(this, EStyle.Color)
                .setDark(ETheme.dark)
                .setEnabled(control.enabled)
                .setPlain(!control.darkEffect)
                .setComponentStyle(control.styleType)
        )
    }
    contentItem: Item {
        EIcon {
            id: statusIcon

            width: 20
            height: 20
            iconSize: 20
            color: control.accentColor
            anchors.verticalCenter: parent.verticalCenter
            visible: control.showIcon && !control.iconComponent
            iconSource: control.iconSource > 0 ? control.iconSource
                : control.styleType === EStyle.Success ? EIcons.CIRCLE_CHECK_FILL
                : control.styleType === EStyle.Warning ? EIcons.TRIANGLE_EXCLAMATION_FILL
                : control.styleType === EStyle.Danger ? EIcons.CIRCLE_XMARK_FILL : EIcons.CIRCLE_Info_FILL
        }
        Loader {
            id: iconLoader

            width: 20
            height: 20
            sourceComponent: control.iconComponent
            anchors.verticalCenter: parent.verticalCenter
        }
        Column {
            id: contentColumn

            spacing: 6
            width: Math.max(0, parent.width - x)
            anchors.verticalCenter: parent.verticalCenter
            x: statusIcon.visible || iconLoader.item ? 30 : 0

            Loader {
                width: parent.width
                sourceComponent: control.titleComponent
            }
            EText {
                font.pixelSize: 14
                text: control.title
                width: parent.width
                wrapMode: Text.Wrap
                color: control.accentColor
                font.bold: control.description.length > 0
                visible: text.length > 0 && !control.titleComponent
                horizontalAlignment: control.center ? Text.AlignHCenter : Text.AlignLeft
            }
            Loader {
                width: parent.width
                sourceComponent: control.descriptionComponent
            }
            EText {
                font.pixelSize: 12
                width: parent.width
                wrapMode: Text.Wrap
                text: control.description
                visible: text.length > 0 && !control.descriptionComponent
                horizontalAlignment: control.center ? Text.AlignHCenter : Text.AlignLeft
                color: control.darkEffect ? control.accentColor
                    : EPaletteManager.StatePalette.defaultTextColor(
                    EPaletteManager.createStateObject(this, EStyle.TextColor)
                        .setDark(ETheme.dark)
                        .setEnabled(control.enabled)
                )
            }
        }
    }

    ETextButton {
        id: dismissButton

        readonly property bool stacked: control.closable
            && control.width < control.leftPadding + contentColumn.x + 48 + width + 20

        iconSize: 12
        leftPadding: 6
        rightPadding: 6
        circle: !text.length
        anchors.rightMargin: 10
        text: control.closeText
        visible: control.closable
        anchors.right: parent.right
        iconSource: control.closeText.length > 0 ? 0 : EIcons.XMARK
        width: Math.min(text.length ? implicitWidth : 24, Math.max(0, control.width - 20))
        height: Math.max(24, Math.ceil(implicitContentHeight) + topPadding + bottomPadding)
        accessibleName: text || EControlConfig.textFor(control, "DismissAlert", ELocale.texts)
        y: stacked ? control.height - control.padding - height
            : Math.max(0, (control.description.length > 0 ? 40 : control.height) - height) / 2
        background: ERectangle {
            radius: 4
            color: parent.hovered ? EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)
                : EPaletteManager.BasePalette.transparent
        }

        onClicked: {
            control.visible = false
            control.closed()
        }
    }
}
