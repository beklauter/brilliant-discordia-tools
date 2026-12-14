import { h } from 'vue'
import DefaultTheme from 'vitepress/theme'
import Figure from './Figure.vue'
import Discord from './Discord.vue'
import './style.css'

export default {
  extends: DefaultTheme,
  Layout: () => h(DefaultTheme.Layout, null, { 'home-hero-image': () => h(Figure) }),
  enhanceApp: ({ app }) => app.component('Discord', Discord)
}
