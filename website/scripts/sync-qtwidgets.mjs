import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs'

const checkout = process.argv[2]
const output = new URL('../content/qtwidgets/', import.meta.url)
const { version, revision } = JSON.parse(readFileSync(new URL('source.json', output)))
assert(checkout, 'Usage: node scripts/sync-qtwidgets.mjs <EUI-QtWidgets checkout>')
assert.match(revision, /^[a-f0-9]{40}$/)

function read(file, encoding = 'utf8') {
  return execFileSync('git', ['show', `${revision}:${file}`], { cwd: checkout, encoding })
}

assert(read('CMakeLists.txt').includes(`project(EUI-QtWidgets VERSION ${version} `), 'Check the Widgets version and revision')
const headers = new Map()
const components = {}
const inventory = read('docs/component-alignment.en.md')
for (const [, name, header] of inventory.matchAll(/^\| \[(\w+)\]\(\.\.\/(source\/controls\/[\w/]+\.h)\)/gm)) {
  if (!headers.has(header)) headers.set(header, read(header).split('\n'))
  const declaration = new RegExp(`^class ${name}(?: final)?\\s*:`)
  const line = headers.get(header).findIndex(text => declaration.test(text)) + 1
  assert(line && !components[name], `Missing or duplicate Widgets declaration: ${name}`)
  components[name] = `${header}#L${line}`
}
assert.equal(Object.keys(components).length, inventory.match(/^\| \[/gm)?.length)

const files = {
  'CHANGELOG.md': read('CHANGELOG.md'),
  'guide.en.md': read('docs/guide.en.md'),
  'guide.zh-CN.md': read('docs/guide.zh-CN.md'),
  'components.json': JSON.stringify(components, null, 2) + '\n'
}
for (const image of ['image', 'source']) {
  for (const variant of ['zh', 'en', 'dark-zh', 'dark-en']) {
    const name = `${image}-${variant}.png`
    files[`screenshots/${name}`] = read(`docs/screenshots/${version}/${name}`, null)
  }
}
mkdirSync(new URL('screenshots/', output), { recursive: true })
for (const [name, content] of Object.entries(files)) writeFileSync(new URL(name, output), content)
