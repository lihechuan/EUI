import { useData } from 'vitepress'
import { onMounted, provide, ref, watch } from 'vue'
import DefaultTheme from 'vitepress/theme-without-fonts'

import DocsHome from './DocsHome.vue'
import EditionLink from './EditionLink.vue'
import site from '../../.generated/site.json'
import QmlPlayground from './QmlPlayground.vue'
import './style.css'

export default {
  extends: DefaultTheme,
  setup() {
    const { page, hash } = useData()
    const selected = ref(null)
    provide('eui-edition', selected)

    function selectEdition() {
      const route = '/' + page.value.relativePath.replace(/^en\//, '')
      const edition = site.editions.find(item => item.path ? route.startsWith(item.path + '/') : route.startsWith('/guide/') || route === '/changelog.md')
      if (edition) selected.value = edition
      else if (route === '/versions.md') selected.value = site.editions.find(item => hash.value === '#' + item.id) || selected.value
      else if (route.startsWith('/components/') && selected.value?.id === 'qtwidgets') selected.value = null
    }

    selectEdition()
    onMounted(() => {
      watch([page, hash], ([, fragment], _, onCleanup) => {
        selectEdition()
        // VitePress uses pushState for in-page links, which does not update CSS :target.
        if (!fragment) return
        const target = document.getElementById(fragment.slice(1))
        if (!target?.matches('.version-option, .component-links a')) return
        target.classList.add('hash-target')
        onCleanup(() => target.classList.remove('hash-target'))
      }, { immediate: true, flush: 'post' })
    })
  },
  enhanceApp({ app }) {
    app.component('DocsHome', DocsHome)
    app.component('EditionLink', EditionLink)
    app.component('QmlPlayground', QmlPlayground)
  }
}
