import { readdirSync, statSync } from 'node:fs'

// Adapt Gallery excerpts to the component page's own preview surface.
export function prepareExamples(name, samples, language) {
  const zh = language === 'zh'
  const desktop = {
    EECharts: zh ? '此组件使用 Qt WebEngine。请在 Gallery 中运行这些图表示例。' : 'This component uses Qt WebEngine. Run these chart examples in the Gallery.',
    EMediaPlayer: zh ? '音视频播放依赖桌面多媒体后端，请在 Gallery 中体验。' : 'Media playback requires the desktop multimedia backend. Try it in the Gallery.',
    EPdfViewer: zh ? 'PDF 分页和检索使用桌面版 Qt PDF 或 WebEngine。请在本地 Gallery 中打开 PDF。' : 'PDF navigation and search need desktop Qt PDF or WebEngine. Open a PDF in the local Gallery.',
    EFileExplorer: zh ? '目录浏览需要本机文件系统。请在本地 Gallery 中选择根目录。' : 'Directory browsing needs the local filesystem. Choose a root folder in the local Gallery.',
    ESystemTrayIcon: zh ? '系统托盘由桌面环境提供。请在支持系统托盘的桌面运行 Gallery。' : 'The system tray is a desktop feature. Run the Gallery on a desktop with tray support.',
    EFilePicker: zh ? '文件选择涉及本机文件系统，请在 Gallery 中体验。' : 'File selection uses the local filesystem. Try it in the Gallery.',
    EFolderPicker: zh ? '文件夹选择涉及本机文件系统，请在 Gallery 中体验。' : 'Folder selection uses the local filesystem. Try it in the Gallery.',
    EUpload: zh ? '此示例需要选择本地文件及配置上传服务，请在 Gallery 中运行。' : 'This example requires local file selection and an upload service. Run it in the Gallery.',
  }
  if (name === 'EOrgChart') samples = [...samples, orgChartWidth(zh)]
  if (name === 'EIcon') samples = [iconBrowser(zh), ...samples]
  if (name === 'EECharts') samples = [liveChart(zh), ...samples]
  return samples.map(sample => {
    let code = sample.code.replace(/^(?:\\x20)+\s*$/gm, '')
      .replace(/"\$\{(qsTr\("[^"\n]*"\))\}"/g, '$1')
      .replaceAll('${playground.invocation}', 'EAnimation.play(animationCard, "bounce")')
    const imports = new Set(code.match(/^import .+$/gm) || [])
    imports.add('import QtQuick.Controls 2.15')
    imports.add('import QtQuick.Layouts 1.15')
    let body = code.replace(/^import .+\n/gm, '').trim()
    if (/^EApplicationWindow\s*\{/.test(body) && name !== 'EAppBar') {
      body = body.replace(/^EApplicationWindow/, 'Item').replace(/^ {4}(?:visible|flags|title):.*\n/gm, '')
    }
    if (name === 'EAnimation') body = body.replaceAll('"${', '"')
    if (name === 'ETable' && body.includes('layoutKey:')) {
      // The browser runtime cannot restore desktop QSettings.
      if (body.includes('rowDraggable: true')) {
        sample = { ...sample, title: zh ? '行列拖动、单选与高亮' : 'Row and column dragging, single selection and highlights' }
      }
      body = body.replace(/^ +layoutKey: .*\n/gm, '')
    }
    if (name === 'ETable' && body.includes('exampleData.models.TableAvatars')) {
      const [root, id] = body.match(/^Column \{\n    id: (\w+)/)
      body = body.replace('\n    readonly property var rows: exampleData.models.TableAvatars || []\n', '')
        .replaceAll('(exampleData.models.TableAvatars || [])', `${id}.rows`)
        .replace(root, `${root}\n\n    ${avatarRows(zh, id)}`)
        .replace('rowKey: "avatar"', 'rowKey: "id"')
      if (id === 'proxyExample') {
        body = body.replace('    Row {\n        spacing: 8', '    Flow {\n        spacing: 8\n        width: parent.width')
          .replace('width: 200', 'width: Math.min(200, parent.width)')
      }
    }
    if (name === 'EWatermark') body = body.replace('qrc:/example/eui-mark.svg', 'qrc:/example/images/gallery/lake.jpg')
    if (name === 'EImageViewer') body = body.replace(/^EImage\s*\{/, 'EImageViewer {')
    body = body.replace(/allowDownload:\s*true/g, 'allowDownload: false')
    if (!/allowDownload:/.test(body)) body = body.replace(/\b(EImage|EImageViewer)\s*\{/g, '$1 {\n    allowDownload: false')
    if (name === 'EAppBar' && /^EApplicationWindow\s*\{/.test(body)) body = `EAppBar {
    width: parent.width
    title: ${JSON.stringify(zh ? '我的应用' : 'My application')}
    showClose: false
    showMaximize: false
    showMinimize: false

    EThemeSwitch {}
}`
    if (/^EAffix\s*\{/.test(body)) body = `Flickable {
    id: flickable

    clip: true
    height: 280
    width: parent.width
    contentHeight: 760

    Column {
        width: parent.width
        spacing: 20

        EText { text: ${JSON.stringify(zh ? '向下滚动，按钮会固定在顶部' : 'Scroll down to pin the button')} }
        EAffix {
            target: flickable
            EButton { text: ${JSON.stringify(zh ? '固定操作' : 'Pinned action')} }
        }
        Repeater {
            model: 14
            EText { text: ${JSON.stringify(zh ? '内容 ' : 'Content ')} + (index + 1) }
        }
    }
}`
    if (/^(EAnchor|EBacktop)\s*\{/.test(body)) body = `Item {
    width: parent.width
    height: 280

    Flickable {
        id: scroll

        clip: true
        width: parent.width - 130
        height: parent.height
        contentHeight: sections.height

        Column {
            id: sections

            width: parent.width
            spacing: 20

            ECard {
                id: overview

                height: 240
                width: parent.width
                header: ${JSON.stringify(zh ? '概览' : 'Overview')}
            }
            ECard {
                id: details

                height: 240
                width: parent.width
                header: ${JSON.stringify(zh ? '详细内容' : 'Details')}
            }
        }
    }
    ${name === 'EAnchor' ? `EAnchor {
        x: parent.width - 120
        target: scroll
        model: [{ title: ${JSON.stringify(zh ? '概览' : 'Overview')}, target: overview },
            { title: ${JSON.stringify(zh ? '详细内容' : 'Details')}, target: details }]
    }` : 'EBacktop { target: scroll }'}
}`
    if (/^(EPopconfirm|EPopover)\s*\{/.test(body)) body = `Column {
    spacing: 16

    EButton {
        id: referenceButton

        text: ${JSON.stringify(zh ? '点击查看' : 'Click to open')}
    }
    ${name} {
        reference: referenceButton
        text: ${JSON.stringify(zh ? (name === 'EPopconfirm' ? '确定执行此操作？' : '这里是弹出内容') : (name === 'EPopconfirm' ? 'Confirm this action?' : 'Popover content'))}
    }
}`
    if (name === 'ETour' && /^ETour\s*\{/.test(body) && /startButton/.test(body)) body = `Column {
    EButton {
        id: startButton

        text: ${JSON.stringify(zh ? '启动引导' : 'Start tour')}
        onClicked: tour.start()
    }
    ${body.split('\n').join('\n    ')}
}`
    if (name === 'EInfiniteScroll' && /model: items/.test(body) && !/property var items/.test(body)) body = body.replace('EInfiniteScroll {', `EInfiniteScroll {
    property var items: ["Alpha", "Beta", "Gamma", "Delta"]
    property var nextItems: ["Epsilon", "Zeta", "Eta", "Theta"]

    height: 240
    width: parent.width`)
    if (/^(EDialog|EDrawer)\s*\{/.test(body)) body = `Column {
    EButton {
        text: ${JSON.stringify(zh ? '打开' : 'Open')}
        onClicked: examplePopup.open()
    }
    ${body.replace(/^(\w+)\s*\{/, '$1 {\n    id: examplePopup').split('\n').join('\n    ')}
}`
    const roots = [...body.matchAll(/^[A-Z]\w*\s*\{/gm)]
    if (roots.length > 1) body = `Column {
    spacing: 16
    width: parent.width

${body.split('\n').map(line => line ? '    ' + line : '').join('\n')}
}`
    if ((name === 'EMessageBox' || name === 'ENotification') && !/text:/.test(body)) {
      body = body.replace('EButton {', `EButton {\n        text: ${JSON.stringify(zh ? '打开' : 'Open')}`)
    }
    body = body.replace(/^ {4}width: (640|760)\s*$/m, '    width: Math.min($1, parent.width)')
    code = [...imports].sort((a, b) => {
      const category = line => line.startsWith('import EUI') ? 0 : /^import QtQuick \d/.test(line) ? 1 : 2
      return category(a) - category(b) || a.length - b.length || a.localeCompare(b)
    }).join('\n') + '\n\n' + body
    return { ...sample, code, ...(desktop[name] ? { reason: desktop[name] } : {}) }
  })
}

// Match the JPGs bundled by playground/build.py.
const gallery = new URL('../../assets/images/gallery/', import.meta.url)
const avatars = readdirSync(gallery).filter(file => /^avatar-\d+\.jpg$/.test(file)).sort()
  .map(file => ({ file, size: statSync(new URL(file, gallery)).size }))
function avatarRows(zh, id) {
  const categories = id === 'proxyExample' ? (zh ? ['英雄', '野怪'] : ['Heroes', 'Monsters']) : ['heroes', 'monsters']
  const images = avatars.map(({ file, size }) => `        {file: ${JSON.stringify(file)}, size: ${size}}`)
  return `readonly property var images: [
${images.join(',\n')}
    ]
    readonly property var rows: Array.from({length: 24}, function(_, i) {
        const image = images[i % images.length]
        return {
            id: i + 1,
            name: ${JSON.stringify(zh ? '头像 ' : 'Avatar ')} + (i + 1),
            format: "JPG",
            imageWidth: 256,
            imageHeight: 256,
            fileSize: image.size,
            category: i % 2 ? ${JSON.stringify(categories[0])} : ${JSON.stringify(categories[1])},
            avatar: "qrc:/example/images/gallery/" + image.file
        }
    })`
}

function orgChartWidth(zh) {
  return {
    title: zh ? '调整节点宽度与标题省略' : 'Node width and title elision',
    code: `import EUI 1.0
import QtQuick 2.15

Column {
    spacing: 12
    width: parent.width

    EText {
        text: ${JSON.stringify(zh ? '节点宽度' : 'Node width')} + "  " + Math.round(slider.value) + " px"
    }
    ESlider {
        id: slider

        to: 280
        from: 0
        value: 110
        stepSize: 1
        width: Math.min(360, parent.width)
    }
    EOrgChart {
        height: 196
        width: parent.width
        nodeWidth: slider.value
        model: [{
            key: "team",
            label: ${JSON.stringify(zh ? '产品设计与用户体验研究中心' : 'Product design and user research')},
            children: [{ key: "qa", label: ${JSON.stringify(zh ? '质量保障与自动化测试' : 'Quality assurance')} }]
        }]
    }
}`
  }
}

function iconBrowser(zh) {
  return {
    title: zh ? '搜索图标' : 'Search icons',
    code: `import EUI 1.0
import QtQuick 2.15

Column {
    spacing: 12
    width: parent.width

    Row {
        spacing: 8
        width: parent.width

        EInput {
            id: search

            clearable: true
            prefixIcon: EIcons.MAGNIFIER
            width: Math.max(0, parent.width - countLabel.width - 8)
            placeholderText: ${JSON.stringify(zh ? '搜索图标，例如 arrow' : 'Search icons, e.g. arrow')}

            onTextChanged: results.positionViewAtBeginning()
        }
        EText {
            id: countLabel

            anchors.verticalCenter: parent.verticalCenter
            text: results.count + " / " + exampleData.icons.length
        }
    }
    ListView {
        id: results

        clip: true
        height: 240
        width: parent.width
        ScrollBar.vertical: ScrollBar {}
        boundsBehavior: Flickable.StopAtBounds
        model: {
            const query = search.text.trim().replace(/^EIcons\\./i, "").replace(/\\s+/g, "_").toLowerCase()
            return exampleData.icons.filter(function(icon) {
                return icon.name.toLowerCase().indexOf(query) >= 0
            })
        }
        delegate: Row {
            height: 40
            spacing: 12
            width: ListView.view.width

            EIcon {
                iconSize: 24
                iconSource: modelData.value
                anchors.verticalCenter: parent.verticalCenter
            }
            EText {
                elide: Text.ElideRight
                text: "EIcons." + modelData.name
                width: Math.max(0, parent.width - 44)
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        EText {
            width: parent.width
            wrapMode: Text.WordWrap
            visible: results.count === 0
            anchors.centerIn: parent
            horizontalAlignment: Text.AlignHCenter
            text: ${JSON.stringify(zh ? '没有匹配的图标，试试其他名称。' : 'No matching icons. Try another name.')}
        }
    }
}`,
  }
}

function liveChart(zh) {
  return {
    title: zh ? '实时更新图表' : 'Live chart updates',
    code: `import EUI 1.0
import QtQuick 2.15

Column {
    spacing: 12
    width: parent.width

    Flow {
        spacing: 12
        width: parent.width

        ESwitch {
            id: live

            text: ${JSON.stringify(zh ? '实时数据' : 'Live data')}
        }
        EButton {
            text: ${JSON.stringify(zh ? '重置图表' : 'Reset chart')}

            onClicked: {
                live.checked = false
                chart.values = chart.initialValues
            }
        }
    }
    EECharts {
        id: chart

        property var values: initialValues

        readonly property var initialValues: [12, 18, 14, 27, 20, 31]

        height: 320
        width: parent.width
        option: ({
            yAxis: {type: "value"},
            xAxis: {type: "category", data: ["1", "2", "3", "4", "5", "6"]},
            series: [{type: "line", data: values}]
        })
    }
    Timer {
        repeat: true
        interval: 1500
        running: live.checked && chart.ready

        onTriggered: chart.values = chart.values.slice(1).concat(Math.round(Math.random() * 40))
    }
}`,
  }
}
