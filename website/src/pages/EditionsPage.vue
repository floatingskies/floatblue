<script setup lang="ts">
import CommandBlock from '../components/CommandBlock.vue'
import PageHero from '../components/PageHero.vue'
import { editions, editionSwitch, site } from '../content'
</script>

<template>
  <div class="wrap">
    <PageHero
      eyebrow="Editions"
      title="Four editions, one image underneath"
      lede="Workstation, Deckstation, Serverblue and HomeCore are built by the same workflows from the same repositories: signed, atomic, updated as whole images. What changes is what the machine is for."
    >
      <div class="hero-actions">
        <RouterLink class="btn btn-primary btn-lg" to="/download">Download an edition</RouterLink>
        <a class="btn btn-quiet btn-lg" :href="site.actions" rel="noopener noreferrer">Build status</a>
      </div>
    </PageHero>

    <nav class="edition-nav" aria-label="Editions">
      <a v-for="edition in editions" :key="edition.slug" :href="`#${edition.slug}`">
        {{ edition.label }} · {{ edition.name }}
      </a>
    </nav>

    <section v-for="edition in editions" :id="edition.slug" :key="edition.slug" class="section">
      <div class="section-head">
        <div>
          <span class="eyebrow">{{ edition.label }}</span>
          <h2 class="h-section">{{ edition.name }}</h2>
        </div>
        <p>{{ edition.blurb }}</p>
      </div>

      <div class="two-col">
        <div>
          <dl class="fact-list">
            <div>
              <dt>Image</dt>
              <dd><code>{{ site.image }}:{{ edition.tag }}</code></dd>
            </div>
            <div>
              <dt>Base</dt>
              <dd>{{ edition.base }}</dd>
            </div>
            <div>
              <dt>Desktop</dt>
              <dd>{{ edition.desktop }}</dd>
            </div>
            <div>
              <dt>Updates</dt>
              <dd>{{ edition.moves }}, atomic</dd>
            </div>
            <div>
              <dt>Status</dt>
              <dd>{{ edition.status }}</dd>
            </div>
          </dl>

          <ul class="edition-points">
            <li v-for="point in edition.points" :key="point">{{ point }}</li>
          </ul>
        </div>

        <div class="grid" style="gap: 1rem; align-content: start">
          <CommandBlock label="Switch an existing system" :text="editionSwitch(edition.tag)" />
          <p style="font-size: 0.9rem; color: var(--muted)">
            {{ edition.note }}
          </p>
        </div>
      </div>
    </section>

    <section class="section">
      <div class="card card-flat" style="padding: clamp(1.5rem, 4vw, 2.5rem); gap: 0.8rem">
        <span class="eyebrow" style="margin: 0">Same underneath</span>
        <h2 class="h-section">What every edition shares</h2>
        <p style="max-width: 44rem">
          The same signing key, the same Fedora repositories, the same terminal setup and the same
          update model: a new image, staged, applied on reboot, with the previous deployment still
          in the boot menu. The desktop editions add the look and the apps; the server editions add
          the services and the admin helper.
        </p>
        <p style="margin-top: 0.6rem; display: flex; flex-wrap: wrap; gap: 0.6rem">
          <RouterLink class="btn btn-primary" to="/download">Download</RouterLink>
          <RouterLink class="btn btn-quiet" to="/inside">What ships inside</RouterLink>
        </p>
      </div>
    </section>
  </div>
</template>
