<script setup lang="ts">
import { editions, repos, site } from '../content'

const asset = (file: string) => `${import.meta.env.BASE_URL}img/${file}`
</script>

<template>
  <footer class="site-footer">
    <div class="wrap footer-top">
      <div class="footer-brand">
        <img :src="asset('floatblue.png')" alt="" width="44" height="44">
        <span>Floatblue</span>
        <p>
          Fedora Atomic with the setup already done. A personal project, not a distribution, built
          with BlueBuild on Fedora and Universal Blue.
        </p>
      </div>

      <div class="footer-cols">
        <div>
          <h2>Editions</h2>
          <ul>
            <li v-for="edition in editions" :key="edition.slug">
              <RouterLink :to="`/editions#${edition.slug}`">{{ edition.short }}</RouterLink>
            </li>
          </ul>
        </div>

        <div>
          <h2>Project</h2>
          <ul>
            <li><RouterLink to="/inside">What’s inside</RouterLink></li>
            <li><RouterLink to="/download">Download</RouterLink></li>
            <li><RouterLink to="/docs">User guide</RouterLink></li>
            <li><RouterLink to="/about">About and source</RouterLink></li>
          </ul>
        </div>

        <div>
          <h2>Repositories</h2>
          <ul>
            <li v-for="repo in repos.slice(0, 3)" :key="repo.name">
              <a :href="repo.url" rel="noopener noreferrer">{{ repo.name }}</a>
            </li>
            <li><a :href="site.releases" rel="noopener noreferrer">Releases</a></li>
            <li><a :href="site.issues" rel="noopener noreferrer">Issues</a></li>
          </ul>
        </div>

        <div>
          <h2>Built on</h2>
          <ul>
            <li><a href="https://fedoraproject.org" rel="noopener noreferrer">Fedora</a></li>
            <li><a href="https://universal-blue.org" rel="noopener noreferrer">Universal Blue</a></li>
            <li><a href="https://blue-build.org" rel="noopener noreferrer">BlueBuild</a></li>
            <li><a href="https://www.gnome.org" rel="noopener noreferrer">GNOME</a></li>
            <li><a href="https://kde.org" rel="noopener noreferrer">KDE</a></li>
          </ul>
        </div>
      </div>
    </div>

    <div class="footer-band">
      <div class="wrap footer-base">
        <span>Static files, no tracker, no cookie.</span>
        <span>Not affiliated with Fedora, Universal Blue, KDE or the GNOME Foundation.</span>
      </div>
    </div>
  </footer>
</template>
