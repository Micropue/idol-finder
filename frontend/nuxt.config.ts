// https://nuxt.com/docs/api/configuration/nuxt-config
const backendBaseUrl = (process.env.NUXT_API_BASE || 'http://localhost:7070')
  .replace(/\/+$/, '')

export default defineNuxtConfig({
  compatibilityDate: '2026-12-22',
  devtools: { enabled: false },
  devServer: {
    host: '0.0.0.0',
    port: 3458,
    allowedHosts: true
  },
  modules: ['@nuxt/ui'],
  css: [
    '@fontsource-variable/syne/index.css',
    '@fontsource/geist/400.css',
    '@fontsource/geist/500.css',
    '@fontsource/geist/600.css',
    '@fontsource/geist/700.css',
    '@fontsource/geist-mono/400.css',
    '~/assets/css/main.css',
  ],
  icon: {
    localApiEndpoint: '/_nuxt_icon',
    clientBundle: {
      scan: true,
    },
    serverBundle: {
      collections: ['mdi'],
    },
    fallbackToApi: false,
  },
  colorMode: {
    preference: 'dark',
    fallback: 'dark',
    storageKey: 'idol-finder-color-mode',
  },
  runtimeConfig: {
    apiBase: backendBaseUrl,
    public: {
      apiBase: process.env.NUXT_PUBLIC_API_BASE || '',
    },
  },
  routeRules: {
    '/dashboard': {
      ssr: false,
      headers: {
        'X-Robots-Tag': 'noindex, nofollow',
      },
    },
    '/api/**': {
      proxy: `${backendBaseUrl}/api/**`,
    },
  },
  app: {
    pageTransition: {
      name: 'page',
      mode: 'out-in',
    },
    head: {
      htmlAttrs: { lang: 'zh-CN' },
      title: 'Idol Finder',
      meta: [
        {
          name: 'description',
          content: 'Idol Finder —— 快速查找和整理偶像资料。',
        },
        {
          name: 'referrer',
          content: 'same-origin',
        },
        {
          name: 'theme-color',
          content: '#050505',
        },
      ],
      link: [
        { rel: 'icon', type: 'image/x-icon', href: '/favicon.ico', sizes: 'any' },
        { rel: 'icon', type: 'image/svg+xml', href: '/favicon.svg', sizes: 'any' },
        { rel: 'icon', type: 'image/png', href: '/favicon-32x32.png', sizes: '32x32' },
        { rel: 'apple-touch-icon', href: '/apple-touch-icon.png', sizes: '180x180' },
        { rel: 'manifest', href: '/site.webmanifest' },
      ],
    },
  },
})
