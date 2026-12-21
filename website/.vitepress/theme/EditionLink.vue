<script setup>
import { useData } from 'vitepress'
import { computed, inject } from 'vue'
import NavBarLink from 'vitepress/dist/client/theme-default/components/VPNavBarMenuLink.vue'
import ScreenLink from 'vitepress/dist/client/theme-default/components/VPNavScreenMenuLink.vue'

const props = defineProps({ text: String, section: String, screenMenu: Boolean })
const { lang } = useData()
const selected = inject('eui-edition')

const item = computed(() => {
  const { section, text } = props
  const prefix = lang.value === 'zh-CN' ? '' : '/en'
  const edition = selected.value
  const path = edition?.path || ''
  const routes = {
    guide: path + '/guide/getting-started',
    components: (edition?.id === 'qtwidgets' ? path : '') + '/components/',
    changelog: path + '/changelog',
    versions: '/versions' + (edition ? '#' + edition.id : '')
  }
  return { text, link: prefix + routes[section], activeMatch: `^${prefix}/(?:pyside6/|qtwidgets/)?${section}(?:/|$)` }
})
</script>

<template>
  <component :is="screenMenu ? ScreenLink : NavBarLink" :item="item" />
</template>
