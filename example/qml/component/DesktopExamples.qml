import EUI 1.0
import QtQuick 2.15

ExamplePage {
    id: control

    readonly property var definitions: [
    {
        "name": "EFilePicker",
        "cases": [
            {
                "name": "EFilePicker",
                "title": "PickerOpenExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEFilePicker {\n    width: Math.min(420, parent ? parent.width : 420)\n}\n"
            },
            {
                "name": "EFilePicker",
                "title": "PickerSaveFile",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEFilePicker {\n    width: Math.min(420, parent ? parent.width : 420)\n    mode: \"save\"\n}\n"
            },
            {
                "name": "EFilePicker",
                "title": "PickerMultipleExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEFilePicker {\n    width: Math.min(420, parent ? parent.width : 420)\n    multiple: true\n}\n"
            },
            {
                "name": "EFilePicker",
                "title": "PickerFiltersExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEFilePicker {\n    width: Math.min(420, parent ? parent.width : 420)\n    nameFilters: [\"Text files (*.txt *.qml)\", \"All files (*)\"]\n}\n"
            },
            {
                "name": "EFilePicker",
                "title": "PickerDisabledExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEFilePicker {\n    width: Math.min(420, parent ? parent.width : 420)\n    enabled: false\n}\n"
            }
        ]
    },
    {
        "name": "EFolderPicker",
        "cases": [
            {
                "name": "EFolderPicker",
                "title": "PickerFolderExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEFolderPicker {\n    width: Math.min(420, parent ? parent.width : 420)\n}\n"
            },
            {
                "name": "EFolderPicker",
                "title": "PickerInitialFolderExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEFolderPicker {\n    width: Math.min(420, parent ? parent.width : 420)\n    folder: Qt.resolvedUrl(\".\")\n}\n"
            },
            {
                "name": "EFolderPicker",
                "title": "PickerDisabledExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEFolderPicker {\n    width: Math.min(420, parent ? parent.width : 420)\n    enabled: false\n}\n"
            },
            {
                "name": "EFolderPicker",
                "title": "PickerCustomFolderExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEFolderPicker {\n    clearable: false\n    dialogTitle: ELocale.texts.PickerProjectFolder\n    width: Math.min(420, parent ? parent.width : 420)\n}\n"
            },
            {
                "name": "EFolderPicker",
                "title": "PickerCompactFolderExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEFolderPicker {\n    size: EStyle.Small\n    width: Math.min(420, parent ? parent.width : 420)\n}\n"
            }
        ]
    },
    {
        "name": "EToolBar",
        "cases": [
            {
                "name": "EToolBar",
                "title": "ToolbarActionsExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEToolBar {\n    width: Math.min(420, parent ? parent.width : 420)\n    model: [{text: ELocale.texts.DesktopOpen, command: \"open\", iconSource: EIcons.FOLDER},\n        {text: ELocale.texts.DesktopSave, command: \"save\", iconSource: EIcons.COPY},\n        {text: ELocale.texts.DesktopCopy, command: \"copy\", iconSource: EIcons.COPY}]\n}\n"
            },
            {
                "name": "EToolBar",
                "title": "ToolbarOverflowExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEToolBar {\n    width: Math.min(150, parent ? parent.width : 150)\n    model: [{text: ELocale.texts.DesktopOpen, command: \"open\", iconSource: EIcons.FOLDER},\n        {text: ELocale.texts.DesktopSave, command: \"save\", iconSource: EIcons.COPY},\n        {text: ELocale.texts.DesktopCopy, command: \"copy\", iconSource: EIcons.COPY}]\n}\n"
            },
            {
                "name": "EToolBar",
                "title": "ToolbarCheckedExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEToolBar {\n    width: Math.min(420, parent ? parent.width : 420)\n    model: [{text: ELocale.texts.DesktopBold, checkable: true}]\n}\n"
            },
            {
                "name": "EToolBar",
                "title": "ToolbarIconsExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEToolBar {\n    width: Math.min(420, parent ? parent.width : 420)\n    model: [{text: ELocale.texts.DesktopOpen, command: \"open\", iconSource: EIcons.FOLDER},\n        {text: ELocale.texts.DesktopSave, command: \"save\", iconSource: EIcons.COPY},\n        {text: ELocale.texts.DesktopCopy, command: \"copy\", iconSource: EIcons.COPY}]\n    showText: false\n}\n"
            },
            {
                "name": "EToolBar",
                "title": "ToolbarNativeExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEToolBar {\n    width: Math.min(420, parent ? parent.width : 420)\n    model: [{action: saveAction}]\n\n    Action {\n        id: saveAction\n\n        text: ELocale.texts.DesktopSave\n        checkable: true\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ECodeView",
        "cases": [
            {
                "name": "ECodeView",
                "title": "CodeViewBasicExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nECodeView {\n    width: Math.min(420, parent ? parent.width : 420)\n    height: 160\n    code: \"import EUI 1.0\\n\\nEButton {\\n    text: \\\"Hello\\\"\\n}\\n\"\n}\n"
            },
            {
                "name": "ECodeView",
                "title": "CodeViewNumbersExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nECodeView {\n    width: Math.min(420, parent ? parent.width : 420)\n    height: 160\n    code: \"EInput {\\n    clearable: true\\n}\\n\"\n    showLineNumbers: false\n}\n"
            },
            {
                "name": "ECodeView",
                "title": "CodeViewCopyExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nECodeView {\n    width: Math.min(420, parent ? parent.width : 420)\n    height: 160\n    code: \"EFilePicker {\\n    mode: \\\"save\\\"\\n}\\n\"\n    showCopy: false\n}\n"
            },
            {
                "name": "ECodeView",
                "title": "CodeViewJsExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nECodeView {\n    width: Math.min(420, parent ? parent.width : 420)\n    height: 160\n    code: \"function sum(a, b) {\\n    return a + b\\n}\\n\"\n    language: \"javascript\"\n}\n"
            },
            {
                "name": "ECodeView",
                "title": "CodeViewPlainExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nECodeView {\n    width: Math.min(420, parent ? parent.width : 420)\n    height: 160\n    code: ELocale.texts.DesktopPlainCodeSample\n    language: \"text\"\n}\n"
            }
        ]
    },
    {
        "name": "ECommandPalette",
        "cases": [
            {
                "name": "ECommandPalette",
                "title": "PaletteBasicExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nColumn {\n    width: Math.min(420, parent ? parent.width : 420)\n    spacing: 8\n\n    EButton {\n        text: ELocale.texts.DesktopOpenPalette\n\n        onClicked: palette.open()\n    }\n    ECommandPalette {\n        id: palette\n\n        shortcut: \"\"\n        model: [{text: ELocale.texts.DesktopOpen, command: \"open\", iconSource: EIcons.FOLDER},\n        {text: ELocale.texts.DesktopSave, command: \"save\", iconSource: EIcons.COPY},\n        {text: ELocale.texts.DesktopCopy, command: \"copy\", iconSource: EIcons.COPY}]\n    }\n}\n"
            },
            {
                "name": "ECommandPalette",
                "title": "PaletteKeywordsExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nColumn {\n    width: Math.min(420, parent ? parent.width : 420)\n    spacing: 8\n\n    EButton {\n        text: ELocale.texts.DesktopOpenPalette\n\n        onClicked: palette.open()\n    }\n    ECommandPalette {\n        id: palette\n\n        shortcut: \"\"\n        model: [{text: ELocale.texts.DesktopOpen, command: \"open\", keywords: ELocale.texts.DesktopDocumentKeywords},\n            {text: ELocale.texts.DesktopSave, command: \"save\"}]\n    }\n}\n"
            },
            {
                "name": "ECommandPalette",
                "title": "PaletteDisabledExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nColumn {\n    width: Math.min(420, parent ? parent.width : 420)\n    spacing: 8\n\n    EButton {\n        text: ELocale.texts.DesktopOpenPalette\n\n        onClicked: palette.open()\n    }\n    ECommandPalette {\n        id: palette\n\n        shortcut: \"\"\n        model: [{text: ELocale.texts.DesktopOpen, command: \"open\", enabled: false},\n            {text: ELocale.texts.DesktopSave, command: \"save\"}]\n    }\n}\n"
            },
            {
                "name": "ECommandPalette",
                "title": "PalettePersistentExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nColumn {\n    width: Math.min(420, parent ? parent.width : 420)\n    spacing: 8\n\n    EButton {\n        text: ELocale.texts.DesktopOpenPalette\n\n        onClicked: palette.open()\n    }\n    ECommandPalette {\n        id: palette\n\n        shortcut: \"\"\n        model: [{text: ELocale.texts.DesktopOpen, command: \"open\", iconSource: EIcons.FOLDER},\n        {text: ELocale.texts.DesktopSave, command: \"save\", iconSource: EIcons.COPY},\n        {text: ELocale.texts.DesktopCopy, command: \"copy\", iconSource: EIcons.COPY}]\n        closeOnTrigger: false\n    }\n}\n"
            },
            {
                "name": "ECommandPalette",
                "title": "PaletteNativeExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nColumn {\n    width: Math.min(420, parent ? parent.width : 420)\n    spacing: 8\n\n    EButton {\n        text: ELocale.texts.DesktopOpenPalette\n\n        onClicked: palette.open()\n    }\n    ECommandPalette {\n        id: palette\n\n        shortcut: \"\"\n        model: [{action: saveAction}]\n    }\n    Action {\n        id: saveAction\n\n        text: ELocale.texts.DesktopSave\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EWizard",
        "cases": [
            {
                "name": "EWizard",
                "title": "WizardBasicExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEWizard {\n    id: wizard\n\n    width: Math.min(520, parent ? parent.width : 520)\n    model: [{title: ELocale.texts.WizardFirstStep, component: firstPage},\n        {title: ELocale.texts.WizardSecondStep, component: reviewPage}]\n\n    Component {\n        id: firstPage\n\n        EInput { placeholderText: ELocale.texts.DesktopNameHint }\n    }\n    Component {\n        id: reviewPage\n\n        EText { text: ELocale.texts.WizardSecondStep }\n    }\n}\n"
            },
            {
                "name": "EWizard",
                "title": "WizardValidationExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEWizard {\n    id: wizard\n\n    width: Math.min(520, parent ? parent.width : 520)\n    beforeLeave: function(from, to) { return to <= from || wizard.currentPage.text.length > 0 }\n    model: [{title: ELocale.texts.WizardFirstStep, component: firstPage},\n        {title: ELocale.texts.WizardSecondStep, component: reviewPage}]\n\n    Component {\n        id: firstPage\n\n        EInput { placeholderText: ELocale.texts.DesktopNameHint }\n    }\n    Component {\n        id: reviewPage\n\n        EText { text: ELocale.texts.WizardSecondStep }\n    }\n}\n"
            },
            {
                "name": "EWizard",
                "title": "WizardAsyncExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEWizard {\n    id: wizard\n\n    width: Math.min(520, parent ? parent.width : 520)\n    beforeLeave: function() { return Promise.resolve(true) }\n    model: [{title: ELocale.texts.WizardFirstStep, component: firstPage},\n        {title: ELocale.texts.WizardSecondStep, component: reviewPage}]\n\n    Component {\n        id: firstPage\n\n        EInput { placeholderText: ELocale.texts.DesktopNameHint }\n    }\n    Component {\n        id: reviewPage\n\n        EText { text: ELocale.texts.WizardSecondStep }\n    }\n}\n"
            },
            {
                "name": "EWizard",
                "title": "WizardJumpExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEWizard {\n    id: wizard\n\n    width: Math.min(520, parent ? parent.width : 520)\n    allowJump: true\n    model: [{title: ELocale.texts.WizardFirstStep, component: firstPage},\n        {title: ELocale.texts.WizardSecondStep, component: reviewPage}]\n\n    Component {\n        id: firstPage\n\n        EInput { placeholderText: ELocale.texts.DesktopNameHint }\n    }\n    Component {\n        id: reviewPage\n\n        EText { text: ELocale.texts.WizardSecondStep }\n    }\n}\n"
            },
            {
                "name": "EWizard",
                "title": "WizardDisabledExample",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Controls 2.15\n\nEWizard {\n    id: wizard\n\n    width: Math.min(520, parent ? parent.width : 520)\n    model: [{title: ELocale.texts.WizardFirstStep, component: firstPage}, {title: ELocale.texts.WizardThirdStep, disabled: true},\n        {title: ELocale.texts.WizardSecondStep, component: reviewPage}]\n\n    Component {\n        id: firstPage\n\n        EInput { placeholderText: ELocale.texts.DesktopNameHint }\n    }\n    Component {\n        id: reviewPage\n\n        EText { text: ELocale.texts.WizardSecondStep }\n    }\n}\n"
            },
            {
                "name": "EWizard",
                "title": "DemoWizardLifecycle",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    EWizard {\n        id: wizard\n\n        width: Math.min(620, parent.width - 24)\n        model: [{title: ELocale.texts.DemoWizardDetails, component: details},\n            {title: ELocale.texts.DemoWizardReview, component: review}]\n\n        onCompleted: status.text = ELocale.texts.Completed\n        onCanceled: status.text = ELocale.texts.DemoCanceled\n\n        Component {\n            id: details\n\n            Item {\n                EInput {\n                    width: parent.width\n                    placeholderText: ELocale.texts.EnterAName\n                    anchors.verticalCenter: parent.verticalCenter\n                }\n            }\n        }\n        Component {\n            id: review\n\n            EText {\n                wrapMode: Text.WordWrap\n                verticalAlignment: Text.AlignVCenter\n                text: ELocale.texts.DemoWizardReviewHint\n            }\n        }\n    }\n    EText {\n        id: status\n\n        width: parent.width - 24\n        height: Math.max(18, implicitHeight)\n    }\n    EButton {\n        text: ELocale.texts.Reset\n\n        onClicked: {\n            wizard.reset()\n            status.text = \"\"\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EFormList",
        "cases": [
            {
                "name": "EFormList",
                "title": "DemoFormListScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFormList {\n        id: contacts\n\n        model: [\"Alex\", \"Sam\"]\n        width: Math.min(520, parent.width)\n        addText: ELocale.texts.DemoAddEntry\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: ELocale.texts.DemoCount.arg(contacts.itemCount)\n    }\n}\n"
            },
            {
                "name": "EFormList",
                "title": "DemoFormListScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEFormList {\n    max: 3\n    min: 1\n    model: [\"main.qml\", \"App.qml\"]\n    width: Math.min(530, parent.width)\n}\n"
            },
            {
                "name": "EFormList",
                "title": "DemoFormListScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEFormList {\n    movable: false\n    model: [\"v1.0\"]\n    removable: false\n    width: Math.min(480, parent.width)\n    createItem: function(index) { return \"v1.\" + index }\n}\n"
            },
            {
                "name": "EFormList",
                "title": "DemoFormListScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEFormList {\n    id: variables\n\n    width: Math.min(600, parent.width)\n    createItem: function() { return {key: \"\", value: \"\"} }\n    model: [{key: \"HOST\", value: \"localhost\"}, {key: \"PORT\", value: \"8080\"}]\n    itemDelegate: Row {\n        spacing: 6\n\n        EInput {\n            text: itemData.key\n            width: Math.max(0, (parent.width - 6) / 2)\n\n            onTextEdited: variables.update(itemIndex, {key: text, value: itemData.value})\n        }\n        EInput {\n            text: itemData.value\n            width: Math.max(0, (parent.width - 6) / 2)\n\n            onTextEdited: variables.update(itemIndex, {key: itemData.key, value: text})\n        }\n    }\n}\n"
            },
            {
                "name": "EFormList",
                "title": "DemoFormListScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFormList {\n        id: sample\n\n        max: 5\n        model: [\"App.qml\", \"Theme.qml\"]\n        width: Math.min(560, parent.width)\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: sample.canAdd\n            text: ELocale.texts.DemoAddEntry\n\n            onClicked: sample.insert(0, \"New.qml\")\n        }\n        EButton {\n            enabled: sample.itemCount > 1\n            text: ELocale.texts.DemoReview\n\n            onClicked: sample.move(sample.itemCount - 1, 0)\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EButtonGroup",
        "cases": [
            {
                "name": "EButtonGroup",
                "title": "DemoButtonGroupScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EButtonGroup {\n        onClicked: function(button) { result.text = button.text }\n\n        EButton {\n            text: ELocale.texts.DemoDraft\n        }\n        EButton {\n            text: ELocale.texts.DemoReview\n        }\n        EButton {\n            text: ELocale.texts.DemoPublish\n        }\n    }\n    EText {\n        id: result\n\n        text: \"—\"\n    }\n}\n"
            },
            {
                "name": "EButtonGroup",
                "title": "DemoButtonGroupScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEButtonGroup {\n    EButton {\n        checked: true\n        checkable: true\n        text: ELocale.texts.DemoDraft\n    }\n    EButton {\n        checkable: true\n        text: ELocale.texts.DemoReview\n    }\n    EButton {\n        checkable: true\n        text: ELocale.texts.DemoPublish\n    }\n}\n"
            },
            {
                "name": "EButtonGroup",
                "title": "DemoButtonGroupScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEButtonGroup {\n    exclusive: true\n\n    EButton {\n        checked: true\n        checkable: true\n        text: ELocale.texts.DemoCompact\n    }\n    EButton {\n        checkable: true\n        text: ELocale.texts.DemoStandard\n    }\n}\n"
            },
            {
                "name": "EButtonGroup",
                "title": "DemoButtonGroupScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EButtonGroup {\n        orientation: Qt.Vertical\n\n        onClicked: function(button) { result.text = button.text }\n\n        EButton {\n            text: ELocale.texts.DemoDraft\n        }\n        EButton {\n            text: ELocale.texts.DemoReview\n        }\n        EButton {\n            text: ELocale.texts.DemoPublish\n        }\n    }\n    EText {\n        id: result\n\n        text: \"—\"\n    }\n}\n"
            },
            {
                "name": "EButtonGroup",
                "title": "DemoButtonGroupScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EButtonGroup {\n        size: EStyle.Small\n\n        onClicked: function(button) { result.text = button.text }\n\n        EButton {\n            text: ELocale.texts.DemoDraft\n        }\n        EButton {\n            enabled: false\n            text: ELocale.texts.DemoReview\n        }\n        EButton {\n            text: ELocale.texts.DemoPublish\n        }\n    }\n    EText {\n        id: result\n\n        text: \"—\"\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ERangeInput",
        "cases": [
            {
                "name": "ERangeInput",
                "title": "DemoRangeInputScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nERangeInput {\n    value: [20, 75]\n    width: Math.min(450, parent.width)\n}\n"
            },
            {
                "name": "ERangeInput",
                "title": "DemoRangeInputScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nERangeInput {\n    unit: \"°C\"\n    minimum: -50\n    value: [null, 0]\n    width: Math.min(450, parent.width)\n}\n"
            },
            {
                "name": "ERangeInput",
                "title": "DemoRangeInputScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nERangeInput {\n    step: 0.25\n    unit: \"kg\"\n    precision: 2\n    value: [2.5, 3.75]\n    width: Math.min(450, parent.width)\n}\n"
            },
            {
                "name": "ERangeInput",
                "title": "DemoRangeInputScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nERangeInput {\n    separator: \"→\"\n    value: [8, 16]\n    allowEmpty: false\n    width: Math.min(450, parent.width)\n}\n"
            },
            {
                "name": "ERangeInput",
                "title": "DemoRangeInputScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ERangeInput {\n        id: sample\n\n        value: [2, 9]\n        width: Math.min(450, parent.width)\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: \"90 → 10\"\n\n            onClicked: sample.commit(90, 10)\n        }\n        EButton {\n            text: \"10 → 90\"\n\n            onClicked: sample.commit(10, 90)\n        }\n        EButton {\n            text: ELocale.texts.DemoClearAll\n\n            onClicked: sample.clear()\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: sample.valid ? JSON.stringify(sample.value) : sample.validationMessage\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EHighlight",
        "cases": [
            {
                "name": "EHighlight",
                "title": "DemoHighlightScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEHighlight {\n    keywords: [\"Qt\"]\n    width: parent.width\n    text: ELocale.texts.DemoSourceText\n}\n"
            },
            {
                "name": "EHighlight",
                "title": "DemoHighlightScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEHighlight {\n    width: parent.width\n    keywords: [\"Qt\", \"Qt Quick\"]\n    text: ELocale.texts.DemoSourceText\n}\n"
            },
            {
                "name": "EHighlight",
                "title": "DemoHighlightScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEHighlight {\n    keywords: [\"Qt\"]\n    caseSensitive: true\n    width: parent.width\n    text: \"Qt · QT · qt · Qt Quick\"\n}\n"
            },
            {
                "name": "EHighlight",
                "title": "DemoHighlightScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEHighlight {\n    width: parent.width\n    text: \"<EUI> & C++ [Qt]\"\n    highlightColor: \"#136D72\"\n    highlightTextColor: \"white\"\n    keywords: [\"<EUI>\", \"C++\", \"[Qt]\"]\n}\n"
            },
            {
                "name": "EHighlight",
                "title": "DemoHighlightScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EInput {\n        id: query\n\n        text: \"Qt\"\n        width: Math.min(340, parent.width)\n    }\n    EHighlight {\n        id: result\n\n        width: parent.width\n        keywords: [query.text]\n        text: ELocale.texts.DemoSourceText\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: String(result.matchCount)\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ELogViewer",
        "cases": [
            {
                "name": "ELogViewer",
                "title": "DemoLogViewerScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nELogViewer {\n    height: 170\n    width: parent.width\n    entries: [{level: \"info\", text: ELocale.texts.DemoLogOk},\n        {level: \"warning\", text: ELocale.texts.DemoLogWarn}, {level: \"error\", text: ELocale.texts.DemoLogFail}]\n}\n"
            },
            {
                "name": "ELogViewer",
                "title": "DemoLogViewerScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nELogViewer {\n    height: 170\n    level: \"error\"\n    width: parent.width\n    entries: [{level: \"info\", text: ELocale.texts.DemoLogOk},\n        {level: \"warning\", text: ELocale.texts.DemoLogWarn}, {level: \"error\", text: ELocale.texts.DemoLogFail}]\n}\n"
            },
            {
                "name": "ELogViewer",
                "title": "DemoLogViewerScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nELogViewer {\n    height: 170\n    showToolbar: false\n    width: parent.width\n    entries: [{level: \"info\", text: ELocale.texts.DemoLogOk},\n        {level: \"warning\", text: ELocale.texts.DemoLogWarn}, {level: \"error\", text: ELocale.texts.DemoLogFail}]\n}\n"
            },
            {
                "name": "ELogViewer",
                "title": "DemoLogViewerScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ELogViewer {\n        id: sample\n\n        height: 180\n        follow: false\n        width: parent.width\n        entries: [{level: \"info\", text: ELocale.texts.DemoLogOk},\n            {level: \"warning\", text: ELocale.texts.DemoLogWarn}, {level: \"error\", text: ELocale.texts.DemoLogFail}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoAppendLog\n\n            onClicked: sample.append(ELocale.texts.DemoIncoming, \"info\")\n        }\n        EButton {\n            text: ELocale.texts.DemoFollow\n\n            onClicked: sample.resume()\n        }\n        EButton {\n            text: ELocale.texts.DemoPause\n\n            onClicked: sample.follow = false\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: ELocale.texts.DemoCount.arg(sample.pendingCount)\n    }\n}\n"
            },
            {
                "name": "ELogViewer",
                "title": "DemoLogViewerScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ELogViewer {\n        id: sample\n\n        height: 184\n        historyLimit: 6\n        width: parent.width\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoAppendLog\n\n            onClicked: sample.appendBatch([{text: ELocale.texts.DemoLogOk}, {level: \"warning\", text: ELocale.texts.DemoLogWarn}])\n        }\n        EButton {\n            text: ELocale.texts.DemoClearAll\n\n            onClicked: sample.clear()\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EJsonViewer",
        "cases": [
            {
                "name": "EJsonViewer",
                "title": "DemoJsonViewerScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEJsonViewer {\n    height: 210\n    width: parent.width\n    value: ({id: 7, ready: true, tags: [\"Qt\", \"EUI\"], extra: null})\n}\n"
            },
            {
                "name": "EJsonViewer",
                "title": "DemoJsonViewerScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEJsonViewer {\n    height: 210\n    width: parent.width\n    sourceText: '{\"name\":\"EUI\",\"version\":[1,5,0]}'\n}\n"
            },
            {
                "name": "EJsonViewer",
                "title": "DemoJsonViewerScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEJsonViewer {\n    height: 210\n    filterText: \"Quick\"\n    width: parent.width\n    value: ({frameworks: [\"Widgets\", \"Quick\"], project: \"EUI\"})\n}\n"
            },
            {
                "name": "EJsonViewer",
                "title": "DemoJsonViewerScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEJsonViewer {\n    height: 210\n    expanded: false\n    width: parent.width\n    value: ({reports: {sales: [13, 21, 34]}})\n}\n"
            },
            {
                "name": "EJsonViewer",
                "title": "DemoJsonViewerScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EInput {\n        id: jsonInput\n\n        width: parent.width\n        text: '{\"status\":true}'\n    }\n    EJsonViewer {\n        height: 160\n        width: parent.width\n        sourceText: jsonInput.text\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EImageCropper",
        "cases": [
            {
                "name": "EImageCropper",
                "title": "DemoImageCropperScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEImageCropper {\n    height: 242\n    width: Math.min(550, parent.width)\n    source: \"qrc:/example/images/gallery/lake.jpg\"\n}\n"
            },
            {
                "name": "EImageCropper",
                "title": "DemoImageCropperScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEImageCropper {\n    height: 242\n    aspectRatio: 1\n    width: Math.min(550, parent.width)\n    source: \"qrc:/example/images/gallery/lake.jpg\"\n}\n"
            },
            {
                "name": "EImageCropper",
                "title": "DemoImageCropperScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEImageCropper {\n    height: 242\n    aspectRatio: 16 / 9\n    width: Math.min(550, parent.width)\n    source: \"qrc:/example/images/gallery/lake.jpg\"\n}\n"
            },
            {
                "name": "EImageCropper",
                "title": "DemoImageCropperScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EImageCropper {\n        id: sample\n\n        height: 248\n        width: Math.min(550, parent.width)\n        source: \"qrc:/example/images/gallery/lake.jpg\"\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoRotate\n\n            onClicked: sample.rotate(90)\n        }\n        EButton {\n            text: ELocale.texts.DemoZoom\n\n            onClicked: sample.zoom(1.25)\n        }\n        EButton {\n            text: ELocale.texts.DemoZoomOut\n\n            onClicked: sample.zoom(0.8)\n        }\n        EButton {\n            text: ELocale.texts.DemoResetScene\n\n            onClicked: sample.reset()\n        }\n    }\n}\n"
            },
            {
                "name": "EImageCropper",
                "title": "DemoImageCropperScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EImageCropper {\n        id: sample\n\n        height: 230\n        movable: false\n        width: Math.min(540, parent.width)\n        source: \"qrc:/example/images/gallery/lake.jpg\"\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: \"50%\"\n\n            onClicked: sample.setCrop(Qt.rect(0.25, 0.25, 0.5, 0.5))\n        }\n        EButton {\n            text: ELocale.texts.DemoResetScene\n\n            onClicked: sample.reset()\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: String(sample.sourceRect)\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EOverflowList",
        "cases": [
            {
                "name": "EOverflowList",
                "title": "DemoOverflowListScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEOverflowList {\n    width: Math.min(338, parent.width)\n    items: [\"Qt Quick\", \"Qt Widgets\", \"PySide6\", \"QML\", \"C++\", \"Python\"]\n}\n"
            },
            {
                "name": "EOverflowList",
                "title": "DemoOverflowListScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEOverflowList {\n    maxVisible: 2\n    width: Math.min(338, parent.width)\n    items: [\"Qt Quick\", \"Qt Widgets\", \"PySide6\", \"QML\", \"C++\", \"Python\"]\n}\n"
            },
            {
                "name": "EOverflowList",
                "title": "DemoOverflowListScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEOverflowList {\n    maxVisible: 3\n    collapseStart: true\n    width: Math.min(338, parent.width)\n    items: [\"Qt Quick\", \"Qt Widgets\", \"PySide6\", \"QML\", \"C++\", \"Python\"]\n}\n"
            },
            {
                "name": "EOverflowList",
                "title": "DemoOverflowListScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEOverflowList {\n    spacing: 2\n    maxVisible: 4\n    width: Math.min(338, parent.width)\n    items: [\"Qt Quick\", \"Qt Widgets\", \"PySide6\", \"QML\", \"C++\", \"Python\"]\n}\n"
            },
            {
                "name": "EOverflowList",
                "title": "DemoOverflowListScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EOverflowList {\n        maxVisible: 2\n        width: Math.min(360, parent.width)\n        items: [\"Qt Quick\", \"Qt Widgets\", \"PySide6\", \"QML\", \"C++\", \"Python\"]\n\n        onMoreClicked: function(items) { hidden.text = items.join(\" · \") }\n    }\n    EText {\n        id: hidden\n\n        text: \"…\"\n        width: parent.width\n        wrapMode: Text.Wrap\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EResizeBox",
        "cases": [
            {
                "name": "EResizeBox",
                "title": "DemoResizeBoxScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nItem {\n    height: 150\n    width: Math.min(420, parent.width)\n\n    EResizeBox {\n        id: frame\n\n        height: 90\n        maximumWidth: parent.width\n        maximumHeight: parent.height\n        width: Math.min(176, parent.width)\n\n        Rectangle {\n            radius: 8\n            color: \"#235B99\"\n            anchors.fill: parent\n\n            Text {\n                id: badge\n\n                color: \"white\"\n                anchors.centerIn: parent\n                text: \"%1 × %2\".arg(Math.round(frame.width)).arg(Math.round(frame.height))\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EResizeBox",
                "title": "DemoResizeBoxScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nItem {\n    height: 150\n    width: Math.min(420, parent.width)\n\n    EResizeBox {\n        id: frame\n\n        height: 90\n        edges: Qt.RightEdge\n        maximumWidth: parent.width\n        maximumHeight: parent.height\n        width: Math.min(176, parent.width)\n\n        Rectangle {\n            radius: 8\n            color: \"#235B99\"\n            anchors.fill: parent\n\n            Text {\n                id: badge\n\n                color: \"white\"\n                anchors.centerIn: parent\n                text: \"%1 × %2\".arg(Math.round(frame.width)).arg(Math.round(frame.height))\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EResizeBox",
                "title": "DemoResizeBoxScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nItem {\n    height: 150\n    width: Math.min(420, parent.width)\n\n    EResizeBox {\n        id: frame\n\n        height: 90\n        edges: Qt.BottomEdge\n        maximumWidth: parent.width\n        maximumHeight: parent.height\n        width: Math.min(176, parent.width)\n\n        Rectangle {\n            radius: 8\n            color: \"#235B99\"\n            anchors.fill: parent\n\n            Text {\n                id: badge\n\n                color: \"white\"\n                anchors.centerIn: parent\n                text: \"%1 × %2\".arg(Math.round(frame.width)).arg(Math.round(frame.height))\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EResizeBox",
                "title": "DemoResizeBoxScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nItem {\n    height: 150\n    width: Math.min(420, parent.width)\n\n    EResizeBox {\n        id: frame\n\n        height: 90\n        minimumHeight: 80\n        minimumWidth: 140\n        maximumWidth: parent.width\n        maximumHeight: parent.height\n        width: Math.min(176, parent.width)\n\n        Rectangle {\n            radius: 8\n            color: \"#235B99\"\n            anchors.fill: parent\n\n            Text {\n                id: badge\n\n                color: \"white\"\n                anchors.centerIn: parent\n                text: \"%1 × %2\".arg(Math.round(frame.width)).arg(Math.round(frame.height))\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EResizeBox",
                "title": "DemoResizeBoxScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nItem {\n    height: 150\n    width: Math.min(420, parent.width)\n\n    EResizeBox {\n        id: frame\n\n        height: 90\n        handleSize: 12\n        maximumWidth: parent.width\n        maximumHeight: parent.height\n        width: Math.min(176, parent.width)\n\n        Rectangle {\n            radius: 8\n            color: \"#235B99\"\n            anchors.fill: parent\n\n            Text {\n                id: badge\n\n                color: \"white\"\n                anchors.centerIn: parent\n                text: \"%1 × %2\".arg(Math.round(frame.width)).arg(Math.round(frame.height))\n            }\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EDragMove",
        "cases": [
            {
                "name": "EDragMove",
                "title": "DemoDragMoveScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nItem {\n    height: 150\n    width: Math.min(420, parent.width)\n\n    EDragMove {\n        id: frame\n\n        height: 90\n        width: Math.min(176, parent.width)\n\n        Rectangle {\n            radius: 8\n            color: \"#235B99\"\n            anchors.fill: parent\n\n            Text {\n                id: badge\n\n                color: \"white\"\n                anchors.centerIn: parent\n                text: \"%1, %2\".arg(Math.round(frame.x)).arg(Math.round(frame.y))\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EDragMove",
                "title": "DemoDragMoveScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nItem {\n    height: 150\n    width: Math.min(420, parent.width)\n\n    EDragMove {\n        id: frame\n\n        height: 90\n        vertical: false\n        width: Math.min(176, parent.width)\n\n        Rectangle {\n            radius: 8\n            color: \"#235B99\"\n            anchors.fill: parent\n\n            Text {\n                id: badge\n\n                color: \"white\"\n                anchors.centerIn: parent\n                text: \"%1, %2\".arg(Math.round(frame.x)).arg(Math.round(frame.y))\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EDragMove",
                "title": "DemoDragMoveScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nItem {\n    height: 150\n    width: Math.min(420, parent.width)\n\n    EDragMove {\n        id: frame\n\n        height: 90\n        horizontal: false\n        width: Math.min(176, parent.width)\n\n        Rectangle {\n            radius: 8\n            color: \"#235B99\"\n            anchors.fill: parent\n\n            Text {\n                id: badge\n\n                color: \"white\"\n                anchors.centerIn: parent\n                text: \"%1, %2\".arg(Math.round(frame.x)).arg(Math.round(frame.y))\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EDragMove",
                "title": "DemoDragMoveScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nItem {\n    height: 150\n    width: Math.min(420, parent.width)\n\n    EDragMove {\n        id: frame\n\n        height: 90\n        width: Math.min(176, parent.width)\n        bounds: Qt.rect(0, 0, Math.min(300, parent.width), 110)\n\n        Rectangle {\n            radius: 8\n            color: \"#235B99\"\n            anchors.fill: parent\n\n            Text {\n                id: badge\n\n                color: \"white\"\n                anchors.centerIn: parent\n                text: \"%1, %2\".arg(Math.round(frame.x)).arg(Math.round(frame.y))\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EDragMove",
                "title": "DemoDragMoveScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nItem {\n    height: 150\n    width: Math.min(420, parent.width)\n\n    EDragMove {\n        id: frame\n\n        height: 90\n        handle: badge\n        width: Math.min(176, parent.width)\n\n        Rectangle {\n            radius: 8\n            color: \"#235B99\"\n            anchors.fill: parent\n\n            Text {\n                id: badge\n\n                color: \"white\"\n                anchors.centerIn: parent\n                text: \"%1, %2\".arg(Math.round(frame.x)).arg(Math.round(frame.y))\n            }\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EKbd",
        "cases": [
            {
                "name": "EKbd",
                "title": "DemoKbdScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEKbd {\n    sequence: \"Ctrl+S\"\n}\n"
            },
            {
                "name": "EKbd",
                "title": "DemoKbdScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEKbd {\n    sequence: \"Ctrl+Shift+P\"\n}\n"
            },
            {
                "name": "EKbd",
                "title": "DemoKbdScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEKbd {\n    macOS: true\n    sequence: \"Ctrl+Alt+K\"\n}\n"
            },
            {
                "name": "EKbd",
                "title": "DemoKbdScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEKbd {\n    sequence: \"Ctrl++\"\n}\n"
            },
            {
                "name": "EKbd",
                "title": "DemoKbdScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEKbd {\n    sequence: \"F11\"\n}\n"
            }
        ]
    },
    {
        "name": "EComment",
        "cases": [
            {
                "name": "EComment",
                "title": "DemoCommentScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEComment {\n    actions: []\n    time: \"09:40\"\n    author: \"Alex\"\n    width: parent.width\n    text: ELocale.texts.DemoCommentAsk\n}\n"
            },
            {
                "name": "EComment",
                "title": "DemoCommentScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEComment {\n    time: \"09:40\"\n    author: \"Alex\"\n    width: parent.width\n    text: ELocale.texts.DemoCommentAsk\n    replies: [{author: \"Sam\", time: \"09:45\", text: ELocale.texts.DemoCommentReply}]\n}\n"
            },
            {
                "name": "EComment",
                "title": "DemoCommentScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEComment {\n    time: \"09:40\"\n    author: \"Alex\"\n    width: parent.width\n    text: ELocale.texts.DemoCommentAsk\n    replies: [{author: \"Sam\", text: ELocale.texts.DemoCommentReply,\n        replies: [{author: \"Alex\", text: ELocale.texts.DemoThanks}]}]\n}\n"
            },
            {
                "name": "EComment",
                "title": "DemoCommentScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEComment {\n    indent: 12\n    time: \"09:40\"\n    author: \"Alex\"\n    width: parent.width\n    text: ELocale.texts.DemoCommentAsk\n    replies: [{author: \"Sam\", time: \"09:45\", text: ELocale.texts.DemoCommentReply}]\n}\n"
            },
            {
                "name": "EComment",
                "title": "DemoCommentScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EComment {\n        time: \"09:40\"\n        author: \"Alex\"\n        width: parent.width\n        text: ELocale.texts.DemoCommentAsk\n        actions: [ELocale.texts.DemoReplyAction, ELocale.texts.DemoArchiveAction]\n        replies: [{author: \"Sam\", time: \"09:45\", text: ELocale.texts.DemoCommentReply}]\n\n        onActionTriggered: function(action, comment, path) { result.text = action + \" · \" + comment.author }\n    }\n    EText {\n        id: result\n\n        text: \"—\"\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EChatView",
        "cases": [
            {
                "name": "EChatView",
                "title": "DemoChatViewScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEChatView {\n    height: 222\n    width: parent.width\n    messages: [{role: \"user\", sender: \"Alex\", text: ELocale.texts.DemoCommentAsk, time: \"09:40\"},\n        {role: \"assistant\", sender: \"Sam\", text: ELocale.texts.DemoCommentReply, time: \"09:45\"}]\n}\n"
            },
            {
                "name": "EChatView",
                "title": "DemoChatViewScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEChatView {\n    height: 222\n    width: parent.width\n    messages: [{role: \"user\", sender: \"Alex\", text: ELocale.texts.DemoCommentAsk, time: \"09:40\"},\n        {role: \"user\", sender: \"Alex\", text: \"layout.qml\"},\n        {role: \"assistant\", sender: \"Sam\", text: ELocale.texts.DemoCommentReply, time: \"09:45\"}]\n}\n"
            },
            {
                "name": "EChatView",
                "title": "DemoChatViewScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEChatView {\n    height: 222\n    width: parent.width\n    ownRole: \"assistant\"\n    messages: [{role: \"user\", sender: \"Alex\", text: ELocale.texts.DemoCommentAsk, time: \"09:40\"},\n        {role: \"assistant\", sender: \"Sam\", text: ELocale.texts.DemoCommentReply, time: \"09:45\"}]\n}\n"
            },
            {
                "name": "EChatView",
                "title": "DemoChatViewScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEChatView {\n    height: 222\n    width: parent.width\n    messages: [{role: \"user\", text: ELocale.texts.DemoCommentAsk, status: ELocale.texts.DemoSentLabel},\n        {role: \"user\", text: \"layout.png\", status: ELocale.texts.DemoFailedLabel}]\n}\n"
            },
            {
                "name": "EChatView",
                "title": "DemoChatViewScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EChatView {\n        id: sample\n\n        height: 234\n        width: parent.width\n        messages: [{role: \"user\", sender: \"Alex\", text: ELocale.texts.DemoCommentAsk, time: \"09:40\"},\n            {role: \"assistant\", sender: \"Sam\", text: ELocale.texts.DemoCommentReply, time: \"09:45\"}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoHistory\n\n            onClicked: sample.prepend([{role: \"assistant\", sender: \"Sam\", text: \"v1.0\", time: \"09:00\"}])\n        }\n        EButton {\n            text: ELocale.texts.DemoIncoming\n\n            onClicked: sample.append({role: \"user\", sender: \"Alex\", text: ELocale.texts.DemoThanks})\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EChatInput",
        "cases": [
            {
                "name": "EChatInput",
                "title": "DemoChatInputScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EChatInput {\n        width: parent.width\n        placeholderText: ELocale.texts.DemoAttachHint\n\n        onAttachRequested: attach(\"layout-\" + (attachments.length + 1) + \".qml\")\n        onSent: function(message, files) {\n            status.text = ELocale.texts.DemoSentLabel + \" · \" + message + \" \" + files.join(\", \")\n        }\n    }\n    EText {\n        id: status\n\n        text: \"—\"\n        width: parent.width\n        wrapMode: Text.Wrap\n    }\n}\n"
            },
            {
                "name": "EChatInput",
                "title": "DemoChatInputScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EChatInput {\n        clearOnSend: false\n        width: parent.width\n        text: ELocale.texts.DemoThanks\n\n        onAttachRequested: attach(\"layout-\" + (attachments.length + 1) + \".qml\")\n        onSent: function(message, files) {\n            status.text = ELocale.texts.DemoSentLabel + \" · \" + message + \" \" + files.join(\", \")\n        }\n    }\n    EText {\n        id: status\n\n        text: \"—\"\n        width: parent.width\n        wrapMode: Text.Wrap\n    }\n}\n"
            },
            {
                "name": "EChatInput",
                "title": "DemoChatInputScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EChatInput {\n        sendOnEnter: false\n        width: parent.width\n        allowAttachments: false\n        text: \"Qt Quick\\nQt Widgets\"\n\n        onAttachRequested: attach(\"layout-\" + (attachments.length + 1) + \".qml\")\n        onSent: function(message, files) {\n            status.text = ELocale.texts.DemoSentLabel + \" · \" + message + \" \" + files.join(\", \")\n        }\n    }\n    EText {\n        id: status\n\n        text: \"—\"\n        width: parent.width\n        wrapMode: Text.Wrap\n    }\n}\n"
            },
            {
                "name": "EChatInput",
                "title": "DemoChatInputScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EChatInput {\n        width: parent.width\n        attachments: [\"report.pdf\", \"review.txt\"]\n\n        onAttachRequested: attach(\"layout-\" + (attachments.length + 1) + \".qml\")\n        onSent: function(message, files) {\n            status.text = ELocale.texts.DemoSentLabel + \" · \" + message + \" \" + files.join(\", \")\n        }\n    }\n    EText {\n        id: status\n\n        text: \"—\"\n        width: parent.width\n        wrapMode: Text.Wrap\n    }\n}\n"
            },
            {
                "name": "EChatInput",
                "title": "DemoChatInputScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EChatInput {\n        busy: true\n        width: parent.width\n        text: ELocale.texts.DemoCommentAsk\n\n        onAttachRequested: attach(\"layout-\" + (attachments.length + 1) + \".qml\")\n        onStopRequested: {\n            busy = false\n            status.text = ELocale.texts.DemoStopLabel\n        }\n        onSent: function(message, files) {\n            status.text = ELocale.texts.DemoSentLabel + \" · \" + message + \" \" + files.join(\", \")\n        }\n    }\n    EText {\n        id: status\n\n        text: \"—\"\n        width: parent.width\n        wrapMode: Text.Wrap\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EMarquee",
        "cases": [
            {
                "name": "EMarquee",
                "title": "DemoMarqueeScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMarquee {\n    text: ELocale.texts.DemoNoticeText\n    width: Math.min(246, parent.width)\n}\n"
            },
            {
                "name": "EMarquee",
                "title": "DemoMarqueeScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMarquee {\n    text: ELocale.texts.DemoSuccess\n    width: Math.min(246, parent.width)\n}\n"
            },
            {
                "name": "EMarquee",
                "title": "DemoMarqueeScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMarquee {\n    speed: 92\n    text: ELocale.texts.DemoNoticeText\n    width: Math.min(246, parent.width)\n}\n"
            },
            {
                "name": "EMarquee",
                "title": "DemoMarqueeScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMarquee {\n    gap: 86\n    pauseOnHover: false\n    text: ELocale.texts.DemoNoticeText\n    width: Math.min(246, parent.width)\n}\n"
            },
            {
                "name": "EMarquee",
                "title": "DemoMarqueeScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EMarquee {\n        id: sample\n\n        paused: true\n        text: ELocale.texts.DemoNoticeText\n        width: Math.min(268, parent.width)\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: sample.paused ? ELocale.texts.DemoResume : ELocale.texts.DemoPause\n\n            onClicked: sample.paused = !sample.paused\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EEquation",
        "cases": [
            {
                "name": "EEquation",
                "title": "DemoEquationScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEEquation {\n    formula: \"a_1^2+b_2^2=c^2\"\n}\n"
            },
            {
                "name": "EEquation",
                "title": "DemoEquationScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEEquation {\n    formula: \"\\\\frac{x^2+1}{\\\\sqrt[3]{a_1}}\"\n}\n"
            },
            {
                "name": "EEquation",
                "title": "DemoEquationScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEEquation {\n    pixelSize: 32\n    formula: \"\\\\sum_{i=1}^{n}\\\\alpha_i\"\n}\n"
            },
            {
                "name": "EEquation",
                "title": "DemoEquationScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEEquation {\n    pixelSize: 30\n    color: \"#168570\"\n    formula: \"\\\\text{Area} = \\\\pi \\\\bar{r}^2\"\n}\n"
            },
            {
                "name": "EEquation",
                "title": "DemoEquationScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EInput {\n        id: expression\n\n        text: \"\\\\frac{1}{x+1}\"\n        width: Math.min(380, parent.width)\n    }\n    EEquation {\n        formula: expression.text\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ELottie",
        "cases": [
            {
                "name": "ELottie",
                "title": "DemoLottieScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nELottie {\n    height: 100\n    width: Math.min(300, parent.width)\n    animationData: ({\n        w: 240, h: 80, fr: 30, ip: 0, op: 60,\n        layers: [{ty: 4, shapes: [\n            {ty: \"el\", s: {k: [40, 40]}, p: {k: [\n                {t: 0, s: [30, 40]}, {t: 30, s: [210, 40]}, {t: 60, s: [30, 40]}\n            ]}},\n            {ty: \"fl\", c: {k: [0.1, 0.52, 0.81, 1]}}\n        ]}]\n    })\n}\n"
            },
            {
                "name": "ELottie",
                "title": "DemoLottieScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nELottie {\n    loops: 1\n    height: 100\n    width: Math.min(300, parent.width)\n    animationData: ({\n        w: 240, h: 80, fr: 30, ip: 0, op: 60,\n        layers: [{ty: 4, shapes: [\n            {ty: \"el\", s: {k: [40, 40]}, p: {k: [\n                {t: 0, s: [30, 40]}, {t: 30, s: [210, 40]}, {t: 60, s: [30, 40]}\n            ]}},\n            {ty: \"fl\", c: {k: [0.1, 0.52, 0.81, 1]}}\n        ]}]\n    })\n}\n"
            },
            {
                "name": "ELottie",
                "title": "DemoLottieScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nELottie {\n    speed: 0.5\n    height: 100\n    width: Math.min(300, parent.width)\n    animationData: ({\n        w: 240, h: 80, fr: 30, ip: 0, op: 60,\n        layers: [\n            {ty: 1, parent: 2, sw: 56, sh: 56, sc: \"#168570\", masksProperties: [\n                {mode: \"a\", pt: {k: {c: true, v: [[0, 28], [28, 0], [56, 28], [28, 56]]}}}\n            ]},\n            {ty: 3, ind: 2, ks: {p: {k: [\n                {t: 0, s: [6, 12]}, {t: 30, s: [178, 12]}, {t: 60, s: [6, 12]}\n            ]}}}\n        ]\n    })\n}\n"
            },
            {
                "name": "ELottie",
                "title": "DemoLottieScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ELottie {\n        id: sample\n\n        height: 110\n        autoPlay: false\n        width: Math.min(320, parent.width)\n        animationData: ({\n            w: 240, h: 80, fr: 30, ip: 0, op: 60,\n            layers: [{ty: 4, shapes: [\n                {ty: \"el\", s: {k: [40, 40]}, p: {k: [\n                    {t: 0, s: [30, 40]}, {t: 30, s: [210, 40]}, {t: 60, s: [30, 40]}\n                ]}},\n                {ty: \"fl\", c: {k: [0.1, 0.52, 0.81, 1]}}\n            ]}]\n        })\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoPlay\n\n            onClicked: sample.play()\n        }\n        EButton {\n            text: ELocale.texts.DemoPause\n\n            onClicked: sample.pause()\n        }\n        EButton {\n            text: ELocale.texts.DemoStop\n\n            onClicked: sample.stop()\n        }\n    }\n}\n"
            },
            {
                "name": "ELottie",
                "title": "DemoLottieScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ELottie {\n        id: sample\n\n        height: 100\n        autoPlay: false\n        width: Math.min(300, parent.width)\n        animationData: ({\n            w: 240, h: 80, fr: 30, ip: 0, op: 60,\n            layers: [{ty: 4, shapes: [\n                {ty: \"el\", s: {k: [40, 40]}, p: {k: [\n                    {t: 0, s: [30, 40]}, {t: 30, s: [210, 40]}, {t: 60, s: [30, 40]}\n                ]}},\n                {ty: \"fl\", c: {k: [0.1, 0.52, 0.81, 1]}}\n            ]}]\n        })\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: \"0%\"\n\n            onClicked: sample.seek(0)\n        }\n        EButton {\n            text: \"25%\"\n\n            onClicked: sample.seek(0.25)\n        }\n        EButton {\n            text: \"50%\"\n\n            onClicked: sample.seek(0.5)\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: Math.round(sample.progress * 100) + \"%\"\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EFilterBuilder",
        "cases": [
            {
                "name": "EFilterBuilder",
                "title": "DemoFilterBuilderScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEFilterBuilder {\n    width: parent.width\n    fields: [\"price\", \"stock\", \"sku\"]\n    rules: [{field: \"price\", operator: \"greater\", value: 12}, {field: \"stock\", operator: \"less\", value: 5}]\n}\n"
            },
            {
                "name": "EFilterBuilder",
                "title": "DemoFilterBuilderScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEFilterBuilder {\n    conjunction: \"or\"\n    width: parent.width\n    fields: [\"price\", \"stock\", \"sku\"]\n    rules: [{field: \"price\", operator: \"greater\", value: 12}, {field: \"stock\", operator: \"less\", value: 5}]\n}\n"
            },
            {
                "name": "EFilterBuilder",
                "title": "DemoFilterBuilderScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEFilterBuilder {\n    width: parent.width\n    fields: [\"price\", \"stock\", \"sku\"]\n    rules: [{field: \"sku\", operator: \"contains\", value: \"QT\"},\n        {conjunction: \"or\", rules: [{field: \"price\", operator: \"greater\", value: 12}, {field: \"stock\", operator: \"less\", value: 5}]}]\n}\n"
            },
            {
                "name": "EFilterBuilder",
                "title": "DemoFilterBuilderScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFilterBuilder {\n        id: sample\n\n        width: parent.width\n        fields: [\"price\", \"stock\", \"sku\"]\n        rules: [{field: \"price\", operator: \"greater\", value: 12}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoAppendFilter\n\n            onClicked: sample.addRule(\"stock\", \"less\", 5)\n        }\n        EButton {\n            text: ELocale.texts.DemoGroupOr\n\n            onClicked: sample.addGroup(\"or\")\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: JSON.stringify(sample.toJSON())\n    }\n}\n"
            },
            {
                "name": "EFilterBuilder",
                "title": "DemoFilterBuilderScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFilterBuilder {\n        id: query\n\n        width: parent.width\n        fields: [\"price\", \"stock\", \"sku\"]\n        rules: [{field: \"price\", operator: \"greater\", value: 12}, {field: \"stock\", operator: \"less\", value: 5}]\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: \"price: 19 · stock: 2 → \" + (query.matches({price: 19, stock: 2}) ? ELocale.texts.DemoMatched : ELocale.texts.DemoNotMatched)\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EMultiColumnSelect",
        "cases": [
            {
                "name": "EMultiColumnSelect",
                "title": "DemoMultiColumnSelectScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMultiColumnSelect {\n    width: Math.min(400, parent.width)\n    rows: [{id: 0, label: \"Alex\", team: \"Qt Quick\"}, {id: 1, label: \"Sam\", team: \"Qt Widgets\"},\n        {id: 2, label: \"Lee\", team: \"PySide6\"}]\n    columns: [{key: \"id\", label: \"ID\", width: 60}, {key: \"label\", label: ELocale.texts.DemoMember},\n        {key: \"team\", label: ELocale.texts.DemoTeam}]\n}\n"
            },
            {
                "name": "EMultiColumnSelect",
                "title": "DemoMultiColumnSelectScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMultiColumnSelect {\n    value: 0\n    width: Math.min(400, parent.width)\n    rows: [{id: 0, label: \"Alex\", team: \"Qt Quick\"}, {id: 1, label: \"Sam\", team: \"Qt Widgets\"},\n        {id: 2, label: \"Lee\", team: \"PySide6\"}]\n    columns: [{key: \"id\", label: \"ID\", width: 60}, {key: \"label\", label: ELocale.texts.DemoMember},\n        {key: \"team\", label: ELocale.texts.DemoTeam}]\n}\n"
            },
            {
                "name": "EMultiColumnSelect",
                "title": "DemoMultiColumnSelectScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMultiColumnSelect {\n    maxVisibleRows: 2\n    width: Math.min(400, parent.width)\n    rows: [{id: 0, label: \"Alex\", team: \"Qt Quick\"}, {id: 1, label: \"Sam\", team: \"Qt Widgets\"},\n        {id: 2, label: \"Lee\", team: \"PySide6\"}]\n    columns: [{key: \"id\", label: \"ID\", width: 60}, {key: \"label\", label: ELocale.texts.DemoMember},\n        {key: \"team\", label: ELocale.texts.DemoTeam}]\n}\n"
            },
            {
                "name": "EMultiColumnSelect",
                "title": "DemoMultiColumnSelectScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMultiColumnSelect {\n    value: 1\n    searchable: false\n    width: Math.min(400, parent.width)\n    rows: [{id: 0, label: \"Alex\", team: \"Qt Quick\"}, {id: 1, label: \"Sam\", team: \"Qt Widgets\"},\n        {id: 2, label: \"Lee\", team: \"PySide6\"}]\n    columns: [{key: \"id\", label: \"ID\", width: 60}, {key: \"label\", label: ELocale.texts.DemoMember},\n        {key: \"team\", label: ELocale.texts.DemoTeam}]\n}\n"
            },
            {
                "name": "EMultiColumnSelect",
                "title": "DemoMultiColumnSelectScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EMultiColumnSelect {\n        id: member\n\n        value: \"PySide6\"\n        valueRole: \"team\"\n        width: Math.min(400, parent.width)\n        columns: [{key: \"id\", label: \"ID\", width: 60}, {key: \"label\", label: ELocale.texts.DemoMember},\n            {key: \"team\", label: ELocale.texts.DemoTeam}]\n        rows: [{id: 0, label: \"Alex\", team: \"Qt Quick\"}, {disabled: true, id: 1, label: \"Sam\", team: \"Qt Widgets\"},\n            {id: 2, label: \"Lee\", team: \"PySide6\"}]\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: String(member.value)\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ESignature",
        "cases": [
            {
                "name": "ESignature",
                "title": "DemoSignatureScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ESignature {\n        id: sample\n\n        height: 145\n        width: Math.min(492, parent.width)\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: !sample.empty\n            text: ELocale.texts.DemoUndoLast\n\n            onClicked: sample.undo()\n        }\n        EButton {\n            enabled: !sample.empty\n            text: ELocale.texts.DemoClearAll\n\n            onClicked: sample.clear()\n        }\n    }\n}\n"
            },
            {
                "name": "ESignature",
                "title": "DemoSignatureScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ESignature {\n        id: sample\n\n        height: 145\n        penColor: \"#316BC3\"\n        width: Math.min(492, parent.width)\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: !sample.empty\n            text: ELocale.texts.DemoUndoLast\n\n            onClicked: sample.undo()\n        }\n        EButton {\n            enabled: !sample.empty\n            text: ELocale.texts.DemoClearAll\n\n            onClicked: sample.clear()\n        }\n    }\n}\n"
            },
            {
                "name": "ESignature",
                "title": "DemoSignatureScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ESignature {\n        id: sample\n\n        height: 145\n        penWidth: 6\n        width: Math.min(492, parent.width)\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: !sample.empty\n            text: ELocale.texts.DemoUndoLast\n\n            onClicked: sample.undo()\n        }\n        EButton {\n            enabled: !sample.empty\n            text: ELocale.texts.DemoClearAll\n\n            onClicked: sample.clear()\n        }\n    }\n}\n"
            },
            {
                "name": "ESignature",
                "title": "DemoSignatureScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ESignature {\n        id: sample\n\n        height: 145\n        penColor: \"#328874\"\n        backgroundColor: \"transparent\"\n        width: Math.min(492, parent.width)\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: !sample.empty\n            text: ELocale.texts.DemoUndoLast\n\n            onClicked: sample.undo()\n        }\n        EButton {\n            enabled: !sample.empty\n            text: ELocale.texts.DemoClearAll\n\n            onClicked: sample.clear()\n        }\n    }\n}\n"
            },
            {
                "name": "ESignature",
                "title": "DemoSignatureScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ESignature {\n        id: sample\n\n        height: 125\n        penWidth: 3\n        penColor: \"#3376CA\"\n        width: Math.min(458, parent.width)\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoInkPreset\n\n            onClicked: {\n                sample.beginStroke(20, 75)\n                sample.addPoint(65, 40)\n                sample.addPoint(100, 90)\n                sample.addPoint(174, 30)\n                sample.endStroke()\n            }\n        }\n        EButton {\n            text: ELocale.texts.DemoClearAll\n\n            onClicked: sample.clear()\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: ELocale.texts.DemoSignatureStrokes.arg(sample.strokeCount)\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EBarcode",
        "cases": [
            {
                "name": "EBarcode",
                "title": "DemoBarcodeScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEBarcode {\n    value: \"4006381333931\"\n}\n"
            },
            {
                "name": "EBarcode",
                "title": "DemoBarcodeScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEBarcode {\n    value: \"012345678901\"\n}\n"
            },
            {
                "name": "EBarcode",
                "title": "DemoBarcodeScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEBarcode {\n    barHeight: 64\n    quietZone: 18\n    format: \"EAN-8\"\n    value: \"9638507\"\n}\n"
            },
            {
                "name": "EBarcode",
                "title": "DemoBarcodeScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEBarcode {\n    barHeight: 55\n    format: \"UPC-A\"\n    showText: false\n    value: \"03600029145\"\n}\n"
            },
            {
                "name": "EBarcode",
                "title": "DemoBarcodeScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EInput {\n        id: code\n\n        text: \"4006381333931\"\n        width: Math.min(320, parent.width)\n    }\n    EBarcode {\n        value: code.text\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EDashboardLayout",
        "cases": [
            {
                "name": "EDashboardLayout",
                "title": "DemoDashboardLayoutScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDashboardLayout {\n    height: 206\n    width: parent.width\n    panels: [{id: \"a\", title: ELocale.texts.DemoSales, value: \"¥ 8,650\", x: 0, y: 0, w: 6, h: 2},\n        {id: \"b\", title: ELocale.texts.DemoOrders, value: 37, x: 6, y: 0, w: 6, h: 1},\n        {id: \"c\", title: ELocale.texts.DemoStock, value: 218, x: 6, y: 1, w: 6, h: 1}]\n}\n"
            },
            {
                "name": "EDashboardLayout",
                "title": "DemoDashboardLayoutScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDashboardLayout {\n    gap: 5\n    height: 206\n    rowHeight: 52\n    width: parent.width\n    panels: [{id: \"a\", title: ELocale.texts.DemoSales, value: \"¥ 8,650\", x: 0, y: 0, w: 6, h: 2},\n        {id: \"b\", title: ELocale.texts.DemoOrders, value: 37, x: 6, y: 0, w: 6, h: 1},\n        {id: \"c\", title: ELocale.texts.DemoStock, value: 218, x: 6, y: 1, w: 6, h: 1}]\n}\n"
            },
            {
                "name": "EDashboardLayout",
                "title": "DemoDashboardLayoutScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDashboardLayout {\n    height: 206\n    editable: false\n    width: parent.width\n    panels: [{id: \"a\", title: ELocale.texts.DemoSales, value: \"¥ 8,650\", x: 0, y: 0, w: 6, h: 2},\n        {id: \"b\", title: ELocale.texts.DemoOrders, value: 37, x: 6, y: 0, w: 6, h: 1},\n        {id: \"c\", title: ELocale.texts.DemoStock, value: 218, x: 6, y: 1, w: 6, h: 1}]\n}\n"
            },
            {
                "name": "EDashboardLayout",
                "title": "DemoDashboardLayoutScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EDashboardLayout {\n        id: sample\n\n        height: 285\n        width: parent.width\n        panels: [{id: \"a\", title: ELocale.texts.DemoSales, value: \"¥ 8,650\", x: 0, y: 0, w: 6, h: 2},\n            {id: \"b\", title: ELocale.texts.DemoOrders, value: 37, x: 6, y: 0, w: 6, h: 1},\n            {id: \"c\", title: ELocale.texts.DemoStock, value: 218, x: 6, y: 1, w: 6, h: 1}]\n\n        onConflict: result.text = ELocale.texts.DemoOverlap\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoTryOverlap\n\n            onClicked: sample.movePanel(\"a\", 6, 0)\n        }\n        EButton {\n            text: ELocale.texts.DemoMoveRight\n\n            onClicked: sample.movePanel(\"a\", 6, 2)\n        }\n    }\n    EText {\n        id: result\n\n        text: \"—\"\n    }\n}\n"
            },
            {
                "name": "EDashboardLayout",
                "title": "DemoDashboardLayoutScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EDashboardLayout {\n        id: sample\n\n        property string saved: \"\"\n\n        height: 260\n        width: parent.width\n        panels: [{id: \"a\", title: ELocale.texts.DemoSales, value: \"¥ 8,650\", x: 0, y: 0, w: 6, h: 2},\n            {id: \"b\", title: ELocale.texts.DemoOrders, value: 37, x: 6, y: 0, w: 6, h: 1},\n            {id: \"c\", title: ELocale.texts.DemoStock, value: 218, x: 6, y: 1, w: 6, h: 1}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoSaveState\n\n            onClicked: sample.saved = sample.saveLayout()\n        }\n        EButton {\n            enabled: sample.saved.length > 0\n            text: ELocale.texts.DemoRestoreState\n\n            onClicked: sample.restoreLayout(sample.saved)\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EPivotPanel",
        "cases": [
            {
                "name": "EPivotPanel",
                "title": "DemoPivotPanelScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEPivotPanel {\n    valueField: \"qty\"\n    columnField: \"team\"\n    rowFields: [\"city\"]\n    width: parent.width\n    fields: [\"city\", \"team\", \"qty\"]\n    rows: [{city: \"Nanjing\", team: \"A\", qty: 12}, {city: \"Nanjing\", team: \"A\", qty: 6},\n        {city: \"Nanjing\", team: \"B\", qty: 8}, {city: \"Suzhou\", team: \"B\", qty: 16},\n        {city: \"Suzhou\", team: \"A\", qty: 0}]\n}\n"
            },
            {
                "name": "EPivotPanel",
                "title": "DemoPivotPanelScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEPivotPanel {\n    method: \"avg\"\n    valueField: \"qty\"\n    columnField: \"team\"\n    rowFields: [\"city\"]\n    width: parent.width\n    fields: [\"city\", \"team\", \"qty\"]\n    rows: [{city: \"Nanjing\", team: \"A\", qty: 12}, {city: \"Nanjing\", team: \"A\", qty: 6},\n        {city: \"Nanjing\", team: \"B\", qty: 8}, {city: \"Suzhou\", team: \"B\", qty: 16},\n        {city: \"Suzhou\", team: \"A\", qty: 0}]\n}\n"
            },
            {
                "name": "EPivotPanel",
                "title": "DemoPivotPanelScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEPivotPanel {\n    method: \"count\"\n    valueField: \"qty\"\n    columnField: \"team\"\n    rowFields: [\"city\"]\n    width: parent.width\n    fields: [\"city\", \"team\", \"qty\"]\n    rows: [{city: \"Nanjing\", team: \"A\", qty: 12}, {city: \"Nanjing\", team: \"A\", qty: 6},\n        {city: \"Nanjing\", team: \"B\", qty: 8}, {city: \"Suzhou\", team: \"B\", qty: 16},\n        {city: \"Suzhou\", team: \"A\", qty: 0}]\n}\n"
            },
            {
                "name": "EPivotPanel",
                "title": "DemoPivotPanelScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEPivotPanel {\n    valueField: \"qty\"\n    columnField: \"team\"\n    rowFields: [\"city\"]\n    width: parent.width\n    filters: ({team: \"A\"})\n    fields: [\"city\", \"team\", \"qty\"]\n    rows: [{city: \"Nanjing\", team: \"A\", qty: 12}, {city: \"Nanjing\", team: \"A\", qty: 6},\n        {city: \"Nanjing\", team: \"B\", qty: 8}, {city: \"Suzhou\", team: \"B\", qty: 16},\n        {city: \"Suzhou\", team: \"A\", qty: 0}]\n}\n"
            },
            {
                "name": "EPivotPanel",
                "title": "DemoPivotPanelScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EPivotPanel {\n        id: sample\n\n        valueField: \"qty\"\n        columnField: \"team\"\n        rowFields: [\"city\"]\n        width: parent.width\n        fields: [\"city\", \"team\", \"qty\"]\n        rows: [{city: \"Nanjing\", team: \"A\", qty: 12}, {city: \"Nanjing\", team: \"A\", qty: 6},\n            {city: \"Nanjing\", team: \"B\", qty: 8}, {city: \"Suzhou\", team: \"B\", qty: 16},\n            {city: \"Suzhou\", team: \"A\", qty: 0}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoSwap\n\n            onClicked: {\n                const key = sample.rowFields[0]\n                sample.rowFields = [sample.columnField]\n                sample.columnField = key\n            }\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EGantt",
        "cases": [
            {
                "name": "EGantt",
                "title": "DemoGanttScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEGantt {\n    dayCount: 12\n    dayWidth: 34\n    labelWidth: 116\n    width: parent.width\n    startDate: new Date(2026, 5, 8)\n    tasks: [{id: 1, label: ELocale.texts.DemoPlan, start: 0, duration: 9, locked: true},\n        {id: 2, label: ELocale.texts.DemoDesign, parentId: 1, start: 0, duration: 3},\n        {id: 3, label: ELocale.texts.DemoBuild, parentId: 1, start: 4, duration: 4, dependsOn: [2]},\n        {id: 4, label: ELocale.texts.DemoShip, start: 9, milestone: true, dependsOn: [3]}]\n}\n"
            },
            {
                "name": "EGantt",
                "title": "DemoGanttScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEGantt {\n    dayCount: 12\n    dayWidth: 34\n    collapsed: [1]\n    labelWidth: 116\n    width: parent.width\n    startDate: new Date(2026, 5, 8)\n    tasks: [{id: 1, label: ELocale.texts.DemoPlan, start: 0, duration: 9, locked: true},\n        {id: 2, label: ELocale.texts.DemoDesign, parentId: 1, start: 0, duration: 3},\n        {id: 3, label: ELocale.texts.DemoBuild, parentId: 1, start: 4, duration: 4, dependsOn: [2]},\n        {id: 4, label: ELocale.texts.DemoShip, start: 9, milestone: true, dependsOn: [3]}]\n}\n"
            },
            {
                "name": "EGantt",
                "title": "DemoGanttScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEGantt {\n    dayCount: 12\n    dayWidth: 34\n    rowHeight: 28\n    labelWidth: 116\n    width: parent.width\n    startDate: new Date(2026, 5, 8)\n    tasks: [{id: 1, label: ELocale.texts.DemoPlan, start: 0, duration: 9, locked: true},\n        {id: 2, label: ELocale.texts.DemoDesign, parentId: 1, start: 0, duration: 3},\n        {id: 3, label: ELocale.texts.DemoBuild, parentId: 1, start: 4, duration: 4, dependsOn: [2]},\n        {id: 4, label: ELocale.texts.DemoShip, start: 9, milestone: true, dependsOn: [3]}]\n}\n"
            },
            {
                "name": "EGantt",
                "title": "DemoGanttScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEGantt {\n    dayCount: 12\n    dayWidth: 34\n    editable: false\n    labelWidth: 116\n    width: parent.width\n    startDate: new Date(2026, 5, 8)\n    tasks: [{id: 1, label: ELocale.texts.DemoPlan, start: 0, duration: 9, locked: true},\n        {id: 2, label: ELocale.texts.DemoDesign, parentId: 1, start: 0, duration: 3},\n        {id: 3, label: ELocale.texts.DemoBuild, parentId: 1, start: 4, duration: 4, dependsOn: [2]},\n        {id: 4, label: ELocale.texts.DemoShip, start: 9, milestone: true, dependsOn: [3]}]\n}\n"
            },
            {
                "name": "EGantt",
                "title": "DemoGanttScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EGantt {\n        id: sample\n\n        dayCount: 12\n        dayWidth: 34\n        labelWidth: 116\n        width: parent.width\n        startDate: new Date(2026, 5, 8)\n        tasks: [{id: 1, label: ELocale.texts.DemoPlan, start: 0, duration: 9, locked: true},\n            {id: 2, label: ELocale.texts.DemoDesign, parentId: 1, start: 0, duration: 3},\n            {id: 3, label: ELocale.texts.DemoBuild, parentId: 1, start: 4, duration: 4, dependsOn: [2]},\n            {id: 4, label: ELocale.texts.DemoShip, start: 9, milestone: true, dependsOn: [3]}]\n\n        onTaskChanged: status.text = ELocale.texts.DemoActionDone\n        onScheduleRejected: status.text = ELocale.texts.DemoConflict\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: \"−2\"\n\n            onClicked: sample.schedule(3, 2, 4)\n        }\n        EButton {\n            text: \"+1\"\n\n            onClicked: sample.schedule(3, 5, 4)\n        }\n        EButton {\n            text: ELocale.texts.DemoResetScene\n\n            onClicked: sample.schedule(3, 4, 4)\n        }\n    }\n    EText {\n        id: status\n\n        text: \"—\"\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EDiagram",
        "cases": [
            {
                "name": "EDiagram",
                "title": "DemoDiagramScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDiagram {\n    height: 195\n    nodeWidth: 96\n    width: parent.width\n    edges: [{from: 1, to: 2}]\n    nodes: [{id: 1, label: ELocale.texts.DemoDraft, x: 12, y: 24},\n        {id: 2, label: ELocale.texts.DemoReview, x: 192, y: 96}]\n}\n"
            },
            {
                "name": "EDiagram",
                "title": "DemoDiagramScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDiagram {\n    zoom: 0.75\n    height: 195\n    nodeWidth: 96\n    width: parent.width\n    edges: [{from: 1, to: 2}]\n    nodes: [{id: 1, label: ELocale.texts.DemoDraft, x: 12, y: 24},\n        {id: 2, label: ELocale.texts.DemoReview, x: 192, y: 96}]\n}\n"
            },
            {
                "name": "EDiagram",
                "title": "DemoDiagramScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDiagram {\n    height: 195\n    nodeWidth: 96\n    editable: false\n    width: parent.width\n    edges: [{from: 1, to: 2}]\n    nodes: [{id: 1, label: ELocale.texts.DemoDraft, x: 12, y: 24},\n        {id: 2, label: ELocale.texts.DemoReview, x: 192, y: 96}]\n}\n"
            },
            {
                "name": "EDiagram",
                "title": "DemoDiagramScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EDiagram {\n        id: sample\n\n        height: 200\n        nodeWidth: 96\n        width: parent.width\n        nodes: [{id: 1, label: ELocale.texts.DemoDraft, x: 12, y: 24},\n            {id: 2, label: ELocale.texts.DemoReview, x: 192, y: 96}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: !sample.edges.length\n            text: ELocale.texts.DemoConnectNodes\n\n            onClicked: sample.connectNodes(1, 2)\n        }\n        EButton {\n            enabled: sample.canUndo\n            text: ELocale.texts.DemoUndoLast\n\n            onClicked: sample.undo()\n        }\n    }\n}\n"
            },
            {
                "name": "EDiagram",
                "title": "DemoDiagramScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EDiagram {\n        id: sample\n\n        height: 200\n        nodeWidth: 96\n        selection: [2]\n        width: parent.width\n        edges: [{from: 1, to: 2}]\n        nodes: [{id: 1, label: ELocale.texts.DemoDraft, x: 12, y: 24},\n            {id: 2, label: ELocale.texts.DemoReview, x: 192, y: 96}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoRemove\n            enabled: sample.selection.length > 0\n\n            onClicked: sample.removeSelected()\n        }\n        EButton {\n            enabled: sample.canUndo\n            text: ELocale.texts.DemoUndoLast\n\n            onClicked: sample.undo()\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ESpreadsheet",
        "cases": [
            {
                "name": "ESpreadsheet",
                "title": "DemoSpreadsheetScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nESpreadsheet {\n    height: 268\n    currentCell: \"B2\"\n    width: parent.width\n    sheets: [{name: \"Sales\", cells: {A1: 14, A2: 28, B1: \"=A1*2\", B2: \"=SUM(A1:A2)\"}}]\n}\n"
            },
            {
                "name": "ESpreadsheet",
                "title": "DemoSpreadsheetScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nESpreadsheet {\n    height: 268\n    currentSheet: 1\n    width: parent.width\n    sheets: [{name: \"Orders\", cells: {A1: 9, A2: 16}},\n        {name: \"Totals\", cells: {A1: \"=Orders!A1+Orders!A2\"}}]\n}\n"
            },
            {
                "name": "ESpreadsheet",
                "title": "DemoSpreadsheetScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nESpreadsheet {\n    height: 268\n    width: parent.width\n    sheets: [{name: \"Errors\", cells: {A1: \"=A2\", A2: \"=A1\", B1: \"=1/0\"}}]\n}\n"
            },
            {
                "name": "ESpreadsheet",
                "title": "DemoSpreadsheetScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nESpreadsheet {\n    height: 268\n    cellWidth: 84\n    readOnly: true\n    rowCount: 10000\n    width: parent.width\n    sheets: [{name: \"Sales\", cells: {A1: 14, A2: 28, B1: \"=A1*2\", B2: \"=SUM(A1:A2)\"}}]\n}\n"
            },
            {
                "name": "ESpreadsheet",
                "title": "DemoSpreadsheetScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ESpreadsheet {\n        id: sample\n\n        height: 260\n        currentCell: \"B2\"\n        width: parent.width\n        sheets: [{name: \"Sales\", cells: {A1: 14, A2: 28,\n            B1: \"=PRODUCT(A1:A2)\", B2: \"=ROUND(MEDIAN($A$1:A2), 1)\"}}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoChangeCell\n\n            onClicked: sample.setCell(\"A1\", Number(sample.rawValue(\"A1\")) + 1)\n        }\n        EButton {\n            text: ELocale.texts.DemoResetScene\n\n            onClicked: sample.setCell(\"A1\", 14)\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: \"B2 = \" + sample.cellValue(\"B2\")\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EMapView",
        "cases": [
            {
                "name": "EMapView",
                "title": "DemoMapViewScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMapView {\n    zoom: 11\n    height: 245\n    latitude: 31.22\n    longitude: 121.47\n    width: parent.width\n    markers: [{label: \"A\", longitude: 121.43, latitude: 31.24},\n        {label: \"B\", longitude: 121.52, latitude: 31.2}]\n}\n"
            },
            {
                "name": "EMapView",
                "title": "DemoMapViewScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMapView {\n    zoom: 11\n    height: 245\n    latitude: 31.22\n    longitude: 121.47\n    width: parent.width\n    markers: [{label: \"A\", longitude: 121.43, latitude: 31.24},\n        {label: \"B\", longitude: 121.52, latitude: 31.2}]\n    layers: [{id: \"route\", label: ELocale.texts.DemoRoute, type: \"LineString\",\n        coordinates: [[121.43, 31.24], [121.45, 31.21], [121.52, 31.2]]}]\n}\n"
            },
            {
                "name": "EMapView",
                "title": "DemoMapViewScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMapView {\n    zoom: 11\n    height: 245\n    latitude: 31.22\n    longitude: 121.47\n    width: parent.width\n    markers: [{label: \"A\", longitude: 121.43, latitude: 31.24},\n        {label: \"B\", longitude: 121.52, latitude: 31.2}]\n    layers: [{id: \"area\", label: ELocale.texts.DemoArea, type: \"Polygon\",\n        coordinates: [[[121.41, 31.25], [121.50, 31.26], [121.54, 31.19],\n            [121.46, 31.18], [121.41, 31.25]]]}]\n}\n"
            },
            {
                "name": "EMapView",
                "title": "DemoMapViewScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EMapView {\n        id: sample\n\n        zoom: 11\n        height: 256\n        latitude: 31.22\n        longitude: 121.47\n        width: parent.width\n        markers: [{label: \"A\", longitude: 121.43, latitude: 31.24},\n            {label: \"B\", longitude: 121.52, latitude: 31.2}]\n        layers: [{id: \"area\", label: ELocale.texts.DemoArea, type: \"Polygon\",\n            coordinates: [[[121.41, 31.25], [121.50, 31.26], [121.54, 31.19],\n                [121.46, 31.18], [121.41, 31.25]]]},\n            {id: \"route\", label: ELocale.texts.DemoRoute, type: \"LineString\",\n            coordinates: [[121.43, 31.24], [121.45, 31.21], [121.52, 31.2]]}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoRouteSwitch\n\n            onClicked: sample.setLayerVisible(\"route\", !sample.layerVisible(\"route\"))\n        }\n        EButton {\n            text: ELocale.texts.DemoFit\n\n            onClicked: sample.setView(121.47, 31.22, 11)\n        }\n    }\n}\n"
            },
            {
                "name": "EMapView",
                "title": "DemoMapViewScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EMapView {\n        zoom: 11\n        height: 225\n        latitude: 31.22\n        longitude: 121.47\n        width: parent.width\n        layers: [{id: \"route\", label: ELocale.texts.DemoRoute, data: {\n            type: \"FeatureCollection\", features: [\n                {type: \"Feature\", properties: {name: \"A\"},\n                    geometry: {type: \"Point\", coordinates: [121.43, 31.24]}},\n                {type: \"Feature\", properties: {name: \"B\"},\n                    geometry: {type: \"Point\", coordinates: [121.52, 31.2]}},\n                {type: \"Feature\", geometry: {type: \"LineString\",\n                    coordinates: [[121.43, 31.24], [121.45, 31.21], [121.52, 31.2]]}}\n            ]\n        }}]\n\n        onMarkerClicked: function(marker) {\n            result.text = marker.label + \" · \" + marker.longitude + \", \" + marker.latitude\n        }\n    }\n    EText {\n        id: result\n\n        text: ELocale.texts.DemoChoosePin\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EBlockEditor",
        "cases": [
            {
                "name": "EBlockEditor",
                "title": "DemoBlockEditorScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEBlockEditor {\n    height: 258\n    width: parent.width\n    blocks: [{type: \"heading\", text: ELocale.texts.DemoDocSection},\n        {type: \"paragraph\", text: ELocale.texts.DemoEditHint}, {type: \"code\", text: \"import EUI 1.0\"}]\n}\n"
            },
            {
                "name": "EBlockEditor",
                "title": "DemoBlockEditorScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEBlockEditor {\n    height: 258\n    width: parent.width\n    blocks: [{type: \"image\", text: \"qrc:/example/images/gallery/lake.jpg\"}]\n}\n"
            },
            {
                "name": "EBlockEditor",
                "title": "DemoBlockEditorScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEBlockEditor {\n    height: 258\n    readOnly: true\n    width: parent.width\n    blocks: [{type: \"heading\", text: ELocale.texts.DemoDocSection},\n        {type: \"paragraph\", text: ELocale.texts.DemoEditHint}, {type: \"code\", text: \"import EUI 1.0\"}]\n}\n"
            },
            {
                "name": "EBlockEditor",
                "title": "DemoBlockEditorScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EBlockEditor {\n        id: sample\n\n        height: 268\n        width: parent.width\n        blocks: [{type: \"heading\", text: ELocale.texts.DemoDocSection},\n            {type: \"paragraph\", text: ELocale.texts.DemoEditHint}, {type: \"code\", text: \"import EUI 1.0\"}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoAddEntry\n\n            onClicked: sample.insert(0, {type: \"paragraph\", text: ELocale.texts.DemoDraft})\n        }\n        EButton {\n            text: ELocale.texts.DemoCycle\n            enabled: sample.blocks.length > 1\n\n            onClicked: sample.move(0, sample.blocks.length - 1)\n        }\n    }\n}\n"
            },
            {
                "name": "EBlockEditor",
                "title": "DemoBlockEditorScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EBlockEditor {\n        id: sample\n\n        property string saved: \"\"\n\n        height: 245\n        width: parent.width\n        blocks: [{type: \"heading\", text: ELocale.texts.DemoDocSection},\n            {type: \"paragraph\", text: ELocale.texts.DemoEditHint}, {type: \"code\", text: \"import EUI 1.0\"}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoArchive\n\n            onClicked: sample.saved = sample.serialize()\n        }\n        EButton {\n            enabled: sample.saved.length > 0\n            text: ELocale.texts.DemoResetScene\n\n            onClicked: sample.load(sample.saved)\n        }\n    }\n    EText {\n        text: sample.saved\n        width: parent.width\n        wrapMode: Text.Wrap\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EDocumentEditor",
        "cases": [
            {
                "name": "EDocumentEditor",
                "title": "DemoDocumentEditorScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDocumentEditor {\n    height: 380\n    splitView: false\n    width: parent.width\n    html: \"<h2>\" + ELocale.texts.DemoReportTitle + \"</h2><p>\" + ELocale.texts.DemoReportLine + \"</p>\"\n}\n"
            },
            {
                "name": "EDocumentEditor",
                "title": "DemoDocumentEditorScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDocumentEditor {\n    height: 380\n    header: \"EUI\"\n    width: parent.width\n    footer: ELocale.texts.DemoTeam\n    html: \"<h2>\" + ELocale.texts.DemoReportTitle + \"</h2><p>\" + ELocale.texts.DemoReportLine + \"</p>\"\n        + \"<table border='1' cellspacing='0' cellpadding='5'><tr><td colspan='2'><b>2026</b></td></tr>\"\n        + \"<tr><td>Q1</td><td>128</td></tr>\"\n        + \"<tr><td>Q2</td><td>156</td></tr></table>\"\n}\n"
            },
            {
                "name": "EDocumentEditor",
                "title": "DemoDocumentEditorScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDocumentEditor {\n    height: 380\n    readOnly: true\n    splitView: false\n    previewOnly: true\n    width: parent.width\n    html: \"<h2>\" + ELocale.texts.DemoReportTitle + \"</h2><p>\" + ELocale.texts.DemoReportLine + \"</p>\"\n}\n"
            },
            {
                "name": "EDocumentEditor",
                "title": "DemoDocumentEditorScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EDocumentEditor {\n        id: sample\n\n        height: 375\n        splitView: false\n        width: parent.width\n        html: \"<h2>\" + ELocale.texts.DemoReportTitle + \"</h2><p>\" + ELocale.texts.DemoReportLine + \"</p>\"\n            + \"<h2 style='page-break-before:always'>\" + ELocale.texts.DemoPageTwo + \"</h2><p>\" + ELocale.texts.DemoReportLineTwo + \"</p>\"\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: sample.previewOnly ? ELocale.texts.DemoEdit : ELocale.texts.DemoViewPreview\n\n            onClicked: sample.previewOnly = !sample.previewOnly\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: ELocale.texts.DemoViewPreview + \" · \" + sample.pageCount\n    }\n}\n"
            },
            {
                "name": "EDocumentEditor",
                "title": "DemoDocumentEditorScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFilePicker {\n        nameFilters: [\"DOCX (*.docx)\"]\n        width: Math.min(454, parent.width)\n        dialogTitle: ELocale.texts.DemoOpenDoc\n\n        onPicked: function(value) { doc.openDocx(value) }\n    }\n    EDocumentEditor {\n        id: doc\n\n        height: 350\n        width: parent.width\n        html: \"<h2>\" + ELocale.texts.DemoReportTitle + \"</h2><p>\" + ELocale.texts.DemoReportLine + \"</p>\"\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: doc.errorString || (doc.fileUrl.toString() || ELocale.texts.DemoDocHint)\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EPropertyGrid",
        "cases": [
            {
                "name": "EPropertyGrid",
                "title": "DemoPropertyGridScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEPropertyGrid {\n    width: Math.min(485, parent.width)\n    object: ({active: true, size: 16, mode: \"Qt Quick\", accent: \"#397fdb\"})\n    fields: [{name: \"active\", label: ELocale.texts.DemoEnabled, group: ELocale.texts.DemoDisplay},\n        {name: \"size\", label: ELocale.texts.DemoZoomLevel, type: \"int\", min: 8, max: 64, group: ELocale.texts.DemoDisplay},\n        {name: \"mode\", label: ELocale.texts.DemoTools, options: [\"Qt Quick\", \"Qt Widgets\"], group: ELocale.texts.DemoDetails},\n        {name: \"accent\", label: ELocale.texts.DemoColor, type: \"color\", group: ELocale.texts.DemoDetails}]\n}\n"
            },
            {
                "name": "EPropertyGrid",
                "title": "DemoPropertyGridScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEPropertyGrid {\n    width: Math.min(485, parent.width)\n    collapsedGroups: [ELocale.texts.DemoDetails]\n    object: ({active: true, size: 16, mode: \"Qt Quick\", accent: \"#397fdb\"})\n    fields: [{name: \"active\", label: ELocale.texts.DemoEnabled, group: ELocale.texts.DemoDisplay},\n        {name: \"size\", label: ELocale.texts.DemoZoomLevel, type: \"int\", min: 8, max: 64, group: ELocale.texts.DemoDisplay},\n        {name: \"mode\", label: ELocale.texts.DemoTools, options: [\"Qt Quick\", \"Qt Widgets\"], group: ELocale.texts.DemoDetails},\n        {name: \"accent\", label: ELocale.texts.DemoColor, type: \"color\", group: ELocale.texts.DemoDetails}]\n}\n"
            },
            {
                "name": "EPropertyGrid",
                "title": "DemoPropertyGridScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEPropertyGrid {\n    labelWidth: 92\n    width: Math.min(485, parent.width)\n    object: ({active: true, size: 16, mode: \"Qt Quick\", accent: \"#397fdb\"})\n    fields: [{name: \"active\", label: ELocale.texts.DemoEnabled, group: ELocale.texts.DemoDisplay},\n        {name: \"size\", label: ELocale.texts.DemoZoomLevel, type: \"int\", min: 8, max: 64, group: ELocale.texts.DemoDisplay},\n        {name: \"mode\", label: ELocale.texts.DemoTools, options: [\"Qt Quick\", \"Qt Widgets\"], group: ELocale.texts.DemoDetails},\n        {name: \"accent\", label: ELocale.texts.DemoColor, type: \"color\", group: ELocale.texts.DemoDetails}]\n}\n"
            },
            {
                "name": "EPropertyGrid",
                "title": "DemoPropertyGridScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEPropertyGrid {\n    editable: false\n    width: Math.min(485, parent.width)\n    object: ({active: true, size: 16, mode: \"Qt Quick\", accent: \"#397fdb\"})\n    fields: [{name: \"active\", label: ELocale.texts.DemoEnabled, group: ELocale.texts.DemoDisplay},\n        {name: \"size\", label: ELocale.texts.DemoZoomLevel, type: \"int\", min: 8, max: 64, group: ELocale.texts.DemoDisplay},\n        {name: \"mode\", label: ELocale.texts.DemoTools, options: [\"Qt Quick\", \"Qt Widgets\"], group: ELocale.texts.DemoDetails},\n        {name: \"accent\", label: ELocale.texts.DemoColor, type: \"color\", group: ELocale.texts.DemoDetails}]\n}\n"
            },
            {
                "name": "EPropertyGrid",
                "title": "DemoPropertyGridScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EPropertyGrid {\n        id: sample\n\n        width: Math.min(460, parent.width)\n        object: ({active: true, size: 16, mode: \"Qt Quick\", accent: \"#397fdb\"})\n        fields: [{name: \"active\", label: ELocale.texts.DemoEnabled, group: ELocale.texts.DemoDisplay},\n            {name: \"size\", label: ELocale.texts.DemoZoomLevel, type: \"int\", min: 8, max: 64, group: ELocale.texts.DemoDisplay},\n            {name: \"mode\", label: ELocale.texts.DemoTools, options: [\"Qt Quick\", \"Qt Widgets\"], group: ELocale.texts.DemoDetails},\n            {name: \"accent\", label: ELocale.texts.DemoColor, type: \"color\", group: ELocale.texts.DemoDetails}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: \"+1\"\n\n            onClicked: sample.setValue(\"size\", sample.valueFor(\"size\") + 1)\n        }\n        EButton {\n            text: ELocale.texts.DemoResetScene\n\n            onClicked: sample.resetField(\"size\")\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: JSON.stringify(sample.object)\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EDockManager",
        "cases": [
            {
                "name": "EDockManager",
                "title": "DemoDockManagerScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDockManager {\n    height: 286\n    sideWidth: 128\n    bottomHeight: 105\n    width: parent.width\n    panels: [{id: \"tools\", area: \"left\", title: ELocale.texts.DemoTools, text: \"App.qml\"},\n        {id: \"output\", area: \"bottom\", title: ELocale.texts.DemoOutput, text: ELocale.texts.DemoLogOk}]\n\n    EText {\n        anchors.centerIn: parent\n        text: ELocale.texts.DemoDocSection\n    }\n}\n"
            },
            {
                "name": "EDockManager",
                "title": "DemoDockManagerScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDockManager {\n    height: 235\n    sideWidth: 128\n    bottomHeight: 105\n    width: parent.width\n    panels: [{id: \"tools\", area: \"left\", title: ELocale.texts.DemoTools, text: \"App.qml\"},\n        {id: \"output\", area: \"left\", title: ELocale.texts.DemoOutput, text: ELocale.texts.DemoLogOk}]\n\n    EText {\n        anchors.centerIn: parent\n        text: ELocale.texts.DemoDocSection\n    }\n}\n"
            },
            {
                "name": "EDockManager",
                "title": "DemoDockManagerScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDockManager {\n    height: 315\n    sideWidth: 128\n    bottomHeight: 105\n    width: parent.width\n    panels: [{id: \"tools\", area: \"floating\", x: 20, y: 24, width: 200, height: 118, title: ELocale.texts.DemoTools, text: \"App.qml\"},\n        {id: \"output\", area: \"bottom\", title: ELocale.texts.DemoOutput, text: ELocale.texts.DemoLogOk}]\n\n    EText {\n        anchors.centerIn: parent\n        text: ELocale.texts.DemoDocSection\n    }\n}\n"
            },
            {
                "name": "EDockManager",
                "title": "DemoDockManagerScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EDockManager {\n        id: sample\n\n        height: 310\n        sideWidth: 128\n        bottomHeight: 105\n        width: parent.width\n        panels: [{id: \"tools\", area: \"left\", title: ELocale.texts.DemoTools, text: \"App.qml\"},\n            {id: \"output\", area: \"bottom\", title: ELocale.texts.DemoOutput, text: ELocale.texts.DemoLogOk}]\n\n        EText {\n            anchors.centerIn: parent\n            text: ELocale.texts.DemoDocSection\n        }\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoMoveRight\n\n            onClicked: sample.dock(\"tools\", \"right\")\n        }\n        EButton {\n            text: ELocale.texts.DemoDetach\n\n            onClicked: sample.floatPanel(\"tools\", 36, 24)\n        }\n        EButton {\n            text: ELocale.texts.DemoResetScene\n\n            onClicked: sample.dock(\"tools\", \"left\")\n        }\n    }\n}\n"
            },
            {
                "name": "EDockManager",
                "title": "DemoDockManagerScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EDockManager {\n        id: sample\n\n        property string saved: \"\"\n\n        height: 298\n        sideWidth: 128\n        bottomHeight: 105\n        width: parent.width\n        panels: [{id: \"tools\", area: \"left\", title: ELocale.texts.DemoTools, text: \"App.qml\"},\n            {id: \"output\", area: \"bottom\", title: ELocale.texts.DemoOutput, text: ELocale.texts.DemoLogOk}]\n\n        EText {\n            anchors.centerIn: parent\n            text: ELocale.texts.DemoDocSection\n        }\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoSaveState\n\n            onClicked: sample.saved = sample.saveLayout()\n        }\n        EButton {\n            enabled: sample.saved.length > 0\n            text: ELocale.texts.DemoRestoreState\n\n            onClicked: sample.restoreLayout(sample.saved)\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EFileExplorer",
        "cases": [
            {
                "name": "EFileExplorer",
                "title": "DemoFileExplorerScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFolderPicker {\n        id: folder\n\n        width: Math.min(510, parent.width)\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: folder.value ? browser.path : ELocale.texts.DemoSelectRoot\n    }\n    EFileExplorer {\n        id: browser\n\n        height: 256\n        width: parent.width\n        rootFolder: folder.value || \"\"\n    }\n}\n"
            },
            {
                "name": "EFileExplorer",
                "title": "DemoFileExplorerScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFolderPicker {\n        id: folder\n\n        width: Math.min(510, parent.width)\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: folder.value ? browser.path : ELocale.texts.DemoSelectRoot\n    }\n    EFileExplorer {\n        id: browser\n\n        height: 256\n        showTree: false\n        width: parent.width\n        rootFolder: folder.value || \"\"\n    }\n}\n"
            },
            {
                "name": "EFileExplorer",
                "title": "DemoFileExplorerScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFolderPicker {\n        id: folder\n\n        width: Math.min(510, parent.width)\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: folder.value ? browser.path : ELocale.texts.DemoSelectRoot\n    }\n    EFileExplorer {\n        id: browser\n\n        height: 256\n        showPreview: false\n        width: parent.width\n        rootFolder: folder.value || \"\"\n    }\n}\n"
            },
            {
                "name": "EFileExplorer",
                "title": "DemoFileExplorerScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFolderPicker {\n        id: folder\n\n        width: Math.min(510, parent.width)\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: folder.value ? browser.path : ELocale.texts.DemoSelectRoot\n    }\n    EFileExplorer {\n        id: browser\n\n        height: 256\n        showTree: false\n        showPreview: false\n        width: parent.width\n        rootFolder: folder.value || \"\"\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: browser.selectedUrl.toString()\n    }\n}\n"
            },
            {
                "name": "EFileExplorer",
                "title": "DemoFileExplorerScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFolderPicker {\n        id: folder\n\n        width: Math.min(510, parent.width)\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: folder.value ? browser.path : ELocale.texts.DemoSelectRoot\n    }\n    EFileExplorer {\n        id: browser\n\n        height: 256\n        width: parent.width\n        rootFolder: folder.value || \"\"\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoPrevious\n            enabled: browser.currentFolder.toString().length > 0\n\n            onClicked: browser.up()\n        }\n        EButton {\n            text: ELocale.texts.DemoRefreshFeed\n            enabled: browser.currentFolder.toString().length > 0\n\n            onClicked: browser.refresh()\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ECodeEditor",
        "cases": [
            {
                "name": "ECodeEditor",
                "title": "DemoCodeEditorScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nECodeEditor {\n    height: 242\n    width: parent.width\n    text: \"import QtQuick 2.15\\n\\nRectangle {\\n    width: 140\\n    height: 80\\n    color: \\\"#407bea\\\"\\n}\"\n}\n"
            },
            {
                "name": "ECodeEditor",
                "title": "DemoCodeEditorScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nECodeEditor {\n    height: 242\n    width: parent.width\n    diagnostics: [{line: 4, message: ELocale.texts.DemoFixSize}]\n    text: \"import QtQuick 2.15\\n\\nRectangle {\\n    width: 140\\n    height: 80\\n    color: \\\"#407bea\\\"\\n}\"\n}\n"
            },
            {
                "name": "ECodeEditor",
                "title": "DemoCodeEditorScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nECodeEditor {\n    height: 242\n    readOnly: true\n    showToolbar: false\n    width: parent.width\n    text: \"import QtQuick 2.15\\n\\nRectangle {\\n    width: 140\\n    height: 80\\n    color: \\\"#407bea\\\"\\n}\"\n}\n"
            },
            {
                "name": "ECodeEditor",
                "title": "DemoCodeEditorScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nECodeEditor {\n    height: 242\n    highlight: false\n    width: parent.width\n    text: \"import QtQuick 2.15\\n\\nRectangle {\\n    width: 140\\n    height: 80\\n    color: \\\"#407bea\\\"\\n}\"\n}\n"
            },
            {
                "name": "ECodeEditor",
                "title": "DemoCodeEditorScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ECodeEditor {\n        id: sample\n\n        height: 252\n        query: \"140\"\n        replacement: \"280\"\n        width: parent.width\n        text: \"import QtQuick 2.15\\n\\nRectangle {\\n    width: 140\\n    height: 80\\n    color: \\\"#407bea\\\"\\n}\"\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoFindNext\n\n            onClicked: sample.findNext()\n        }\n        EButton {\n            text: ELocale.texts.DemoReplaceAll\n\n            onClicked: sample.replaceAll()\n        }\n        EButton {\n            text: \"4:5\"\n\n            onClicked: sample.goTo(4, 5)\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: ELocale.texts.DemoRow + \" \" + sample.line + \" · \" + ELocale.texts.DemoColumn + \" \" + sample.column\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EDiffViewer",
        "cases": [
            {
                "name": "EDiffViewer",
                "title": "DemoDiffViewerScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDiffViewer {\n    height: 215\n    width: parent.width\n    before: \"import EUI 1.0\\nEText {\\n    text: \\\"A\\\"\\n}\\n\"\n    after: \"import EUI 1.0\\n\\nEText {\\n    text: \\\"B\\\"\\n    enabled: false\\n}\\n\"\n}\n"
            },
            {
                "name": "EDiffViewer",
                "title": "DemoDiffViewerScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDiffViewer {\n    height: 215\n    width: parent.width\n    before: \"Qt Quick\\nQt Widgets\"\n    after: \"Qt Quick\\nPySide6\\nQt Widgets\"\n}\n"
            },
            {
                "name": "EDiffViewer",
                "title": "DemoDiffViewerScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDiffViewer {\n    height: 215\n    after: \"v1\\nv3\"\n    showToolbar: false\n    width: parent.width\n    before: \"v1\\nv2\\nv3\"\n}\n"
            },
            {
                "name": "EDiffViewer",
                "title": "DemoDiffViewerScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEDiffViewer {\n    height: 215\n    width: parent.width\n    ignoreWhitespace: true\n    after: \"EUI\\nQt Quick\\nQt 6\"\n    before: \"EUI  \\nQt Quick\\nQt 5\"\n}\n"
            },
            {
                "name": "EDiffViewer",
                "title": "DemoDiffViewerScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EDiffViewer {\n        id: sample\n\n        height: 255\n        width: parent.width\n        before: \"import EUI 1.0\\nEText {\\n    text: \\\"A\\\"\\n}\\n\"\n        after: \"import EUI 1.0\\n\\nEText {\\n    text: \\\"B\\\"\\n    enabled: false\\n}\\n\"\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoPrevious\n\n            onClicked: sample.previousChange()\n        }\n        EButton {\n            text: ELocale.texts.DemoCycle\n\n            onClicked: sample.nextChange()\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: String(sample.changeCount)\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EFontPicker",
        "cases": [
            {
                "name": "EFontPicker",
                "title": "DemoFontPickerScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEFontPicker {\n    width: Math.min(535, parent.width)\n    sample: ELocale.texts.DemoFonts + \" · EUI\"\n}\n"
            },
            {
                "name": "EFontPicker",
                "title": "DemoFontPickerScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEFontPicker {\n    maximumSize: 24\n    minimumSize: 10\n    width: Math.min(535, parent.width)\n}\n"
            },
            {
                "name": "EFontPicker",
                "title": "DemoFontPickerScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEFontPicker {\n    width: Math.min(535, parent.width)\n    value: Qt.font({family: Qt.application.font.family, pointSize: 16, bold: true, italic: true})\n}\n"
            },
            {
                "name": "EFontPicker",
                "title": "DemoFontPickerScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEFontPicker {\n    width: Math.min(535, parent.width)\n    families: [Qt.application.font.family, \"Arial\", \"Courier New\"]\n    value: Qt.font({family: Qt.application.font.family, pointSize: 13})\n}\n"
            },
            {
                "name": "EFontPicker",
                "title": "DemoFontPickerScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFontPicker {\n        id: picker\n\n        width: Math.min(515, parent.width)\n    }\n    EText {\n        font: picker.value\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: ELocale.texts.DemoReportLine\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EStatusBar",
        "cases": [
            {
                "name": "EStatusBar",
                "title": "DemoStatusBarScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEStatusBar {\n    width: parent.width\n    text: ELocale.texts.DemoLogOk\n}\n"
            },
            {
                "name": "EStatusBar",
                "title": "DemoStatusBarScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEStatusBar {\n    width: parent.width\n    text: ELocale.texts.DemoLogOk\n\n    EText { text: \"Ln 8 · Col 4\" }\n}\n"
            },
            {
                "name": "EStatusBar",
                "title": "DemoStatusBarScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEStatusBar {\n    width: parent.width\n    text: ELocale.texts.DemoLogOk\n\n    EKbd { sequence: \"Ctrl+S\" }\n}\n"
            },
            {
                "name": "EStatusBar",
                "title": "DemoStatusBarScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EStatusBar {\n        id: sample\n\n        timeout: 1600\n        width: parent.width\n        text: ELocale.texts.DemoLogOk\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoPublish\n\n            onClicked: sample.showMessage(ELocale.texts.DemoNewMessage)\n        }\n    }\n}\n"
            },
            {
                "name": "EStatusBar",
                "title": "DemoStatusBarScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EStatusBar {\n        id: sample\n\n        width: parent.width\n        text: ELocale.texts.DemoLogOk\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoPublish\n\n            onClicked: sample.showMessage(ELocale.texts.DemoNewMessage, 0)\n        }\n        EButton {\n            text: ELocale.texts.DemoClearAll\n\n            onClicked: sample.clearMessage()\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ESettingCard",
        "cases": [
            {
                "name": "ESettingCard",
                "title": "DemoSettingCardScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nESettingCard {\n    value: true\n    title: ELocale.texts.DemoAutosave\n    width: Math.min(560, parent.width)\n    description: ELocale.texts.DemoAutosaveHelp\n}\n"
            },
            {
                "name": "ESettingCard",
                "title": "DemoSettingCardScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nESettingCard {\n    value: \"standard\"\n    editorType: \"select\"\n    width: Math.min(560, parent.width)\n    title: ELocale.texts.DemoAppearance\n    options: [{label: ELocale.texts.DemoStandard, value: \"standard\"}, {label: ELocale.texts.DemoCompact, value: \"compact\"}]\n}\n"
            },
            {
                "name": "ESettingCard",
                "title": "DemoSettingCardScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nESettingCard {\n    value: \"Ctrl+P\"\n    editorType: \"shortcut\"\n    width: Math.min(560, parent.width)\n    title: ELocale.texts.DemoCommandKey\n}\n"
            },
            {
                "name": "ESettingCard",
                "title": "DemoSettingCardScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nESettingCard {\n    enabled: false\n    title: ELocale.texts.DemoAutosave\n    width: Math.min(560, parent.width)\n    description: ELocale.texts.DemoAutosaveHelp\n}\n"
            },
            {
                "name": "ESettingCard",
                "title": "DemoSettingCardScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ESettingCard {\n        id: autoSave\n\n        value: true\n        title: ELocale.texts.DemoAutosave\n        width: Math.min(566, parent.width)\n        description: ELocale.texts.DemoAutosaveHelp\n    }\n    ESettingCard {\n        enabled: autoSave.value\n        title: ELocale.texts.DemoNotify\n        width: Math.min(566, parent.width)\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EPdfViewer",
        "cases": [
            {
                "name": "EPdfViewer",
                "title": "DemoPdfViewerScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFilePicker {\n        id: file\n\n        nameFilters: [\"PDF (*.pdf)\"]\n        width: Math.min(492, parent.width)\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: file.value ? pdf.errorString : ELocale.texts.DemoPdfHint\n    }\n    EPdfViewer {\n        id: pdf\n\n        height: 365\n        width: parent.width\n        source: file.value || \"\"\n    }\n}\n"
            },
            {
                "name": "EPdfViewer",
                "title": "DemoPdfViewerScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFilePicker {\n        id: file\n\n        nameFilters: [\"PDF (*.pdf)\"]\n        width: Math.min(492, parent.width)\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: file.value ? pdf.errorString : ELocale.texts.DemoPdfHint\n    }\n    EPdfViewer {\n        id: pdf\n\n        zoom: 1.25\n        height: 365\n        width: parent.width\n        source: file.value || \"\"\n    }\n}\n"
            },
            {
                "name": "EPdfViewer",
                "title": "DemoPdfViewerScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFilePicker {\n        id: file\n\n        nameFilters: [\"PDF (*.pdf)\"]\n        width: Math.min(492, parent.width)\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: file.value ? pdf.errorString : ELocale.texts.DemoPdfHint\n    }\n    EPdfViewer {\n        id: pdf\n\n        height: 365\n        showToolbar: false\n        width: parent.width\n        source: file.value || \"\"\n    }\n}\n"
            },
            {
                "name": "EPdfViewer",
                "title": "DemoPdfViewerScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFilePicker {\n        id: file\n\n        nameFilters: [\"PDF (*.pdf)\"]\n        width: Math.min(492, parent.width)\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: file.value ? pdf.errorString : ELocale.texts.DemoPdfHint\n    }\n    EPdfViewer {\n        id: pdf\n\n        height: 365\n        width: parent.width\n        source: file.value || \"\"\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: pdf.ready\n            text: ELocale.texts.DemoGoFirst\n\n            onClicked: pdf.goToPage(1)\n        }\n        EButton {\n            text: ELocale.texts.DemoGoSecond\n            enabled: pdf.ready && pdf.pageCount > 1\n\n            onClicked: pdf.goToPage(2)\n        }\n    }\n}\n"
            },
            {
                "name": "EPdfViewer",
                "title": "DemoPdfViewerScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EFilePicker {\n        id: file\n\n        nameFilters: [\"PDF (*.pdf)\"]\n        width: Math.min(492, parent.width)\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: file.value ? pdf.errorString : ELocale.texts.DemoPdfHint\n    }\n    EPdfViewer {\n        id: pdf\n\n        height: 365\n        width: parent.width\n        source: file.value || \"\"\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EInput {\n            id: query\n\n            width: Math.min(195, parent.width)\n            placeholderText: ELocale.texts.DemoSearchDoc\n        }\n        EButton {\n            text: ELocale.texts.DemoFindNext\n            enabled: pdf.ready && query.text.length > 0\n\n            onClicked: pdf.find(query.text)\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: pdf.matchedPages.join(\", \")\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EPrintPreview",
        "cases": [
            {
                "name": "EPrintPreview",
                "title": "DemoPrintPreviewScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEPrintPreview {\n    height: 356\n    width: parent.width\n    html: \"<h2>\" + ELocale.texts.DemoReportTitle + \"</h2><p>\" + ELocale.texts.DemoReportLine + \"</p>\"\n}\n"
            },
            {
                "name": "EPrintPreview",
                "title": "DemoPrintPreviewScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEPrintPreview {\n    height: 356\n    footer: \"EUI\"\n    width: parent.width\n    header: ELocale.texts.DemoTeam\n    html: \"<h2>\" + ELocale.texts.DemoReportTitle + \"</h2><p>\" + ELocale.texts.DemoReportLine + \"</p>\"\n        + \"<table border='1' cellspacing='0' cellpadding='5'><tr><td colspan='2'><b>2026</b></td></tr>\"\n        + \"<tr><td>Q1</td><td>128</td></tr>\"\n        + \"<tr><td>Q2</td><td>156</td></tr></table>\"\n}\n"
            },
            {
                "name": "EPrintPreview",
                "title": "DemoPrintPreviewScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEPrintPreview {\n    zoom: 0.32\n    height: 356\n    showToolbar: false\n    width: parent.width\n    html: \"<h2>\" + ELocale.texts.DemoReportTitle + \"</h2><p>\" + ELocale.texts.DemoReportLine + \"</p>\"\n}\n"
            },
            {
                "name": "EPrintPreview",
                "title": "DemoPrintPreviewScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EPrintPreview {\n        id: sample\n\n        height: 365\n        width: parent.width\n        html: \"<h2>\" + ELocale.texts.DemoReportTitle + \"</h2><p>\" + ELocale.texts.DemoReportLine + \"</p>\"\n            + \"<h2 style='page-break-before:always'>\" + ELocale.texts.DemoPageTwo + \"</h2><p>\" + ELocale.texts.DemoReportLineTwo + \"</p>\"\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoGoFirst\n\n            onClicked: sample.goToPage(1)\n        }\n        EButton {\n            enabled: sample.pageCount >= 2\n            text: ELocale.texts.DemoGoSecond\n\n            onClicked: sample.goToPage(2)\n        }\n    }\n}\n"
            },
            {
                "name": "EPrintPreview",
                "title": "DemoPrintPreviewScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EPrintPreview {\n        id: sample\n\n        height: 336\n        width: parent.width\n        html: \"<h2>\" + ELocale.texts.DemoReportTitle + \"</h2><p>\" + ELocale.texts.DemoReportLine + \"</p>\"\n            + \"<h2 style='page-break-before:always'>\" + ELocale.texts.DemoPageTwo + \"</h2><p>\" + ELocale.texts.DemoReportLineTwo + \"</p>\"\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: \"40%\"\n\n            onClicked: sample.setZoom(0.4)\n        }\n        EButton {\n            text: \"80%\"\n\n            onClicked: sample.setZoom(0.8)\n        }\n        EButton {\n            text: ELocale.texts.DemoRefreshFeed\n\n            onClicked: sample.refresh()\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ERibbon",
        "cases": [
            {
                "name": "ERibbon",
                "title": "DemoRibbonScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ERibbon {\n        width: parent.width\n        pages: [{label: ELocale.texts.DemoHome, groups: [{label: ELocale.texts.DemoEdit, actions: [\n            {id: \"draft\", label: ELocale.texts.DemoDraft}, {id: \"review\", label: ELocale.texts.DemoReview}]}]},\n            {label: ELocale.texts.DemoTools, groups: [{label: ELocale.texts.DemoWorkspace, actions: [\n                {id: \"save\", label: ELocale.texts.DemoArchive}, {id: \"send\", label: ELocale.texts.DemoPublish}]}]}]\n\n        onTriggered: function(command, action) { status.text = action.label }\n    }\n    EText {\n        id: status\n\n        text: \"—\"\n    }\n}\n"
            },
            {
                "name": "ERibbon",
                "title": "DemoRibbonScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ERibbon {\n        width: parent.width\n        quickActions: [{id: \"open\", label: ELocale.texts.DemoOpenFile}]\n        pages: [{label: ELocale.texts.DemoHome, groups: [{label: ELocale.texts.DemoEdit, actions: [\n            {id: \"draft\", label: ELocale.texts.DemoDraft}, {id: \"review\", label: ELocale.texts.DemoReview}]}]},\n            {label: ELocale.texts.DemoTools, groups: [{label: ELocale.texts.DemoWorkspace, actions: [\n                {id: \"save\", label: ELocale.texts.DemoArchive}, {id: \"send\", label: ELocale.texts.DemoPublish}]}]}]\n\n        onTriggered: function(command, action) { status.text = action.label }\n    }\n    EText {\n        id: status\n\n        text: \"—\"\n    }\n}\n"
            },
            {
                "name": "ERibbon",
                "title": "DemoRibbonScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ERibbon {\n        collapsed: true\n        width: parent.width\n        pages: [{label: ELocale.texts.DemoHome, groups: [{label: ELocale.texts.DemoEdit, actions: [\n            {id: \"draft\", label: ELocale.texts.DemoDraft}, {id: \"review\", label: ELocale.texts.DemoReview}]}]},\n            {label: ELocale.texts.DemoTools, groups: [{label: ELocale.texts.DemoWorkspace, actions: [\n                {id: \"save\", label: ELocale.texts.DemoArchive}, {id: \"send\", label: ELocale.texts.DemoPublish}]}]}]\n\n        onTriggered: function(command, action) { status.text = action.label }\n    }\n    EText {\n        id: status\n\n        text: \"—\"\n    }\n}\n"
            },
            {
                "name": "ERibbon",
                "title": "DemoRibbonScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ERibbon {\n        currentIndex: 1\n        width: parent.width\n        pages: [{label: ELocale.texts.DemoHome, groups: [{label: ELocale.texts.DemoEdit, actions: [\n            {id: \"draft\", label: ELocale.texts.DemoDraft}, {id: \"review\", label: ELocale.texts.DemoReview}]}]},\n            {label: ELocale.texts.DemoTools, groups: [{label: ELocale.texts.DemoWorkspace, actions: [\n                {id: \"save\", label: ELocale.texts.DemoArchive}, {id: \"send\", label: ELocale.texts.DemoPublish}]}]}]\n\n        onTriggered: function(command, action) { status.text = action.label }\n    }\n    EText {\n        id: status\n\n        text: \"—\"\n    }\n}\n"
            },
            {
                "name": "ERibbon",
                "title": "DemoRibbonScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ERibbon {\n        context: \"image\"\n        width: parent.width\n        pages: [{label: ELocale.texts.DemoHome, groups: [{label: ELocale.texts.DemoEdit, actions: [\n            {id: \"draft\", label: ELocale.texts.DemoDraft}, {id: \"review\", label: ELocale.texts.DemoReview}]}]},\n            {context: \"image\", label: ELocale.texts.DemoImage, groups: [{label: ELocale.texts.DemoWorkspace, actions: [\n                {id: \"save\", label: ELocale.texts.DemoArchive}, {id: \"send\", label: ELocale.texts.DemoPublish}]}]}]\n\n        onTriggered: function(command, action) { status.text = action.label }\n    }\n    EText {\n        id: status\n\n        text: \"—\"\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ESystemTrayIcon",
        "cases": [
            {
                "name": "ESystemTrayIcon",
                "title": "DemoSystemTrayIconScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ESystemTrayIcon {\n        id: tray\n\n        toolTip: ELocale.texts.DemoWorkspace\n        iconSource: \"qrc:/example/eui-mark.svg\"\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: tray.available ? ELocale.texts.DemoTrayReady : ELocale.texts.DemoTrayOff\n    }\n}\n"
            },
            {
                "name": "ESystemTrayIcon",
                "title": "DemoSystemTrayIconScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ESystemTrayIcon {\n        id: tray\n\n        toolTip: ELocale.texts.DemoWorkspace\n        iconSource: \"qrc:/example/eui-mark.svg\"\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: tray.available ? ELocale.texts.DemoTrayReady : ELocale.texts.DemoTrayOff\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: tray.available\n            text: tray.active ? ELocale.texts.DemoTrayHide : ELocale.texts.DemoTrayShow\n\n            onClicked: tray.active = !tray.active\n        }\n    }\n}\n"
            },
            {
                "name": "ESystemTrayIcon",
                "title": "DemoSystemTrayIconScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ESystemTrayIcon {\n        id: tray\n\n        toolTip: ELocale.texts.DemoWorkspace\n        iconSource: \"qrc:/example/eui-mark.svg\"\n        actions: [{id: \"home\", label: ELocale.texts.DemoHome}, {id: \"archive\", label: ELocale.texts.DemoArchive}]\n\n        onTriggered: function(id) { status.text = String(id) }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: tray.available ? ELocale.texts.DemoTrayReady : ELocale.texts.DemoTrayOff\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: tray.available\n            text: tray.active ? ELocale.texts.DemoTrayHide : ELocale.texts.DemoTrayShow\n\n            onClicked: tray.active = !tray.active\n        }\n        EButton {\n            text: ELocale.texts.DemoHome\n\n            onClicked: tray.invoke(0)\n        }\n    }\n    EText {\n        id: status\n\n        text: \"—\"\n    }\n}\n"
            },
            {
                "name": "ESystemTrayIcon",
                "title": "DemoSystemTrayIconScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ESystemTrayIcon {\n        id: tray\n\n        toolTip: ELocale.texts.DemoWorkspace\n        iconSource: \"qrc:/example/eui-mark.svg\"\n        actions: [{id: \"home\", label: ELocale.texts.DemoHome}, {disabled: true, id: \"archive\", label: ELocale.texts.DemoArchive}]\n\n        onTriggered: function(id) { status.text = String(id) }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: tray.available ? ELocale.texts.DemoTrayReady : ELocale.texts.DemoTrayOff\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: tray.available\n            text: tray.active ? ELocale.texts.DemoTrayHide : ELocale.texts.DemoTrayShow\n\n            onClicked: tray.active = !tray.active\n        }\n        EButton {\n            text: ELocale.texts.DemoHome\n\n            onClicked: tray.invoke(0)\n        }\n    }\n    EText {\n        id: status\n\n        text: \"—\"\n    }\n}\n"
            },
            {
                "name": "ESystemTrayIcon",
                "title": "DemoSystemTrayIconScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ESystemTrayIcon {\n        id: tray\n\n        toolTip: ELocale.texts.DemoWorkspace\n        iconSource: \"qrc:/example/eui-mark.svg\"\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: tray.available ? ELocale.texts.DemoTrayReady : ELocale.texts.DemoTrayOff\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: tray.available\n            text: tray.active ? ELocale.texts.DemoTrayHide : ELocale.texts.DemoTrayShow\n\n            onClicked: tray.active = !tray.active\n        }\n        EButton {\n            text: ELocale.texts.DemoNotify\n            enabled: tray.shown && tray.supportsMessages\n\n            onClicked: tray.showMessage(ELocale.texts.DemoWorkspace, ELocale.texts.DemoNewMessage, 3000)\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EUndoView",
        "cases": [
            {
                "name": "EUndoView",
                "title": "DemoUndoViewScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEUndoView {\n    height: 166\n    width: Math.min(346, parent.width)\n\n    Component.onCompleted: {\n        reset(\"v1\")\n        push(ELocale.texts.DemoDesign, \"v2\")\n        push(ELocale.texts.DemoBuild, \"v3\")\n        push(ELocale.texts.DemoReview, \"v4\")\n    }\n}\n"
            },
            {
                "name": "EUndoView",
                "title": "DemoUndoViewScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEUndoView {\n    limit: 2\n    height: 166\n    width: Math.min(346, parent.width)\n\n    Component.onCompleted: {\n        reset(\"v1\")\n        push(ELocale.texts.DemoDesign, \"v2\")\n        push(ELocale.texts.DemoBuild, \"v3\")\n        push(ELocale.texts.DemoReview, \"v4\")\n    }\n}\n"
            },
            {
                "name": "EUndoView",
                "title": "DemoUndoViewScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEUndoView {\n    height: 166\n    width: Math.min(346, parent.width)\n    initialText: ELocale.texts.DemoDraft\n\n    Component.onCompleted: {\n        reset(\"v1\")\n        push(ELocale.texts.DemoDesign, \"v2\")\n        push(ELocale.texts.DemoBuild, \"v3\")\n        push(ELocale.texts.DemoReview, \"v4\")\n    }\n}\n"
            },
            {
                "name": "EUndoView",
                "title": "DemoUndoViewScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EUndoView {\n        id: sample\n\n        height: 166\n        width: Math.min(368, parent.width)\n\n        Component.onCompleted: {\n            reset(\"v1\")\n            push(ELocale.texts.DemoDesign, \"v2\")\n            push(ELocale.texts.DemoBuild, \"v3\")\n            push(ELocale.texts.DemoReview, \"v4\")\n        }\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: sample.canUndo\n            text: ELocale.texts.DemoUndoLast\n\n            onClicked: sample.undo()\n        }\n        EButton {\n            enabled: sample.canRedo\n            text: ELocale.texts.DemoRedoLast\n\n            onClicked: sample.redo()\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: String(sample.currentValue)\n    }\n}\n"
            },
            {
                "name": "EUndoView",
                "title": "DemoUndoViewScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EUndoView {\n        id: sample\n\n        height: 170\n        width: Math.min(368, parent.width)\n\n        Component.onCompleted: {\n            reset(\"v1\")\n            push(ELocale.texts.DemoDesign, \"v2\")\n            push(ELocale.texts.DemoBuild, \"v3\")\n            push(ELocale.texts.DemoReview, \"v4\")\n        }\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: sample.canUndo\n            text: ELocale.texts.DemoUndoLast\n\n            onClicked: sample.undo()\n        }\n        EButton {\n            text: ELocale.texts.DemoPublish\n\n            onClicked: sample.push(ELocale.texts.DemoPublish, \"v5\")\n        }\n        EButton {\n            text: ELocale.texts.DemoResetScene\n\n            onClicked: sample.reset(\"v1\")\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: String(sample.currentValue)\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EMdiArea",
        "cases": [
            {
                "name": "EMdiArea",
                "title": "DemoMdiAreaScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMdiArea {\n    activeId: 2\n    height: 270\n    width: parent.width\n    documents: [{id: 1, title: \"App.qml\", text: \"import EUI 1.0\"},\n        {id: 2, title: \"Notes.md\", text: ELocale.texts.DemoReportLine}]\n}\n"
            },
            {
                "name": "EMdiArea",
                "title": "DemoMdiAreaScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMdiArea {\n    activeId: 2\n    height: 270\n    closable: false\n    width: parent.width\n    documents: [{id: 1, title: \"App.qml\", text: \"import EUI 1.0\"},\n        {id: 2, title: \"Notes.md\", text: ELocale.texts.DemoReportLine}]\n}\n"
            },
            {
                "name": "EMdiArea",
                "title": "DemoMdiAreaScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EMdiArea {\n        id: sample\n\n        activeId: 2\n        height: 288\n        width: parent.width\n        documents: [{id: 1, title: \"App.qml\", text: \"import EUI 1.0\"},\n            {id: 2, title: \"Notes.md\", text: ELocale.texts.DemoReportLine}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoCascade\n\n            onClicked: sample.arrange(\"cascade\")\n        }\n        EButton {\n            text: ELocale.texts.DemoTile\n\n            onClicked: sample.arrange(\"tile\")\n        }\n    }\n}\n"
            },
            {
                "name": "EMdiArea",
                "title": "DemoMdiAreaScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EMdiArea {\n        id: sample\n\n        activeId: 2\n        height: 275\n        width: parent.width\n        documents: [{id: 1, title: \"App.qml\", text: \"import EUI 1.0\"},\n            {id: 2, title: \"Notes.md\", text: ELocale.texts.DemoReportLine}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoHorizontal\n\n            onClicked: sample.arrange(\"horizontal\")\n        }\n        EButton {\n            text: ELocale.texts.DemoVertical\n\n            onClicked: sample.arrange(\"vertical\")\n        }\n    }\n}\n"
            },
            {
                "name": "EMdiArea",
                "title": "DemoMdiAreaScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EMdiArea {\n        id: sample\n\n        activeId: 2\n        height: 280\n        width: parent.width\n        documents: [{id: 1, title: \"App.qml\", text: \"import EUI 1.0\"},\n            {id: 2, title: \"Notes.md\", text: ELocale.texts.DemoReportLine}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            enabled: sample.indexOf(3) < 0\n            text: ELocale.texts.DemoAddEntry\n\n            onClicked: sample.add({id: 3, title: \"Review.txt\", text: ELocale.texts.DemoReview})\n        }\n        EButton {\n            enabled: sample.count > 0\n            text: ELocale.texts.DemoClose\n\n            onClicked: sample.close(sample.activeId)\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ECascaderPanel",
        "cases": [
            {
                "name": "ECascaderPanel",
                "title": "DemoCascaderPanelScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nECascaderPanel {\n    height: 200\n    width: Math.min(495, parent.width)\n    options: [{value: \"qt\", label: \"Qt\", children: [\n        {value: \"quick\", label: \"Qt Quick\"}, {value: \"widgets\", label: \"Qt Widgets\"}]},\n        {value: \"lang\", label: ELocale.texts.DemoDevelopment, children: [\n            {value: \"cpp\", label: \"C++\"}, {value: \"py\", label: \"Python\"}]}]\n}\n"
            },
            {
                "name": "ECascaderPanel",
                "title": "DemoCascaderPanelScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nECascaderPanel {\n    height: 200\n    value: [\"qt\", \"quick\"]\n    width: Math.min(495, parent.width)\n    options: [{value: \"qt\", label: \"Qt\", children: [\n        {value: \"quick\", label: \"Qt Quick\"}, {value: \"widgets\", label: \"Qt Widgets\"}]},\n        {value: \"lang\", label: ELocale.texts.DemoDevelopment, children: [\n            {value: \"cpp\", label: \"C++\"}, {value: \"py\", label: \"Python\"}]}]\n}\n"
            },
            {
                "name": "ECascaderPanel",
                "title": "DemoCascaderPanelScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nECascaderPanel {\n    height: 200\n    multiple: true\n    value: [[\"qt\", \"widgets\"]]\n    width: Math.min(495, parent.width)\n    options: [{value: \"qt\", label: \"Qt\", children: [\n        {value: \"quick\", label: \"Qt Quick\"}, {value: \"widgets\", label: \"Qt Widgets\"}]},\n        {value: \"lang\", label: ELocale.texts.DemoDevelopment, children: [\n            {value: \"cpp\", label: \"C++\"}, {value: \"py\", label: \"Python\"}]}]\n}\n"
            },
            {
                "name": "ECascaderPanel",
                "title": "DemoCascaderPanelScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nECascaderPanel {\n    height: 200\n    value: [\"qt\"]\n    checkStrictly: true\n    width: Math.min(495, parent.width)\n    options: [{value: \"qt\", label: \"Qt\", children: [\n        {value: \"quick\", label: \"Qt Quick\"}, {value: \"widgets\", label: \"Qt Widgets\"}]},\n        {value: \"lang\", label: ELocale.texts.DemoDevelopment, children: [\n            {value: \"cpp\", label: \"C++\"}, {value: \"py\", label: \"Python\"}]}]\n}\n"
            },
            {
                "name": "ECascaderPanel",
                "title": "DemoCascaderPanelScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ECascaderPanel {\n        id: sample\n\n        height: 194\n        width: Math.min(495, parent.width)\n        options: [{value: \"qt\", label: \"Qt\", children: [\n            {value: \"quick\", label: \"Qt Quick\"}, {value: \"widgets\", label: \"Qt Widgets\"}]},\n            {value: \"lang\", label: ELocale.texts.DemoDevelopment, children: [\n                {value: \"cpp\", label: \"C++\"}, {value: \"py\", label: \"Python\"}]}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: \"Qt Quick\"\n\n            onClicked: sample.commitPath([\"qt\", \"quick\"])\n        }\n        EButton {\n            text: ELocale.texts.DemoClearAll\n\n            onClicked: sample.clearSelection()\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: sample.selectedLabel || \"—\"\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ESchemaForm",
        "cases": [
            {
                "name": "ESchemaForm",
                "title": "DemoSchemaFormScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nESchemaForm {\n    width: Math.min(470, parent.width)\n    model: ({active: true, qty: 24, sku: \"QT-001\"})\n    schema: [{prop: \"sku\", label: \"SKU\"}, {prop: \"qty\", type: \"number\", label: ELocale.texts.DemoStock}]\n}\n"
            },
            {
                "name": "ESchemaForm",
                "title": "DemoSchemaFormScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nESchemaForm {\n    width: Math.min(470, parent.width)\n    model: ({active: true, qty: 24, sku: \"QT-001\"})\n    schema: [{prop: \"active\", type: \"switch\", label: ELocale.texts.DemoEnabled},\n        {prop: \"sku\", label: \"SKU\", visible: function(record) { return record.active }}]\n}\n"
            },
            {
                "name": "ESchemaForm",
                "title": "DemoSchemaFormScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nESchemaForm {\n    width: Math.min(470, parent.width)\n    model: ({active: true, qty: 24, sku: \"QT-001\"})\n    linkFields: function(key, value) { return key === \"active\" ? {qty: value ? 24 : 0} : {} }\n    schema: [{prop: \"active\", type: \"switch\", label: ELocale.texts.DemoEnabled},\n        {prop: \"qty\", type: \"number\", label: ELocale.texts.DemoStock}]\n}\n"
            },
            {
                "name": "ESchemaForm",
                "title": "DemoSchemaFormScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nESchemaForm {\n    model: ({view: \"quick\"})\n    width: Math.min(455, parent.width)\n    schema: [{prop: \"view\", type: \"select\", label: ELocale.texts.DemoDisplay,\n        options: [{label: \"Qt Quick\", value: \"quick\"}, {label: \"Qt Widgets\", value: \"widgets\"}]}]\n}\n"
            },
            {
                "name": "ESchemaForm",
                "title": "DemoSchemaFormScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ESchemaForm {\n        id: sample\n\n        model: ({sku: \"\"})\n        width: Math.min(455, parent.width)\n        schema: [{prop: \"sku\", label: \"SKU\", required: true}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoRunCheck\n\n            onClicked: sample.validate()\n        }\n        EButton {\n            text: ELocale.texts.DemoResetScene\n\n            onClicked: sample.edit(\"sku\", \"\")\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EMarkdown",
        "cases": [
            {
                "name": "EMarkdown",
                "title": "DemoMarkdownScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMarkdown {\n    height: 178\n    width: parent.width\n    text: \"## \" + ELocale.texts.DemoReportTitle + \"\\n\\n\" + ELocale.texts.DemoReportLine\n}\n"
            },
            {
                "name": "EMarkdown",
                "title": "DemoMarkdownScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMarkdown {\n    height: 178\n    width: parent.width\n    text: \"**QML**\\n\\n```qml\\nEButton {\\n    text: \\\"EUI\\\"\\n}\\n```\"\n}\n"
            },
            {
                "name": "EMarkdown",
                "title": "DemoMarkdownScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMarkdown {\n    height: 178\n    showCopy: false\n    width: parent.width\n    text: \"**QML**\\n\\n```qml\\nEButton {\\n    text: \\\"EUI\\\"\\n}\\n```\"\n}\n"
            },
            {
                "name": "EMarkdown",
                "title": "DemoMarkdownScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EMarkdown {\n        height: 95\n        width: parent.width\n        text: \"[EUI](https://github.com/lihechuan/EUI)\"\n\n        onLinkActivated: function(link) { result.text = link }\n    }\n    EText {\n        id: result\n\n        text: \"—\"\n        width: parent.width\n        wrapMode: Text.Wrap\n    }\n}\n"
            },
            {
                "name": "EMarkdown",
                "title": "DemoMarkdownScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EMarkdown {\n        id: sample\n\n        height: 164\n        follow: true\n        width: parent.width\n        text: \"## \" + ELocale.texts.DemoReportTitle + \"\\n\\n\" + ELocale.texts.DemoReportLine\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoAddEntry\n\n            onClicked: sample.append(\"\\n\\n- \" + ELocale.texts.DemoReportLineTwo)\n        }\n        EButton {\n            text: ELocale.texts.DemoClearAll\n\n            onClicked: sample.text = \"\"\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ERelativeTime",
        "cases": [
            {
                "name": "ERelativeTime",
                "title": "DemoRelativeTimeScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nERelativeTime {\n    timestamp: Date.now()\n}\n"
            },
            {
                "name": "ERelativeTime",
                "title": "DemoRelativeTimeScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nERelativeTime {\n    timestamp: Date.now() - 180000\n}\n"
            },
            {
                "name": "ERelativeTime",
                "title": "DemoRelativeTimeScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nERelativeTime {\n    timestamp: Date.now() + 7200000\n}\n"
            },
            {
                "name": "ERelativeTime",
                "title": "DemoRelativeTimeScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nERelativeTime {\n    timestamp: 1000000\n    referenceTime: 4600000\n}\n"
            },
            {
                "name": "ERelativeTime",
                "title": "DemoRelativeTimeScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nERelativeTime {\n    absoluteDays: 1\n    format: \"yyyy-MM-dd\"\n    timestamp: new Date(2025, 3, 6)\n}\n"
            }
        ]
    },
    {
        "name": "ETagGroup",
        "cases": [
            {
                "name": "ETagGroup",
                "title": "DemoTagGroupScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nETagGroup {\n    width: Math.min(365, parent.width)\n    items: [\"Qt Quick\", \"Qt Widgets\", \"PySide6\", \"QML\", \"C++\", \"Python\"]\n}\n"
            },
            {
                "name": "ETagGroup",
                "title": "DemoTagGroupScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nETagGroup {\n    closable: true\n    width: Math.min(365, parent.width)\n    items: [\"Qt Quick\", \"Qt Widgets\", \"PySide6\", \"QML\", \"C++\", \"Python\"]\n}\n"
            },
            {
                "name": "ETagGroup",
                "title": "DemoTagGroupScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nETagGroup {\n    maxVisible: 2\n    collapseStart: true\n    width: Math.min(365, parent.width)\n    items: [\"Qt Quick\", \"Qt Widgets\", \"PySide6\", \"QML\", \"C++\", \"Python\"]\n}\n"
            },
            {
                "name": "ETagGroup",
                "title": "DemoTagGroupScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nETagGroup {\n    spacing: 10\n    styleType: EStyle.Success\n    width: Math.min(365, parent.width)\n    items: [\"Qt Quick\", \"Qt Widgets\", \"PySide6\", \"QML\", \"C++\", \"Python\"]\n}\n"
            },
            {
                "name": "ETagGroup",
                "title": "DemoTagGroupScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ETagGroup {\n        id: sample\n\n        closable: true\n        width: Math.min(396, parent.width)\n        items: [\"Qt Quick\", \"Qt Widgets\", \"PySide6\", \"QML\", \"C++\", \"Python\"]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoRemove\n            enabled: sample.items.length > 0\n\n            onClicked: sample.remove(0)\n        }\n        EButton {\n            text: ELocale.texts.DemoResetScene\n\n            onClicked: sample.items = [\"Qt Quick\", \"Qt Widgets\", \"PySide6\", \"QML\", \"C++\", \"Python\"]\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ELoadingBar",
        "cases": [
            {
                "name": "ELoadingBar",
                "title": "DemoLoadingBarScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ELoadingBar {\n        id: sample\n\n        width: parent.width\n\n        Component.onCompleted: start()\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoStart\n\n            onClicked: sample.start()\n        }\n        EButton {\n            text: ELocale.texts.DemoFinish\n            enabled: sample.pendingCount > 0\n\n            onClicked: sample.finish()\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: ELocale.texts.DemoRequests.arg(sample.pendingCount)\n    }\n}\n"
            },
            {
                "name": "ELoadingBar",
                "title": "DemoLoadingBarScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ELoadingBar {\n        id: sample\n\n        width: parent.width\n\n        Component.onCompleted: start()\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoStartMany\n\n            onClicked: {\n                sample.start()\n                sample.start()\n            }\n        }\n        EButton {\n            text: ELocale.texts.DemoFinish\n            enabled: sample.pendingCount > 0\n\n            onClicked: sample.finish()\n        }\n        EButton {\n            text: ELocale.texts.DemoResetScene\n\n            onClicked: sample.reset()\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: ELocale.texts.DemoRequests.arg(sample.pendingCount)\n    }\n}\n"
            },
            {
                "name": "ELoadingBar",
                "title": "DemoLoadingBarScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ELoadingBar {\n        id: sample\n\n        width: parent.width\n\n        Component.onCompleted: start()\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoStart\n\n            onClicked: sample.start()\n        }\n        EButton {\n            text: ELocale.texts.DemoFail\n            enabled: sample.pendingCount > 0\n\n            onClicked: sample.fail()\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: ELocale.texts.DemoRequests.arg(sample.pendingCount)\n    }\n}\n"
            },
            {
                "name": "ELoadingBar",
                "title": "DemoLoadingBarScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ELoadingBar {\n        id: sample\n\n        width: parent.width\n\n        Component.onCompleted: start()\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoStart\n\n            onClicked: sample.start()\n        }\n        EButton {\n            text: \"60%\"\n            enabled: sample.pendingCount > 0\n\n            onClicked: sample.value = 0.6\n        }\n        EButton {\n            text: ELocale.texts.DemoFinish\n            enabled: sample.pendingCount > 0\n\n            onClicked: sample.finish()\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: ELocale.texts.DemoRequests.arg(sample.pendingCount)\n    }\n}\n"
            },
            {
                "name": "ELoadingBar",
                "title": "DemoLoadingBarScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    ELoadingBar {\n        id: sample\n\n        strokeWidth: 7\n        width: parent.width\n\n        Component.onCompleted: start()\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoStart\n\n            onClicked: sample.start()\n        }\n        EButton {\n            text: ELocale.texts.DemoResetScene\n\n            onClicked: sample.reset()\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: ELocale.texts.DemoRequests.arg(sample.pendingCount)\n    }\n}\n"
            }
        ]
    },
    {
        "name": "ETrigger",
        "cases": [
            {
                "name": "ETrigger",
                "title": "DemoTriggerScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EButton {\n        id: targetButton\n\n        text: ELocale.texts.DemoDetails\n    }\n    ETrigger {\n        id: popup\n\n        target: targetButton\n        text: ELocale.texts.DemoReportLine\n    }\n}\n"
            },
            {
                "name": "ETrigger",
                "title": "DemoTriggerScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EButton {\n        id: targetButton\n\n        text: ELocale.texts.DemoDetails\n    }\n    ETrigger {\n        id: popup\n\n        showAfter: 200\n        trigger: \"hover\"\n        target: targetButton\n        text: ELocale.texts.DemoReportLine\n    }\n}\n"
            },
            {
                "name": "ETrigger",
                "title": "DemoTriggerScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EButton {\n        id: targetButton\n\n        text: ELocale.texts.DemoDetails\n    }\n    ETrigger {\n        id: popup\n\n        showArrow: true\n        target: targetButton\n        placement: EPlacement.Top\n        text: ELocale.texts.DemoReportLine\n    }\n}\n"
            },
            {
                "name": "ETrigger",
                "title": "DemoTriggerScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EButton {\n        id: targetButton\n\n        text: ELocale.texts.DemoDetails\n    }\n    ETrigger {\n        id: popup\n\n        autoClose: 2000\n        target: targetButton\n        text: ELocale.texts.DemoReportLine\n    }\n}\n"
            },
            {
                "name": "ETrigger",
                "title": "DemoTriggerScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EButton {\n        id: targetButton\n\n        text: ELocale.texts.DemoDetails\n\n        onClicked: popup.toggle()\n    }\n    ETrigger {\n        id: popup\n\n        trigger: \"manual\"\n        target: targetButton\n        popupDelegate: EButton {\n            text: ELocale.texts.DemoClose\n\n            onClicked: popup.hide()\n        }\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EBottomNavigation",
        "cases": [
            {
                "name": "EBottomNavigation",
                "title": "DemoBottomNavigationScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEBottomNavigation {\n    width: Math.min(430, parent.width)\n    items: [{label: ELocale.texts.DemoHome, icon: EIcons.LAYOUT_CELLS},\n        {label: ELocale.texts.DemoMessages, icon: EIcons.COMMENT}, {label: ELocale.texts.DemoAccount, icon: EIcons.PERSON}]\n}\n"
            },
            {
                "name": "EBottomNavigation",
                "title": "DemoBottomNavigationScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEBottomNavigation {\n    width: Math.min(430, parent.width)\n    items: [{label: ELocale.texts.DemoHome, icon: EIcons.LAYOUT_CELLS},\n        {label: ELocale.texts.DemoMessages, icon: EIcons.COMMENT, badge: 8}, {label: ELocale.texts.DemoAccount, icon: EIcons.PERSON}]\n}\n"
            },
            {
                "name": "EBottomNavigation",
                "title": "DemoBottomNavigationScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEBottomNavigation {\n    currentIndex: 2\n    width: Math.min(430, parent.width)\n    items: [{label: ELocale.texts.DemoHome, icon: EIcons.LAYOUT_CELLS},\n        {label: ELocale.texts.DemoMessages, icon: EIcons.COMMENT, dot: true}, {label: ELocale.texts.DemoAccount, icon: EIcons.PERSON}]\n}\n"
            },
            {
                "name": "EBottomNavigation",
                "title": "DemoBottomNavigationScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEBottomNavigation {\n    width: Math.min(430, parent.width)\n    items: [{label: ELocale.texts.DemoHome, icon: EIcons.LAYOUT_CELLS},\n        {label: ELocale.texts.DemoMessages, icon: EIcons.COMMENT, disabled: true}, {label: ELocale.texts.DemoAccount, icon: EIcons.PERSON}]\n}\n"
            },
            {
                "name": "EBottomNavigation",
                "title": "DemoBottomNavigationScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EBottomNavigation {\n        id: sample\n\n        width: Math.min(410, parent.width)\n        items: [{label: ELocale.texts.DemoHome, icon: EIcons.LAYOUT_CELLS},\n            {label: ELocale.texts.DemoMessages, icon: EIcons.COMMENT}, {label: ELocale.texts.DemoAccount, icon: EIcons.PERSON}]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoCycle\n\n            onClicked: sample.step(1)\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: sample.currentItem.label\n    }\n}\n"
            }
        ]
    },
    {
        "name": "EWheelPicker",
        "cases": [
            {
                "name": "EWheelPicker",
                "title": "DemoWheelPickerScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEWheelPicker {\n    value: [10, \"30\"]\n    width: Math.min(350, parent.width)\n    columns: [[8, 9, 10, 11, 12], [\"00\", \"15\", \"30\", \"45\"]]\n}\n"
            },
            {
                "name": "EWheelPicker",
                "title": "DemoWheelPickerScene2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEWheelPicker {\n    width: Math.min(350, parent.width)\n    columns: [[\"Qt\", \"Python\"], function(values) {\n        return values[0] === \"Qt\" ? [\"Qt Quick\", \"Qt Widgets\"] : [\"PySide6\", \"QML\"]\n    }]\n}\n"
            },
            {
                "name": "EWheelPicker",
                "title": "DemoWheelPickerScene3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEWheelPicker {\n    width: Math.min(350, parent.width)\n    columns: [[0, {label: \"1\", value: 1, disabled: true}, 2, 3]]\n}\n"
            },
            {
                "name": "EWheelPicker",
                "title": "DemoWheelPickerScene4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEWheelPicker {\n    rowHeight: 30\n    visibleRows: 3\n    width: Math.min(350, parent.width)\n    columns: [[8, 9, 10, 11, 12], [\"00\", \"15\", \"30\", \"45\"]]\n}\n"
            },
            {
                "name": "EWheelPicker",
                "title": "DemoWheelPickerScene5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EWheelPicker {\n        id: sample\n\n        width: Math.min(350, parent.width)\n        columns: [[8, 9, 10, 11, 12], [\"00\", \"15\", \"30\", \"45\"]]\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: \"+15\"\n\n            onClicked: sample.step(1, 1)\n        }\n        EButton {\n            text: ELocale.texts.DemoResetScene\n\n            onClicked: sample.value = [8, \"00\"]\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: sample.selectedValues.join(\":\")\n    }\n}\n"
            }
        ]
    }
]

    title: ELocale.texts.DesktopComponents

    Repeater {
        model: {
            const cases = []
            for (const entry of control.definitions) {
                if (control.selectedComponent && control.selectedComponent !== entry.name)
                    continue
                for (let i = 0; i < entry.cases.length; ++i)
                    cases.push({index: i, sample: entry.cases[i]})
            }
            return cases
        }

        ExampleSection {
            id: section

            readonly property var definition: modelData.sample
            readonly property int sampleIndex: modelData.index

            componentName: definition.name

            ExampleCase {
                id: scenario

                property var sample: null

                code: section.definition.code
                title: ELocale.texts[section.definition.title]
                objectName: "showcase" + section.componentName + section.sampleIndex

                Item {
                    id: preview

                    width: parent.width
                    implicitHeight: scenario.sample ? Math.max(48, scenario.sample.implicitHeight,
                        scenario.sample.height) : 160

                    Component.onCompleted: {
                        scenario.sample = Qt.createQmlObject(scenario.code, preview, scenario.objectName)
                    }
                }
            }
        }
    }
}
