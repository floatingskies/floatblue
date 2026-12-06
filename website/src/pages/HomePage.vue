<script setup lang="ts">
import { ref } from 'vue'
import CommandBlock from '../components/CommandBlock.vue'
import { command, editions, features, release, site, wallpapers } from '../content'

const asset = (file: string) => `${import.meta.env.BASE_URL}img/${file}`

const mode = ref<'day' | 'night'>('day')

const highlights = features.slice(0, 3)
</script>

<template>
  <div class="home">
    <section class="hero-home">
      <div class="hero-glow" aria-hidden="true" />
      <div class="wrap hero-home-inner">
        <RouterLink class="announce" to="/editions">
          <span class="announce-dot" aria-hidden="true" />
          Deckstation, Serverblue and HomeCore have landed
          <span aria-hidden="true">→</span>
        </RouterLink>

        <h1 class="h-hero-home">
          It’s your computer.<br>
          Already set up.
        </h1>
        <p class="hero-home-lede">{{ site.summary }}</p>
        <p class="hero-free">Free &amp; open source · no account, no tracker</p>

        <div class="hero-actions hero-home-actions">
          <RouterLink class="btn btn-primary btn-lg" to="/download">Download the ISO</RouterLink>
          <RouterLink class="btn btn-quiet btn-lg btn-on-blue" to="/download#switch">
            Switch an existing system
          </RouterLink>
        </div>

        <div class="release-badge">
          <span class="release-label">Fedora base</span>
          <strong class="release-number">{{ release.base }}</strong>
          <span class="release-channel">{{ release.channel }} channel</span>
        </div>
      </div>
    </section>

    <div class="wrap">
      <section class="section">
        <div class="section-head">
          <h2 class="h-section">Four editions, one base</h2>
          <p>
            The same signed Fedora Atomic image, built for four different machines. Pick the one the
            computer is for; the update model is identical.
          </p>
        </div>

        <div class="edition-board">
          <article
            v-for="edition in editions"
            :key="edition.slug"
            class="board-card"
            :class="`board-${edition.slug}`"
          >
            <div class="board-head">
              <img :src="asset('floatblue.png')" alt="" width="26" height="26">
              <span>{{ edition.label }}</span>
            </div>
            <h3>{{ edition.headline }}</h3>
            <p class="board-body">{{ edition.blurb }}</p>
            <p class="board-meta">{{ edition.base }} · {{ edition.moves }}</p>
            <div class="board-actions">
              <RouterLink class="btn btn-primary" to="/download">Download</RouterLink>
              <RouterLink class="btn btn-quiet" :to="`/editions#${edition.slug}`">Learn more</RouterLink>
            </div>
          </article>
        </div>
      </section>

      <section class="section">
        <div class="section-head">
          <h2 class="h-section">Why this image exists</h2>
          <p>Three decisions every atomic desktop leaves to you, made once so a reinstall is not a setup day.</p>
        </div>

        <div class="grid grid-3">
          <article v-for="item in highlights" :key="item.title" class="card">
            <span class="card-tag">{{ item.tag }}</span>
            <h3>{{ item.title }}</h3>
            <p>{{ item.body }}</p>
          </article>
        </div>

        <p style="margin-top: 1.5rem; font-size: 0.92rem">
          <RouterLink to="/inside">Everything that ships in the image →</RouterLink>
        </p>
      </section>

      <section class="section">
        <div class="two-col">
          <div>
            <span class="eyebrow">Two ways in</span>
            <h2 class="h-section">Install, or move the system you have</h2>
            <p style="margin-top: 1rem; color: var(--muted)">
              The ISO is there for a machine that has no Fedora yet. On an existing atomic system one
              command is enough, and the deployment you came from stays in the boot menu.
            </p>
            <p style="margin-top: 1.5rem; display: flex; flex-wrap: wrap; gap: 0.6rem">
              <RouterLink class="btn btn-quiet" to="/download">How to install</RouterLink>
              <a class="btn btn-quiet" :href="site.latestIso" rel="noopener noreferrer">Latest release</a>
            </p>
          </div>

          <CommandBlock label="Switch from Fedora Atomic" :text="command" />
        </div>
      </section>

      <section class="section">
        <div class="section-head">
          <h2 class="h-section">A desktop you can look at</h2>
          <p>The wallpapers are shipped day and night with the image. The theme follows the accent you pick.</p>
          <span class="segmented">
            <button type="button" :aria-pressed="mode === 'day'" @click="mode = 'day'">Day</button>
            <button type="button" :aria-pressed="mode === 'night'" @click="mode = 'night'">Night</button>
          </span>
        </div>

        <div class="gallery">
          <figure v-for="wall in wallpapers.slice(0, 4)" :key="wall.slug">
            <img
              :src="asset(`wall-${wall.slug}-${mode}.jpg`)"
              :alt="`${wall.label}, ${mode}`"
              loading="lazy"
              width="440"
              height="275"
            >
            <figcaption>{{ wall.label }}</figcaption>
          </figure>
        </div>

        <p style="margin-top: 1.5rem; font-size: 0.92rem">
          <RouterLink to="/inside#wallpapers">All the wallpapers, day and night →</RouterLink>
        </p>
      </section>

      <section class="section">
        <div class="card card-flat" style="padding: clamp(1.5rem, 4vw, 2.5rem); gap: 0.8rem">
          <span class="eyebrow" style="margin: 0">Next step</span>
          <h2 class="h-section">Try it on a spare machine, or in a VM</h2>
          <p style="max-width: 42rem">
            Boot the live image, install it, and decide after a week. Updates arrive as whole images, so rolling
            back is one reboot from the boot menu.
          </p>
          <p style="margin-top: 0.6rem; display: flex; flex-wrap: wrap; gap: 0.6rem">
            <RouterLink class="btn btn-primary" to="/download">Download</RouterLink>
            <RouterLink class="btn btn-quiet" to="/docs">Read the guide</RouterLink>
          </p>
        </div>
      </section>
    </div>
  </div>
</template>
