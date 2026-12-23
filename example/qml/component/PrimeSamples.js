.pragma library

var definitions = {
    "EKnob": {
        "name": "EKnob",
        "cases": [
            {
                "name": "EKnob",
                "title": "PrimeKnobCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEKnob {\n    value: 65\n}\n"
            },
            {
                "name": "EKnob",
                "title": "PrimeKnobCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEKnob {\n    to: 20\n    from: -20\n    value: 10\n    stepSize: 5\n}\n"
            },
            {
                "name": "EKnob",
                "title": "PrimeKnobCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEKnob {\n    value: 40\n    suffix: \"%\"\n}\n"
            },
            {
                "name": "EKnob",
                "title": "PrimeKnobCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEKnob {\n    value: 75\n    strokeWidth: 16\n    color: \"#67c23a\"\n}\n"
            },
            {
                "name": "EKnob",
                "title": "PrimeKnobCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEKnob {\n    value: 80\n    readOnly: true\n}\n"
            }
        ]
    },
    "ECompare": {
        "name": "ECompare",
        "cases": [
            {
                "name": "ECompare",
                "title": "PrimeCompareCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nECompare {\n    value: 50\n    height: 220\n    width: Math.min(540, parent.width)\n    beforeSource: \"qrc:/example/images/gallery/neon-red.jpg\"\n    afterSource: \"qrc:/example/images/gallery/neon-purple.jpg\"\n}\n"
            },
            {
                "name": "ECompare",
                "title": "PrimeCompareCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nECompare {\n    height: 220\n    hover: true\n    width: Math.min(540, parent.width)\n    beforeSource: \"qrc:/example/images/gallery/neon-red.jpg\"\n    afterSource: \"qrc:/example/images/gallery/neon-purple.jpg\"\n}\n"
            },
            {
                "name": "ECompare",
                "title": "PrimeCompareCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nECompare {\n    height: 220\n    vertical: true\n    width: Math.min(540, parent.width)\n    beforeSource: \"qrc:/example/images/gallery/neon-red.jpg\"\n    afterSource: \"qrc:/example/images/gallery/neon-purple.jpg\"\n}\n"
            },
            {
                "name": "ECompare",
                "title": "PrimeCompareCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nECompare {\n    height: 220\n    width: Math.min(540, parent.width)\n    beforeSource: \"qrc:/example/images/gallery/neon-red.jpg\"\n    afterSource: \"qrc:/example/images/gallery/neon-purple.jpg\"\n    handleComponent: EText {\n        text: \"◆\"\n        verticalAlignment: Text.AlignVCenter\n        horizontalAlignment: Text.AlignHCenter\n    }\n}\n"
            },
            {
                "name": "ECompare",
                "title": "PrimeCompareCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nECompare {\n    value: 0\n    height: 220\n    width: Math.min(540, parent.width)\n    Accessible.description: \"Arrow keys, Home, End\"\n    beforeSource: \"qrc:/example/images/gallery/neon-red.jpg\"\n    afterSource: \"qrc:/example/images/gallery/neon-purple.jpg\"\n}\n"
            }
        ]
    },
    "EFloatLabel": {
        "name": "EFloatLabel",
        "cases": [
            {
                "name": "EFloatLabel",
                "title": "PrimeFloatLabelCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFloatLabel {\n    width: 300\n    text: ELocale.texts.Name2\n\n    EInput {\n        width: parent.width\n    }\n}\n"
            },
            {
                "name": "EFloatLabel",
                "title": "PrimeFloatLabelCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFloatLabel {\n    width: 300\n    text: ELocale.texts.Name2\n\n    EInput {\n        text: \"EUI\"\n        width: parent.width\n    }\n}\n"
            },
            {
                "name": "EFloatLabel",
                "title": "PrimeFloatLabelCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFloatLabel {\n    width: 300\n    text: ELocale.texts.Name2\n\n    EInput {\n        text: \"EUI2026!\"\n        showPassword: true\n        width: parent.width\n    }\n}\n"
            },
            {
                "name": "EFloatLabel",
                "title": "PrimeFloatLabelCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFloatLabel {\n    width: 300\n    text: ELocale.texts.Name2\n\n    EInput {\n        enabled: false\n        width: parent.width\n    }\n}\n"
            },
            {
                "name": "EFloatLabel",
                "title": "PrimeFloatLabelCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFloatLabel {\n    width: 300\n    text: ELocale.texts.Name2\n\n    EInput {\n        clearable: true\n        text: \"Clear me\"\n        width: parent.width\n    }\n}\n"
            }
        ]
    },
    "EIftaLabel": {
        "name": "EIftaLabel",
        "cases": [
            {
                "name": "EIftaLabel",
                "title": "PrimeIftaLabelCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEIftaLabel {\n    width: 300\n    text: ELocale.texts.Name2\n\n    EInput {\n        width: parent.width\n    }\n}\n"
            },
            {
                "name": "EIftaLabel",
                "title": "PrimeIftaLabelCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEIftaLabel {\n    width: 300\n    text: ELocale.texts.Name2\n\n    EInput {\n        text: \"EUI\"\n        width: parent.width\n    }\n}\n"
            },
            {
                "name": "EIftaLabel",
                "title": "PrimeIftaLabelCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEIftaLabel {\n    width: 300\n    text: ELocale.texts.Name2\n\n    EInput {\n        text: \"EUI2026!\"\n        showPassword: true\n        width: parent.width\n    }\n}\n"
            },
            {
                "name": "EIftaLabel",
                "title": "PrimeIftaLabelCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEIftaLabel {\n    width: 300\n    text: ELocale.texts.Name2\n\n    EInput {\n        enabled: false\n        width: parent.width\n    }\n}\n"
            },
            {
                "name": "EIftaLabel",
                "title": "PrimeIftaLabelCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEIftaLabel {\n    width: 300\n    text: ELocale.texts.Name2\n\n    EInput {\n        clearable: true\n        text: \"Clear me\"\n        width: parent.width\n    }\n}\n"
            }
        ]
    },
    "ELabel": {
        "name": "ELabel",
        "cases": [
            {
                "name": "ELabel",
                "title": "PrimeLabelCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nColumn {\n    spacing: 12\n\n    ELabel {\n        target: field\n        text: ELocale.texts.DemoAccount\n    }\n    EInput {\n        id: field\n\n        width: 300\n    }\n}\n"
            },
            {
                "name": "ELabel",
                "title": "PrimeLabelCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nColumn {\n    spacing: 12\n\n    ELabel {\n        target: field\n        text: ELocale.texts.DemoAccount\n    }\n    EInput {\n        id: field\n\n        width: 300\n        text: \"EUI\"\n    }\n}\n"
            },
            {
                "name": "ELabel",
                "title": "PrimeLabelCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nColumn {\n    spacing: 12\n\n    ELabel {\n        target: field\n        text: ELocale.texts.DemoAccount\n    }\n    EInput {\n        id: field\n\n        width: 300\n        showPassword: true\n    }\n}\n"
            },
            {
                "name": "ELabel",
                "title": "PrimeLabelCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nColumn {\n    spacing: 12\n\n    ELabel {\n        target: field\n        text: ELocale.texts.DemoAccount\n    }\n    EInput {\n        id: field\n\n        width: 300\n        enabled: false\n    }\n}\n"
            },
            {
                "name": "ELabel",
                "title": "PrimeLabelCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nColumn {\n    spacing: 12\n\n    ELabel {\n        target: field\n        text: ELocale.texts.DemoAccount\n    }\n    EInput {\n        id: field\n\n        width: 300\n        clearable: true\n        text: ELocale.texts.DemoAccount\n    }\n}\n"
            }
        ]
    },
    "EInputGroup": {
        "name": "EInputGroup",
        "cases": [
            {
                "name": "EInputGroup",
                "title": "PrimeInputGroupCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEInputGroup {\n    width: Math.min(480, parent.width)\n\n    EInput {\n        Layout.fillWidth: true\n        placeholderText: ELocale.texts.Search\n    }\n    EButton {\n        text: ELocale.texts.Search\n    }\n}\n"
            },
            {
                "name": "EInputGroup",
                "title": "PrimeInputGroupCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEInputGroup {\n    width: Math.min(480, parent.width)\n\n    ESelect {\n        currentIndex: 0\n        Layout.minimumWidth: 120\n        Layout.preferredWidth: 120\n        model: [\"https://\", \"http://\"]\n    }\n    EInput {\n        text: \"example.com\"\n        Layout.fillWidth: true\n    }\n}\n"
            },
            {
                "name": "EInputGroup",
                "title": "PrimeInputGroupCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEInputGroup {\n    width: Math.min(480, parent.width)\n\n    EButton {\n        enabled: false\n        iconSource: EIcons.MAGNIFIER\n    }\n    EInput {\n        Layout.fillWidth: true\n    }\n}\n"
            },
            {
                "name": "EInputGroup",
                "title": "PrimeInputGroupCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEInputGroup {\n    width: Math.min(480, parent.width)\n\n    EInput {\n        Layout.fillWidth: true\n        placeholderText: \"First\"\n    }\n    EInput {\n        Layout.fillWidth: true\n        placeholderText: ELocale.texts.DemoLast\n    }\n}\n"
            },
            {
                "name": "EInputGroup",
                "title": "PrimeInputGroupCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEInputGroup {\n    width: Math.min(480, parent.width)\n\n    EInput {\n        text: \"100\"\n        Layout.fillWidth: true\n    }\n    EButton {\n        text: \"USD\"\n        enabled: false\n    }\n}\n"
            },
            {
                "name": "EInputGroup",
                "title": "PrimeInputGroupCase6",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\n\nColumn {\n    spacing: 16\n    width: Math.min(480, parent.width)\n\n    Row {\n        spacing: 12\n\n        EText {\n            text: ELocale.texts.PrimeInputGroupSpacing\n            anchors.verticalCenter: parent.verticalCenter\n        }\n        ESpinBox {\n            id: gap\n\n            to: 48\n            from: 0\n            value: 16\n            stepSize: 4\n            editable: true\n            objectName: \"inputGroupSpacingControl\"\n        }\n        EText {\n            text: \"px\"\n            anchors.verticalCenter: parent.verticalCenter\n        }\n    }\n    EInputGroup {\n        spacing: gap.value\n        width: parent.width\n        objectName: \"customSpacingInputGroup\"\n\n        EInput {\n            Layout.fillWidth: true\n            placeholderText: \"First\"\n        }\n        EInput {\n            Layout.fillWidth: true\n            placeholderText: ELocale.texts.DemoLast\n        }\n    }\n}\n"
            }
        ]
    },
    "EListbox": {
        "name": "EListbox",
        "cases": [
            {
                "name": "EListbox",
                "title": "PrimeListboxCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEListbox {\n    value: 1\n    width: 320\n    height: 200\n    model: [{\n        \"label\": ELocale.texts.Design,\n        \"value\": 1\n    }, {\n        \"label\": ELocale.texts.DemoDevelop,\n        \"value\": 2\n    }, {\n        \"label\": ELocale.texts.Review,\n        \"value\": 3,\n        \"disabled\": true\n    }, {\n        \"label\": ELocale.texts.DemoRelease,\n        \"value\": 4\n    }]\n}\n"
            },
            {
                "name": "EListbox",
                "title": "PrimeListboxCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEListbox {\n    width: 320\n    height: 200\n    multiple: true\n    values: [1, 2]\n    model: [{\n        \"label\": ELocale.texts.Design,\n        \"value\": 1\n    }, {\n        \"label\": ELocale.texts.DemoDevelop,\n        \"value\": 2\n    }, {\n        \"label\": ELocale.texts.Review,\n        \"value\": 3,\n        \"disabled\": true\n    }, {\n        \"label\": ELocale.texts.DemoRelease,\n        \"value\": 4\n    }]\n}\n"
            },
            {
                "name": "EListbox",
                "title": "PrimeListboxCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEListbox {\n    width: 320\n    height: 200\n    filterable: true\n    model: [{\n        \"label\": ELocale.texts.Design,\n        \"value\": 1\n    }, {\n        \"label\": ELocale.texts.DemoDevelop,\n        \"value\": 2\n    }, {\n        \"label\": ELocale.texts.Review,\n        \"value\": 3,\n        \"disabled\": true\n    }, {\n        \"label\": ELocale.texts.DemoRelease,\n        \"value\": 4\n    }]\n}\n"
            },
            {
                "name": "EListbox",
                "title": "PrimeListboxCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEListbox {\n    value: 2\n    width: 320\n    height: 200\n    Accessible.description: \"Up, Down, Space, Enter\"\n    model: [{\n        \"label\": ELocale.texts.Design,\n        \"value\": 1\n    }, {\n        \"label\": ELocale.texts.DemoDevelop,\n        \"value\": 2\n    }, {\n        \"label\": ELocale.texts.Review,\n        \"value\": 3,\n        \"disabled\": true\n    }, {\n        \"label\": ELocale.texts.DemoRelease,\n        \"value\": 4\n    }]\n}\n"
            },
            {
                "name": "EListbox",
                "title": "PrimeListboxCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEListbox {\n    width: 320\n    height: 200\n    itemDelegate: EText {\n        text: \"★ \" + parent.optionData.label\n        verticalAlignment: Text.AlignVCenter\n    }\n    model: [{\n        \"label\": ELocale.texts.Design,\n        \"value\": 1\n    }, {\n        \"label\": ELocale.texts.DemoDevelop,\n        \"value\": 2\n    }, {\n        \"label\": ELocale.texts.Review,\n        \"value\": 3,\n        \"disabled\": true\n    }, {\n        \"label\": ELocale.texts.DemoRelease,\n        \"value\": 4\n    }]\n}\n"
            }
        ]
    },
    "EOrderList": {
        "name": "EOrderList",
        "cases": [
            {
                "name": "EOrderList",
                "title": "PrimeOrderListCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEOrderList {\n    height: 220\n    values: [ELocale.texts.DemoDevelop]\n    width: Math.min(460, parent.width)\n    model: [ELocale.texts.Design, ELocale.texts.DemoDevelop, ELocale.texts.Review, ELocale.texts.DemoRelease]\n}\n"
            },
            {
                "name": "EOrderList",
                "title": "PrimeOrderListCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEOrderList {\n    height: 220\n    values: [ELocale.texts.DemoDevelop, ELocale.texts.Review]\n    width: Math.min(460, parent.width)\n    model: [ELocale.texts.Design, ELocale.texts.DemoDevelop, ELocale.texts.Review, ELocale.texts.DemoRelease]\n}\n"
            },
            {
                "name": "EOrderList",
                "title": "PrimeOrderListCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEOrderList {\n    height: 220\n    filterable: true\n    width: Math.min(460, parent.width)\n    model: [ELocale.texts.Design, ELocale.texts.DemoDevelop, ELocale.texts.Review, ELocale.texts.DemoRelease]\n}\n"
            },
            {
                "name": "EOrderList",
                "title": "PrimeOrderListCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEOrderList {\n    height: 220\n    values: [ELocale.texts.Design, ELocale.texts.DemoRelease]\n    width: Math.min(460, parent.width)\n    model: [ELocale.texts.Design, ELocale.texts.DemoDevelop, ELocale.texts.Review, ELocale.texts.DemoRelease]\n}\n"
            },
            {
                "name": "EOrderList",
                "title": "PrimeOrderListCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEOrderList {\n    height: 220\n    enabled: false\n    values: [ELocale.texts.Design]\n    width: Math.min(460, parent.width)\n    model: [ELocale.texts.Design, ELocale.texts.DemoDevelop, ELocale.texts.Review, ELocale.texts.DemoRelease]\n}\n"
            }
        ]
    },
    "EOrgChart": {
        "name": "EOrgChart",
        "cases": [
            {
                "name": "EOrgChart",
                "title": "PrimeOrgChartCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEOrgChart {\n    height: 270\n    width: Math.min(700, parent.width)\n    model: [{\n        \"key\": \"team\",\n        \"label\": ELocale.texts.DemoTeam,\n        \"children\": [{\n            \"key\": \"design\",\n            \"label\": ELocale.texts.Design\n        }, {\n            \"key\": \"dev\",\n            \"label\": ELocale.texts.DemoDevelopment,\n            \"children\": [{\n                \"key\": \"qa\",\n                \"label\": ELocale.texts.DemoQualityAssurance\n            }]\n        }]\n    }]\n}\n"
            },
            {
                "name": "EOrgChart",
                "title": "PrimeOrgChartCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEOrgChart {\n    height: 270\n    collapsedKeys: [\"dev\"]\n    width: Math.min(700, parent.width)\n    model: [{\n        \"key\": \"team\",\n        \"label\": ELocale.texts.DemoTeam,\n        \"children\": [{\n            \"key\": \"design\",\n            \"label\": ELocale.texts.Design\n        }, {\n            \"key\": \"dev\",\n            \"label\": ELocale.texts.DemoDevelopment,\n            \"children\": [{\n                \"key\": \"qa\",\n                \"label\": ELocale.texts.DemoQualityAssurance\n            }]\n        }]\n    }]\n}\n"
            },
            {
                "name": "EOrgChart",
                "title": "PrimeOrgChartCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEOrgChart {\n    height: 270\n    selectionMode: \"multiple\"\n    selectedKeys: [\"design\", \"qa\"]\n    width: Math.min(700, parent.width)\n    model: [{\n        \"key\": \"team\",\n        \"label\": ELocale.texts.DemoTeam,\n        \"children\": [{\n            \"key\": \"design\",\n            \"label\": ELocale.texts.Design\n        }, {\n            \"key\": \"dev\",\n            \"label\": ELocale.texts.DemoDevelopment,\n            \"children\": [{\n                \"key\": \"qa\",\n                \"label\": ELocale.texts.DemoQualityAssurance\n            }]\n        }]\n    }]\n}\n"
            },
            {
                "name": "EOrgChart",
                "title": "PrimeOrgChartCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEOrgChart {\n    height: 270\n    selectionMode: \"checkbox\"\n    width: Math.min(700, parent.width)\n    model: [{\n        \"key\": \"team\",\n        \"label\": ELocale.texts.DemoTeam,\n        \"children\": [{\n            \"key\": \"design\",\n            \"label\": ELocale.texts.Design\n        }, {\n            \"key\": \"dev\",\n            \"label\": ELocale.texts.DemoDevelopment,\n            \"children\": [{\n                \"key\": \"qa\",\n                \"label\": ELocale.texts.DemoQualityAssurance\n            }]\n        }]\n    }]\n}\n"
            },
            {
                "name": "EOrgChart",
                "title": "PrimeOrgChartCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEOrgChart {\n    height: 270\n    width: Math.min(700, parent.width)\n    nodeDelegate: EText {\n        anchors.centerIn: parent\n        text: \"★ \" + parent.node.label\n    }\n    model: [{\n        \"key\": \"team\",\n        \"label\": ELocale.texts.DemoTeam,\n        \"children\": [{\n            \"key\": \"design\",\n            \"label\": ELocale.texts.Design\n        }, {\n            \"key\": \"dev\",\n            \"label\": ELocale.texts.DemoDevelopment,\n            \"children\": [{\n                \"key\": \"qa\",\n                \"label\": ELocale.texts.DemoQualityAssurance\n            }]\n        }]\n    }]\n}\n"
            }
        ]
    },
    "EMeterGroup": {
        "name": "EMeterGroup",
        "cases": [
            {
                "name": "EMeterGroup",
                "title": "PrimeMeterGroupCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEMeterGroup {\n    width: 360\n    values: [{\n        \"label\": ELocale.texts.DemoUsed,\n        \"value\": 40,\n        \"color\": \"#409eff\"\n    }, {\n        \"label\": ELocale.texts.DemoCache,\n        \"value\": 25,\n        \"color\": \"#67c23a\"\n    }, {\n        \"label\": ELocale.texts.DemoFree,\n        \"value\": 35,\n        \"color\": \"#909399\"\n    }]\n}\n"
            },
            {
                "name": "EMeterGroup",
                "title": "PrimeMeterGroupCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEMeterGroup {\n    width: 360\n    labelsOnTop: true\n    values: [{\n        \"label\": ELocale.texts.DemoUsed,\n        \"value\": 40,\n        \"color\": \"#409eff\"\n    }, {\n        \"label\": ELocale.texts.DemoCache,\n        \"value\": 25,\n        \"color\": \"#67c23a\"\n    }, {\n        \"label\": ELocale.texts.DemoFree,\n        \"value\": 35,\n        \"color\": \"#909399\"\n    }]\n}\n"
            },
            {
                "name": "EMeterGroup",
                "title": "PrimeMeterGroupCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEMeterGroup {\n    width: 360\n    height: 180\n    vertical: true\n    values: [{\n        \"label\": ELocale.texts.DemoUsed,\n        \"value\": 40,\n        \"color\": \"#409eff\"\n    }, {\n        \"label\": ELocale.texts.DemoCache,\n        \"value\": 25,\n        \"color\": \"#67c23a\"\n    }, {\n        \"label\": ELocale.texts.DemoFree,\n        \"value\": 35,\n        \"color\": \"#909399\"\n    }]\n}\n"
            },
            {
                "name": "EMeterGroup",
                "title": "PrimeMeterGroupCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEMeterGroup {\n    width: 360\n    maximum: 200\n    values: [{\n        \"label\": ELocale.texts.DemoUsed,\n        \"value\": 40,\n        \"color\": \"#409eff\"\n    }, {\n        \"label\": ELocale.texts.DemoCache,\n        \"value\": 25,\n        \"color\": \"#67c23a\"\n    }, {\n        \"label\": ELocale.texts.DemoFree,\n        \"value\": 35,\n        \"color\": \"#909399\"\n    }]\n}\n"
            },
            {
                "name": "EMeterGroup",
                "title": "PrimeMeterGroupCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEMeterGroup {\n    width: 360\n    barSize: 24\n    values: [{\n        \"label\": ELocale.texts.DemoUsed,\n        \"value\": 40,\n        \"color\": \"#409eff\"\n    }, {\n        \"label\": ELocale.texts.DemoCache,\n        \"value\": 25,\n        \"color\": \"#67c23a\"\n    }, {\n        \"label\": ELocale.texts.DemoFree,\n        \"value\": 35,\n        \"color\": \"#909399\"\n    }]\n}\n"
            },
            {
                "name": "EMeterGroup",
                "title": "PrimeMeterGroupCase6",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEMeterGroup {\n    width: 360\n    barSize: 16\n    diameter: 180\n    circular: true\n    values: [{\n        \"label\": ELocale.texts.DemoUsed,\n        \"value\": 40,\n        \"color\": \"#409eff\"\n    }, {\n        \"label\": ELocale.texts.DemoCache,\n        \"value\": 25,\n        \"color\": \"#67c23a\"\n    }, {\n        \"label\": ELocale.texts.DemoFree,\n        \"value\": 35,\n        \"color\": \"#909399\"\n    }]\n}\n"
            },
            {
                "name": "EMeterGroup",
                "title": "PrimeMeterGroupCase7",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEMeterGroup {\n    width: 360\n    maximum: 160\n    diameter: 140\n    circular: true\n    labelsOnTop: true\n    values: [{\n        \"label\": ELocale.texts.DemoUsed,\n        \"value\": 40,\n        \"color\": \"#409eff\"\n    }, {\n        \"label\": ELocale.texts.DemoCache,\n        \"value\": 25,\n        \"color\": \"#67c23a\"\n    }, {\n        \"label\": ELocale.texts.DemoFree,\n        \"value\": 35,\n        \"color\": \"#909399\"\n    }]\n}\n"
            },
            {
                "name": "EMeterGroup",
                "title": "PrimeMeterGroupCase8",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEMeterGroup {\n    width: 360\n    barSize: 10\n    values: [{label: \"Completed\", value: 75, color: \"#67c23a\"},\n        {label: \"Failed\", value: 15, color: \"#f56c6c\"},\n        {label: \"Pending\", value: 3, color: \"#e6a23c\"},\n        {label: \"Running\", value: 3, color: \"#409eff\"},\n        {label: \"Other\", value: 4, color: \"#909399\"}]\n}\n"
            }
        ]
    },
    "EFieldset": {
        "name": "EFieldset",
        "cases": [
            {
                "name": "EFieldset",
                "title": "PrimeFieldsetCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFieldset {\n    width: 360\n    title: ELocale.texts.DemoAccount\n\n    Column {\n        spacing: 12\n        width: parent.width\n\n        EInput {\n            width: parent.width\n            placeholderText: ELocale.texts.Name2\n        }\n        EInput {\n            width: parent.width\n            placeholderText: ELocale.texts.Email\n        }\n    }\n}\n"
            },
            {
                "name": "EFieldset",
                "title": "PrimeFieldsetCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFieldset {\n    width: 360\n    title: ELocale.texts.DemoAccount\n    collapsible: true\n\n    Column {\n        spacing: 12\n        width: parent.width\n\n        EInput {\n            width: parent.width\n            placeholderText: ELocale.texts.Name2\n        }\n        EInput {\n            width: parent.width\n            placeholderText: ELocale.texts.Email\n        }\n    }\n}\n"
            },
            {
                "name": "EFieldset",
                "title": "PrimeFieldsetCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFieldset {\n    width: 360\n    collapsed: true\n    title: ELocale.texts.DemoAccount\n    collapsible: true\n\n    Column {\n        spacing: 12\n        width: parent.width\n\n        EInput {\n            width: parent.width\n            placeholderText: ELocale.texts.Name2\n        }\n        EInput {\n            width: parent.width\n            placeholderText: ELocale.texts.Email\n        }\n    }\n}\n"
            },
            {
                "name": "EFieldset",
                "title": "PrimeFieldsetCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFieldset {\n    width: 360\n    padding: 10\n    topPadding: 28\n    title: ELocale.texts.DemoAccount\n\n    Column {\n        spacing: 12\n        width: parent.width\n\n        EInput {\n            width: parent.width\n            placeholderText: ELocale.texts.Name2\n        }\n        EInput {\n            width: parent.width\n            placeholderText: ELocale.texts.Email\n        }\n    }\n}\n"
            },
            {
                "name": "EFieldset",
                "title": "PrimeFieldsetCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFieldset {\n    width: 360\n    enabled: false\n    title: ELocale.texts.DemoAccount\n\n    Column {\n        spacing: 12\n        width: parent.width\n\n        EInput {\n            width: parent.width\n            placeholderText: ELocale.texts.Name2\n        }\n        EInput {\n            width: parent.width\n            placeholderText: ELocale.texts.Email\n        }\n    }\n}\n"
            }
        ]
    },
    "EInplace": {
        "name": "EInplace",
        "cases": [
            {
                "name": "EInplace",
                "title": "PrimeInplaceCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEInplace {\n    width: 320\n    text: ELocale.texts.PrimeInplaceCase1\n\n    EInput {\n        text: ELocale.texts.DemoEditableValue\n    }\n}\n"
            },
            {
                "name": "EInplace",
                "title": "PrimeInplaceCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEInplace {\n    width: 320\n    closable: true\n    text: ELocale.texts.PrimeInplaceCase1\n\n    EInput {\n        text: ELocale.texts.DemoEditableValue\n    }\n}\n"
            },
            {
                "name": "EInplace",
                "title": "PrimeInplaceCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEInplace {\n    width: 320\n    active: true\n    text: ELocale.texts.PrimeInplaceCase1\n\n    EInput {\n        text: ELocale.texts.DemoEditableValue\n    }\n}\n"
            },
            {
                "name": "EInplace",
                "title": "PrimeInplaceCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEInplace {\n    id: inplace\n\n    width: 320\n    text: ELocale.texts.PrimeInplaceCase1\n    displayComponent: ETag {\n        text: \"Edit account\"\n        iconSource: EIcons.PENCIL\n\n        onClicked: inplace.open()\n    }\n\n    EInput {\n        text: ELocale.texts.DemoEditableValue\n    }\n}\n"
            },
            {
                "name": "EInplace",
                "title": "PrimeInplaceCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEInplace {\n    width: 320\n    enabled: false\n    text: ELocale.texts.PrimeInplaceCase1\n\n    EInput {\n        text: ELocale.texts.DemoEditableValue\n    }\n}\n"
            }
        ]
    },
    "ETerminal": {
        "name": "ETerminal",
        "cases": [
            {
                "name": "ETerminal",
                "title": "PrimeTerminalCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETerminal {\n    height: 240\n    width: Math.min(600, parent.width)\n    welcome: ELocale.texts.DemoTerminalWelcome\n}\n"
            },
            {
                "name": "ETerminal",
                "title": "PrimeTerminalCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETerminal {\n    height: 240\n    welcome: \"Try status\"\n    width: Math.min(600, parent.width)\n    commandHandler: function(command) {\n        return command === \"status\" ? \"Ready\" : \"Unknown: \" + command\n    }\n}\n"
            },
            {
                "name": "ETerminal",
                "title": "PrimeTerminalCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETerminal {\n    height: 240\n    welcome: \"Try any command\"\n    width: Math.min(600, parent.width)\n    commandHandler: function(command) {\n        return Promise.resolve(\"Done: \" + command)\n    }\n}\n"
            },
            {
                "name": "ETerminal",
                "title": "PrimeTerminalCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETerminal {\n    height: 240\n    width: Math.min(600, parent.width)\n    commandHandler: function(command) {\n        return Promise.reject(\"Failed: \" + command)\n    }\n}\n"
            },
            {
                "name": "ETerminal",
                "title": "PrimeTerminalCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETerminal {\n    height: 240\n    prompt: \"eui >\"\n    historyLimit: 20\n    width: Math.min(600, parent.width)\n}\n"
            }
        ]
    },
    "EDock": {
        "name": "EDock",
        "cases": [
            {
                "name": "EDock",
                "title": "PrimeDockCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEDock {\n    model: [{\n        \"label\": \"Home\",\n        \"iconSource\": EIcons.HOUSE,\n        \"command\": \"home\"\n    }, {\n        \"label\": \"Files\",\n        \"iconSource\": EIcons.FOLDER,\n        \"command\": \"files\"\n    }, {\n        \"label\": \"Search\",\n        \"iconSource\": EIcons.MAGNIFIER,\n        \"command\": \"search\"\n    }]\n}\n"
            },
            {
                "name": "EDock",
                "title": "PrimeDockCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEDock {\n    placement: \"left\"\n    model: [{\n        \"label\": \"Home\",\n        \"iconSource\": EIcons.HOUSE,\n        \"command\": \"home\"\n    }, {\n        \"label\": \"Files\",\n        \"iconSource\": EIcons.FOLDER,\n        \"command\": \"files\"\n    }, {\n        \"label\": \"Search\",\n        \"iconSource\": EIcons.MAGNIFIER,\n        \"command\": \"search\"\n    }]\n}\n"
            },
            {
                "name": "EDock",
                "title": "PrimeDockCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEDock {\n    iconSize: 32\n    itemSize: 60\n    model: [{\n        \"label\": \"Home\",\n        \"iconSource\": EIcons.HOUSE,\n        \"command\": \"home\"\n    }, {\n        \"label\": \"Files\",\n        \"iconSource\": EIcons.FOLDER,\n        \"command\": \"files\"\n    }, {\n        \"label\": \"Search\",\n        \"iconSource\": EIcons.MAGNIFIER,\n        \"command\": \"search\"\n    }]\n}\n"
            },
            {
                "name": "EDock",
                "title": "PrimeDockCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEDock {\n    magnification: 1\n    model: [{\n        \"label\": \"Home\",\n        \"iconSource\": EIcons.HOUSE,\n        \"command\": \"home\"\n    }, {\n        \"label\": \"Files\",\n        \"iconSource\": EIcons.FOLDER,\n        \"command\": \"files\"\n    }, {\n        \"label\": \"Search\",\n        \"iconSource\": EIcons.MAGNIFIER,\n        \"command\": \"search\"\n    }]\n}\n"
            },
            {
                "name": "EDock",
                "title": "PrimeDockCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEDock {\n    model: [{\n        \"label\": \"Home\",\n        \"iconSource\": EIcons.HOUSE,\n        \"command\": \"home\"\n    }, {\n        \"label\": \"Files\",\n        \"iconSource\": EIcons.FOLDER,\n        \"command\": \"files\"\n    }, {\n        \"label\": \"Search\",\n        \"iconSource\": EIcons.MAGNIFIER,\n        \"command\": \"search\"\n    }]\n\n    onCommand: function(command, item) { sampleFeedback.open(String(command)) }\n\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Success\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            }
        ]
    },
    "EMegaMenu": {
        "name": "EMegaMenu",
        "cases": [
            {
                "name": "EMegaMenu",
                "title": "PrimeMegaMenuCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEMegaMenu {\n    width: 520\n    model: [{\n        \"label\": ELocale.texts.DemoWorkspace,\n        \"children\": [{\n            \"label\": ELocale.texts.Design,\n            \"children\": [{\n                \"label\": \"Assets\",\n                \"command\": \"assets\"\n            }, {\n                \"label\": \"Themes\",\n                \"command\": \"themes\"\n            }]\n        }, {\n            \"label\": ELocale.texts.DemoDevelop,\n            \"children\": [{\n                \"label\": \"Code\",\n                \"command\": \"code\"\n            }, {\n                \"label\": \"Build\",\n                \"command\": \"build\"\n            }]\n        }]\n    }, {\n        \"label\": ELocale.texts.DemoHelp,\n        \"children\": [{\n            \"label\": \"Learn\",\n            \"children\": [{\n                \"label\": \"Docs\",\n                \"command\": \"docs\"\n            }]\n        }]\n    }]\n}\n"
            },
            {
                "name": "EMegaMenu",
                "title": "PrimeMegaMenuCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEMegaMenu {\n    width: 180\n    vertical: true\n    model: [{\n        \"label\": ELocale.texts.DemoWorkspace,\n        \"children\": [{\n            \"label\": ELocale.texts.Design,\n            \"children\": [{\n                \"label\": \"Assets\",\n                \"command\": \"assets\"\n            }, {\n                \"label\": \"Themes\",\n                \"command\": \"themes\"\n            }]\n        }, {\n            \"label\": ELocale.texts.DemoDevelop,\n            \"children\": [{\n                \"label\": \"Code\",\n                \"command\": \"code\"\n            }, {\n                \"label\": \"Build\",\n                \"command\": \"build\"\n            }]\n        }]\n    }, {\n        \"label\": ELocale.texts.DemoHelp,\n        \"children\": [{\n            \"label\": \"Learn\",\n            \"children\": [{\n                \"label\": \"Docs\",\n                \"command\": \"docs\"\n            }]\n        }]\n    }]\n}\n"
            },
            {
                "name": "EMegaMenu",
                "title": "PrimeMegaMenuCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEMegaMenu {\n    width: 520\n    columnWidth: 240\n    model: [{\n        \"label\": ELocale.texts.DemoWorkspace,\n        \"children\": [{\n            \"label\": ELocale.texts.Design,\n            \"children\": [{\n                \"label\": \"Assets\",\n                \"command\": \"assets\"\n            }, {\n                \"label\": \"Themes\",\n                \"command\": \"themes\"\n            }]\n        }, {\n            \"label\": ELocale.texts.DemoDevelop,\n            \"children\": [{\n                \"label\": \"Code\",\n                \"command\": \"code\"\n            }, {\n                \"label\": \"Build\",\n                \"command\": \"build\"\n            }]\n        }]\n    }, {\n        \"label\": ELocale.texts.DemoHelp,\n        \"children\": [{\n            \"label\": \"Learn\",\n            \"children\": [{\n                \"label\": \"Docs\",\n                \"command\": \"docs\"\n            }]\n        }]\n    }]\n}\n"
            },
            {
                "name": "EMegaMenu",
                "title": "PrimeMegaMenuCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEMegaMenu {\n    width: 520\n    model: [{\n        \"label\": ELocale.texts.DemoWorkspace,\n        \"children\": [{\n            \"label\": ELocale.texts.Design,\n            \"children\": [{\n                \"label\": \"Assets\",\n                \"command\": \"assets\"\n            }, {\n                \"label\": \"Themes\",\n                \"command\": \"themes\"\n            }]\n        }, {\n            \"label\": ELocale.texts.DemoDevelop,\n            \"children\": [{\n                \"label\": \"Code\",\n                \"command\": \"code\"\n            }, {\n                \"label\": \"Build\",\n                \"command\": \"build\"\n            }]\n        }]\n    }, {\n        \"label\": ELocale.texts.DemoHelp,\n        \"children\": [{\n            \"label\": \"Learn\",\n            \"children\": [{\n                \"label\": \"Docs\",\n                \"command\": \"docs\"\n            }]\n        }]\n    }]\n\n    onCommand: function(command, item) { sampleFeedback.open(String(command)) }\n\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Success\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            },
            {
                "name": "EMegaMenu",
                "title": "PrimeMegaMenuCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEMegaMenu {\n    width: 520\n    enabled: false\n    model: [{\n        \"label\": ELocale.texts.DemoWorkspace,\n        \"children\": [{\n            \"label\": ELocale.texts.Design,\n            \"children\": [{\n                \"label\": \"Assets\",\n                \"command\": \"assets\"\n            }, {\n                \"label\": \"Themes\",\n                \"command\": \"themes\"\n            }]\n        }, {\n            \"label\": ELocale.texts.DemoDevelop,\n            \"children\": [{\n                \"label\": \"Code\",\n                \"command\": \"code\"\n            }, {\n                \"label\": \"Build\",\n                \"command\": \"build\"\n            }]\n        }]\n    }, {\n        \"label\": ELocale.texts.DemoHelp,\n        \"children\": [{\n            \"label\": \"Learn\",\n            \"children\": [{\n                \"label\": \"Docs\",\n                \"command\": \"docs\"\n            }]\n        }]\n    }]\n}\n"
            }
        ]
    },
    "ESidebar": {
        "name": "ESidebar",
        "cases": [
            {
                "name": "ESidebar",
                "title": "PrimeSidebarCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nESidebar {\n    height: 300\n    responsive: false\n    title: ELocale.texts.DemoWorkspace\n    model: [{\n        \"index\": \"home\",\n        \"text\": ELocale.texts.DemoHome,\n        \"iconSource\": EIcons.HOUSE\n    }, {\n        \"index\": \"files\",\n        \"text\": ELocale.texts.DemoFiles,\n        \"iconSource\": EIcons.FOLDER\n    }, {\n        \"index\": \"settings\",\n        \"text\": ELocale.texts.DemoSettings,\n        \"iconSource\": EIcons.GEAR\n    }]\n}\n"
            },
            {
                "name": "ESidebar",
                "title": "PrimeSidebarCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nESidebar {\n    height: 300\n    collapsed: true\n    responsive: false\n    title: ELocale.texts.DemoWorkspace\n    model: [{\n        \"index\": \"home\",\n        \"text\": ELocale.texts.DemoHome,\n        \"iconSource\": EIcons.HOUSE\n    }, {\n        \"index\": \"files\",\n        \"text\": ELocale.texts.DemoFiles,\n        \"iconSource\": EIcons.FOLDER\n    }, {\n        \"index\": \"settings\",\n        \"text\": ELocale.texts.DemoSettings,\n        \"iconSource\": EIcons.GEAR\n    }]\n}\n"
            },
            {
                "name": "ESidebar",
                "title": "PrimeSidebarCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nESidebar {\n    height: 300\n    collapsed: true\n    openOnHover: true\n    responsive: false\n    title: ELocale.texts.DemoWorkspace\n    model: [{\n        \"index\": \"home\",\n        \"text\": ELocale.texts.DemoHome,\n        \"iconSource\": EIcons.HOUSE\n    }, {\n        \"index\": \"files\",\n        \"text\": ELocale.texts.DemoFiles,\n        \"iconSource\": EIcons.FOLDER\n    }, {\n        \"index\": \"settings\",\n        \"text\": ELocale.texts.DemoSettings,\n        \"iconSource\": EIcons.GEAR\n    }]\n}\n"
            },
            {
                "name": "ESidebar",
                "title": "PrimeSidebarCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nESidebar {\n    height: 300\n    responsive: false\n    title: ELocale.texts.DemoWorkspace\n    variant: \"floating\"\n    model: [{\n        \"index\": \"home\",\n        \"text\": ELocale.texts.DemoHome,\n        \"iconSource\": EIcons.HOUSE\n    }, {\n        \"index\": \"files\",\n        \"text\": ELocale.texts.DemoFiles,\n        \"iconSource\": EIcons.FOLDER\n    }, {\n        \"index\": \"settings\",\n        \"text\": ELocale.texts.DemoSettings,\n        \"iconSource\": EIcons.GEAR\n    }]\n}\n"
            },
            {
                "name": "ESidebar",
                "title": "PrimeSidebarCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nItem {\n    height: 60\n    width: 420\n\n    EButton {\n        text: \"Open navigation\"\n\n        onClicked: navigation.open = true\n    }\n    ESidebar {\n        id: navigation\n\n        open: false\n        mode: \"offcanvas\"\n        responsive: false\n        title: ELocale.texts.DemoWorkspace\n        model: [{index: \"home\", text: ELocale.texts.DemoHome, iconSource: EIcons.HOUSE}, {index: \"files\", text: ELocale.texts.DemoFiles, iconSource: EIcons.FOLDER}, {index: \"settings\", text: ELocale.texts.DemoSettings, iconSource: EIcons.GEAR}]\n    }\n}\n"
            }
        ]
    },
    "EChip": {
        "name": "EChip",
        "cases": [
            {
                "name": "EChip",
                "title": "PrimeChipCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nRow {\n    spacing: 12\n\n    EChip {\n        text: \"EUI\"\n    }\n}\n"
            },
            {
                "name": "EChip",
                "title": "PrimeChipCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nRow {\n    spacing: 12\n\n    EChip {\n        text: \"EUI\"\n        iconSource: EIcons.HOUSE\n    }\n}\n"
            },
            {
                "name": "EChip",
                "title": "PrimeChipCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nRow {\n    spacing: 12\n\n    EChip {\n        text: \"EUI\"\n        avatarSource: \"qrc:/example/images/gallery/avatar-01.jpg\"\n    }\n}\n"
            },
            {
                "name": "EChip",
                "title": "PrimeChipCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nRow {\n    spacing: 12\n\n    EChip {\n        text: \"EUI\"\n        closable: true\n\n        onClosed: visible = false\n    }\n}\n"
            },
            {
                "name": "EChip",
                "title": "PrimeChipCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nRow {\n    spacing: 12\n\n    EChip {\n        text: \"EUI\"\n        size: EStyle.Large\n        styleType: EStyle.Success\n    }\n}\n"
            }
        ]
    },
    "EDeferred": {
        "name": "EDeferred",
        "cases": [
            {
                "name": "EDeferred",
                "title": "PrimeDeferredCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nFlickable {\n    id: viewport\n\n    clip: true\n    width: 340\n    height: 180\n    contentHeight: 500\n\n    Rectangle {\n        y: 0\n        width: 320\n        height: 100\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoScrollDown\n            anchors.centerIn: parent\n        }\n    }\n    EDeferred {\n        y: 240\n        width: 300\n        height: 100\n\n        EText {\n            padding: 20\n            text: ELocale.texts.DemoLoadedInViewport\n        }\n    }\n}\n"
            },
            {
                "name": "EDeferred",
                "title": "PrimeDeferredCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nFlickable {\n    id: viewport\n\n    clip: true\n    width: 340\n    height: 180\n    contentHeight: 500\n\n    Rectangle {\n        y: 0\n        width: 320\n        height: 100\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoScrollDown\n            anchors.centerIn: parent\n        }\n    }\n    EDeferred {\n        y: 240\n        width: 300\n        height: 100\n        once: false\n\n        EText {\n            padding: 20\n            text: ELocale.texts.DemoLoadedInViewport\n        }\n    }\n}\n"
            },
            {
                "name": "EDeferred",
                "title": "PrimeDeferredCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nFlickable {\n    id: viewport\n\n    clip: true\n    width: 340\n    height: 180\n    contentHeight: 500\n\n    Rectangle {\n        y: 0\n        width: 320\n        height: 100\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoScrollDown\n            anchors.centerIn: parent\n        }\n    }\n    EDeferred {\n        y: 240\n        once: true\n        width: 300\n        height: 100\n\n        EText {\n            padding: 20\n            text: ELocale.texts.DemoLoadedInViewport\n        }\n    }\n}\n"
            },
            {
                "name": "EDeferred",
                "title": "PrimeDeferredCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nFlickable {\n    id: viewport\n\n    clip: true\n    width: 340\n    height: 180\n    contentHeight: 500\n\n    Rectangle {\n        y: 0\n        width: 320\n        height: 100\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoScrollDown\n            anchors.centerIn: parent\n        }\n    }\n    EDeferred {\n        y: 240\n        width: 300\n        height: 100\n        viewport: viewport\n\n        EText {\n            padding: 20\n            text: ELocale.texts.DemoLoadedInViewport\n        }\n    }\n}\n"
            },
            {
                "name": "EDeferred",
                "title": "PrimeDeferredCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nFlickable {\n    id: viewport\n\n    clip: true\n    width: 340\n    height: 180\n    contentHeight: 500\n\n    Rectangle {\n        y: 0\n        width: 320\n        height: 100\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoScrollDown\n            anchors.centerIn: parent\n        }\n    }\n    EDeferred {\n        y: 240\n        margin: 80\n        width: 300\n        height: 100\n\n        EText {\n            padding: 20\n            text: ELocale.texts.DemoLoadedInViewport\n        }\n    }\n}\n"
            }
        ]
    },
    "EAnimateOnScroll": {
        "name": "EAnimateOnScroll",
        "cases": [
            {
                "name": "EAnimateOnScroll",
                "title": "PrimeAnimateOnScrollCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nFlickable {\n    id: viewport\n\n    clip: true\n    width: 340\n    height: 180\n    contentHeight: 500\n\n    Rectangle {\n        y: 0\n        width: 320\n        height: 100\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoScrollDown\n            anchors.centerIn: parent\n        }\n    }\n    EAnimateOnScroll {\n        y: 240\n        width: 300\n        height: 100\n\n        ERectangle {\n            radius: 8\n            height: 90\n            width: 280\n            color: \"#409eff\"\n\n            EText {\n                color: \"white\"\n                anchors.centerIn: parent\n                text: ELocale.texts.DemoScrollAnimation\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EAnimateOnScroll",
                "title": "PrimeAnimateOnScrollCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nFlickable {\n    id: viewport\n\n    clip: true\n    width: 340\n    height: 180\n    contentHeight: 500\n\n    Rectangle {\n        y: 0\n        width: 320\n        height: 100\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoScrollDown\n            anchors.centerIn: parent\n        }\n    }\n    EAnimateOnScroll {\n        y: 240\n        width: 300\n        height: 100\n        once: false\n\n        ERectangle {\n            radius: 8\n            height: 90\n            width: 280\n            color: \"#409eff\"\n\n            EText {\n                color: \"white\"\n                anchors.centerIn: parent\n                text: ELocale.texts.DemoScrollAnimation\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EAnimateOnScroll",
                "title": "PrimeAnimateOnScrollCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nFlickable {\n    id: viewport\n\n    clip: true\n    width: 340\n    height: 180\n    contentHeight: 500\n\n    Rectangle {\n        y: 0\n        width: 320\n        height: 100\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoScrollDown\n            anchors.centerIn: parent\n        }\n    }\n    EAnimateOnScroll {\n        y: 240\n        once: true\n        width: 300\n        height: 100\n\n        ERectangle {\n            radius: 8\n            height: 90\n            width: 280\n            color: \"#409eff\"\n\n            EText {\n                color: \"white\"\n                anchors.centerIn: parent\n                text: ELocale.texts.DemoScrollAnimation\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EAnimateOnScroll",
                "title": "PrimeAnimateOnScrollCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nFlickable {\n    id: viewport\n\n    clip: true\n    width: 340\n    height: 180\n    contentHeight: 500\n\n    Rectangle {\n        y: 0\n        width: 320\n        height: 100\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoScrollDown\n            anchors.centerIn: parent\n        }\n    }\n    EAnimateOnScroll {\n        y: 240\n        width: 300\n        height: 100\n        viewport: viewport\n\n        ERectangle {\n            radius: 8\n            height: 90\n            width: 280\n            color: \"#409eff\"\n\n            EText {\n                color: \"white\"\n                anchors.centerIn: parent\n                text: ELocale.texts.DemoScrollAnimation\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EAnimateOnScroll",
                "title": "PrimeAnimateOnScrollCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nFlickable {\n    id: viewport\n\n    clip: true\n    width: 340\n    height: 180\n    contentHeight: 500\n\n    Rectangle {\n        y: 0\n        width: 320\n        height: 100\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoScrollDown\n            anchors.centerIn: parent\n        }\n    }\n    EAnimateOnScroll {\n        y: 240\n        width: 300\n        height: 100\n        duration: 600\n        enterEffect: \"slideInUp\"\n\n        ERectangle {\n            radius: 8\n            height: 90\n            width: 280\n            color: \"#409eff\"\n\n            EText {\n                color: \"white\"\n                anchors.centerIn: parent\n                text: ELocale.texts.DemoScrollAnimation\n            }\n        }\n    }\n}\n"
            }
        ]
    },
    "ERipple": {
        "name": "ERipple",
        "cases": [
            {
                "name": "ERipple",
                "title": "PrimeRippleCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nERipple {\n    height: 80\n    width: 280\n\n    ERectangle {\n        radius: 8\n        anchors.fill: parent\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoClickAnywhere\n            anchors.centerIn: parent\n        }\n    }\n}\n"
            },
            {
                "name": "ERipple",
                "title": "PrimeRippleCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nERipple {\n    height: 80\n    width: 280\n    duration: 900\n\n    ERectangle {\n        radius: 8\n        anchors.fill: parent\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoClickAnywhere\n            anchors.centerIn: parent\n        }\n    }\n}\n"
            },
            {
                "name": "ERipple",
                "title": "PrimeRippleCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nERipple {\n    height: 80\n    width: 280\n    color: \"#67c23a\"\n\n    ERectangle {\n        radius: 8\n        anchors.fill: parent\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoClickAnywhere\n            anchors.centerIn: parent\n        }\n    }\n}\n"
            },
            {
                "name": "ERipple",
                "title": "PrimeRippleCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nERipple {\n    height: 48\n    width: 180\n\n    ERectangle {\n        radius: 8\n        anchors.fill: parent\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoClickAnywhere\n            anchors.centerIn: parent\n        }\n    }\n}\n"
            },
            {
                "name": "ERipple",
                "title": "PrimeRippleCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nERipple {\n    height: 80\n    width: 280\n    enabled: false\n\n    ERectangle {\n        radius: 8\n        anchors.fill: parent\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            text: ELocale.texts.DemoClickAnywhere\n            anchors.centerIn: parent\n        }\n    }\n}\n"
            }
        ]
    },
    "EFocusTrap": {
        "name": "EFocusTrap",
        "cases": [
            {
                "name": "EFocusTrap",
                "title": "PrimeFocusTrapCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFocusTrap {\n    width: 420\n    height: 110\n\n    Column {\n        spacing: 10\n\n        EText {\n            text: \"Tab / Shift+Tab\"\n        }\n        Row {\n            spacing: 10\n\n            EInput {\n                width: 180\n                placeholderText: ELocale.texts.DemoFocusHere\n            }\n            EButton {\n                text: ELocale.texts.Next\n            }\n            EButton {\n                text: ELocale.texts.DemoLast\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EFocusTrap",
                "title": "PrimeFocusTrapCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFocusTrap {\n    width: 420\n    height: 110\n\n    Column {\n        spacing: 10\n\n        EText {\n            text: \"Shift+Tab: move backwards\"\n        }\n        Row {\n            spacing: 10\n\n            EInput {\n                width: 180\n                placeholderText: ELocale.texts.DemoFocusHere\n            }\n            EButton {\n                text: \"Previous\"\n            }\n            EButton {\n                text: ELocale.texts.DemoLast\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EFocusTrap",
                "title": "PrimeFocusTrapCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFocusTrap {\n    width: 420\n    height: 110\n    active: false\n\n    Column {\n        spacing: 10\n\n        EText {\n            text: \"Tab / Shift+Tab\"\n        }\n        Row {\n            spacing: 10\n\n            EInput {\n                width: 180\n                placeholderText: ELocale.texts.DemoFocusHere\n            }\n            EButton {\n                text: ELocale.texts.Next\n            }\n            EButton {\n                text: ELocale.texts.DemoLast\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EFocusTrap",
                "title": "PrimeFocusTrapCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFocusTrap {\n    width: 420\n    height: 110\n    enabled: false\n\n    Column {\n        spacing: 10\n\n        EText {\n            text: \"Tab / Shift+Tab\"\n        }\n        Row {\n            spacing: 10\n\n            EInput {\n                width: 180\n                placeholderText: ELocale.texts.DemoFocusHere\n            }\n            EButton {\n                text: ELocale.texts.Next\n            }\n            EButton {\n                text: ELocale.texts.DemoLast\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EFocusTrap",
                "title": "PrimeFocusTrapCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 16\n\n    EFocusTrap {\n        height: 50\n        width: 420\n\n        Row {\n            spacing: 12\n\n            EInput {\n                width: 180\n                placeholderText: \"First region\"\n            }\n            EButton { text: \"First region action\" }\n        }\n    }\n    EFocusTrap {\n        height: 50\n        width: 420\n\n        Row {\n            spacing: 12\n\n            EInput {\n                width: 180\n                placeholderText: \"Second region\"\n            }\n            EButton { text: \"Second region action\" }\n        }\n    }\n}\n"
            }
        ]
    },
    "EDialogService": {
        "name": "EDialogService",
        "cases": [
            {
                "name": "EDialogService",
                "title": "PrimeDialogServiceCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nItem {\n    height: 50\n    width: 420\n\n    EButton {\n        text: ELocale.texts.OpenDialog\n\n        onClicked: dialogs.open(content, {\n            \"greeting\": ELocale.texts.PrimeDialogServiceCase1\n        }, {\n            \"title\": ELocale.texts.DemoServiceDialog,\n            \"onClose\": function(value, accepted) {\n                sampleFeedback.open(accepted ? JSON.stringify(value) : ELocale.texts.DemoCancelled)\n            }\n        })\n    }\n    EDialogService {\n        id: dialogs\n    }\n    Component {\n        id: content\n\n        Column {\n            property var dialogRef\n            property string greeting: ELocale.texts.DemoGreeting\n\n            spacing: 12\n\n            EText {\n                text: parent.greeting\n            }\n            EButton {\n                text: ELocale.texts.DemoReturnResult\n\n                onClicked: parent.dialogRef.resolve({\n                    \"saved\": true\n                })\n            }\n        }\n    }\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Info\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            },
            {
                "name": "EDialogService",
                "title": "PrimeDialogServiceCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nItem {\n    height: 50\n    width: 420\n\n    EButton {\n        text: ELocale.texts.OpenDialog\n\n        onClicked: dialogs.open(content, {\n            \"greeting\": \"Parameters: EUI\"\n        }, {\n            \"title\": ELocale.texts.DemoServiceDialog,\n            \"onClose\": function(value, accepted) {\n                sampleFeedback.open(accepted ? JSON.stringify(value) : ELocale.texts.DemoCancelled)\n            }\n        })\n    }\n    EDialogService {\n        id: dialogs\n    }\n    Component {\n        id: content\n\n        Column {\n            property var dialogRef\n            property string greeting: ELocale.texts.DemoGreeting\n\n            spacing: 12\n\n            EText {\n                text: parent.greeting\n            }\n            EButton {\n                text: ELocale.texts.DemoReturnResult\n\n                onClicked: parent.dialogRef.resolve({\n                    \"saved\": true\n                })\n            }\n        }\n    }\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Info\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            },
            {
                "name": "EDialogService",
                "title": "PrimeDialogServiceCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nItem {\n    height: 50\n    width: 420\n\n    EButton {\n        text: ELocale.texts.OpenDialog\n\n        onClicked: dialogs.open(content, {\n            \"greeting\": ELocale.texts.PrimeDialogServiceCase1\n        }, {\n            \"title\": ELocale.texts.DemoServiceDialog,\n            \"onClose\": function(value, accepted) {\n                sampleFeedback.open(accepted ? JSON.stringify(value) : ELocale.texts.DemoCancelled)\n            }\n        })\n    }\n    EDialogService {\n        id: dialogs\n    }\n    Component {\n        id: content\n\n        Column {\n            property var dialogRef\n            property string greeting: ELocale.texts.DemoGreeting\n\n            spacing: 12\n\n            EText {\n                text: parent.greeting\n            }\n            EButton {\n                text: ELocale.texts.DemoReturnResult\n\n                onClicked: parent.dialogRef.resolve({\n                    \"saved\": true, \"name\": \"EUI\", \"count\": 3\n                })\n            }\n        }\n    }\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Info\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            },
            {
                "name": "EDialogService",
                "title": "PrimeDialogServiceCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nItem {\n    height: 50\n    width: 420\n\n    EButton {\n        text: ELocale.texts.OpenDialog\n\n        onClicked: dialogs.open(content, {\n            \"greeting\": ELocale.texts.PrimeDialogServiceCase1\n        }, {\n            \"title\": ELocale.texts.DemoServiceDialog,\n            \"onClose\": function(value, accepted) {\n                sampleFeedback.open(accepted ? JSON.stringify(value) : ELocale.texts.DemoCancelled)\n            }\n        })\n    }\n    EDialogService {\n        id: dialogs\n    }\n    Component {\n        id: content\n\n        Column {\n            property var dialogRef\n            property string greeting: ELocale.texts.DemoGreeting\n\n            spacing: 12\n\n            EText {\n                text: parent.greeting\n            }\n            EButton {\n                text: \"Cancel dialog\"\n\n                onClicked: parent.dialogRef.reject()\n            }\n        }\n    }\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Info\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            },
            {
                "name": "EDialogService",
                "title": "PrimeDialogServiceCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nItem {\n    height: 50\n    width: 520\n\n    EButton {\n        text: ELocale.texts.OpenDialog\n\n        onClicked: dialogs.open(content, {\n            \"greeting\": ELocale.texts.PrimeDialogServiceCase1\n        }, {\n            \"title\": \"Multiple dialogs\", \"width\": 360,\n            \"onClose\": function(value, accepted) {\n                sampleFeedback.open(accepted ? JSON.stringify(value) : ELocale.texts.DemoCancelled)\n            }\n        })\n    }\n    EDialogService {\n        id: dialogs\n    }\n    Component {\n        id: content\n\n        Column {\n            property var dialogRef\n            property string greeting: ELocale.texts.DemoGreeting\n\n            spacing: 12\n\n            EText {\n                text: parent.greeting\n            }\n            EButton {\n                text: ELocale.texts.DemoReturnResult\n\n                onClicked: parent.dialogRef.resolve({\n                    \"saved\": true\n                })\n            }\n        }\n    }\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Info\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            }
        ]
    },
    "EDynamicDialog": {
        "name": "EDynamicDialog",
        "cases": [
            {
                "name": "EDynamicDialog",
                "title": "PrimeDynamicDialogCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nItem {\n    height: 50\n    width: 420\n\n    EButton {\n        text: ELocale.texts.OpenDialog\n\n        onClicked: dialog.openComponent(content, {\n            \"greeting\": ELocale.texts.PrimeDialogServiceCase1\n        })\n    }\n    EDynamicDialog {\n        id: dialog\n\n        title: ELocale.texts.DemoDynamicDialog\n\n        onFinished: function(result, accepted) { sampleFeedback.open(accepted ? JSON.stringify(result) : ELocale.texts.DemoCancelled) }\n    }\n    Component {\n        id: content\n\n        Column {\n            property var dialogRef\n            property string greeting: ELocale.texts.DemoGreeting\n\n            spacing: 12\n\n            EText {\n                text: parent.greeting\n            }\n            EButton {\n                text: ELocale.texts.DemoReturnResult\n\n                onClicked: parent.dialogRef.resolve({\n                    \"saved\": true\n                })\n            }\n        }\n    }\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Info\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            },
            {
                "name": "EDynamicDialog",
                "title": "PrimeDynamicDialogCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nItem {\n    height: 50\n    width: 420\n\n    EButton {\n        text: ELocale.texts.OpenDialog\n\n        onClicked: dialog.openComponent(content, {\n            \"greeting\": \"Parameters: EUI\"\n        })\n    }\n    EDynamicDialog {\n        id: dialog\n\n        title: ELocale.texts.DemoDynamicDialog\n\n        onFinished: function(result, accepted) { sampleFeedback.open(accepted ? JSON.stringify(result) : ELocale.texts.DemoCancelled) }\n    }\n    Component {\n        id: content\n\n        Column {\n            property var dialogRef\n            property string greeting: ELocale.texts.DemoGreeting\n\n            spacing: 12\n\n            EText {\n                text: parent.greeting\n            }\n            EButton {\n                text: ELocale.texts.DemoReturnResult\n\n                onClicked: parent.dialogRef.resolve({\n                    \"saved\": true\n                })\n            }\n        }\n    }\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Info\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            },
            {
                "name": "EDynamicDialog",
                "title": "PrimeDynamicDialogCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nItem {\n    height: 50\n    width: 420\n\n    EButton {\n        text: ELocale.texts.OpenDialog\n\n        onClicked: dialog.openComponent(content, {\n            \"greeting\": ELocale.texts.PrimeDialogServiceCase1\n        })\n    }\n    EDynamicDialog {\n        id: dialog\n\n        title: ELocale.texts.DemoDynamicDialog\n\n        onFinished: function(result, accepted) { sampleFeedback.open(accepted ? JSON.stringify(result) : ELocale.texts.DemoCancelled) }\n    }\n    Component {\n        id: content\n\n        Column {\n            property var dialogRef\n            property string greeting: ELocale.texts.DemoGreeting\n\n            spacing: 12\n\n            EText {\n                text: parent.greeting\n            }\n            EButton {\n                text: ELocale.texts.DemoReturnResult\n\n                onClicked: parent.dialogRef.resolve({\n                    \"saved\": true, \"name\": \"EUI\", \"count\": 3\n                })\n            }\n        }\n    }\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Info\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            },
            {
                "name": "EDynamicDialog",
                "title": "PrimeDynamicDialogCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nItem {\n    height: 50\n    width: 420\n\n    EButton {\n        text: ELocale.texts.OpenDialog\n\n        onClicked: dialog.openComponent(content, {\n            \"greeting\": ELocale.texts.PrimeDialogServiceCase1\n        })\n    }\n    EDynamicDialog {\n        id: dialog\n\n        title: ELocale.texts.DemoDynamicDialog\n\n        onFinished: function(result, accepted) { sampleFeedback.open(accepted ? JSON.stringify(result) : ELocale.texts.DemoCancelled) }\n    }\n    Component {\n        id: content\n\n        Column {\n            property var dialogRef\n            property string greeting: ELocale.texts.DemoGreeting\n\n            spacing: 12\n\n            EText {\n                text: parent.greeting\n            }\n            EButton {\n                text: \"Cancel dialog\"\n\n                onClicked: parent.dialogRef.reject()\n            }\n        }\n    }\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Info\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            },
            {
                "name": "EDynamicDialog",
                "title": "PrimeDynamicDialogCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nItem {\n    height: 50\n    width: 420\n\n    EButton {\n        text: ELocale.texts.OpenDialog\n\n        onClicked: dialog.openComponent(content, {\n            \"greeting\": ELocale.texts.PrimeDialogServiceCase1\n        })\n    }\n    EDynamicDialog {\n        id: dialog\n\n        destroyOnClose: false\n        title: ELocale.texts.DemoDynamicDialog\n\n        onFinished: function(result, accepted) { sampleFeedback.open(accepted ? JSON.stringify(result) : ELocale.texts.DemoCancelled) }\n    }\n    Component {\n        id: content\n\n        Column {\n            property var dialogRef\n            property string greeting: ELocale.texts.DemoGreeting\n\n            spacing: 12\n\n            EText {\n                text: parent.greeting\n            }\n            EButton {\n                text: ELocale.texts.DemoReturnResult\n\n                onClicked: parent.dialogRef.resolve({\n                    \"saved\": true\n                })\n            }\n        }\n    }\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Info\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            }
        ]
    },
    "EScheduler": {
        "name": "EScheduler",
        "cases": [
            {
                "name": "EScheduler",
                "title": "PrimeSchedulerCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEScheduler {\n    height: 500\n    date: new Date(2026, 9, 15)\n    width: Math.min(860, parent.width)\n    events: [{\n        \"key\": \"design\",\n        \"title\": ELocale.texts.DemoDesignReview,\n        \"start\": new Date(2026, 9, 15, 9),\n        \"end\": new Date(2026, 9, 15, 10)\n    }, {\n        \"key\": \"release\",\n        \"title\": ELocale.texts.DemoRelease,\n        \"start\": new Date(2026, 9, 16),\n        \"end\": new Date(2026, 9, 18),\n        \"allDay\": true,\n        \"color\": \"#67c23a\"\n    }]\n}\n"
            },
            {
                "name": "EScheduler",
                "title": "PrimeSchedulerCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEScheduler {\n    height: 500\n    view: \"week\"\n    date: new Date(2026, 9, 15)\n    width: Math.min(860, parent.width)\n    events: [{\n        \"key\": \"design\",\n        \"title\": ELocale.texts.DemoDesignReview,\n        \"start\": new Date(2026, 9, 15, 9),\n        \"end\": new Date(2026, 9, 15, 10)\n    }, {\n        \"key\": \"release\",\n        \"title\": ELocale.texts.DemoRelease,\n        \"start\": new Date(2026, 9, 16),\n        \"end\": new Date(2026, 9, 18),\n        \"allDay\": true,\n        \"color\": \"#67c23a\"\n    }]\n}\n"
            },
            {
                "name": "EScheduler",
                "title": "PrimeSchedulerCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEScheduler {\n    height: 500\n    view: \"day\"\n    date: new Date(2026, 9, 15)\n    width: Math.min(860, parent.width)\n    events: [{\n        \"key\": \"design\",\n        \"title\": ELocale.texts.DemoDesignReview,\n        \"start\": new Date(2026, 9, 15, 9),\n        \"end\": new Date(2026, 9, 15, 10)\n    }, {\n        \"key\": \"release\",\n        \"title\": ELocale.texts.DemoRelease,\n        \"start\": new Date(2026, 9, 16),\n        \"end\": new Date(2026, 9, 18),\n        \"allDay\": true,\n        \"color\": \"#67c23a\"\n    }]\n}\n"
            },
            {
                "name": "EScheduler",
                "title": "PrimeSchedulerCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEScheduler {\n    height: 500\n    date: new Date(2026, 9, 15)\n    width: Math.min(860, parent.width)\n    events: [{\n        \"key\": \"design\",\n        \"title\": ELocale.texts.DemoDesignReview,\n        \"start\": new Date(2026, 9, 15, 9),\n        \"end\": new Date(2026, 9, 15, 10)\n    }, {\n        \"key\": \"release\",\n        \"title\": ELocale.texts.DemoRelease,\n        \"start\": new Date(2026, 9, 16),\n        \"end\": new Date(2026, 9, 18),\n        \"allDay\": true,\n        \"color\": \"#67c23a\"\n    }]\n\n    onEventClicked: function(event) { sampleFeedback.open(event.title) }\n    onSlotClicked: function(date) { sampleFeedback.open(Qt.formatDate(date, \"yyyy-MM-dd\")) }\n\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Info\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            },
            {
                "name": "EScheduler",
                "title": "PrimeSchedulerCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEScheduler {\n    height: 500\n    readOnly: true\n    date: new Date(2026, 9, 15)\n    width: Math.min(860, parent.width)\n    events: [{\n        \"key\": \"design\",\n        \"title\": ELocale.texts.DemoDesignReview,\n        \"start\": new Date(2026, 9, 15, 9),\n        \"end\": new Date(2026, 9, 15, 10)\n    }, {\n        \"key\": \"release\",\n        \"title\": ELocale.texts.DemoRelease,\n        \"start\": new Date(2026, 9, 16),\n        \"end\": new Date(2026, 9, 18),\n        \"allDay\": true,\n        \"color\": \"#67c23a\"\n    }]\n}\n"
            }
        ]
    },
    "ETaskBoard": {
        "name": "ETaskBoard",
        "cases": [
            {
                "name": "ETaskBoard",
                "title": "PrimeTaskBoardCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETaskBoard {\n    height: 310\n    width: Math.min(860, parent.width)\n    tasks: [{\n        \"key\": 1,\n        \"title\": ELocale.texts.TaskDesignComponents,\n        \"status\": \"todo\"\n    }, {\n        \"key\": 2,\n        \"title\": ELocale.texts.TaskImplementInteractions,\n        \"status\": \"doing\"\n    }, {\n        \"key\": 3,\n        \"title\": ELocale.texts.TaskWriteTests,\n        \"status\": \"todo\"\n    }, {\n        \"key\": 4,\n        \"title\": ELocale.texts.TaskDocumentApi,\n        \"status\": \"done\"\n    }]\n}\n"
            },
            {
                "name": "ETaskBoard",
                "title": "PrimeTaskBoardCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETaskBoard {\n    height: 310\n    filterable: true\n    width: Math.min(860, parent.width)\n    tasks: [{\n        \"key\": 1,\n        \"title\": ELocale.texts.TaskDesignComponents,\n        \"status\": \"todo\"\n    }, {\n        \"key\": 2,\n        \"title\": ELocale.texts.TaskImplementInteractions,\n        \"status\": \"doing\"\n    }, {\n        \"key\": 3,\n        \"title\": ELocale.texts.TaskWriteTests,\n        \"status\": \"todo\"\n    }, {\n        \"key\": 4,\n        \"title\": ELocale.texts.TaskDocumentApi,\n        \"status\": \"done\"\n    }]\n}\n"
            },
            {
                "name": "ETaskBoard",
                "title": "PrimeTaskBoardCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETaskBoard {\n    height: 310\n    width: Math.min(860, parent.width)\n    columns: [{\n        \"key\": \"todo\",\n        \"title\": ELocale.texts.TaskTodo\n    }, {\n        \"key\": \"doing\",\n        \"title\": ELocale.texts.TaskDoing,\n        \"limit\": 1\n    }, {\n        \"key\": \"done\",\n        \"title\": ELocale.texts.TaskDone\n    }]\n    tasks: [{\n        \"key\": 1,\n        \"title\": ELocale.texts.TaskDesignComponents,\n        \"status\": \"todo\"\n    }, {\n        \"key\": 2,\n        \"title\": ELocale.texts.TaskImplementInteractions,\n        \"status\": \"doing\"\n    }, {\n        \"key\": 3,\n        \"title\": ELocale.texts.TaskWriteTests,\n        \"status\": \"todo\"\n    }, {\n        \"key\": 4,\n        \"title\": ELocale.texts.TaskDocumentApi,\n        \"status\": \"done\"\n    }]\n}\n"
            },
            {
                "name": "ETaskBoard",
                "title": "PrimeTaskBoardCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETaskBoard {\n    height: 310\n    width: Math.min(860, parent.width)\n    cardDelegate: EText {\n        wrapMode: Text.Wrap\n        text: \"#\" + parent.taskData.key + \"  \" + parent.taskData.title\n    }\n    tasks: [{\n        \"key\": 1,\n        \"title\": ELocale.texts.TaskDesignComponents,\n        \"status\": \"todo\"\n    }, {\n        \"key\": 2,\n        \"title\": ELocale.texts.TaskImplementInteractions,\n        \"status\": \"doing\"\n    }, {\n        \"key\": 3,\n        \"title\": ELocale.texts.TaskWriteTests,\n        \"status\": \"todo\"\n    }, {\n        \"key\": 4,\n        \"title\": ELocale.texts.TaskDocumentApi,\n        \"status\": \"done\"\n    }]\n}\n"
            },
            {
                "name": "ETaskBoard",
                "title": "PrimeTaskBoardCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETaskBoard {\n    height: 310\n    readOnly: true\n    width: Math.min(860, parent.width)\n    tasks: [{\n        \"key\": 1,\n        \"title\": ELocale.texts.TaskDesignComponents,\n        \"status\": \"todo\"\n    }, {\n        \"key\": 2,\n        \"title\": ELocale.texts.TaskImplementInteractions,\n        \"status\": \"doing\"\n    }, {\n        \"key\": 3,\n        \"title\": ELocale.texts.TaskWriteTests,\n        \"status\": \"todo\"\n    }, {\n        \"key\": 4,\n        \"title\": ELocale.texts.TaskDocumentApi,\n        \"status\": \"done\"\n    }]\n}\n"
            },
            {
                "name": "ETaskBoard",
                "title": "DemoMoveGuard",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    ETaskBoard {\n        width: parent.width - 24\n        beforeMove: function(task, status) { return status !== \"done\" }\n        columns: [{key: \"todo\", title: \"Todo\"}, {key: \"doing\", title: \"Doing\", limit: 1},\n            {key: \"done\", title: \"Done\"}]\n        tasks: [\n            {key: \"a\", title: ELocale.texts.DesignSystem, status: \"todo\"},\n            {key: \"b\", title: ELocale.texts.DemoImplementComponents, status: \"doing\"},\n            {key: \"c\", title: ELocale.texts.DemoCreateProject, status: \"done\"}\n        ]\n    }\n    EText {\n        wrapMode: Text.WordWrap\n        width: parent.width - 24\n        text: ELocale.texts.DemoMoveHint\n    }\n}\n"
            },
            {
                "name": "ETaskBoard",
                "title": "DemoTaggedCards",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    ETaskBoard {\n        width: parent.width - 24\n        cardDelegate: Column {\n            readonly property var task: parent.taskData\n\n            spacing: 4\n\n            EText {\n                text: parent.task.title\n            }\n            ETag {\n                text: parent.task.status\n            }\n        }\n        tasks: [\n            {key: \"a\", title: ELocale.texts.DesignSystem, status: \"todo\"},\n            {key: \"b\", title: ELocale.texts.DemoImplementComponents, status: \"doing\"},\n            {key: \"c\", title: ELocale.texts.DemoCreateProject, status: \"done\"}\n        ]\n\n        onTaskClicked: function(task) { status.text = task.title }\n    }\n    EText {\n        id: status\n\n        width: parent.width - 24\n        height: Math.max(18, implicitHeight)\n    }\n}\n"
            }
        ]
    },
    "ETextEditor": {
        "name": "ETextEditor",
        "cases": [
            {
                "name": "ETextEditor",
                "title": "PrimeTextEditorCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETextEditor {\n    height: 260\n    width: Math.min(650, parent.width)\n    text: ELocale.texts.DemoEditorDocument\n}\n"
            },
            {
                "name": "ETextEditor",
                "title": "PrimeTextEditorCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETextEditor {\n    height: 260\n    readOnly: true\n    width: Math.min(650, parent.width)\n    text: ELocale.texts.DemoEditorDocument\n}\n"
            },
            {
                "name": "ETextEditor",
                "title": "PrimeTextEditorCase3",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETextEditor {\n    height: 260\n    showToolbar: false\n    width: Math.min(650, parent.width)\n    text: ELocale.texts.DemoEditorDocument\n}\n"
            },
            {
                "name": "ETextEditor",
                "title": "PrimeTextEditorCase4",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETextEditor {\n    height: 260\n    width: Math.min(650, parent.width)\n    text: ELocale.texts.DemoEditorDocument\n\n    Component.onCompleted: {\n        editor.select(0, 3)\n        applyFormat(\"color\", \"#409eff\")\n    }\n}\n"
            },
            {
                "name": "ETextEditor",
                "title": "PrimeTextEditorCase5",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETextEditor {\n    text: \"\"\n    height: 260\n    placeholderText: \"Start writing…\"\n    width: Math.min(650, parent.width)\n}\n"
            },
            {
                "name": "ETextEditor",
                "title": "DemoCharacterFormat",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    width: parent.width\n\n    ETextEditor {\n        height: 260\n        width: parent.width - 24\n        text: '<p><a href=\"https://www.qt.io\"><b><i style=\"font-size:16pt;color:#409eff\">'\n            + 'Qt Widgets</i></b></a> rich text</p>'\n\n        Component.onCompleted: editor.select(0, 10)\n    }\n}\n"
            },
            {
                "name": "ETextEditor",
                "title": "DemoParagraphFormat",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    width: parent.width\n\n    ETextEditor {\n        height: 260\n        width: parent.width - 24\n        text: '<ol style=\"text-align:left\"><li><p>Qt Widgets</p></li>'\n            + '<li><p>C++</p></li><li><p>EUI</p></li></ol>'\n    }\n}\n"
            },
            {
                "name": "ETextEditor",
                "title": "DemoEditHistory",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    ETextEditor {\n        id: rich\n\n        showToolbar: false\n        width: parent.width - 24\n        text: \"<p>Write <b>rich text</b> without the toolbar.</p>\"\n    }\n    EButton {\n        text: ELocale.texts.EditorUndo\n\n        onClicked: rich.undo()\n    }\n    EButton {\n        text: ELocale.texts.EditorRedo\n\n        onClicked: rich.redo()\n    }\n}\n"
            }
        ]
    },
    "EInput": {
        "name": "EInput",
        "cases": [
            {
                "name": "EInput",
                "title": "PrimeInputCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEInput {\n    width: 320\n    text: \"Eui2026!\"\n    showPassword: true\n    showPasswordStrength: true\n}\n"
            },
            {
                "name": "EInput",
                "title": "PrimeInputCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEInput {\n    width: 320\n    showPassword: true\n    showPasswordStrength: true\n    passwordRules: [{\n        \"label\": \"Minimum 12 characters\",\n        \"minLength\": 12\n    }, {\n        \"label\": \"At least one digit\",\n        \"pattern\": /[0-9]/\n    }]\n}\n"
            }
        ]
    },
    "ETransfer": {
        "name": "ETransfer",
        "cases": [
            {
                "name": "ETransfer",
                "title": "PrimeTransferCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETransfer {\n    value: [2, 3]\n    reorderable: true\n    width: Math.min(700, parent.width)\n    data: [{\n        \"key\": 1,\n        \"label\": \"Design\"\n    }, {\n        \"key\": 2,\n        \"label\": \"Develop\"\n    }, {\n        \"key\": 3,\n        \"label\": \"Review\"\n    }]\n}\n"
            },
            {
                "name": "ETransfer",
                "title": "PrimeTransferCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETransfer {\n    value: [3]\n    draggable: true\n    reorderable: true\n    width: Math.min(700, parent.width)\n    data: [{\n        \"key\": 1,\n        \"label\": \"Design\"\n    }, {\n        \"key\": 2,\n        \"label\": \"Develop\"\n    }, {\n        \"key\": 3,\n        \"label\": \"Review\"\n    }]\n}\n"
            }
        ]
    },
    "EDropdown": {
        "name": "EDropdown",
        "cases": [
            {
                "name": "EDropdown",
                "title": "PrimeDropdownCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEDropdown {\n    width: 420\n    height: 100\n    trigger: \"contextmenu\"\n    model: [{\n        \"label\": \"Copy\",\n        \"command\": \"copy\"\n    }, {\n        \"label\": \"Paste\",\n        \"command\": \"paste\"\n    }]\n\n    ERectangle {\n        anchors.fill: parent\n        color: EPaletteManager.ThemePalette.surfaceHover(ETheme.dark)\n\n        EText {\n            anchors.centerIn: parent\n            text: \"Right-click anywhere\"\n        }\n    }\n}\n"
            },
            {
                "name": "EDropdown",
                "title": "PrimeDropdownCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nItem {\n    height: 60\n    width: 420\n\n    EButton {\n        text: \"Open at (120, 40)\"\n\n        onClicked: menu.openAt(120, 40)\n    }\n    EDropdown {\n        id: menu\n\n        model: [{\n            \"label\": \"Action\",\n            \"command\": \"action\"\n        }]\n    }\n}\n"
            }
        ]
    },
    "EImage": {
        "name": "EImage",
        "cases": [
            {
                "name": "EImage",
                "title": "PrimeImageCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEImage {\n    width: 260\n    height: 160\n    preview: true\n    showThumbnails: true\n    source: \"qrc:/example/images/gallery/lake.jpg\"\n    previewSrcList: [\"qrc:/example/images/gallery/lake.jpg\",\n        \"qrc:/example/images/gallery/neon-red.jpg\",\n        \"qrc:/example/images/gallery/neon-purple.jpg\",\n        \"qrc:/example/images/gallery/tree.jpg\",\n        \"qrc:/example/images/gallery/ocean.jpg\"]\n}\n"
            },
            {
                "name": "EImage",
                "title": "PrimeImageCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEImage {\n    width: 260\n    height: 160\n    preview: true\n    allowDownload: false\n    showThumbnails: true\n    source: \"qrc:/example/images/gallery/lake.jpg\"\n    previewSrcList: [\"qrc:/example/images/gallery/lake.jpg\",\n        \"qrc:/example/images/gallery/neon-red.jpg\",\n        \"qrc:/example/images/gallery/neon-purple.jpg\",\n        \"qrc:/example/images/gallery/tree.jpg\",\n        \"qrc:/example/images/gallery/ocean.jpg\"]\n}\n"
            }
        ]
    },
    "EImageViewer": {
        "name": "EImageViewer",
        "cases": [
            {
                "name": "EImageViewer",
                "title": "PrimeImageViewerCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEImage {\n    width: 260\n    height: 160\n    preview: true\n    showThumbnails: true\n    source: \"qrc:/example/images/gallery/lake.jpg\"\n    previewSrcList: [\"qrc:/example/images/gallery/lake.jpg\",\n        \"qrc:/example/images/gallery/neon-red.jpg\",\n        \"qrc:/example/images/gallery/neon-purple.jpg\",\n        \"qrc:/example/images/gallery/tree.jpg\",\n        \"qrc:/example/images/gallery/ocean.jpg\"]\n}\n"
            },
            {
                "name": "EImageViewer",
                "title": "PrimeImageViewerCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEImage {\n    width: 260\n    height: 160\n    preview: true\n    allowDownload: false\n    showThumbnails: true\n    source: \"qrc:/example/images/gallery/lake.jpg\"\n    previewSrcList: [\"qrc:/example/images/gallery/lake.jpg\",\n        \"qrc:/example/images/gallery/neon-red.jpg\",\n        \"qrc:/example/images/gallery/neon-purple.jpg\",\n        \"qrc:/example/images/gallery/tree.jpg\",\n        \"qrc:/example/images/gallery/ocean.jpg\"]\n}\n"
            }
        ]
    },
    "ETag": {
        "name": "ETag",
        "cases": [
            {
                "name": "ETag",
                "title": "PrimeTagCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETag {\n    text: \"EUI\"\n    iconSource: EIcons.HOUSE\n}\n"
            },
            {
                "name": "ETag",
                "title": "PrimeTagCase2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nETag {\n    text: \"EUI\"\n    avatarSource: \"qrc:/example/images/gallery/avatar-02.jpg\"\n}\n"
            }
        ]
    },
    "EFormItem": {
        "name": "EFormItem",
        "cases": [
            {
                "name": "EFormItem",
                "title": "PrimeFormItemCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEFormItem {\n    width: 420\n    label: \"Account\"\n\n    EInput {\n        width: 280\n        placeholderText: \"Click Account to focus\"\n    }\n}\n"
            }
        ]
    },
    "EDialog": {
        "name": "EDialog",
        "cases": [
            {
                "name": "EDialog",
                "title": "PrimeDialogCase1",
                "code": "import EUI 1.0\nimport EUI 1.0\nimport QtQuick 2.15\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\nimport QtQuick.Controls 2.15\n\nItem {\n    height: 50\n    width: 420\n\n    EButton {\n        text: \"Open dialog\"\n\n        onClicked: dialogs.open(content, {\n            \"greeting\": \"Dynamic content\"\n        }, {\n            \"title\": \"Service dialog\",\n            \"onClose\": function(value, accepted) {\n                sampleFeedback.open(accepted ? JSON.stringify(value) : \"Cancelled\")\n            }\n        })\n    }\n    EDialogService {\n        id: dialogs\n    }\n    Component {\n        id: content\n\n        Column {\n            property var dialogRef\n            property string greeting: \"Hello\"\n\n            spacing: 12\n\n            EText {\n                text: parent.greeting\n            }\n            EButton {\n                text: \"Return result\"\n\n                onClicked: parent.dialogRef.resolve({\n                    \"saved\": true\n                })\n            }\n        }\n    }\n    EMessage {\n        id: sampleFeedback\n\n        type: EStyle.Info\n        objectName: \"sampleFeedback\"\n    }\n}\n"
            }
        ]
    },
    "EApp": {
        "name": "EApp",
        "cases": [
            {
                "name": "EApp",
                "title": "PrimeAppCase1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\nimport QtQuick.Layouts 1.15\nimport QtQuick.Controls 2.15\n\nEApp {\n    id: app\n\n    height: 60\n    width: 420\n\n    EButton {\n        text: \"Open from app\"\n\n        onClicked: app.dialog.open(content, {\n            \"greeting\": \"Application context\"\n        }, {\n            \"title\": \"Dialog\"\n        })\n    }\n    Component {\n        id: content\n\n        EText {\n            property var dialogRef\n            property string greeting\n\n            height: 80\n            text: greeting\n        }\n    }\n}\n"
            }
        ]
    },
    "EAnchor": {
        "name": "EAnchor",
        "firstIndex": 5,
        "cases": [
            {
                "name": "EAnchor",
                "title": "DemoAnchorContent",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    EScrollbar {\n        height: 180\n        width: Math.min(500, parent.width - 24)\n\n        Flickable {\n            id: view\n\n            clip: true\n            contentHeight: 720\n            contentWidth: width\n            boundsBehavior: Flickable.StopAtBounds\n\n            Repeater {\n                id: sections\n\n                model: 4\n\n                EText {\n                    height: 180\n                    y: index * height\n                    width: parent.width\n                    text: \"Section \" + (index + 1)\n                }\n            }\n        }\n    }\n    EAnchor {\n        width: 240\n        target: view\n        marker: false\n        model: sections.count === 4 ? [1, 2, 3, 4].map(function(number) {\n            return {text: \"Section \" + number, href: \"#section\" + number,\n                target: sections.itemAt(number - 1), contentComponent: number === 1 ? overview : null}\n        }) : []\n\n        Component {\n            id: overview\n\n            Item {\n                implicitHeight: 24\n\n                ETag {\n                    anchors.centerIn: parent\n                    text: ELocale.texts.DemoProjectOverview\n                }\n            }\n        }\n    }\n}\n"
            }
        ]
    },
    "EAutocomplete": {
        "name": "EAutocomplete",
        "firstIndex": 6,
        "cases": [
            {
                "name": "EAutocomplete",
                "title": "ThreeSizes2",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nESpace {\n    width: parent.width\n\n    Repeater {\n        model: [EStyle.Small, EStyle.Medium, EStyle.Large]\n\n        EAutocomplete {\n            size: modelData\n            width: Math.min(180, parent.width)\n            model: [\"Apple\", \"Banana\", \"Cherry\"]\n        }\n    }\n}\n"
            },
            {
                "name": "EAutocomplete",
                "title": "DemoReadOnlyDisabled",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nFlow {\n    spacing: 12\n    width: parent.width\n\n    EAutocomplete {\n        readOnly: true\n        text: \"Qt Widgets\"\n        width: Math.min(220, parent.width)\n    }\n    EAutocomplete {\n        enabled: false\n        text: \"Qt Widgets\"\n        width: Math.min(220, parent.width)\n    }\n}\n"
            }
        ]
    },
    "EBacktop": {
        "name": "EBacktop",
        "firstIndex": 5,
        "cases": [
            {
                "name": "EBacktop",
                "title": "DemoSmoothBacktop",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    EScrollbar {\n        height: 180\n        width: Math.min(500, parent.width - 24)\n\n        Flickable {\n            id: view\n\n            clip: true\n            contentY: 260\n            contentHeight: 720\n            contentWidth: width\n            boundsBehavior: Flickable.StopAtBounds\n\n            Column {\n                width: parent.width\n\n                Repeater {\n                    model: 4\n\n                    EText {\n                        height: 180\n                        width: parent.width\n                        text: ELocale.texts.ProjectNumber.arg(index + 1)\n                    }\n                }\n            }\n        }\n    }\n    Item {\n        width: 40\n        height: 40\n\n        EBacktop {\n            target: view\n            duration: 600\n            visibilityHeight: 100\n        }\n    }\n}\n"
            },
            {
                "name": "EBacktop",
                "title": "DemoSwitchBacktop",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 8\n    spacing: 8\n    width: parent.width\n\n    EScrollbar {\n        height: 104\n        width: Math.min(500, parent.width - 16)\n\n        Flickable {\n            id: view\n\n            clip: true\n            contentY: 260\n            contentHeight: 520\n            contentWidth: width\n            boundsBehavior: Flickable.StopAtBounds\n\n            Column {\n                width: parent.width\n\n                Repeater {\n                    model: 10\n\n                    EText {\n                        height: 52\n                        width: parent.width\n                        verticalAlignment: Text.AlignVCenter\n                        text: \"A · \" + ELocale.texts.ProjectNumber.arg(index + 1)\n                    }\n                }\n            }\n        }\n    }\n    Item {\n        height: 40\n        width: parent.width - 16\n\n        EBacktop {\n            id: back\n\n            target: view\n            visibilityHeight: 100\n        }\n        EText {\n            x: 52\n            anchors.verticalCenter: parent.verticalCenter\n            text: ELocale.texts.DemoBacktopTarget.arg(back.target === view ? \"A\" : \"B\")\n        }\n    }\n    EScrollbar {\n        height: 104\n        width: Math.min(500, parent.width - 16)\n\n        Flickable {\n            id: other\n\n            clip: true\n            contentY: 260\n            contentHeight: 520\n            contentWidth: width\n            boundsBehavior: Flickable.StopAtBounds\n\n            Column {\n                width: parent.width\n\n                Repeater {\n                    model: 10\n\n                    EText {\n                        height: 52\n                        width: parent.width\n                        verticalAlignment: Text.AlignVCenter\n                        text: \"B · \" + ELocale.texts.ProjectNumber.arg(index + 1)\n                    }\n                }\n            }\n        }\n    }\n    EButton {\n        text: ELocale.texts.DemoSwitchBacktop\n\n        onClicked: back.target = back.target === view ? other : view\n    }\n}\n"
            }
        ]
    },
    "EBreadcrumb": {
        "name": "EBreadcrumb",
        "firstIndex": 5,
        "cases": [
            {
                "name": "EBreadcrumb",
                "title": "DemoBreadcrumbItem",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    width: parent.width\n\n    EBreadcrumb {\n        model: [\"Home\", {text: \"Components\", contentComponent: project}, \"Navigation\"]\n\n        Component {\n            id: project\n\n            ETag {\n                text: \"Project\"\n                styleType: EStyle.Primary\n            }\n        }\n    }\n}\n"
            }
        ]
    },
    "ECascader": {
        "name": "ECascader",
        "firstIndex": 5,
        "cases": [
            {
                "name": "ECascader",
                "title": "DemoLazyChildren",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nECascader {\n    lazy: true\n    width: Math.min(480, parent.width)\n    options: [{value: \"cn\", label: ELocale.texts.China}]\n    lazyLoad: function(node, resolve) {\n        request.resolve = resolve\n        request.restart()\n    }\n\n    Timer {\n        id: request\n\n        property var resolve\n\n        interval: 300\n\n        onTriggered: resolve([{value: \"hz\", label: ELocale.texts.Hangzhou, leaf: true}])\n    }\n}\n"
            }
        ]
    },
    "ECheckBox": {
        "name": "ECheckBox",
        "firstIndex": 6,
        "cases": [
            {
                "name": "ECheckBox",
                "title": "DemoBusinessValues",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    ECheckBox {\n        id: choice\n\n        value: \"yes\"\n        falseValue: \"no\"\n        trueValue: \"yes\"\n        text: ELocale.texts.DemoBusinessValue\n    }\n    EText {\n        text: String(choice.value)\n    }\n}\n"
            },
            {
                "name": "ECheckBox",
                "title": "DemoCustomIndicators",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nECheckBox {\n    optSize: 20\n    optRadius: 0\n    checked: true\n    color: \"#a855f7\"\n    text: ELocale.texts.DemoIndicator\n}\n"
            }
        ]
    },
    "ECheckBoxButton": {
        "name": "ECheckBoxButton",
        "firstIndex": 5,
        "cases": [
            {
                "name": "ECheckBoxButton",
                "title": "DemoBusinessValues",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    ECheckBoxButton {\n        id: choice\n\n        value: \"yes\"\n        falseValue: \"no\"\n        trueValue: \"yes\"\n        text: ELocale.texts.DemoBusinessValue\n    }\n    EText {\n        text: String(choice.value)\n    }\n}\n"
            }
        ]
    },
    "EColorPicker": {
        "name": "EColorPicker",
        "firstIndex": 5,
        "cases": [
            {
                "name": "EColorPicker",
                "title": "DemoColorFormats",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    EColorPicker {\n        id: picker\n\n        showAlpha: true\n        colorFormat: formats.value\n    }\n    ESelect {\n        id: formats\n\n        value: \"hex\"\n        width: Math.min(300, parent.width - 24)\n        model: [\"hex\", \"hex3\", \"hex4\", \"hex6\", \"hex8\", \"name\", \"rgb\", \"prgb\", \"hsl\", \"hsv\"]\n    }\n    EText {\n        text: String(picker.value)\n    }\n}\n"
            },
            {
                "name": "EColorPicker",
                "title": "DemoColorPickerScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EColorPicker {\n        id: picker\n\n        gradientAngle: 30\n        gradientEnabled: true\n        gradientStops: [{position: 0, color: \"#286bd4\"}, {position: 0.5, color: \"#17adad\"},\n            {position: 1, color: \"#df9c22\"}]\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.Wrap\n        text: ELocale.texts.DemoGradientTip\n    }\n    EButton {\n        text: ELocale.texts.DemoEditGradient\n\n        onClicked: picker.show()\n    }\n}\n"
            }
        ]
    },
    "EColorPickerPanel": {
        "name": "EColorPickerPanel",
        "firstIndex": 5,
        "cases": [
            {
                "name": "EColorPickerPanel",
                "title": "DemoColorFormats",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    EColorPickerPanel {\n        id: picker\n\n        showAlpha: true\n        colorFormat: formats.value\n    }\n    ESelect {\n        id: formats\n\n        value: \"hex\"\n        width: Math.min(300, parent.width - 24)\n        model: [\"hex\", \"hex3\", \"hex4\", \"hex6\", \"hex8\", \"name\", \"rgb\", \"prgb\", \"hsl\", \"hsv\"]\n    }\n    EText {\n        text: String(picker.value)\n    }\n}\n"
            }
        ]
    },
    "EConfigProvider": {
        "name": "EConfigProvider",
        "firstIndex": 5,
        "cases": [
            {
                "name": "EConfigProvider",
                "title": "DemoClearValues",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEConfigProvider {\n    width: parent.width\n    valueOnClear: \"reset\"\n    implicitHeight: choices.height\n    emptyValues: [null, \"\", \"reset\"]\n\n    Column {\n        id: choices\n\n        width: parent.width\n\n        ESelect {\n            id: select\n\n            value: \"a\"\n            clearable: true\n            textRole: \"label\"\n            valueRole: \"value\"\n            width: parent.width\n            model: [{label: \"Alpha\", value: \"a\"}, {label: \"Beta\", value: \"b\"}]\n        }\n        EButton {\n            text: ELocale.texts.Clear\n\n            onClicked: select.clear()\n        }\n    }\n}\n"
            },
            {
                "name": "EConfigProvider",
                "title": "DemoLinkAndTable",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEConfigProvider {\n    width: parent.width\n    implicitHeight: content.height\n    link: ({type: EStyle.Primary, underline: \"always\"})\n    table: ({showOverflowTooltip: true, tooltipEffect: \"light\",\n        tooltipOptions: {showAfter: 150, placement: \"bottom\"}})\n\n    Column {\n        id: content\n\n        width: parent.width\n\n        ELink {\n            text: ELocale.texts.DemoConfiguredLink\n        }\n        ETable {\n            height: 150\n            width: Math.min(320, parent.width)\n            model: [{name: ELocale.texts.DemoOverflowText}]\n            columns: [{prop: \"name\", label: ELocale.texts.Name2, width: 150}]\n            tooltipFormatter: function(context) {\n                return ELocale.texts.DemoValuePrefix + context.cellValue\n            }\n        }\n    }\n}\n"
            },
            {
                "name": "EConfigProvider",
                "title": "DemoAppServices",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEApp {\n    id: app\n\n    width: parent.width\n    dialogConfig: ({draggable: true, alignCenter: true})\n    messageConfig: ({duration: 1500, grouping: true, max: 3})\n\n    Column {\n        objectName: \"serviceButtons\"\n\n        EButton {\n            text: ELocale.texts.DemoMessageButton\n\n            onClicked: app.useApp().message.open(ELocale.texts.Saved2)\n        }\n        EButton {\n            text: ELocale.texts.DemoDialogButton\n\n            onClicked: app.useApp().modal.confirm(ELocale.texts.DemoReuseServices,\n                ELocale.texts.DemoApplication)\n        }\n    }\n}\n"
            }
        ]
    },
    "EForm": {
        "name": "EForm",
        "firstIndex": 6,
        "cases": [
            {
                "name": "EForm",
                "title": "DemoModelValidation",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    EForm {\n        id: form\n\n        labelWidth: 100\n        labelSuffix: \":\"\n        labelPosition: \"left\"\n        validateOnChange: true\n        width: parent.width - 24\n        validateOnRuleChange: false\n        model: ({profile: {name: \"\", email: \"\"}})\n        rules: ({profile: {\n            name: [{required: true, min: 3, max: 20}],\n            email: [{required: true, type: \"email\", trigger: \"blur\"}]\n        }})\n\n        onSubmitted: function(valid) {\n            status.result = valid ? ELocale.texts.DemoFieldsPassed : ELocale.texts.DemoCheckForm\n        }\n\n        EFormItem {\n            width: parent.width\n            prop: \"profile.name\"\n            label: ELocale.texts.DemoProfileName\n\n            EInput { width: parent.width }\n        }\n        EFormItem {\n            width: parent.width\n            prop: \"profile.email\"\n            label: ELocale.texts.Email\n            rules: [{trigger: \"blur\", validator: function(rule, value, done) {\n                lookup.done = done\n                lookup.email = String(value).toLowerCase()\n                lookup.restart()\n            }}]\n\n            EInput { width: parent.width }\n        }\n    }\n    Timer {\n        id: lookup\n\n        property var done\n        property string email\n\n        interval: 500\n\n        onTriggered: done(email === \"used@example.com\" ? ELocale.texts.DemoEmailTaken : true)\n    }\n    Flow {\n        spacing: 12\n        width: parent.width - 24\n\n        EButton {\n            text: ELocale.texts.DemoSubmit\n\n            onClicked: form.submit()\n        }\n        EButton {\n            text: ELocale.texts.ClearValidation\n\n            onClicked: {\n                form.clearValidate()\n                status.result = \"\"\n            }\n        }\n        EButton {\n            text: ELocale.texts.DemoResetName\n\n            onClicked: {\n                form.resetFields([\"profile.name\"])\n                status.result = \"\"\n            }\n        }\n    }\n    EText {\n        id: status\n\n        property string result: \"\"\n\n        width: parent.width - 24\n        height: Math.max(18, implicitHeight)\n        text: form.validating ? ELocale.texts.Validating : result\n    }\n}\n"
            }
        ]
    },
    "ERadio": {
        "name": "ERadio",
        "firstIndex": 5,
        "cases": [
            {
                "name": "ERadio",
                "title": "DemoBusinessValues",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    ERadio {\n        id: choice\n\n        value: 42\n        modelValue: 42\n        text: ELocale.texts.DemoBusinessValue\n    }\n    EText {\n        text: String(choice.modelValue)\n    }\n}\n"
            },
            {
                "name": "ERadio",
                "title": "DemoCustomIndicators",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nERadio {\n    optSize: 20\n    checked: true\n    color: \"#a855f7\"\n    text: ELocale.texts.DemoIndicator\n}\n"
            }
        ]
    },
    "ERadioButton": {
        "name": "ERadioButton",
        "firstIndex": 5,
        "cases": [
            {
                "name": "ERadioButton",
                "title": "DemoBusinessValues",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    ERadioButton {\n        id: choice\n\n        value: 42\n        modelValue: 42\n        text: ELocale.texts.DemoBusinessValue\n    }\n    EText {\n        text: String(choice.modelValue)\n    }\n}\n"
            }
        ]
    },
    "ESteps": {
        "name": "ESteps",
        "firstIndex": 5,
        "cases": [
            {
                "name": "ESteps",
                "title": "DemoStepsSpacing",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    width: parent.width\n\n    ESteps {\n        active: 1\n        space: \"30%\"\n        clickable: true\n        alignCenter: true\n        width: Math.min(600, parent.width - 24)\n        model: [{title: \"Create\"}, {title: \"Disabled\", disabled: true}, {title: \"Complete\"}]\n    }\n}\n"
            }
        ]
    },
    "ETabs": {
        "name": "ETabs",
        "firstIndex": 5,
        "cases": [
            {
                "name": "ETabs",
                "title": "DemoAsyncSwitch",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 16\n    width: parent.width\n\n    ETabs {\n        id: tabs\n\n        lazy: true\n        width: Math.min(480, parent.width)\n        beforeLeave: function() {\n            return new Promise(function(resolve) {\n                if (approval.running)\n                    approval.resolve(false)\n                approval.resolve = resolve\n                approval.restart()\n            })\n        }\n        model: [\n            {name: \"overview\", text: ELocale.texts.Overview, labelComponent: tag, contentComponent: pane},\n            {name: \"activity\", text: ELocale.texts.Activity, contentComponent: pane},\n            {name: \"settings\", text: ELocale.texts.Settings, contentComponent: pane},\n            {name: \"locked\", text: ELocale.texts.Archived, disabled: true}\n        ]\n\n        Component {\n            id: tag\n\n            ETag { text: ELocale.texts.Overview }\n        }\n        Component {\n            id: pane\n\n            EText {\n                text: parent.entry.text + ELocale.texts.IndependentTabContent\n            }\n        }\n        Timer {\n            id: approval\n\n            property var resolve\n\n            interval: 250\n\n            onTriggered: resolve(true)\n        }\n    }\n    EText {\n        width: parent.width\n        wrapMode: Text.WordWrap\n        text: ELocale.texts.DemoWaitBeforeSwitch\n    }\n}\n"
            }
        ]
    },
    "ETour": {
        "name": "ETour",
        "firstIndex": 5,
        "cases": [
            {
                "name": "ETour",
                "title": "DemoTourTheme",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    EButton {\n        id: action\n\n        objectName: \"tourAction\"\n        text: ELocale.texts.ActionEntry\n\n        onClicked: tour.start()\n    }\n    EButton {\n        text: ELocale.texts.StartTour\n\n        onClicked: tour.start()\n    }\n    ETour {\n        id: tour\n\n        type: \"primary\"\n        showClose: false\n        objectName: \"tour\"\n        placement: \"right-start\"\n        steps: [\n            {target: action, title: ELocale.texts.ActionEntry, description: ELocale.texts.DemoFollowTarget,\n                nextButtonProps: {text: ELocale.texts.DemoContinue}, prevButtonProps: {visible: false}},\n            {title: ELocale.texts.Done, description: ELocale.texts.DemoCenteredStep}\n        ]\n    }\n}\n"
            },
            {
                "name": "ETour",
                "title": "DemoTourContent",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    EButton {\n        id: action\n\n        objectName: \"tourAction\"\n        text: ELocale.texts.ActionEntry\n\n        onClicked: tour.start()\n    }\n    EButton {\n        text: ELocale.texts.StartTour\n\n        onClicked: tour.start()\n    }\n    ETour {\n        id: tour\n\n        objectName: \"tour\"\n        descriptionDelegate: EText {\n            wrapMode: Text.WordWrap\n            text: ELocale.texts.DemoCustomTourBody\n        }\n        headerDelegate: EText {\n            type: \"primary\"\n            text: ELocale.texts.DemoGuidePrefix + tour.step.title\n        }\n        indicatorsDelegate: EText {\n            type: \"success\"\n            text: (tour.currentStep + 1) + \" / \" + tour.stepCount\n        }\n        steps: [\n            {target: action, title: ELocale.texts.ActionEntry, description: ELocale.texts.DemoFollowTarget},\n            {title: ELocale.texts.Done, description: ELocale.texts.DemoCenteredStep}\n        ]\n    }\n}\n"
            },
            {
                "name": "ETour",
                "title": "DemoTourScroll",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    EButton {\n        id: action\n\n        objectName: \"tourAction\"\n        text: ELocale.texts.ActionEntry\n\n        onClicked: tour.start()\n    }\n    EButton {\n        text: ELocale.texts.StartTour\n\n        onClicked: tour.start()\n    }\n    EScrollbar {\n        height: 240\n        width: Math.min(600, parent.width - 24)\n\n        Flickable {\n            clip: true\n            contentHeight: 1000\n            contentWidth: width\n            boundsBehavior: Flickable.StopAtBounds\n\n            EButton {\n                id: distant\n\n                x: 12\n                y: 1000 - height - 12\n                text: ELocale.texts.DemoDistantAction\n            }\n        }\n    }\n    ETour {\n        id: tour\n\n        objectName: \"tour\"\n        scrollIntoViewOptions: ({block: \"center\", inline: \"nearest\", behavior: \"smooth\"})\n        steps: [{target: distant, title: ELocale.texts.DemoTourScroll,\n            description: ELocale.texts.DemoTrackTarget}]\n    }\n}\n"
            }
        ]
    },
    "ETree": {
        "name": "ETree",
        "firstIndex": 6,
        "cases": [
            {
                "name": "ETree",
                "title": "DemoEditTree",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    padding: 12\n    spacing: 12\n    width: parent.width\n\n    ETree {\n        id: tree\n\n        lazy: true\n        height: 220\n        showCheckbox: true\n        width: parent.width - 24\n        model: [{id: \"root\", label: ELocale.texts.DemoLoadOnDemand}]\n        load: function(node, resolve) {\n            request.resolve = resolve\n            request.restart()\n        }\n\n        Timer {\n            id: request\n\n            property var resolve\n\n            interval: 350\n\n            onTriggered: resolve([\n                {id: \"root-1\", label: ELocale.texts.DemoLoadedNode, isLeaf: true},\n                {id: \"root-2\", label: ELocale.texts.DemoAnotherNode, isLeaf: true}\n            ])\n        }\n    }\n    EButton {\n        property int count: 0\n\n        enabled: !tree.isLoading(\"root\")\n        text: ELocale.texts.DemoAppendNode\n\n        onClicked: {\n            tree.append({id: \"extra-\" + ++count, label: \"New node\", isLeaf: true}, \"root\")\n            tree.setExpanded(\"root\", true)\n        }\n    }\n}\n"
            }
        ]
    },
    "ETreeSelect": {
        "name": "ETreeSelect",
        "firstIndex": 5,
        "cases": [
            {
                "name": "ETreeSelect",
                "title": "DemoLazyChildren",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nETreeSelect {\n    lazy: true\n    multiple: true\n    showCheckbox: true\n    defaultExpandAll: false\n    width: Math.min(480, parent.width)\n    data: [{value: \"remote\", label: ELocale.texts.DemoExpandToLoad}]\n    load: function(node, resolve) {\n        request.resolve = resolve\n        request.restart()\n    }\n\n    Timer {\n        id: request\n\n        property var resolve\n\n        interval: 300\n\n        onTriggered: resolve([{leaf: true, value: \"loaded\", label: \"Qt Widgets\"}])\n    }\n}\n"
            }
        ]
    },
    "EFloatButtonGroup": {
        "name": "EFloatButtonGroup",
        "firstIndex": 5,
        "cases": [
            {
                "name": "EFloatButtonGroup",
                "title": "DemoFloatButtonGroupScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nItem {\n    height: 160\n    width: parent.width\n\n    EFloatButtonGroup {\n        arc: true\n        open: true\n        arcRadius: 84\n        spanAngle: 180\n        startAngle: -180\n        trigger: \"click\"\n        anchors.bottom: parent.bottom\n        anchors.horizontalCenter: parent.horizontalCenter\n\n        EFloatButton { iconSource: EIcons.PENCIL }\n        EFloatButton { iconSource: EIcons.CHECK }\n        EFloatButton { iconSource: EIcons.BELL }\n    }\n}\n"
            }
        ]
    },
    "EText": {
        "name": "EText",
        "firstIndex": 5,
        "cases": [
            {
                "name": "EText",
                "title": "DemoTextScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nEText {\n    font.bold: true\n    gradientAngle: 15\n    font.pixelSize: 34\n    text: ELocale.texts.DemoGradientText\n    gradientColors: [\"#375ac7\", \"#13a498\", \"#b76a18\"]\n}\n"
            }
        ]
    },
    "EStatistic": {
        "name": "EStatistic",
        "firstIndex": 5,
        "cases": [
            {
                "name": "EStatistic",
                "title": "DemoStatisticScene1",
                "code": "import EUI 1.0\nimport QtQuick 2.15\n\nColumn {\n    spacing: 12\n    width: parent.width\n\n    EStatistic {\n        id: sample\n\n        value: 1260\n        animated: true\n        duration: 1100\n        startValue: 680\n        width: Math.min(260, parent.width)\n        title: ELocale.texts.DemoAnimatedTotal\n    }\n    Flow {\n        spacing: 8\n        width: parent.width\n\n        EButton {\n            text: ELocale.texts.DemoReplay\n\n            onClicked: sample.restartAnimation()\n        }\n        EButton {\n            text: \"+100\"\n\n            onClicked: sample.value += 100\n        }\n    }\n}\n"
            }
        ]
    }
}
