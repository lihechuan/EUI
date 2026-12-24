import assert from 'node:assert/strict'
import { existsSync, readFileSync, readdirSync } from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import { createMarkdownRenderer } from 'vitepress'

const source = fileURLToPath(new URL('../.generated/', import.meta.url))
const repository = path.resolve(source, '../..')
const site = JSON.parse(readFileSync(path.join(source, 'site.json')))
const api = JSON.parse(readFileSync(path.join(repository, 'example/data/component-api.json')))
const widgets = JSON.parse(readFileSync(path.join(repository, 'website/content/qtwidgets/source.json')))
const published = JSON.parse(readFileSync(path.join(repository, 'website/content/qtwidgets/components.json')))
const { components: development } = JSON.parse(readFileSync(path.join(repository, 'website/content/qtwidgets/development.json')))
const usage = JSON.parse(readFileSync(path.join(repository, 'website/content/development.json')))
const widgetsRevision = `${widgets.repository}/blob/${widgets.revision}`
const editions = new Map([['', 'C++ / Qt Quick'], ['/pyside6', 'Python / PySide6'], ['/qtwidgets', 'C++ / Qt Widgets']])
assert.equal(widgets.repository, 'https://github.com/lihechuan/EUI-QtWidgets')
assert.match(widgets.revision, /^[a-f0-9]{40}$/)
const renderer = await createMarkdownRenderer(source)
const pages = new Map()

function collect(directory) {
  for (const entry of readdirSync(directory, { withFileTypes: true })) {
    const absolute = path.join(directory, entry.name)
    if (entry.isDirectory() && entry.name !== 'public') collect(absolute)
    if (!entry.isFile() || !entry.name.endsWith('.md')) continue
    const relative = path.relative(source, absolute).replaceAll('\\', '/')
    const text = readFileSync(absolute, 'utf8')
    const html = renderer.render(text, { path: absolute, relativePath: relative })
    const url = '/' + relative.replace(/\.md$/, '.html')
    const page = { relative, text, html, ids: new Set([...html.matchAll(/\bid="([^"]+)"/g)].map(match => match[1])) }
    pages.set(url, page)
    if (url.endsWith('/index.html')) pages.set(url.replace(/index\.html$/, ''), page)
  }
}

collect(source)
for (const prefix of ['', '/en']) {
  assert(!pages.has(`${prefix}/guide/deployment.html`), 'Deployment instructions must not be published in the user guide')
  assert.match(pages.get(`${prefix}/guide/troubleshooting.html`).text, /^# 6\. /m, 'Troubleshooting must follow the Gallery chapter')
}
for (const [url, heading, language] of [['/versions.html', '选择版本', 'zh-CN'], ['/en/versions.html', 'Choose a version', 'en']]) {
  const page = pages.get(url)
  assert(page, `Missing version selector: ${url}`)
  assert.match(page.text, new RegExp(`^# ${heading}$`, 'm'))
  const options = page.html.match(/<div class="version-options">([\s\S]*?)<\/section>\s*<\/div>/)?.[0] || ''
  const cards = [...options.matchAll(/<section class="version-option" id="([^"]+)">([\s\S]*?)<\/section>/g)]
  assert.deepEqual(cards.map(([, id]) => id), ['cpp', 'python', 'qtwidgets'], `Missing edition cards in ${url}`)
  for (const [index, [edition, label]] of [...editions].entries()) {
    const [, id, card] = cards[index]
    const version = site.releases[id]
    assert(card.includes(`<h2>${label}<span>v${version}</span>`), `Wrong edition heading in ${url}#${id}`)
    assert(card.includes(`href=".${edition}/guide/getting-started.html"`), `Missing guide in ${id}`)
    assert(card.includes(`href=".${edition}/changelog.html"`), `Missing changelog in ${id}`)
  }
  const widgetsCard = cards[2][2]
  assert(widgetsCard.includes(`href="${widgets.repository}/archive/${widgets.revision}.zip"`))
  assert(page.text.includes(widgets.repository + '/releases'))
  assert(!/仅提供源码|source only/i.test(page.text), 'All three editions offer Gallery packages')
  assert(page.text.includes('https://github.com/lihechuan/EUI/releases'))
  assert(page.text.includes('https://github.com/lihechuan/EUI-PySide6/releases'))
  assert(page.text.includes('Windows x64') && page.text.includes('macOS Intel') && page.text.includes('Apple Silicon'))
  const prefix = language === 'en' ? '/en' : ''
  for (const edition of editions.keys()) assert(page.text.includes(`](${prefix}${edition}/guide/getting-started)`), `Missing development path: ${edition}`)
  for (const path of ['components/', 'guide/integration']) assert(page.text.includes(`](${prefix}/qtwidgets/${path})`))
  for (const [edition, repo] of [['cpp', 'EUI'], ['python', 'EUI-PySide6'], ['qtwidgets', 'EUI-QtWidgets']]) {
    assert(page.ids.has(edition), `Missing download anchor: ${edition}`)
    const release = site.releases[edition]
    const download = `https://github.com/lihechuan/${repo}/releases/download/v${release}/`
    const assets = [...page.html.matchAll(/href="([^"]+)"/g)].map(match => match[1]).filter(link => link.startsWith(download))
    assert.equal(assets.length, 9, `Unexpected package count: ${repo}`)
    assert.equal(new Set(assets).size, assets.length, `Duplicate packages: ${repo}`)
    assert(assets.includes(download + 'SHA256SUMS.txt'))
    assert.equal(assets.some(link => link.includes('windows-x86')), edition !== 'python')
    if (edition === 'qtwidgets') {
      for (const platform of ['windows-x64-qt5', 'windows-x86-qt5', 'macos-arm64-qt6', 'macos-x64-qt6']) {
        const base = `${download}EUI-QtWidgets-Gallery-${release}-${platform}`
        assert(assets.includes(base + (platform.startsWith('windows') ? '-setup.exe' : '.dmg')))
        assert(assets.includes(base + '-portable.zip'))
      }
    }
    if (edition === 'python') {
      const wheel = `eui_pyside6-${release}-py3-none-any.whl`
      assert(assets.includes(download + wheel))
      assert(assets.includes(download + `eui_pyside6-${release}.tar.gz`))
      assert(pages.get(`${prefix}/pyside6/guide/build.html`).text.includes('pip install ./' + wheel))
    }
  }
}
const home = readFileSync(path.join(repository, 'website/.vitepress/theme/DocsHome.vue'), 'utf8')
assert.deepEqual(site.editions.map(edition => [edition.path, edition.label]), [...editions])
assert(home.includes('v-for="edition in site.editions"'), 'Home must list every edition')
assert(!home.includes('EUI-PySide6/blob/master/docs/guide.'), 'Home guide links must not leave the documentation site')
assert.deepEqual(site.releases, JSON.parse(readFileSync(path.join(repository, 'website/content/releases.json'))))
assert.deepEqual([...site.development].sort(), Object.keys(development).sort())
const additions = new Set(site.groups.flatMap(group => group.items)
  .filter(item => !item.demo && item.introducedIn === site.highlightsVersion).map(item => item.name))
assert.equal(site.additionCount, additions.size)
assert.equal(Object.keys(published).length, site.componentCount)
assert(additions.size && [...additions].every(name => development[name]))
assert(home.includes('url(developmentGuide)') && home.includes('site.additionCount') && home.includes('site.highlightsVersion'), 'Home must link to the release highlights')
assert(home.includes('site.screenshotVersion'), 'Home images must use the screenshot index version')
for (const name of ['overview', 'table', 'task-board', 'echarts-mixed']) {
  for (const theme of ['', '-dark']) {
    for (const language of ['zh', 'en']) assert(existsSync(path.join(source, `public/screenshots/${site.screenshotVersion}/${name}${theme}-${language}.png`)))
  }
}
for (const prefix of ['', '/en']) {
  for (const route of ['/guide/getting-started', '/guide/prerequisites', '/guide/build', '/guide/integration', '/guide/features', '/guide/gallery', '/guide/development', '/guide/troubleshooting', '/changelog']) {
    for (const [edition, label] of editions) {
      const { id, version } = site.editions.find(item => item.path === edition)
      const page = pages.get(`${prefix}${edition}${route}.html`)
      assert(page, `Missing edition page: ${prefix}${edition}${route}`)
      if (route === '/guide/gallery' || route === '/changelog') {
        assert(page.text.includes(`](${prefix}${edition}/guide/development)`), `Missing release highlights link on ${page.relative}`)
        assert(page.text.includes(`v${site.highlightsVersion}`), `Missing highlights version on ${page.relative}`)
      }
      if (route === '/changelog') {
        assert(page.text.includes(`${label} · v${version}**`), `Wrong edition version on ${page.relative}`)
        const file = edition ? `website/content${edition}/CHANGELOG.md` : 'CHANGELOG.md'
        const headings = page.text.match(/^## .+$/gm) || []
        const expected = readFileSync(path.join(repository, file), 'utf8').match(/^## .+$/gm)
        if (expected[0] === `## 未发布 / Unreleased · ${version}`) {
          assert.equal(headings.shift(), `## ${prefix ? 'Unreleased' : '未发布'} · ${version}`)
          expected.shift()
        }
        assert.deepEqual(headings, expected)
        for (const heading of headings) assert.match(heading, /^## \d{4}-\d{2}-\d{2} · \d+\.\d+\.\d+$/, page.relative)
        if (edition === '/qtwidgets') assert.equal(headings.at(-1), '## 2026-11-11 · 1.3.2')
        if (edition === '/pyside6') assert.equal(headings.at(-1), '## 2026-10-22 · 1.3.2')
      }
      if (route === '/guide/development') {
        const language = prefix ? 'en' : 'zh'
        const directory = prefix + (edition === '/qtwidgets' ? edition : '') + '/components/'
        const count = Object.values(development).reduce((total, data) => total + data.count, 0)
        assert(page.text.includes(`v${site.highlightsVersion}`) && page.text.includes(`v${site.releases[id]}`), page.relative)
        assert(page.text.includes(`${count} `), page.relative)
        assert(page.text.includes('EOrgChart') && page.text.includes('EForm'), page.relative)
        for (const name of site.development) {
          const description = usage[name]?.[language]
          assert(description?.trim() && (!prefix || !/\p{Script=Han}/u.test(description)), `Missing ${language} usage for ${name}`)
          assert(page.text.includes(`](${directory}${name}) — ${description}`), `Missing ${name} from ${page.relative}`)
          const detail = pages.get(`${directory}${name}.html`)
          assert(detail?.text.includes(description), `Update usage for ${directory}${name}`)
          assert(!/开发版|已发布的安装包不包含|development source|Released packages do not include/.test(detail.text), detail.relative)
          if (edition === '/qtwidgets') {
            assert(detail.text.includes(`**v${version}**`), `Wrong Widgets version for ${name}`)
          } else {
            const added = additions.has(name)
            const highlight = prefix ? `${added ? 'New' : 'Enhanced'} in v${site.highlightsVersion}`
              : `v${site.highlightsVersion} ${added ? '新增组件' : '功能增强'}`
            assert(detail.text.includes(`[${highlight}](${prefix}/guide/development)`), `Wrong release highlight for ${name}`)
          }
        }
        for (const name of ['EOrgChart', 'ESpreadsheet', 'EGantt', 'EImageCropper', ...(!edition ? ['overview'] : [])]) {
          for (const theme of ['', '-dark']) {
            const image = `/screenshots/${id}/${name}${theme}-${language}.png`
            assert(existsSync(path.join(source, 'public', image)), `Missing ${image}`)
            if (name !== 'overview') assert(page.text.includes(`src="${image}"`), `Wrong preview in ${page.relative}`)
          }
        }
      } else if (edition === '/qtwidgets' && route !== '/changelog') {
        const guide = prefix ? 'guide.en.md' : 'guide.zh-CN.md'
        assert(page.text.includes(`sourceUrl: "${widgetsRevision}/docs/${guide}"`), `Wrong source: ${page.relative}`)
        assert(!page.text.includes('import EUI 1.0') && !page.text.includes('from eui import initialize'))
      }
      assert.match(page.html, /<nav class="edition-switch"/, 'Guides and changelogs must identify the selected edition')
      const navigation = page.html.match(/<nav class="edition-switch"[^>]*>(.*?)<\/nav>/)[1]
      const links = [...navigation.matchAll(/href="([^"]+)"/g)].map(([, target]) => target)
      assert.equal(links.length, editions.size)
      for (const base of ['/', '/EUI/', '/preview/docs/']) {
        const current = `https://eui.invalid${base}${page.relative.replace(/\.md$/, '.html')}`
        for (const [index, target] of [...editions.keys()].entries()) assert.equal(new URL(links[index], current).pathname, `${base.slice(0, -1)}${prefix}${target}${route}.html`, `Edition switching must preserve chapter, language and deployment directory: ${page.relative}`)
      }
      assert(page.html.includes(`aria-current="page">${label}</a>`), `Wrong active edition: ${page.relative}`)
    }
  }
  const widgetsLog = pages.get(`${prefix}/qtwidgets/changelog.html`).text
  assert(widgetsLog.includes('EUI-QtWidgets') && !widgetsLog.includes('English:'))
  assert(widgetsLog.includes(`sourceUrl: "${widgetsRevision}/CHANGELOG.md"`), 'Widgets changelog must link to its source revision')
  assert(widgetsLog.includes(`${prefix}/versions#qtwidgets`))
  const widgetsStart = pages.get(`${prefix}/qtwidgets/guide/getting-started.html`).text
  const widgetsIntegration = pages.get(`${prefix}/qtwidgets/guide/integration.html`).text
  assert(widgetsStart.includes('QWidget') && widgetsStart.includes(`${prefix}/versions#qtwidgets`))
  assert(widgetsIntegration.includes('EUI::Widgets') && widgetsIntegration.includes(`${widgetsRevision}/example/integration/main.cpp`))
  for (const [chapter, image] of [['features', 'image'], ['gallery', 'source']]) {
    const page = pages.get(`${prefix}/qtwidgets/guide/${chapter}.html`)
    const src = `/qtwidgets/screenshots/${widgets.version}/${image}-${prefix ? 'en' : 'zh'}.png`
    assert(page.html.includes(`src="${src}"`), `Missing native Widgets screenshot in ${page.relative}`)
  }
  assert(pages.get(`${prefix}/qtwidgets/guide/gallery.html`).text.includes(`${widgetsRevision}/docs/screenshots/README.md`))
  const catalog = pages.get(`${prefix}/qtwidgets/components/`)
  assert(catalog && !catalog.text.includes('<QmlPlayground'))
  const declarations = [...catalog.html.matchAll(/href="([^"]+\.h#L\d+)"/g)].map(([, href]) => href)
  const direct = Object.keys(published).filter(name => !development[name])
  assert.deepEqual(new Set(declarations), new Set(direct.map(name => `${widgetsRevision}/${published[name]}`)))
  for (const [name, data] of Object.entries(development)) {
    const detail = pages.get(`${prefix}/qtwidgets/components/${name}.html`)
    assert(detail?.text.includes(data.declaration) && detail.text.includes(data.example), `Incomplete Widgets example for ${name}`)
    assert(detail.text.includes(`make${name}(parent, ${!prefix}, 1)`) && !detail.text.includes('<QmlPlayground'))
    assert(catalog.html.includes(`href="./${name}.html"`) || catalog.html.includes(`href="./${name}"`))
    assert(published[name] && detail.html.includes(`href="${widgetsRevision}/${published[name]}"`), `Missing header for ${name}`)
    assert.equal(data.count, additions.has(name) ? 5 : 1)
  }
  assert(declarations.every(link => link.startsWith(`${widgetsRevision}/source/controls/`)))
  for (const route of ['/components/', '/playground.html']) {
    const text = pages.get(prefix + route).text
    assert(text.includes('QML') && text.includes('Qt Widgets'), `Unclear QML scope: ${prefix}${route}`)
  }
  const pythonStart = pages.get(`${prefix}/pyside6/guide/getting-started.html`).text
  const pythonIntegration = pages.get(`${prefix}/pyside6/guide/integration.html`).text
  const pythonLog = pages.get(`${prefix}/pyside6/changelog.html`).text
  assert(pythonStart.includes('EUI-PySide6') && pythonStart.includes('Python'))
  assert(pythonIntegration.includes('from eui import initialize') && pythonIntegration.includes('initialize(engine,'))
  assert(!pythonIntegration.includes('CMakeLists.txt'), 'Python integration must not show the C++ setup')
  assert(pythonLog.includes(site.pythonVersion) && pythonLog.includes('Python / PySide6'))
  assert(!pythonLog.includes('2026-10-20') && !pythonLog.includes('asynchronous form validation'), 'Python changelog must not reuse C++ release notes or dates')
}
assert(pages.get('/guide/getting-started.html').text.includes('/versions'), 'Chinese quick start must link to version selection')
assert(pages.get('/en/guide/getting-started.html').text.includes('/en/versions'), 'English quick start must link to English version selection')
for (const page of new Set(pages.values())) {
  assert(!/本机验证环境限制|本轮验证结果|保留原有工作区修改|未提交或推送|构建产物保留 14 天|Build artifacts are retained for 14 days/.test(page.text), `Internal maintenance notes in ${page.relative}`)
  for (const [, target] of page.html.matchAll(/<img\b[^>]*\bsrc="([^"]*\/screenshots\/[^"/]+\/[^"/]+-(?:zh|en)\.png)"/g)) {
    if (/-dark-(zh|en)\.png$/.test(target)) continue
    assert(page.html.includes(target.replace(/-(zh|en)\.png$/, '-dark-$1.png')), `Missing dark screenshot in ${page.relative}: ${target}`)
  }
}
const errors = []
let links = 0
for (const [url, page] of pages) {
  if (url.endsWith('/index.html')) continue
  for (const [, target] of page.html.matchAll(/\b(?:href|src)="([^"]+)"/g)) {
    if (/^(?:[\w+.-]+:|\/\/)/.test(target)) continue
    const resolved = new URL(target.replaceAll('&amp;', '&'), `https://eui.invalid${url}`)
    const pathname = decodeURIComponent(resolved.pathname)
    if (/\/screenshots\/.*-(zh|en)\.png$/.test(pathname)) {
      const expected = url.startsWith('/en/') ? 'en' : 'zh'
      if (!pathname.endsWith(`-${expected}.png`)) errors.push(`${page.relative}: screenshot language mismatch ${target}`)
    }
    const targetPage = pages.get(pathname) || pages.get(pathname + '.html')
    if (!targetPage && !existsSync(path.join(source, 'public', pathname))) {
      errors.push(`${page.relative}: missing target ${target}`)
    } else if (targetPage && resolved.hash && !targetPage.ids.has(decodeURIComponent(resolved.hash.slice(1)))) {
      errors.push(`${page.relative}: missing anchor ${target}`)
    }
    links += 1
  }
}

let properties = 0
let examples = 0
let interfaces = 0
for (const item of site.groups.flatMap(group => group.items).filter(item => !item.demo)) {
  let localizedCount
  for (const prefix of ['', '/en']) {
    const page = pages.get(`${prefix}/components/${item.name}.html`)
    assert(page, `Missing component page: ${prefix}/${item.name}`)
    const breadcrumb = page.html.match(/<div class="component-breadcrumb">([\s\S]*?)<\/div>/)?.[1]
    assert(breadcrumb, `Missing component breadcrumb: ${prefix}/${item.name}`)
    const targets = [...breadcrumb.matchAll(/\bhref="([^"]+)"/g)].map(([, target]) => target)
    assert.equal(targets.length, 2, `Incomplete component breadcrumb: ${prefix}/${item.name}`)
    for (const base of ['/', '/EUI/', '/preview/docs/']) {
      const deployed = `https://eui.invalid${base}${page.relative.replace(/\.md$/, '.html')}`
      for (const target of targets) {
        assert.equal(new URL(target, deployed).pathname, `${base.slice(0, -1)}${prefix}/components/`, `Component breadcrumb leaves the deployed directory: ${page.relative} (${base})`)
      }
    }
    assert(!page.html.includes('component-source-links') && !/组件源码|示例源码|Component source|Example source/.test(page.text), `Source links left in ${prefix}/${item.name}`)
    assert(page.text.includes(`<QmlPlayground initial="${item.name}" :examples=`), `Missing component playground: ${prefix}/${item.name}`)
    assert(!page.html.includes('class="component-demo') && !/View full image|查看原图/.test(page.text), `Static preview left in ${prefix}/${item.name}`)
    assert(!page.html.includes('/screenshots/'), `Component screenshot left in ${prefix}/${item.name}`)
    const panels = [...page.text.matchAll(/:examples="([^"]+)"/g)].map(([, serialized]) => JSON.parse(serialized.replaceAll('&quot;', '"').replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&amp;', '&')))
    assert(panels.every(samples => samples.length === 1), `Each example must have its own editor and preview: ${prefix}/${item.name}`)
    const cases = panels.flat()
    assert.equal(new Set(cases.map(sample => sample.code)).size, cases.length, `Duplicate examples: ${prefix}/${item.name}`)
    assert.equal(new Set(cases.map(sample => sample.title)).size, cases.length, `Duplicate titles: ${prefix}/${item.name}`)
    assert(cases.length >= 5, `Incomplete Gallery examples: ${prefix}/${item.name}`)
    if (!prefix) localizedCount = cases.length
    else assert.equal(cases.length, localizedCount, `Mismatched example counts: ${item.name}`)
    assert(cases.some(sample => sample.code.includes(item.name)), `Wrong component examples: ${prefix}/${item.name}`)
    assert(cases.every(sample => sample.title && sample.code.startsWith('import EUI 1.0')), `Incomplete example: ${prefix}/${item.name}`)
    if (item.name === 'EOrgChart') {
      assert(cases.some(({ code }) => code.includes('ESlider {') && code.includes('nodeWidth:')), 'Missing interactive node width example')
    }
    if (item.name === 'EBarcode') {
      for (const format of ['EAN-8', 'UPC-A']) assert(cases.some(({ code }) => code.includes(`format: "${format}"`)))
    }
    if (item.name === 'ETable') {
      assert(!cases.some(sample => /exampleData\.models\.TableAvatars|\blayoutKey:/.test(sample.code)),
        `Browser tables must use bundled avatars and an in-memory layout: ${prefix}/ETable`)
    }
    examples += cases.length
    assert(!/点击签名|Follow a signature|查看实现/.test(page.text), `Implementation instructions in ${prefix}/${item.name}`)
    for (const [, content] of page.html.matchAll(/<section class="api-interface"[^>]*>([\s\S]*?)<\/section>/g)) {
      assert(!content.includes('<a '), `Interface signatures must not link away: ${prefix}/${item.name}`)
      assert.match(content, /^<code>.+<\/code><p>.+<\/p>$/, `Missing interface purpose: ${prefix}/${item.name}`)
      if (prefix) assert(!/\p{Script=Han}/u.test(content), `Chinese interface description on English page: ${item.name}`)
      interfaces += 1
    }
    assert.equal((page.html.match(/id="property-/g) || []).length, api[item.name].properties.length, `Incomplete API: ${item.name}`)
    properties += api[item.name].properties.length
  }
}
assert.equal(examples, site.exampleCount * 2, 'Both languages must have the same number of examples')
assert.deepEqual(errors, [], errors.join('\n'))
assert.equal(site.missingExamples.length, 0, 'Every component should have a code example')
assert(pages.get('/guide/features.html').text.includes('EAnimation.play'))
assert(pages.get('/en/guide/integration.html').text.includes('CMakeLists.txt'))
assert(pages.get('/components/ETaskBoard.html').text.includes('taskMoved('))
assert(pages.get('/components/EAnimation.html').text.includes('play(target, effect, options)'))
assert(pages.get('/components/EList.html').text.includes('page 为新的页码，从 1 开始'))
assert(pages.get('/components/EList.html').text.includes('禁用或页码无效时返回 false'))
assert(!pages.get('/components/EFlex.html').text.includes('arrange()'), 'Internal layout helpers must not be published as public methods')
assert(pages.get('/components/ETable.html').text.includes('method-getSelectionRows'))
assert(pages.get('/components/ETree.html').text.includes('method-setCheckedKeys'))
assert(pages.get('/components/EMessage.html').text.includes('open(message, key, duration)'), 'Every public parameter must be preserved, including parameters after nested default expressions')
assert(!pages.get('/components/EMessage.html').text.includes('RandomUtils.nanoid()'), 'Internal default expressions must not appear in method signatures')
const changelog = readFileSync(path.join(repository, 'CHANGELOG.md'), 'utf8').replace(/\r\n/g, '\n')
const chineseChangelog = pages.get('/changelog.html').text
const englishChangelog = pages.get('/en/changelog.html').text
assert.match(chineseChangelog, /^# 更新记录$/m, 'Chinese changelog must have a Chinese title')
assert.match(englishChangelog, /^# Changelog$/m, 'English changelog must have an English title')
assert(!chineseChangelog.includes('English:'), 'Chinese changelog must not include English release notes')
assert(!chineseChangelog.includes('Features, fixes, and compatibility changes'), 'Chinese changelog must not include the English introduction')
assert(!/\p{Script=Han}/u.test(englishChangelog), 'English changelog must not include Chinese text')
assert.equal((chineseChangelog.match(/^(?:\d+\. |[-*] )/gm) || []).length, changelog.match(/^(?:\d+\. |[-*] )/gm).length, 'Every Chinese release note must be preserved')
for (const [, text] of changelog.matchAll(/^English: (.+)$/gm)) assert(englishChangelog.includes(text), 'Every English release note must be preserved')
console.log(`PASS: ${new Set(pages.values()).size} pages, ${links} internal links, ${properties} localized properties, ${examples} independent examples, ${interfaces} described interfaces, matching screenshot languages and key interfaces.`)
