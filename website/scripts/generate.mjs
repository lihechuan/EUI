import assert from 'node:assert/strict'
import { copyFileSync, existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs'
import path from 'node:path'
import { gzipSync } from 'node:zlib'
import { createHash } from 'node:crypto'
import { fileURLToPath } from 'node:url'
import { prepareExamples } from '../playground/examples.mjs'
import { describeInterface } from './interface-descriptions.mjs'

const website = fileURLToPath(new URL('../', import.meta.url))
const root = path.resolve(website, '..')
const output = path.join(website, '.generated')
const repository = 'https://github.com/lihechuan/EUI'
const moduleRoot = 'source/qt5/imports/eui'
const read = file => readFileSync(path.join(root, file), 'utf8').replace(/\r\n/g, '\n')
const releases = JSON.parse(read('website/content/releases.json'))
const wheel = `eui_pyside6-${releases.python}-py3-none-any.whl`
const pythonSource = JSON.parse(read('website/content/pyside6/source.json'))
const widgetsSource = JSON.parse(read('website/content/qtwidgets/source.json'))
const widgetsRevision = `${widgetsSource.repository}/blob/${widgetsSource.revision}`
const pythonVersion = pythonSource.version
const escape = text => String(text ?? '').replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;')
const version = read('CMakeLists.txt').match(/project\(EUI VERSION ([\d.]+)\)/)?.[1]
assert(version, 'Cannot read the EUI version from CMakeLists.txt')
const editions = [
  { id: 'cpp', path: '', label: 'C++ / Qt Quick', version, repository },
  { id: 'python', path: '/pyside6', label: 'Python / PySide6', ...pythonSource },
  { id: 'qtwidgets', path: '/qtwidgets', label: 'C++ / Qt Widgets', ...widgetsSource }
]
const widgetDeclarations = JSON.parse(read('website/content/qtwidgets/components.json'))
const screenshotVersion = read('docs/screenshots/README.md').match(/\((\d+\.\d+\.\d+)\/home-(?:zh|en)\.png\)/)?.[1]
assert(screenshotVersion, 'Cannot read the screenshot version from docs/screenshots/README.md')

const api = JSON.parse(read('example/data/component-api.json'))
const locales = Object.fromEntries(['zh', 'en'].map(language => [language, JSON.parse(read(`${moduleRoot}/i18n/${language}.json`))]))
const catalog = read('example/src/ExampleCatalog.cpp')
const definitions = new Map([...catalog.matchAll(/constexpr Entry (\w+)\[\] = \{([\s\S]*?)\n\};/g)].map(([, name, body]) => [
  name,
  [...body.matchAll(/\{"([^"]+)", "([^"]+)", "([^"]+)", "([^"]+)"(?:, (true|false))?(?:, "([^"]+)")?\}/g)]
    .map(([, name, source, zh, en, demo, introducedIn]) => ({ name, source, zh, en, demo: demo === 'true', introducedIn }))
]))
const groups = [...catalog.matchAll(/\{sizeof\((\w+)\) \/ sizeof\(Entry\), "(\w+)", \1, "([^"]+)", "([^"]+)"\}/g)]
  .map(([, name, id, zh, en]) => ({ id, zh, en, items: definitions.get(name) }))
assert(groups.length && groups.every(group => group.items?.length), 'The Gallery catalog format has changed')
const components = groups.flatMap(group => group.items.filter(item => !item.demo).map(item => ({ ...item, group })))
assert.equal(new Set(components.map(item => item.name)).size, components.length, 'Duplicate Gallery component')
assert.deepEqual(Object.keys(widgetDeclarations).sort(), components.map(item => item.name).sort(), 'Check the Widgets component snapshot')
for (const item of components) assert(api[item.name]?.properties, `Missing API: ${item.name}`)

const qmlTypes = new Map([...read(`${moduleRoot}/qmldir`).matchAll(/^(?:internal )?(\w+)(?: 1\.0)? (controls\/.*\.qml)$/gm)]
  .map(([, name, source]) => [name, `${moduleRoot}/${source}`]))
const samples = new Map([...read('example/src/ExampleData.cpp').matchAll(/\{"(\w+)",\s*R"qml\(([\s\S]*?)\)qml",\s*R"qml\(([\s\S]*?)\)qml"\}/g)]
  .map(([, name, zh, en]) => [name, { zh, en }]))
assert(samples.size > 0, 'Cannot read localized Gallery samples')

function jsonAssignment(file) {
  const text = read(file)
  return JSON.parse(text.slice(text.indexOf('{'), text.lastIndexOf('}') + 1))
}

const prime = jsonAssignment('example/qml/component/PrimeSamples.js')
const core = jsonAssignment('example/qml/component/AntDesignSamples.js')
const desktopText = read('example/qml/component/DesktopExamples.qml')
const desktop = JSON.parse(desktopText.match(/readonly property var definitions:\s*(\[[\s\S]*?\n\])/)[1])
const charts = JSON.parse(read('example/data/echarts-options.json'))
const chartLabels = new Map([...read('example/src/ExampleData.cpp').matchAll(/\{QStringLiteral\("value"\), QStringLiteral\("(\w+)"\)\},\s*\{QStringLiteral\("label"\), QString::fromUtf8\(chinese \? "([^"]+)" : "([^"]+)"\)\}/g)]
  .map(([, name, zh, en]) => [name, { zh, en }]))
const guideNames = ['prerequisites', 'build', 'integration', 'features', 'gallery', 'troubleshooting']

function write(file, text) {
  const target = path.join(output, file)
  mkdirSync(path.dirname(target), { recursive: true })
  writeFileSync(target, text)
}

function page(route, body, source, extra = {}) {
  const frontmatter = Object.entries({ source, ...extra }).map(([key, value]) => `${key}: ${JSON.stringify(value)}`).join('\n')
  write(`${route.replace(/^\//, '').replace(/\/$/, '/index') || 'index'}.md`, `---\n${frontmatter}\n---\n\n${body}\n`)
}

function guideRoute(language, hash = '', edition = '') {
  const prefix = `${language === 'en' ? '/en' : ''}${edition}`
  if (!hash) return `${prefix}/guide/getting-started`
  const section = Number(hash.match(/^#(\d)/)?.[1])
  assert(section >= 1 && section <= guideNames.length, `Unknown guide anchor: ${hash}`)
  return `${prefix}/guide/${guideNames[section - 1]}${hash}`
}

function editionNavigation(language, edition, route) {
  const prefix = language === 'en' ? '/en' : ''
  const directory = path.posix.dirname(`${prefix}${edition}${route}`)
  const links = editions.map(({ path: target, label }) => {
    const href = path.posix.relative(directory, `${prefix}${target}${route}`)
    return `<a href="${href}.html"${target === edition ? ' aria-current="page"' : ''}>${label}</a>`
  })
  return `<nav class="edition-switch" aria-label="${language === 'zh' ? '实现版本' : 'Implementation'}">${links.join('')}</nav>\n\n`
}

function guidePages(language, edition, quickStart) {
  const prefix = (language === 'zh' ? '' : '/en') + edition.path
  const file = `guide.${language === 'zh' ? 'zh-CN' : 'en'}.md`
  const source = edition.path ? `website/content${edition.path}/${file}` : `docs/${file}`
  const meta = { titleTemplate: `${edition.label} | EUI` }
  if (edition.revision) meta.sourceUrl = `${edition.repository}/blob/${edition.revision}/docs/${file}`
  let text = read(source)
  if (edition.id === 'python') text = text.replace(/eui_pyside6-[\d.]+-py3-none-any\.whl/g, wheel)
  const headings = [...text.matchAll(/^## (\d+)\. .+$/gm)]
  assert.equal(headings.length, guideNames.length, `The guide structure has changed: ${source}`)
  const start = '/guide/getting-started'
  page(prefix + start, editionNavigation(language, edition.path, start) + quickStart, edition.path ? source : 'website/scripts/generate.mjs', meta)
  for (const [index, heading] of headings.entries()) {
    assert.equal(Number(heading[1]), index + 1, `Unexpected chapter order: ${source}`)
    const route = '/guide/' + guideNames[index]
    const chapter = text.slice(heading.index, headings[index + 1]?.index ?? text.length).trim().replace(/^(#{2,}) /gm, (_, marks) => marks.slice(1) + ' ')
    let body = rewriteLinks(chapter, `docs/${file}`, language, edition.path)
    if (edition.id === 'qtwidgets' && route === '/guide/troubleshooting') {
      body = body.replace('上表中的可选模块', `[构建选项](${prefix}/guide/build)中的可选模块`)
        .replace('corresponding optional module above', `corresponding [optional module](${prefix}/guide/build)`)
    }
    page(prefix + route, editionNavigation(language, edition.path, route) + body, source, meta)
  }
}

function downloadPage(language) {
  const chinese = language === 'zh'
  const prefix = chinese ? '' : '/en'
  const heading = chinese ? '选择版本' : 'Choose a version'
  const intro = chinese
    ? '按项目使用的语言和界面框架选择版本。Qt Quick 和 PySide6 提供桌面 Gallery 下载，Qt Widgets 提供源码和本地构建指南。'
    : 'Choose your language and UI framework. Download the Gallery for Qt Quick or PySide6, or build the native Qt Widgets Gallery from source.'
  const help = chinese
    ? `## 开始开发

- [C++ / Qt Quick](/guide/getting-started)　用 CMake 构建 QML 插件，或[静态链接 EUI](/guide/integration#36-静态链接-eui)。
- [Python / PySide6](/pyside6/guide/getting-started)　在项目的虚拟环境中[安装 wheel](/pyside6/guide/build#22-为应用安装组件库)，再初始化 QML 引擎。
- [C++ / Qt Widgets](/qtwidgets/guide/getting-started)　通过 CMake [链接 EUI::Widgets](/qtwidgets/guide/integration)，在 QWidget 应用中使用[原生组件](/qtwidgets/components/)。

Qt Quick 和 PySide6 共用 [QML 组件与 API](/components/)，可[在线运行 QML 示例](/playground)。Qt Widgets 示例请在[本地 Gallery](/qtwidgets/guide/gallery) 中运行。

## 下载说明

- Gallery 安装包和免安装包自带运行环境。请按系统和处理器架构选择，免安装包需完整解压。
- 可用对应发行版的 SHA256SUMS.txt 校验附件。当前没有 Linux 安装包。
- Qt Widgets 仅提供源码。解压源码后，请按[环境准备](/qtwidgets/guide/prerequisites)配置 Qt Kit 和编译工具。`
    : `## Start developing

- [C++ / Qt Quick](${prefix}/guide/getting-started) — Build the QML plugin with CMake or [link EUI statically](${prefix}/guide/integration#36-link-eui-statically).
- [Python / PySide6](${prefix}/pyside6/guide/getting-started) — [Install the wheel](${prefix}/pyside6/guide/build#22-install-the-library-for-your-application) in a virtual environment and initialize the QML engine.
- [C++ / Qt Widgets](${prefix}/qtwidgets/guide/getting-started) — [Link EUI::Widgets](${prefix}/qtwidgets/guide/integration) with CMake to use [native components](${prefix}/qtwidgets/components/) in a QWidget application.

Qt Quick and PySide6 share the [QML API](${prefix}/components/) and [online QML playground](${prefix}/playground). Run Qt Widgets examples in the [local Gallery](${prefix}/qtwidgets/guide/gallery).

## Download notes

- Gallery installers and portable packages include the runtime. Choose your system and processor, then extract the entire archive if using a portable build.
- Verify release assets with the matching SHA256SUMS.txt. No Linux installer is available.
- Qt Widgets is available as source only. Extract the source and [set up your Qt Kit and compiler](${prefix}/qtwidgets/guide/prerequisites).`
  return `# ${heading}

${intro}

<nav class="version-jumps" aria-label="${heading}">${editions.map(({ id, label }) => `<a href="#${id}">${label.split(' / ')[1]}</a>`).join('')}</nav>

<div class="version-options">
${editions.map(edition => downloadSection(language, edition)).join('\n')}
</div>

${help}`
}

function packageRows(language, edition) {
  const chinese = language === 'zh'
  const python = edition.id === 'python'
  const name = python ? 'EUI-PySide6' : 'EUI'
  const release = releases[edition.id]
  const download = `${edition.repository}/releases/download/v${release}`
  const platforms = [
    ['windows-x64', 'Windows x64'],
    ['windows-x86', 'Windows x86'],
    ['macos-arm64', 'macOS Apple Silicon'],
    ['macos-x64', 'macOS Intel']
  ]
  const rows = platforms.filter(([platform]) => !python || platform !== 'windows-x86').map(([platform, label]) => {
    const url = `${download}/${name}-Gallery-${release}-${platform}`
    const mac = platform.startsWith('macos')
    const installer = mac ? 'DMG' : 'EXE'
    const portable = chinese ? '免安装' : 'Portable'
    return `<li><strong>${label}</strong>
<a href="${url}${mac ? '.dmg' : '-setup.exe'}" aria-label="${name} ${label} ${installer}">${chinese ? '安装包' : 'Installer'} ${installer}</a>
<a href="${url}-portable.zip" aria-label="${name} ${label} ${portable} ZIP">${portable} ZIP</a></li>`
  })
  if (python) rows.push(`<li><strong>Python 3.10+</strong><a href="${download}/${wheel}">Python wheel</a><a href="${download}/eui_pyside6-${release}.tar.gz">${chinese ? '源码包' : 'Source'} .tar.gz</a></li>`)
  return rows.join('\n')
}

function widgetsRows(chinese) {
  const guide = './qtwidgets/guide'
  return `<li><strong>EUI-QtWidgets v${widgetsSource.version}</strong>
<a href="${widgetsSource.repository}/archive/${widgetsSource.revision}.zip">${chinese ? '源码 ZIP' : 'Source ZIP'}</a>
<a href="${widgetsSource.repository}">GitHub</a></li>
<li><strong>${chinese ? '本地构建' : 'Local build'}</strong>
<a href="${guide}/prerequisites.html">${chinese ? '环境准备' : 'Prerequisites'}</a>
<a href="${guide}/build.html">${chinese ? '构建步骤' : 'Build steps'}</a></li>
<li><strong>${chinese ? '接入应用' : 'Application integration'}</strong>
<a href="${guide}/integration.html">${chinese ? 'CMake 接入' : 'CMake'}</a>
<a href="${widgetsRevision}/example/integration/main.cpp">${chinese ? 'C++ 示例' : 'C++ example'}</a></li>
<li><strong>${chinese ? '原生组件' : 'Native widgets'}</strong>
<a href="./qtwidgets/components/">${chinese ? '组件目录' : 'Components'}</a>
<a href="${guide}/gallery.html">${chinese ? '使用 Gallery' : 'Gallery guide'}</a></li>`
}

function downloadSection(language, edition) {
  const chinese = language === 'zh'
  const { id, label, repository: repo, version: documentation } = edition
  const widgets = id === 'qtwidgets'
  const release = widgets ? documentation : releases[id]
  const description = {
    cpp: chinese ? '用 CMake 构建 QML 插件，支持 Qt 5.15.2 和 Qt 6.5+。' : 'Build the QML plugin with CMake for Qt 5.15.2 or Qt 6.5+.',
    python: chinese ? '使用 Python 3.10+ 安装 wheel，通过 PySide6 初始化 QML 引擎。' : 'Install the wheel with Python 3.10+ and initialize QML with PySide6.',
    qtwidgets: chinese ? '用 C++17 和 Qt 5.15 或 Qt 6 构建原生 QWidget 应用。仅提供源码。' : 'Build native QWidget apps with C++17 and Qt 5.15 or Qt 6. Source only.'
  }
  const extra = widgets
    ? `<a href="${widgetsRevision}/docs/migration.${chinese ? 'zh-CN' : 'en'}.md">${chinese ? '迁移说明' : 'Migration'}</a>
<a href="./qtwidgets/guide/troubleshooting.html">${chinese ? '常见问题' : 'Troubleshooting'}</a>`
    : `<a href="${repo}/releases">${chinese ? '全部发行版' : 'Releases'}</a>
<a href="${repo}">${chinese ? '源码' : 'Source'}</a>
<a href="${repo}/releases/download/v${release}/SHA256SUMS.txt">SHA256</a>`
  return `<section class="version-option" id="${id}">
<h2>${label}<span>v${release}</span></h2>
<p>${description[id]}</p>
<ul>${widgets ? widgetsRows(chinese) : packageRows(language, edition)}</ul>
<div class="version-option-actions">
<a href=".${edition.path}/guide/getting-started.html">${chinese ? '使用指南' : 'Guide'} v${documentation}</a>
<a href=".${edition.path}/changelog.html">${chinese ? '更新记录' : 'Changelog'}</a>
${extra}
</div>
</section>`
}

function changelogPage(language, edition) {
  const chinese = language === 'zh'
  const { id, label, path: folder, revision } = edition
  const source = folder ? `website/content${folder}/CHANGELOG.md` : 'CHANGELOG.md'
  const sections = read(source).split(/^## /m).slice(1)
  assert(sections.length, 'No changelog versions found')
  const entries = sections.map(section => {
    const end = section.indexOf('\n')
    const heading = section.slice(0, end)
    const translations = section.slice(end).split(id === 'python' ? /(?=^1\. )/m : /^English: */m).map(text => text.trim()).filter(Boolean)
    assert(translations.length === 2 && translations.every(Boolean), `Missing changelog translation: ${heading}`)
    return `## ${heading}\n\n${translations[chinese ? 0 : 1]}`
  })
  const introduction = chinese
    ? '# 更新记录\n\n记录各版本的功能、修复和兼容性变化。'
    : '# Changelog\n\nFeatures, fixes, and compatibility changes for each version.'
  const prefix = chinese ? '' : '/en'
  const implementation = `${path.posix.basename(edition.repository)} · ${label} · v${edition.version}`
  const download = id === 'qtwidgets' ? (chinese ? '获取源码' : 'Get source') : `${chinese ? '下载发行版' : 'Download release'} v${releases[id]}`
  const body = editionNavigation(language, folder, '/changelog') + introduction + `\n\n**${implementation}**　[${download}](${prefix}/versions#${id})\n\n` + entries.join('\n\n')
  const meta = { titleTemplate: `${label} | EUI` }
  if (revision) meta.sourceUrl = `${edition.repository}/blob/${revision}/CHANGELOG.md`
  page(`${prefix}${folder}/changelog`, body, source, meta)
}

function screenshotMarkup(target, title, original = '') {
  const images = /-dark-(zh|en)\.png$/.test(target)
    ? [target] : [target, target.replace(/-(zh|en)\.png$/, '-dark-$1.png')]
  return images.map((image, index) => {
    assert(existsSync(path.join(output, 'public', image)), `Missing themed screenshot: ${image}`)
    const theme = images.length > 1 ? ` data-preview-theme="${index ? 'dark' : 'light'}"` : ''
    const markup = `<img${original ? '' : theme} src="${image}" alt="${escape(title)}" loading="lazy">`
    return original ? `<a${theme} href="${original}${image}" target="_blank" rel="noreferrer">${markup}</a>` : markup
  }).join('')
}

function rewriteLinks(text, source, language, edition = '') {
  const prefix = language === 'en' ? '/en' : ''
  const snapshot = editions.find(item => item.path === edition)
  let fence = false
  return text.split('\n').map(line => {
    if (/^\s*```/.test(line)) fence = !fence
    if (fence) return line
    // Inline C++ initializer lists would otherwise be parsed as Vue expressions.
    if (line.includes('{{')) line = line.replace(/`([^`]*\{\{[^`]*)`/g, (_, code) => `<code v-pre>${escape(code)}</code>`)
    if (/^#{1,6} /.test(line) && !line.includes('{#')) {
      const slug = line.replace(/^#+ /, '').toLowerCase().replace(/[^\p{L}\p{N}_ -]/gu, '').replaceAll(' ', '-')
      line += ` {#${slug}}`
    }
    return line.replace(/(!?\[[^\]]*\])\(([^)]+)\)/g, (original, label, target) => {
      if (/^(?:[\w+.-]+:|\/)/.test(target)) return original
      const [file, anchor] = target.split('#')
      const hash = anchor ? `#${anchor}` : ''
      const resolved = file ? path.posix.normalize(path.posix.join(path.posix.dirname(source), file)) : source
      let route
      if (/^docs\/guide\.(zh-CN|en)\.md$/.test(resolved)) {
        route = guideRoute(resolved.includes('zh-CN') ? 'zh' : 'en', hash, edition)
      } else if (resolved === 'README.md' || resolved === 'docs/README.zh-CN.md') {
        if (edition === '/qtwidgets') route = `${prefix}/qtwidgets/guide/getting-started${hash ? '#build-gallery' : ''}`
        else route = edition ? `${prefix}/versions#python` : `${resolved === 'README.md' ? '/en' : ''}/` + hash
      } else if (/^docs\/component-alignment\.(zh-CN|en)\.md$/.test(resolved)) {
        route = `${prefix}/qtwidgets/components/${hash}`
      } else if (resolved === 'CHANGELOG.md') {
        route = `${prefix}${edition}/changelog${hash}`
      } else if (resolved === 'docs/primevue-completion.md' && !edition) {
        route = `${prefix}/guide/extensions${hash}`
      } else if (resolved === 'docs/screenshots/README.md') {
        route = `${prefix}/guide/screenshots${hash}`
      } else if (/^docs\/screenshots\/[^/]+\/[^/]+\.png$/.test(resolved)) {
        route = '/' + resolved.replace(/^docs\//, '')
        if (label.startsWith('!')) return screenshotMarkup(route, label.slice(2, -1))
      } else {
        if (!edition) assert(existsSync(path.join(root, resolved)), `Missing document target: ${source} -> ${target}`)
        route = `${snapshot.repository}/blob/${snapshot.revision || 'master'}/${resolved}${hash}`
      }
      return `${label}(${route})`
    })
  }).join('\n')
}

function dedent(text) {
  const lines = text.replace(/^\n/, '').trimEnd().split('\n')
  const indentation = Math.min(...lines.filter(line => line.trim()).map(line => line.match(/^\s*/)[0].length))
  return lines.map(line => line.slice(indentation)).join('\n')
}

function translateCode(code, language) {
  return code.replace(/\bELocale\.texts\.(\w+)\b/g, (original, key) => locales[language][key] ? `qsTr(${JSON.stringify(locales[language][key])})` : original)
}

function examples(item, language) {
  const result = [...(prime[item.name]?.cases || []), ...(core[item.name] || []), ...(desktop.find(entry => entry.name === item.name)?.cases || [])].map(sample => ({
    title: locales[language][sample.title] || sample.title,
    code: sample.code
  }))
  if (item.name === 'EECharts') {
    for (const [name, option] of Object.entries(charts)) result.push({
      title: chartLabels.get(name)?.[language] || name,
      code: `import EUI 1.0\nimport QtQuick 2.15\n\nEECharts {\n    height: 360\n    width: parent.width\n    option: (${JSON.stringify(option, null, 4).replace(/\n/g, '\n    ')})\n}`
    })
  }
  const qml = read(`example/qml/component/${item.source}`)
  for (const section of qml.split(/\bExampleSection\s*\{/).slice(1)) {
    if (section.match(/componentName: "(\w+)"/)?.[1] !== item.name) continue
    const expressions = /code:\s*(?:GalleryStyle\.sourceCode\(`([\s\S]*?)`\)|exampleData\.samples\.(\w+))/g
    for (const match of section.matchAll(expressions)) {
      const preceding = section.slice(0, match.index)
      const title = [...preceding.matchAll(/title: (?:ELocale\.texts\.(\w+)|"([^"]+)")/g)].at(-1)
      const code = match[1] !== undefined ? dedent(match[1]) : samples.get(match[2])?.[language]
      assert(code, `Missing Gallery sample: ${item.name} ${match[2]}`)
      result.push({ title: locales[language][title?.[1]] || title?.[2] || item[language], code })
    }
  }
  const unique = new Map()
  for (const sample of result) {
    let code = translateCode(sample.code, language).trim()
    if (!/^import /m.test(code)) code = `import EUI 1.0\nimport QtQuick 2.15\n\n${code}`
    if (!unique.has(code)) unique.set(code, { title: sample.title, code })
  }
  return [...unique.values()]
}

function interfaces(name, visited = new Set()) {
  if (visited.has(name)) return { signals: [], methods: [] }
  visited.add(name)
  const file = qmlTypes.get(name)
  if (file) {
    const text = read(file)
    const base = text.match(/^(\w+)\s*\{/m)?.[1]
    const inherited = base ? interfaces(base, visited) : { signals: [], methods: [] }
    return {
      signals: [...inherited.signals, ...[...text.matchAll(/^ {4}signal ([^\n]+)/gm)].map(match => ({ signature: match[1], owner: name }))],
      methods: [...inherited.methods, ...[...text.matchAll(/^ {4}function (\w+\([^\n]*\))\s*\{/gm)].map(match => ({ signature: match[1], owner: name }))]
    }
  }
  const header = api[name]?.properties.find(row => row.owner === name && row.source.endsWith('.h'))?.source
  if (!header) return { signals: [], methods: [] }
  const text = read(header)
  const signalSection = text.match(/signals:\s*([\s\S]*?)(?:\n(?:private|public|protected):|\n\};)/)?.[1] || ''
  return {
    signals: [...signalSection.matchAll(/void ([^;]+);/g)].map(match => ({ signature: match[1].replace(/\s+/g, ' '), owner: name })),
    methods: [...text.matchAll(/Q_INVOKABLE\s+([^;]+);/g)].map(match => ({ signature: match[1].replace(/\s+/g, ' '), owner: name }))
  }
}

function propertyReference(rows, language) {
  const chinese = language === 'zh'
  let text = '<div class="api-reference" v-pre>\n'
  text += `<div class="api-reference-head"><span>${chinese ? '属性' : 'Property'}</span><span>${chinese ? '说明' : 'Description'}</span><span>${chinese ? '取值与默认值' : 'Values and default'}</span></div>\n`
  for (const row of rows) {
    const id = `property-${escape(row.name)}`
    const defaultValue = row.default?.[language] ?? '—'
    const details = row.details?.[language]
    text += `<section class="api-property" id="${id}"><div class="api-property-heading"><span class="api-property-name"><code>${escape(row.name)}</code></span><span class="api-type">${escape(row.type)}</span>`
    if (row.readonly) text += `<span class="api-readonly">${chinese ? '只读' : 'Read only'}</span>`
    text += `</div><div class="api-property-body"><p class="api-description">${escape(row.description?.[language])}</p></div><div class="api-property-values">`
    if (details && details !== 'true / false') {
      const formatted = details.split(/("[^"\n]*"|\b[A-Z]\w*(?:\.\w+)+\b)/g)
        .map((value, index) => index % 2 ? `<code>${escape(value)}</code>` : escape(value).replaceAll('\n', '<br>')).join('')
      text += `<p class="api-details">${formatted}</p>`
    }
    text += `<div class="api-default"><span class="api-default-label">${chinese ? '默认值' : 'Default'}</span>`
    text += defaultValue.length > 80
      ? `<details><summary>${chinese ? '展开默认值' : 'Show default value'}</summary><pre><code>${escape(defaultValue)}</code></pre></details>`
      : `<code class="api-default-value">${escape(defaultValue)}</code>`
    text += '</div></div></section>\n'
  }
  return text + '</div>\n\n'
}

function interfaceReference(entries, kind, language) {
  const unique = new Map(entries.map(entry => [entry.signature.match(/(\w+)\s*\(/)[1], entry]))
  const rows = [...unique.entries()].map(([name, entry]) => ({ name, entry, description: describeInterface(entry, kind, language) })).filter(row => row.description)
  if (!rows.length) return ''
  const chinese = language === 'zh'
  let text = `## ${kind === 'signals' ? chinese ? '信号' : 'Signals' : chinese ? '方法' : 'Methods'}\n\n`
  text += `<div class="api-interfaces" v-pre><div class="api-interface-head"><span>${chinese ? '签名' : 'Signature'}</span><span>${chinese ? '作用' : 'Purpose'}</span></div>\n`
  for (const { name, entry, description } of rows) {
    const parameters = entry.signature.match(/\(([\s\S]*)\)$/)[1]
    const signature = kind === 'signals' ? entry.signature : `${name}(${parameters.split(',').filter(value => value.trim()).map(value => {
      const parameter = value.split('=')[0].trim().match(/(\w+)$/)?.[1]
      assert(parameter, `Cannot read method parameter: ${entry.owner}.${entry.signature}`)
      return parameter
    }).join(', ')})`
    text += `<section class="api-interface" id="${kind === 'signals' ? 'signal' : 'method'}-${name}"><code>${escape(signature)}</code><p>${escape(description)}</p></section>\n`
  }
  return text + '</div>\n\n'
}

function screenshotPage(language) {
  const chinese = language === 'zh'
  const local = value => value.split(' / ')[chinese ? 0 : 1] || value
  let text = chinese ? '# 功能截图\n\n点击图片查看完整的 Gallery 窗口。\n\n' : '# Feature screenshots\n\nOpen an image to view the complete Gallery window.\n\n'
  text += '<div class="screenshot-grid">\n'
  for (const line of read('docs/screenshots/README.md').split('\n')) {
    if (!line.startsWith('|')) continue
    const cells = line.split('|').map(value => value.trim())
    const image = cells[2]?.match(/\]\(([^)]+)-(?:zh|en)\.png\)/)?.[1]
    if (!image) continue
    const target = `/screenshots/${image}-${language}.png`
    const title = local(cells[1])
    text += `<figure>${screenshotMarkup(target, title, chinese ? '..' : '../..')}<figcaption><strong>${escape(title)}</strong><span>${escape(local(cells[3]))}</span></figcaption></figure>\n`
  }
  return text + '</div>\n'
}

function componentIndex(language, widgets) {
  const chinese = language === 'zh'
  const prefix = chinese ? '' : '/en'
  const file = `docs/component-alignment.${chinese ? 'zh-CN' : 'en'}.md`
  const meta = { pageClass: 'component-index' }
  let index
  if (widgets) {
    meta.sourceUrl = `${widgetsRevision}/${file}`
    index = chinese
      ? `# Qt Widgets 组件目录\n\nv${widgetsSource.version} 包含 ${components.length} 个原生组件。点击组件名查看 C++ 类声明。在[本地 Gallery](/qtwidgets/guide/gallery) 搜索同名组件，运行示例并复制 C++ 代码。\n\n[接入 QWidget 应用](/qtwidgets/guide/integration) · [QML 组件目录](/components/)\n\n`
      : `# Qt Widgets components\n\nSelect one of the ${components.length} native components to open its C++ declaration in v${widgetsSource.version}. Search for the same name in the [local Gallery](/en/qtwidgets/guide/gallery) to run and copy C++ examples.\n\n[Integrate with QWidget](/en/qtwidgets/guide/integration) · [QML components](/en/components/)\n\n`
  } else {
    index = chinese
      ? `# QML 组件目录\n\nQt Quick 和 PySide6 共用以下 ${components.length} 个组件。打开组件即可查看 QML 示例、属性、信号与方法。使用 QWidget 开发请查看 [Qt Widgets 组件目录](/qtwidgets/components/)。\n\n`
      : `# QML components\n\nQt Quick and PySide6 share these ${components.length} components. Open a component for QML examples, properties, signals and methods. For native C++ APIs, see [Qt Widgets components](/en/qtwidgets/components/).\n\n`
  }
  for (const group of groups) {
    const items = group.items.filter(item => !item.demo)
    index += `## ${group[language]} <span class="group-count">${items.length}</span> {#${group.id}}\n\n<div class="component-links">\n`
    for (const item of items) {
      const link = widgets ? `id="${item.name}" href="${widgetsRevision}/${widgetDeclarations[item.name]}"` : `href="./${item.name}.html"`
      index += `<a ${link}><span>${item.name}</span><small>${escape(item[language])}</small></a>\n`
    }
    index += '</div>\n\n'
  }
  page(`${prefix}${widgets ? '/qtwidgets' : ''}/components/`, index, widgets ? file : 'example/src/ExampleCatalog.cpp', meta)
}

function componentPage(item, language) {
  const chinese = language === 'zh'
  const prefix = chinese ? '' : '/en'
  const documentation = api[item.name]
  const sampleList = prepareExamples(item.name, examples(item, language), language)
  const declarations = interfaces(item.name)
  const introduced = item.introducedIn ? `<span class="component-introduced">${chinese ? '引入于' : 'Introduced in'} ${item.introducedIn}</span>` : ''
  let text = `<div class="component-breadcrumb"><a href="./">${chinese ? '组件' : 'Components'}</a><span>/</span><a href="./#${item.group.id}">${item.group[language]}</a>${introduced}</div>\n\n`
  text += `# ${item.name} <span class="component-subtitle">${escape(item[language])}</span>\n\n`
  text += `<div class="component-meta">\n\n\`import EUI 1.0\`\n\n[${chinese ? 'Qt Widgets 版' : 'Qt Widgets edition'}](${prefix}/qtwidgets/components/#${item.name})\n\n</div>\n\n`
  text += `## ${chinese ? '示例与代码' : 'Examples'}\n\n`
  for (const sample of sampleList) {
    text += `### ${escape(sample.title)}\n\n<QmlPlayground initial="${item.name}" :examples="${escape(JSON.stringify([sample]))}" />\n\n`
  }
  text += `## ${chinese ? '属性' : 'Properties'}\n\n`
  text += propertyReference(documentation.properties, language)
  for (const kind of ['signals', 'methods']) text += interfaceReference(declarations[kind], kind, language)
  page(`${prefix}/components/${item.name}`, text, 'example/data/component-api.json', { pageClass: 'component-page', outline: [2, 2] })
  return sampleList.length
}

// Only generated output may be replaced; repository documentation remains the source.
assert.equal(output, path.resolve(root, 'website/.generated'))
rmSync(output, { recursive: true, force: true })
mkdirSync(path.join(output, 'public'), { recursive: true })
const runtimeDirectory = path.join(root, 'website/playground/runtime')
for (const file of ['eui-playground.js', 'eui-playground.wasm', 'qtloader.js']) {
  assert(existsSync(path.join(runtimeDirectory, file)), `Missing browser runtime: ${file}`)
  const target = path.join(output, 'public/playground', file)
  mkdirSync(path.dirname(target), { recursive: true })
  copyFileSync(path.join(runtimeDirectory, file), target)
}
const loaderPath = path.join(output, 'public/playground/qtloader.js')
const loaderSource = readFileSync(loaderPath, 'utf8')
const fetchCall = 'return fetch(fullPath).then('
assert(loaderSource.includes(fetchCall), 'Qt loader fetch hook has changed')
const loader = loaderSource.replace(fetchCall, 'return (config.fetch || fetch)(fullPath).then(')
writeFileSync(loaderPath, loader)
const loaderVersion = createHash('sha256').update(loader).digest('hex').slice(0, 12)
writeFileSync(path.join(output, 'public/playground/runtime.html'),
  readFileSync(path.join(root, 'website/playground/runtime.html'), 'utf8').replace('src="qtloader.js"', `src="qtloader.js?v=${loaderVersion}"`))
// Avoid .gz: static servers may decode that suffix before the progress reader sees the bytes.
writeFileSync(path.join(output, 'public/playground/eui-playground.wasm.gzip'),
  gzipSync(readFileSync(path.join(runtimeDirectory, 'eui-playground.wasm')), { level: 9 }))
copyFileSync(path.join(root, 'website/playground/NOTICE.txt'), path.join(output, 'public/playground/NOTICE.txt'))
mkdirSync(path.join(output, 'public/playground/licenses'), { recursive: true })
for (const [file, name] of [
  ['LICENSE', 'EUI-MIT.txt'],
  ['packaging/licenses/Qt-GPL-3.0.txt', 'Qt-GPL-3.0.txt'],
  ['website/.vitepress/theme/fonts/NotoSansSC-OFL.txt', 'NotoSansSC-OFL.txt']
]) copyFileSync(path.join(root, file), path.join(output, 'public/playground/licenses', name))
copyFileSync(path.join(root, 'assets/eui-mark.svg'), path.join(output, 'public/eui-mark.svg'))
const screenshotDirectory = path.join(root, `docs/screenshots/${screenshotVersion}`)
assert(existsSync(screenshotDirectory), `No screenshots for EUI ${screenshotVersion}; refresh them before building the site`)
for (const file of readdirSync(screenshotDirectory)) {
  if (!file.endsWith('.png')) continue
  const target = path.join(output, `public/screenshots/${screenshotVersion}`, file)
  mkdirSync(path.dirname(target), { recursive: true })
  copyFileSync(path.join(screenshotDirectory, file), target)
}

let exampleCount = 0
const missingExamples = []
for (const language of ['zh', 'en']) {
  const chinese = language === 'zh'
  const prefix = chinese ? '' : '/en'
  page(`${prefix}/`, '<DocsHome />', 'website/.vitepress/theme/DocsHome.vue', { layout: 'page', title: chinese ? 'Qt Quick、PySide6 和 Qt Widgets 桌面组件库' : 'Qt Quick, PySide6 and Qt Widgets desktop components' })
  page(`${prefix}/playground`, chinese
    ? '# QML 在线体验\n\n这里运行 Qt Quick 和 PySide6 共用的 [QML 示例](/components/)。编辑代码后点击「运行」，首次运行会下载 Qt 运行器。Qt Widgets 的 C++ 示例请在[本地 Gallery](/qtwidgets/guide/gallery) 中运行。\n\n<QmlPlayground />'
    : '# QML playground\n\nEdit a [QML example](/en/components/) for Qt Quick or PySide6 and select Run. The first run downloads the Qt runtime. Run native Qt Widgets C++ examples in the [local Gallery](/en/qtwidgets/guide/gallery).\n\n<QmlPlayground />',
    'website/playground/main.cpp', { sidebar: false, aside: false, outline: false, pageClass: 'qml-playground-page' })
  const quickStart = chinese
    ? `# 快速开始

使用 C++ 和 Qt Quick 构建 QML 应用。可以先[在线运行 QML 示例](/playground)，也可以切换到 [PySide6 指南](/pyside6/guide/getting-started)或 [Qt Widgets 指南](/qtwidgets/guide/getting-started)。

## 体验 C++ Gallery

在[版本下载](/versions#cpp)中选择适合系统和架构的 Gallery。安装或完整解压后运行，无需预先安装 Qt SDK。

在 Gallery 中搜索组件，体验交互，并展开或复制示例源码。[了解 Gallery](/guide/gallery)。

## 在 C++ 应用中使用

1. 按[环境准备](/guide/prerequisites)配置 Qt Kit 和编译工具。
2. 使用与应用一致的 Qt 版本、架构和配置[构建 EUI](/guide/build)。仅安装了 Qt 6 时，参照 [Qt 6.5+ 构建说明](/guide/build#23-只安装-qt-6-时构建)。
3. 按[接入指南](/guide/integration)加载 QML 插件，或在源码构建中[静态链接 EUI](/guide/integration#36-静态链接-eui)。`
    : `# Quick start

Build a QML app with C++ and Qt Quick. [Try QML online](/en/playground) or switch to the [PySide6 guide](/en/pyside6/guide/getting-started) or the [Qt Widgets guide](/en/qtwidgets/guide/getting-started).

## Try the C++ Gallery

Download a Gallery package for your system and architecture from [Downloads](/en/versions#cpp). Install it or extract the complete portable package. A packaged Gallery does not require a Qt SDK.

Search for a component, try its interactions, and expand or copy its example source. [Learn about the Gallery](/en/guide/gallery).

## Use EUI in a C++ application

1. Set up a Qt Kit and compiler using the [prerequisites](/en/guide/prerequisites).
2. [Build EUI](/en/guide/build) with the same Qt version, architecture and configuration as your app. If you only have Qt 6 installed, follow the [Qt 6.5+ build steps](/en/guide/build#23-build-with-only-qt-6-installed).
3. Load the QML plugin using the [integration example](/en/guide/integration), or [link EUI statically](/en/guide/integration#36-link-eui-statically) when building from source.`
  const quickExample = `

\`\`\`qml
import EUI 1.0
import QtQuick 2.15

EButton {
    text: "${chinese ? '保存' : 'Save'}"
    styleType: EStyle.Primary
}
\`\`\`

${chinese ? '在[组件目录](/components/)中查看用法、属性、信号和方法。' : 'Browse the [component directory](/en/components/) for examples, properties, signals and methods.'}`
  const pythonGuideFile = `website/content/pyside6/guide.${chinese ? 'zh-CN' : 'en'}.md`
  const pythonQuickStart = read(pythonGuideFile).split(/^## /m)[0].trim().split('\n\n').filter((_, index) => index !== 1).join('\n\n')
  const pythonSteps = chinese
    ? `## 开始使用\n\n本指南对应 v${pythonVersion} 源码。[下载 Gallery 或 wheel](/versions#python) 时请使用已发布的 v${releases.python}。\n\n1. 按[环境准备](${prefix}/pyside6/guide/prerequisites)安装 Python 和依赖。\n2. 按[安装与运行](${prefix}/pyside6/guide/build)体验 Gallery 或安装 wheel。\n3. 跟随[接入应用](${prefix}/pyside6/guide/integration)初始化 QML 引擎并运行示例。\n\n组件功能与接口见[组件目录](${prefix}/components/)，发行变化见[Python / PySide6 更新记录](${prefix}/pyside6/changelog)。`
    : `## Get started\n\nThis guide covers the v${pythonVersion} source. The [Gallery and wheel downloads](/en/versions#python) use the published v${releases.python} packages.\n\n1. Install Python and dependencies using the [prerequisites](${prefix}/pyside6/guide/prerequisites).\n2. Follow [installation and running](${prefix}/pyside6/guide/build) to try the Gallery or install a wheel.\n3. Follow [application integration](${prefix}/pyside6/guide/integration) to initialize the QML engine and run the example.\n\nSee the [component directory](${prefix}/components/) for APIs and the [Python / PySide6 changelog](${prefix}/pyside6/changelog) for release changes.`
  const widgetsIntro = chinese
    ? `# Qt Widgets 快速开始

EUI-QtWidgets v${widgetsSource.version} 用于 C++17 的原生 QWidget 应用。通过 CMake 链接 \`EUI::Widgets\`，无需 QML 引擎。

## 构建并运行 Gallery {#build-gallery}

从[版本下载](/versions#qtwidgets)获取并解压源码。按[环境准备](/qtwidgets/guide/prerequisites)安装 Qt 5.15 或 Qt 6、CMake 3.20+ 和 Ninja。在源码根目录打开开发者 PowerShell，将 \`$qtKit\` 改为实际的 Qt 目录。

以下配置只需要 Widgets、Network 和 PrintSupport。需要图表和媒体播放时，请按[构建指南](/qtwidgets/guide/build)安装可选模块并开启相应选项。`
    : `# Qt Widgets quick start

Build native QWidget apps with EUI-QtWidgets v${widgetsSource.version} and C++17. Link \`EUI::Widgets\` with CMake. No QML engine is required.

## Build and run the Gallery {#build-gallery}

[Download and extract the source](/en/versions#qtwidgets). Follow the [prerequisites](/en/qtwidgets/guide/prerequisites) to set up Qt 5.15 or Qt 6, CMake 3.20+ and Ninja. Open Developer PowerShell in the source directory and replace \`$qtKit\` with your Qt path.

This configuration needs only Widgets, Network and PrintSupport. For charts and media playback, [install and enable the optional modules](/en/qtwidgets/guide/build).`
  const widgetsCommands = `

\`\`\`powershell
$qtKit = 'D:/Qt/6.8.3/msvc2022_64'
$env:PATH = "$qtKit/bin;" + $env:PATH
cmake -S . -B build/local -G Ninja -DCMAKE_BUILD_TYPE=Release \`
    "-DCMAKE_PREFIX_PATH=$qtKit" -DEUI_WITH_WEBENGINE=OFF -DEUI_WITH_MULTIMEDIA=OFF
cmake --build build/local --target example --parallel
& ./bin/Release/example.exe --language ${language} --component ETable
\`\`\`

`
  const widgetsSteps = chinese
    ? `启动后会打开表格示例。点击“展开源码”查看 C++ 代码，或在 [Gallery](/qtwidgets/guide/gallery) 中搜索[组件目录](/qtwidgets/components/)里的类名。

## 接入应用

按[接入指南](/qtwidgets/guide/integration)用 \`add_subdirectory\` 引入源码，或用 \`find_package\` 加载已安装的 SDK。两种方式都链接 \`EUI::Widgets\`。参阅 [C++ 示例](${widgetsRevision}/example/integration/main.cpp)和[更新记录](/qtwidgets/changelog)。`
    : `The Gallery opens the table example. Select **Show source** to view the C++ code, or search the [Gallery](/en/qtwidgets/guide/gallery) for a class in the [component directory](/en/qtwidgets/components/).

## Integrate with your app

[Add the source or an installed SDK](/en/qtwidgets/guide/integration) with \`add_subdirectory\` or \`find_package\`. Both approaches link \`EUI::Widgets\`. See the [C++ example](${widgetsRevision}/example/integration/main.cpp) and [changelog](/en/qtwidgets/changelog).`
  const starts = {
    cpp: quickStart + quickExample,
    python: pythonQuickStart + '\n\n' + pythonSteps,
    qtwidgets: widgetsIntro + widgetsCommands + widgetsSteps
  }
  for (const edition of editions) {
    guidePages(language, edition, starts[edition.id])
    changelogPage(language, edition)
  }
  page(`${prefix}/versions`, downloadPage(language), 'website/scripts/generate.mjs', { pageClass: 'versions-page', aside: false })
  page(`${prefix}/guide/screenshots`, screenshotPage(language), 'docs/screenshots/README.md')
  let extensionText = read('docs/primevue-completion.md')
  if (!chinese) extensionText = extensionText.replace(/^(# .+)\n/, '$1\n\n::: info\nThis additional interaction reference is maintained in Chinese. Component properties and examples are available in English in the component directory.\n:::\n')
  page(`${prefix}/guide/extensions`, rewriteLinks(extensionText, 'docs/primevue-completion.md', language), 'docs/primevue-completion.md')
  componentIndex(language, false)
  componentIndex(language, true)
  for (const item of components) {
    const count = componentPage(item, language)
    if (language === 'zh') {
      exampleCount += count
      if (!count) missingExamples.push(item.name)
    }
  }
}

write('site.json', JSON.stringify({ version, pythonVersion, editions, releases, screenshotVersion, groups, componentCount: components.length, exampleCount, missingExamples }, null, 2))
console.log(`Generated EUI ${version}: ${components.length} component pages per language, ${exampleCount} examples, ${guideNames.length} shared guide chapters.`)
if (missingExamples.length) console.log(`Source links provided for components without standalone snippets: ${missingExamples.join(', ')}`)
