import { defineConfig } from 'vitepress'
import { generate } from '../api.js'
import { generateV3 } from '../v3.js'

const base = '/'

const functions = generate()
const v3 = generateV3()

export default defineConfig({
  base,
  outDir: './dist',

  title: 'Brilliant Discordia Tools',
  description: 'Tools for writing Discord bots in Lua with Discordia.',
  lang: 'en-US',
  lastUpdated: true,
  head: [['link', { rel: 'icon', type: 'image/png', href: `${base}logo.png` }]],

  vite: { build: { chunkSizeWarningLimit: 1500 } },

  themeConfig: {
    logo: '/logo.png',
    search: { provider: 'local' },
    outline: [2, 3],
    nav: [
      { text: 'Guide', link: '/guide/getting-started', activeMatch: '/(guide|brilliant)/' },
      { text: 'Functions', activeMatch: '/(functions|api/)', items: functions.nav },
      { text: 'Discordia 3', link: '/v3/', activeMatch: '/v3/' },
      { text: 'Changelog', link: '/changelog' }
    ],
    sidebar: {
      '/functions': functions.sidebar,
      '/api/': functions.sidebar,
      '/v3/': v3,
      '/': [
        {
          text: 'Set up',
          items: [
            { text: 'Getting started', link: '/guide/getting-started' },
            { text: 'Suggestions in VS Code', link: '/guide/autocomplete' },
            { text: 'Start button in VS Code', link: '/guide/side-bar' }
          ]
        },
        {
          text: 'discordia-brilliant',
          items: [
            { text: 'Install', link: '/brilliant/install' },
            { text: 'Messages', link: '/brilliant/messages' },
            { text: 'Buttons and menus', link: '/brilliant/buttons-and-menus' },
            { text: 'Modals', link: '/brilliant/modals' },
            { text: 'Files', link: '/brilliant/files' },
            { text: 'Permissions', link: '/brilliant/permissions' },
            { text: 'API v10', link: '/brilliant/api-v10' }
          ]
        },
        { items: [{ text: 'Functions', link: '/functions' }, { text: 'Changelog', link: '/changelog' }] }
      ]
    },
    footer: { message: 'Made by Brilliant. Not affiliated with Discord.' }
  }
})
