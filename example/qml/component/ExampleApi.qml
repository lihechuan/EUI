import EUI 1.0
import EUI.Private 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Column {
    id: control

    property string componentName: ""

    readonly property var sections: {
        if (!componentName || typeof exampleCatalog === "undefined")
            return []
        exampleCatalog.groups
        const related = {
            ERow: ["ECol"],
            EContainer: ["EHeader", "EAside", "EMain", "EFooter", "EApplicationWindow"]
        }
        return [componentName].concat(related[componentName] || []).map(function(name) {
            return {name: name, api: exampleCatalog.documentation(name)}
        })
    }

    function detailsSummary(entry) {
        const details = entry.details
        if (!details || entry.type === "bool")
            return ""
        return /^[\w.:-]+(?:\n[\w.:-]+)+$/.test(details) ? details.split("\n").join("  ·  ") : details
    }

    function defaultSummary(entry) {
        const value = String(entry.defaultValue || "").trim()
        const component = value.match(/^([\w.]+)\s*\{/)
        if (entry.type === "Component" && component)
            return component[1] + " { \u2026 }"
        if (!entry.readonly && value.length > 48
            && value.replace(/\s+/g, "") === String(entry.binding || "").replace(/\s+/g, ""))
            return ELocale.texts.ApiDynamicDefault
        return value || "—"
    }

    spacing: 32
    visible: sections.length > 0
    objectName: "galleryApiDocumentation"

    Repeater {
        model: control.sections

        Column {
            id: section

            readonly property var documentation: modelData.api
            readonly property string componentName: modelData.name

            spacing: 16
            width: control.width
            objectName: "galleryApiSection"

            Flow {
                spacing: 12
                width: parent.width

                EText {
                    height: 32
                    font.pixelSize: 22
                    color: GalleryStyle.text
                    font.weight: Font.DemiBold
                    objectName: "galleryApiTitle"
                    text: ELocale.texts.ApiAttributes
                    verticalAlignment: Text.AlignVCenter
                    font.family: EDefaultConfig.primaryFontFamily
                }
                EText {
                    height: 32
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    color: GalleryStyle.accent
                    text: section.componentName
                    verticalAlignment: Text.AlignVCenter
                    objectName: "galleryApiComponentName"
                    font.family: EDefaultConfig.primaryFontFamily
                }
                EText {
                    height: 32
                    font.pixelSize: 13
                    color: GalleryStyle.muted
                    verticalAlignment: Text.AlignVCenter
                    objectName: "galleryApiPropertyCount"
                    font.family: EDefaultConfig.primaryFontFamily
                    text: ELocale.texts.ApiPropertyCount.arg((section.documentation.properties || []).length)
                }
            }
            Rectangle {
                radius: 12
                border.width: 1
                width: parent.width
                color: GalleryStyle.surface
                border.color: GalleryStyle.line
                height: tableViewport.height + 2
                objectName: "galleryApiTableFrame"

                Flickable {
                    id: tableViewport

                    x: 1
                    y: 1
                    clip: true
                    width: parent.width - 2
                    contentWidth: table.width
                    contentHeight: table.height
                    objectName: "galleryApiTableViewport"
                    ScrollBar.horizontal: ScrollHandle { }
                    boundsBehavior: Flickable.StopAtBounds
                    flickableDirection: Flickable.HorizontalFlick
                    height: table.height + (contentWidth > width ? ScrollBar.horizontal.height : 0)

                    Column {
                        id: table

                        readonly property bool compact: width < 740
                        readonly property int defaultWidth: Math.min(300, Math.max(202, Math.round(width * 0.24)))
                        readonly property int descriptionWidth: compact ? width : width - nameWidth - defaultWidth
                        readonly property int nameWidth: compact ? width - defaultWidth
                            : Math.min(280, Math.max(194, Math.round(width * 0.23)))

                        width: Math.max(440, tableViewport.width)

                        Rectangle {
                            height: 44
                            radius: 11
                            width: parent.width
                            color: GalleryStyle.preview
                            objectName: "galleryApiTableHeader"

                            Rectangle {
                                height: 12
                                color: parent.color
                                width: parent.width
                                anchors.bottom: parent.bottom
                            }
                            Row {
                                width: parent.width
                                height: parent.height

                                Repeater {
                                    model: [ELocale.texts.ApiName, ELocale.texts.ApiDescription, ELocale.texts.ApiDefault]

                                    EText {
                                        leftPadding: 16
                                        text: modelData
                                        rightPadding: 16
                                        font.pixelSize: 14
                                        height: parent.height
                                        color: GalleryStyle.text
                                        font.weight: Font.DemiBold
                                        verticalAlignment: Text.AlignVCenter
                                        visible: index !== 1 || !table.compact
                                        font.family: EDefaultConfig.primaryFontFamily
                                        width: [table.nameWidth, table.descriptionWidth, table.defaultWidth][index]
                                    }
                                }
                            }
                            Rectangle {
                                height: 1
                                width: parent.width
                                color: GalleryStyle.line
                                anchors.bottom: parent.bottom
                            }
                        }
                        Repeater {
                            model: section.documentation.properties || []

                            Item {
                                id: row

                                readonly property var entry: modelData
                                readonly property string defaultText: control.defaultSummary(entry)
                                readonly property real topHeight: Math.max(nameColumn.implicitHeight, defaultColumn.implicitHeight)
                                readonly property real bodyHeight: descriptionLabel.implicitHeight
                                    + (detailsLabel.text.length ? 6 + detailsLabel.implicitHeight : 0)

                                width: table.width
                                objectName: "galleryApiRow"
                                height: 28 + (table.compact ? topHeight + 10 + bodyHeight : Math.max(topHeight, bodyHeight))

                                Rectangle {
                                    radius: 11
                                    anchors.fill: parent
                                    color: rowHover.hovered ? GalleryStyle.preview : "transparent"

                                    Rectangle {
                                        height: 11
                                        color: parent.color
                                        width: parent.width
                                    }
                                    Rectangle {
                                        height: 11
                                        color: parent.color
                                        width: parent.width
                                        anchors.bottom: parent.bottom
                                        visible: index < (section.documentation.properties || []).length - 1
                                    }
                                }
                                HoverHandler { id: rowHover }
                                Column {
                                    id: nameColumn

                                    x: 16
                                    y: 14
                                    spacing: 4
                                    width: table.nameWidth - 32

                                    TextEdit {
                                        readOnly: true
                                        font.pixelSize: 14
                                        selectByMouse: true
                                        width: parent.width
                                        text: row.entry.name
                                        wrapMode: TextEdit.Wrap
                                        color: GalleryStyle.text
                                        font.weight: Font.DemiBold
                                        objectName: "galleryApiPropertyName"
                                        selectedTextColor: GalleryStyle.text
                                        selectionColor: GalleryStyle.accentSoft
                                        font.family: EDefaultConfig.primaryFontFamily
                                    }
                                    Flow {
                                        spacing: 6
                                        width: parent.width

                                        TextEdit {
                                            readOnly: true
                                            font.pixelSize: 13
                                            selectByMouse: true
                                            text: row.entry.type
                                            wrapMode: TextEdit.Wrap
                                            color: GalleryStyle.teal
                                            objectName: "galleryApiPropertyType"
                                            selectedTextColor: GalleryStyle.text
                                            selectionColor: GalleryStyle.accentSoft
                                            width: Math.min(implicitWidth, parent.width)
                                            font.family: EDefaultConfig.primaryFontFamily
                                        }
                                        EText {
                                            font.pixelSize: 13
                                            wrapMode: Text.Wrap
                                            color: GalleryStyle.muted
                                            text: "· " + row.entry.owner
                                            objectName: "galleryApiPropertyOwner"
                                            width: Math.min(implicitWidth, parent.width)
                                            font.family: EDefaultConfig.primaryFontFamily
                                            visible: row.entry.owner !== section.componentName
                                        }
                                        Rectangle {
                                            radius: 4
                                            height: 18
                                            border.width: 1
                                            color: "transparent"
                                            visible: row.entry.readonly
                                            border.color: GalleryStyle.line
                                            width: readonlyLabel.implicitWidth + 12

                                            EText {
                                                id: readonlyLabel

                                                font.pixelSize: 11
                                                anchors.centerIn: parent
                                                color: GalleryStyle.muted
                                                text: ELocale.texts.ApiReadOnly
                                                font.family: EDefaultConfig.primaryFontFamily
                                            }
                                        }
                                    }
                                }
                                TextEdit {
                                    id: descriptionLabel

                                    readOnly: true
                                    font.pixelSize: 14
                                    selectByMouse: true
                                    wrapMode: TextEdit.Wrap
                                    color: GalleryStyle.text
                                    text: row.entry.description
                                    width: table.descriptionWidth - 32
                                    objectName: "galleryApiDescription"
                                    selectedTextColor: GalleryStyle.text
                                    selectionColor: GalleryStyle.accentSoft
                                    x: table.compact ? 16 : table.nameWidth + 16
                                    font.family: EDefaultConfig.primaryFontFamily
                                    y: table.compact ? 14 + row.topHeight + 10 : 14
                                }
                                TextEdit {
                                    id: detailsLabel

                                    readOnly: true
                                    font.pixelSize: 13
                                    selectByMouse: true
                                    x: descriptionLabel.x
                                    wrapMode: TextEdit.Wrap
                                    visible: text.length > 0
                                    color: GalleryStyle.accent
                                    width: descriptionLabel.width
                                    objectName: "galleryApiDetails"
                                    selectedTextColor: GalleryStyle.text
                                    selectionColor: GalleryStyle.accentSoft
                                    text: control.detailsSummary(row.entry)
                                    font.family: EDefaultConfig.primaryFontFamily
                                    y: descriptionLabel.y + descriptionLabel.implicitHeight + 6
                                }
                                Column {
                                    id: defaultColumn

                                    y: 14
                                    width: table.defaultWidth - 32
                                    x: table.width - table.defaultWidth + 16

                                    TextEdit {
                                        readOnly: true
                                        font.pixelSize: 14
                                        selectByMouse: true
                                        width: parent.width
                                        text: row.defaultText
                                        wrapMode: TextEdit.Wrap
                                        objectName: "galleryApiDefaultValue"
                                        selectedTextColor: GalleryStyle.text
                                        selectionColor: GalleryStyle.accentSoft
                                        font.family: EDefaultConfig.primaryFontFamily
                                        color: row.entry.readonly ? GalleryStyle.muted : GalleryStyle.text
                                    }
                                }
                                Rectangle {
                                    height: 1
                                    color: GalleryStyle.line
                                    width: parent.width - 32
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    visible: index < (section.documentation.properties || []).length - 1
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
