<script setup>
import { computed, inject, ref } from 'vue'
import { useData, withBase } from 'vitepress'
import site from '../../.generated/site.json'

const { lang } = useData()
const editionChoice = inject('eui-edition')

const query = ref('')
const preview = ref('overview')
const selectedGroupId = ref('basic')

const chinese = computed(() => lang.value === 'zh-CN')
const prefix = computed(() => chinese.value ? '' : '/en')
const language = computed(() => chinese.value ? 'zh' : 'en')
const catalog = computed(() => editionChoice.value?.id === 'qtwidgets' ? '/qtwidgets/components/' : '/components/')

const development = new Set(site.development)
const developmentGuide = computed(() => (editionChoice.value?.path || '') + '/guide/development')

const groupIcons = {
  basic: 'M3 3h6v6H3zM15 3h6v6h-6zM3 15h6v6H3zM15 15h6v6h-6z',
  config: 'M4 7h7m4 0h5M4 17h13m4 0h-1M11 4v6M17 14v6',
  form: 'M4 3h16v18H4zM8 8h8M8 12h8M8 16h4',
  data: 'M3 3v18h18M7 16v-5M12 16V7M17 16v-8',
  navigation: 'M4 4h16v16H4zM4 9h16M9 9v11',
  feedback: 'M4 4h16v12h-9l-5 4v-4H4zM8 8h8M8 12h5',
  other: 'M4 5h16M4 12h7m2 0h7M4 19h16',
  visual: 'M5 5h12v12H5zM9 17v4h12V9h-4',
  extensions: 'M4 4h16v16H4zM8 12h8M12 8v8'
}
const previews = {
  overview: { zh: '总览', en: 'Overview' },
  ESpreadsheet: { zh: '电子表格', en: 'Spreadsheet' },
  EGantt: { zh: '甘特图', en: 'Gantt' },
  table: { zh: '表格', en: 'Table' },
  'task-board': { zh: '任务看板', en: 'Task board' },
  'echarts-mixed': { zh: '图表', en: 'Charts' }
}
const summaries = {
  cpp: {
    zh: '使用 Qt 5.15.2 或 Qt 6.5+。通过 CMake 构建 QML 插件，或静态链接到应用。',
    en: 'Build a QML plugin or link EUI statically with CMake and Qt 5.15.2 or Qt 6.5+.'
  },
  python: {
    zh: '使用 Python 3.10+ 和 pip 安装 wheel。在加载窗口前初始化 QML 引擎。',
    en: 'Install the wheel with Python 3.10+ and pip. Initialize the QML engine before loading a window.'
  },
  qtwidgets: {
    zh: '使用 C++17 和 Qt 5.15 或 Qt 6。通过 CMake 链接 EUI::Widgets，直接开发 QWidget 应用。',
    en: 'Use C++17 and Qt 5.15 or Qt 6. Link EUI::Widgets with CMake to build native QWidget apps.'
  }
}

const groups = site.groups.map(group => ({ ...group, items: group.items.filter(item => !item.demo) }))
const components = groups.flatMap(group => group.items)

const keyword = computed(() => query.value.trim().toLowerCase())
const selectedGroup = computed(() => groups.find(group => group.id === selectedGroupId.value))
const results = computed(() => keyword.value
  ? components.filter(item => [item.name, item.zh, item.en].some(label => label.toLowerCase().includes(keyword.value)))
  : selectedGroup.value.items)

function selectGroup(id) {
  query.value = ''
  selectedGroupId.value = id
}

function url(path) {
  const [page, anchor] = path.split('#')
  return withBase(prefix.value + (page.endsWith('/') ? page : page + '.html') + (anchor ? '#' + anchor : ''))
}

function integration(id) {
  if (id === 'python') return url('/pyside6/guide/build#' + (chinese.value ? '22-为应用安装组件库' : '22-install-the-library-for-your-application'))
  if (id === 'qtwidgets') return url('/qtwidgets/guide/integration')
  return url('/guide/integration#' + (chinese.value ? '36-静态链接-eui' : '36-link-eui-statically'))
}

function screenshot(theme) {
  const name = preview.value + (theme === 'dark' ? '-dark' : '')
  const directory = preview.value === 'overview' || development.has(preview.value) ? 'cpp' : site.screenshotVersion
  return withBase('/screenshots/' + directory + '/' + name + '-' + language.value + '.png')
}
</script>

<template>
  <main class="docs-home">
    <section class="intro" aria-labelledby="intro-title">
      <div class="home-wrap intro-layout">
        <div class="intro-copy">
          <div class="intro-brand">
            <strong>EUI</strong>
            <a :href="url('/versions')" :aria-label="chinese ? '版本对比与下载' : 'Compare and download'">
              {{ chinese ? '稳定版' : 'Stable' }} v{{ site.releases.cpp }}<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m9 6 6 6-6 6" /></svg>
            </a>
          </div>
          <h1 id="intro-title"><span class="visually-hidden">EUI </span>{{ chinese ? 'Qt 桌面组件库' : 'Qt desktop components' }}</h1>
          <p class="intro-description">{{ chinese
            ? '用 Qt Quick、PySide6 或原生 Qt Widgets 构建桌面应用。从表单录入、电子表格到甘特图和停靠工作区，查看可运行的中英文示例。'
            : 'Build desktop apps with Qt Quick, PySide6 or native Qt Widgets. Try forms, spreadsheets, Gantt charts and dockable workspaces.' }}</p>
          <div class="intro-actions">
            <a class="primary-action" :href="editionChoice ? url(editionChoice.path + '/guide/getting-started') : '#version-selection-title'">
              {{ chinese ? '快速开始' : 'Get started' }}
              <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 12h16m-7-7 7 7-7 7" /></svg>
            </a>
            <a class="secondary-action" :href="url(catalog)">
              <svg viewBox="0 0 24 24" aria-hidden="true"><path :d="groupIcons.basic" /></svg>
              {{ chinese ? '浏览组件' : 'Components' }}
            </a>
          </div>
          <div class="intro-facts">
            <a href="#directory-title">
              <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m12 2 9 5v10l-9 5-9-5V7zm-9 5 9 5 9-5m-9 5v10" /></svg>
              {{ site.componentCount }} {{ chinese ? '个组件页面' : 'component pages' }}
            </a>
            <a :href="url('/components/')">
              <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m7 7-5 5 5 5m10-10 5 5-5 5m-3-14-4 18" /></svg>
              {{ site.exampleCount }} {{ chinese ? '份 QML 示例' : 'QML examples' }}
            </a>
            <a href="https://github.com/lihechuan/EUI/blob/master/LICENSE">
              <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m12 2 8 3v7c0 4-4 8-8 10-4-2-8-6-8-10V5zm-4 9 3 3 5-5" /></svg>
              {{ chinese ? 'MIT 开源' : 'MIT license' }}
            </a>
          </div>
          <a class="development-link" :href="url(developmentGuide)">
            {{ chinese
              ? `v${site.version} 开发版 · ${site.additionCount} 个新组件与 ${development.size - site.additionCount} 项增强`
              : `v${site.version} in development · ${site.additionCount} new components and ${development.size - site.additionCount} updates` }}
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 12h16m-7-7 7 7-7 7" /></svg>
          </a>
        </div>
        <div class="intro-art">
          <img class="brand-structure" src="./hero.svg" width="760" height="600" fetchpriority="high" alt="">
        </div>
      </div>
    </section>

    <div class="home-wrap home-content">
      <section class="version-selection" aria-labelledby="version-selection-title">
        <div class="section-heading">
          <h2 id="version-selection-title">{{ chinese ? '接入你的项目' : 'Add EUI to your project' }}</h2>
          <a :href="url('/versions')">{{ chinese ? '版本对比与下载' : 'Compare and download' }}<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 12h16m-7-7 7 7-7 7" /></svg></a>
        </div>
        <div class="version-cards">
          <article v-for="edition in site.editions" :key="edition.id" class="version-card" :aria-label="edition.label">
            <div class="version-card-heading">
              <svg v-if="edition.id === 'cpp'" viewBox="0 0 48 48" aria-hidden="true" fill="none">
                <path fill="#569aef" d="M21 2q3-1.7 6 0l15 8.7q3 1.7 3 5.2v16.2q0 3.5-3 5.2L27 46q-3 1.7-6 0L6 37.3q-3-1.7-3-5.2V15.9q0-3.5 3-5.2Z"/>
                <path fill="#2150b2" d="M4 35.6 24 24l20 11.6a5 5 0 0 1-2 1.7L27 46q-3 1.7-6 0L6 37.3a5 5 0 0 1-2-1.7Z"/>
                <path fill="#2775db" d="m24 24 20-11.6a6 6 0 0 1 1 3.5v16.2a6 6 0 0 1-1 3.5Z"/>
                <path stroke="white" stroke-width="6.5" d="M33 18.5a10.6 10.6 0 1 0 0 11"/>
                <path stroke="white" stroke-width="1.7" d="M29 24h6m-3-3v6m4-3h6m-3-3v6"/>
              </svg>
              <svg v-else-if="edition.id === 'python'" viewBox="0 0 48 48" aria-hidden="true">
                <path fill="#3479b5" fill-rule="evenodd" d="M24 2c-10 0-11 2-11 8v3h11v2H8c-8 0-9 19 0 19h3v-5a7 7 0 0 1 7-7h11c4 0 6-2 6-6v-6c0-6-2-8-11-8Zm-5 4a2 2 0 1 0 0 4 2 2 0 1 0 0-4Z"/>
                <path fill="#ffc53d" fill-rule="evenodd" d="M24 46c10 0 11-2 11-8v-3H24v-2h16c8 0 9-19 0-19h-3v5a7 7 0 0 1-7 7H19c-4 0-6 2-6 6v6c0 6 2 8 11 8Zm5-4a2 2 0 1 0 0-4 2 2 0 1 0 0 4Z"/>
              </svg>
              <svg v-else viewBox="0 0 48 48" aria-hidden="true" fill="none">
                <rect x="2" y="4" width="44" height="40" rx="8" fill="#119668"/>
                <path d="M2 16V12a8 8 0 0 1 8-8h28a8 8 0 0 1 8 8v4Z" fill="#22bd89"/>
                <path d="M10 10h1m5 0h1m5 0h1" stroke="white" stroke-width="3" stroke-linecap="round"/>
                <rect x="9" y="21" width="10" height="17" rx="2" fill="white"/>
                <rect x="23" y="21" width="16" height="7" rx="2" fill="white"/>
                <rect x="23" y="31" width="16" height="7" rx="2" fill="white" opacity=".75"/>
              </svg>
              <h3>{{ edition.label }}</h3>
              <span>v{{ site.releases[edition.id] }}</span>
            </div>
            <p>{{ summaries[edition.id][language] }}</p>
            <div class="version-card-actions">
              <a :href="url('/versions#' + edition.id)">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12m-5-5 5 5 5-5M4 15v5h16v-5" /></svg>
                {{ chinese ? '下载 Gallery' : 'Get Gallery' }}
              </a>
              <a :href="url(edition.path + '/guide/getting-started')">{{ chinese ? '使用指南' : 'Guide' }}</a>
              <a :href="integration(edition.id)">
                <template v-if="edition.id === 'cpp'">{{ chinese ? '静态链接' : 'Static linking' }}</template>
                <template v-else-if="edition.id === 'python'">{{ chinese ? '安装 wheel' : 'Install wheel' }}</template>
                <template v-else>{{ chinese ? 'CMake 接入' : 'CMake' }}</template>
              </a>
              <a :href="url(edition.path + '/changelog')">{{ chinese ? '更新记录' : 'Changelog' }}</a>
            </div>
          </article>
        </div>
      </section>

      <section class="component-directory" aria-labelledby="directory-title">
        <div class="section-heading">
          <h2 id="directory-title">{{ chinese ? 'QML 组件索引' : 'QML component index' }}</h2>
          <div class="catalog-links">
            <a :href="url('/components/')">{{ chinese ? '全部 QML 组件' : 'All QML components' }}</a>
            <a :href="url('/qtwidgets/components/')">{{ chinese ? 'Qt Widgets 组件' : 'Qt Widgets components' }}<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 12h16m-7-7 7 7-7 7" /></svg></a>
          </div>
        </div>
        <div class="component-browser">
          <fieldset class="category-selector">
            <legend class="visually-hidden">{{ chinese ? '组件分类' : 'Component categories' }}</legend>
            <label v-for="group in groups" :key="group.id" class="category-option">
              <input type="radio" name="component-category" :value="group.id" :checked="!keyword && group.id === selectedGroupId" aria-controls="component-list" @change="selectGroup(group.id)">
              <span>
                <svg viewBox="0 0 24 24" aria-hidden="true"><path :d="groupIcons[group.id]" /></svg>
                <strong>{{ group[language] }}</strong>
                <small>{{ group.items.length }}</small>
              </span>
            </label>
          </fieldset>
          <div class="component-results">
            <div class="component-results-heading">
              <h3 id="selected-group-title" aria-live="polite">
                <template v-if="keyword">{{ chinese ? '搜索结果' : 'Results' }}</template>
                <a v-else :href="url('/components/#' + selectedGroup.id)">{{ selectedGroup[language] }}</a>
                <span>{{ results.length }}</span>
              </h3>
              <label class="component-filter">
                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="10" cy="10" r="7"/><path d="m15 15 6 6"/></svg>
                <input v-model="query" type="search" :placeholder="chinese ? '搜索所有组件' : 'Search all components'" :aria-label="chinese ? '搜索所有组件' : 'Search all components'" aria-controls="component-list" @keydown.esc="query = ''">
              </label>
            </div>
            <ul id="component-list" :key="keyword || selectedGroup.id" class="home-component-list" aria-labelledby="selected-group-title" tabindex="0">
              <li v-for="item in results" :key="item.name">
                <a :href="url('/components/' + item.name)">
                  <strong>{{ item[language] }}<small v-if="development.has(item.name)">{{ chinese ? '开发版' : 'Dev' }}</small></strong>
                  <span>{{ item.name }}</span>
                  <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m9 6 6 6-6 6" /></svg>
                </a>
              </li>
              <li v-if="!results.length" class="component-empty">
                {{ chinese ? '没有匹配的组件' : 'No matching components' }}
                <button type="button" @click="query = ''">{{ chinese ? '清除搜索' : 'Clear search' }}</button>
              </li>
            </ul>
          </div>
        </div>
      </section>

      <section class="showcase" aria-labelledby="showcase-title">
        <div class="gallery-copy">
          <h2 id="showcase-title">{{ chinese ? '体验 QML Gallery' : 'Explore the QML Gallery' }}</h2>
          <p>{{ chinese
            ? '在桌面上切换主题，直接复制示例的 QML 源码。总览、电子表格和甘特图来自开发版。体验新功能时，请使用对应源码构建 Gallery。'
            : 'Switch themes and copy QML in the desktop app. The overview, spreadsheet and Gantt previews show the development Gallery. Build it from matching source to try these features.' }}</p>
          <div class="gallery-links">
            <a class="primary-action" :href="url('/versions')">
              <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12m-5-5 5 5 5-5M4 15v5h16v-5" /></svg>
              {{ chinese ? '下载 Gallery' : 'Get Gallery' }}
            </a>
            <a :href="url('/guide/gallery')">{{ chinese ? '使用指南' : 'Gallery guide' }}</a>
            <a :href="url('/versions#qtwidgets')">{{ chinese ? '下载 Qt Widgets Gallery' : 'Get the Qt Widgets Gallery' }}</a>
          </div>
          <p class="gallery-note">
            <a :href="url('/playground')">{{ chinese ? '在线体验 QML' : 'Try QML online' }}</a>{{ chinese
              ? ' 时，预览效果可能与桌面端有差异。文件选择、多媒体和 Apache ECharts 等示例请在 Gallery 中体验。'
              : ' in your browser. Previews may differ from the desktop app. Use the Gallery for file dialogs, media playback and Apache ECharts.' }}
          </p>
        </div>
        <div class="gallery-browser">
          <fieldset class="gallery-selector">
            <legend class="visually-hidden">{{ chinese ? 'Gallery 截图' : 'Gallery screenshots' }}</legend>
            <label v-for="(item, name) in previews" :key="name">
              <input v-model="preview" type="radio" name="gallery-preview" :value="name" aria-controls="gallery-preview">
              <span>{{ item[language] }}</span>
            </label>
            <a :href="url('/guide/screenshots')">{{ chinese ? '全部截图' : 'All screenshots' }}</a>
          </fieldset>
          <div id="gallery-preview">
            <a v-for="theme in ['light', 'dark']" :key="theme" class="gallery-image" :data-preview-theme="theme" :href="screenshot(theme)" target="_blank" rel="noreferrer">
              <img :src="screenshot(theme)" :alt="'EUI Gallery ' + previews[preview][language] + (chinese ? '，查看原图' : ', open full image')" loading="lazy" width="1440" height="1000">
            </a>
          </div>
        </div>
      </section>
    </div>
  </main>
</template>

<style src="./home.css"></style>
