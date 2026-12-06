import { createRouter, createWebHistory } from 'vue-router'
import HomePage from './pages/HomePage.vue'
import InsidePage from './pages/InsidePage.vue'
import EditionsPage from './pages/EditionsPage.vue'
import DownloadPage from './pages/DownloadPage.vue'
import DocsPage from './pages/DocsPage.vue'
import AboutPage from './pages/AboutPage.vue'

/*
 * Real URLs, not hashes. GitHub Pages has no rewrite rule, so the build also
 * writes 404.html from index.html: a deep link lands on the shell and the
 * router renders the page it names.
 */
export const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    { path: '/', name: 'home', component: HomePage, meta: { title: 'Floatblue — Fedora Atomic with the desktop done' } },
    { path: '/editions', name: 'editions', component: EditionsPage, meta: { title: 'Editions — Floatblue' } },
    { path: '/inside', name: 'inside', component: InsidePage, meta: { title: 'What’s inside — Floatblue' } },
    { path: '/download', name: 'download', component: DownloadPage, meta: { title: 'Download and install — Floatblue' } },
    { path: '/docs', name: 'docs', component: DocsPage, meta: { title: 'User guide — Floatblue' } },
    { path: '/about', name: 'about', component: AboutPage, meta: { title: 'About — Floatblue' } },
    { path: '/:pathMatch(.*)*', redirect: '/' },
  ],
  scrollBehavior(to, _from, saved) {
    if (saved)
      return saved
    if (to.hash)
      return { el: to.hash, top: 96, behavior: 'smooth' }
    return { top: 0 }
  },
})

router.afterEach((to) => {
  const title = to.meta.title
  if (typeof title === 'string')
    document.title = title
})
