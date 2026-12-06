<script setup lang="ts">
import { ref } from 'vue'
import PageHero from '../components/PageHero.vue'
import { apps, features, labTools, site, wallpapers } from '../content'

const asset = (file: string) => `${import.meta.env.BASE_URL}img/${file}`

const mode = ref<'day' | 'night'>('day')
</script>

<template>
  <div class="wrap">
    <PageHero
      eyebrow="What’s inside"
      title="A working day, already installed"
      lede="The desktop, the apps you would install on the first evening, and the tools a security-minded user expects — in one image that updates as a whole."
    >
      <p class="hero-note">
        The authoritative list, with the Macintosh variants and the server editions, is in the
        <a :href="site.docs" rel="noopener noreferrer">user guide</a>.
      </p>
    </PageHero>

    <section class="section">
      <div class="section-head">
        <h2 class="h-section">Six decisions, made</h2>
        <p>Each one is a BlueBuild module, so it can be read, changed or removed without touching the rest.</p>
      </div>

      <div class="grid grid-3">
        <article v-for="item in features" :key="item.title" class="card">
          <span class="card-tag">{{ item.tag }}</span>
          <h3>{{ item.title }}</h3>
          <p>{{ item.body }}</p>
        </article>
      </div>
    </section>

    <section class="section">
      <div class="section-head">
        <h2 class="h-section">The applications</h2>
        <p>One app per job. Where Fedora would install a second editor or a second calculator, this image ships its own GTK4 one instead.</p>
      </div>

      <div class="grid grid-2">
        <div v-for="group in apps" :key="group.group" class="card card-flat">
          <span class="card-tag">{{ group.group }}</span>
          <p style="display: flex; flex-wrap: wrap; gap: 0.4rem; margin-top: 0.35rem">
            <span
              v-for="item in group.items"
              :key="item"
              style="padding: 0.18rem 0.6rem; border: 1px solid var(--line); border-radius: 999px; font-size: 0.82rem; color: var(--ink)"
            >{{ item }}</span>
          </p>
        </div>
      </div>
    </section>

    <section class="section">
      <div class="two-col">
        <div>
          <span class="eyebrow">Security</span>
          <h2 class="h-section">A toolset, not a distro</h2>
        </div>
        <div class="prose">
          <p>
            Floatblue is a desktop that happens to carry the tools a red team, a blue team or a student
            would otherwise install one at a time: packet capture, intrusion detection, YARA rules,
            reverse engineering, password audits and a local compliance scan.
          </p>
          <p>
            It is not a penetration-testing distribution and it does not pretend to be one. The
            security work lives on top of <code>stable</code> as three team tags — <code>red-team</code>,
            <code>blue-team</code> and <code>purple-team</code> — so the everyday image stays a desktop.
          </p>
          <p>
            The larger stack — Metasploit, Caldera, Sliver, BloodHound, Wazuh, TheHive, MISP,
            Volatility — is reached through <code>yogurt lab</code>, which asks for authorisation,
            pulls the tool into a container, and refuses vague answers. These are real tools: use
            them only on machines you own or have written permission to test.
          </p>
          <div class="grid grid-2" style="margin: 1rem 0">
            <div v-for="group in labTools" :key="group.group" class="card card-flat">
              <span class="card-tag">{{ group.group }}</span>
              <p style="display: flex; flex-wrap: wrap; gap: 0.35rem; margin-top: 0.35rem">
                <span
                  v-for="item in group.items"
                  :key="item"
                  style="padding: 0.16rem 0.55rem; border: 1px solid var(--line); border-radius: 999px; font-size: 0.8rem"
                >{{ item }}</span>
              </p>
            </div>
          </div>
          <p><strong>This is not a toy.</strong> Reading a scope is part of the work, and the lab
            helper is a speed bump, not a licence.</p>
          <p>
            <RouterLink to="/download#tags">See the channels and team tags →</RouterLink>
          </p>
        </div>
      </div>
    </section>

    <section id="wallpapers" class="section">
      <div class="section-head">
        <h2 class="h-section">Wallpapers</h2>
        <p>
          Ten photographs and eight abstract GNOME wallpapers, each shipped in a day and a night
          version, plus twelve graphic ones from Kali. <code>yogurt wallpaper next</code> cycles them
          and can take the accent from the picture.
        </p>
      </div>

      <p style="margin-bottom: 1.25rem">
        <span class="segmented">
          <button type="button" :aria-pressed="mode === 'day'" @click="mode = 'day'">Day</button>
          <button type="button" :aria-pressed="mode === 'night'" @click="mode = 'night'">Night</button>
        </span>
      </p>

      <div class="gallery">
        <figure v-for="wall in wallpapers" :key="wall.slug">
          <img
            :src="asset(`wall-${wall.slug}-${mode}.jpg`)"
            :alt="`${wall.label}, ${mode} version`"
            loading="lazy"
            width="440"
            height="275"
          >
          <figcaption>{{ wall.label }}</figcaption>
        </figure>
      </div>
    </section>
  </div>
</template>
