<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { editions, pages, site } from '../content'

const asset = (file: string) => `${import.meta.env.BASE_URL}img/${file}`

type Theme = 'light' | 'dark'
const theme = ref<Theme>('light')

function systemTheme(): Theme {
  return window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light'
}

function apply(next: Theme) {
  theme.value = next
  document.documentElement.dataset.theme = next
  try {
    localStorage.setItem('floatblue-theme', next)
  }
  catch { /* private mode: the theme just will not persist */ }
}

function toggle() {
  apply(theme.value === 'dark' ? 'light' : 'dark')
}

onMounted(() => {
  let stored: string | null = null
  try {
    stored = localStorage.getItem('floatblue-theme')
  }
  catch { /* ignore */ }

  const initial: Theme = stored === 'light' || stored === 'dark' ? stored : systemTheme()
  theme.value = initial
  document.documentElement.dataset.theme = initial
})
</script>

<template>
  <header class="topbar">
    <div class="wrap topbar-inner">
      <RouterLink class="topbar-brand" to="/">
        <img :src="asset('floatblue.png')" alt="" width="30" height="30">
        <span>Floatblue</span>
      </RouterLink>

      <nav class="topbar-nav" aria-label="Main">
        <RouterLink v-for="page in pages" :key="page.to" :to="page.to">{{ page.label }}</RouterLink>
      </nav>

      <div class="topbar-actions">
        <button
          type="button"
          class="icon-button topbar-icon"
          :aria-label="theme === 'dark' ? 'Switch to the light theme' : 'Switch to the dark theme'"
          :title="theme === 'dark' ? 'Light theme' : 'Dark theme'"
          @click="toggle"
        >
          <svg v-if="theme === 'dark'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true">
            <circle cx="12" cy="12" r="4.2" />
            <path d="M12 2.5v2.2M12 19.3v2.2M2.5 12h2.2M19.3 12h2.2M5.2 5.2l1.6 1.6M17.2 17.2l1.6 1.6M18.8 5.2l-1.6 1.6M6.8 17.2l-1.6 1.6" />
          </svg>
          <svg v-else viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M20 14.5A8.5 8.5 0 0 1 9.5 4a8.5 8.5 0 1 0 10.5 10.5Z" />
          </svg>
        </button>

        <a class="topbar-link" :href="site.repo" rel="noopener noreferrer">Source</a>
        <RouterLink class="topbar-download" to="/download">Download</RouterLink>
      </div>
    </div>

    <div class="channel-strip">
      <div class="wrap channel-inner">
        <span class="channel-label">Editions:</span>
        <RouterLink
          v-for="edition in editions"
          :key="edition.slug"
          class="channel-link"
          :to="`/editions#${edition.slug}`"
        >
          {{ edition.short }}
        </RouterLink>
        <span class="channel-spacer" />
        <a class="channel-link" :href="site.docs" rel="noopener noreferrer">Guide</a>
        <a class="channel-link" :href="site.actions" rel="noopener noreferrer">Builds</a>
      </div>
    </div>
  </header>
</template>
