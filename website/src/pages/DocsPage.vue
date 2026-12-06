<script setup lang="ts">
import CommandBlock from '../components/CommandBlock.vue'
import PageHero from '../components/PageHero.vue'
import { command, docsNav, ostreeCommand, site } from '../content'
</script>

<template>
  <div class="wrap">
    <PageHero
      eyebrow="User guide"
      title="The short version of docs.md"
      lede="Enough to install, theme, update and recover a machine. The full guide — every app, every yogurt command, every troubleshooting entry — lives in the repository."
    >
      <p class="hero-note">
        <a :href="site.docs" rel="noopener noreferrer">Open the complete guide on GitHub →</a>
      </p>
    </PageHero>

    <div class="section two-col two-col-toc">
      <nav class="toc" aria-label="On this page">
        <span class="card-tag" style="padding: 0 0.5rem 0.35rem">Sections</span>
        <a v-for="item in docsNav" :key="item.id" :href="`#${item.id}`">{{ item.label }}</a>
      </nav>

      <div class="prose">
        <h2 id="quick-start">Quick start</h2>
        <p>
          From Fedora Atomic, bootc or Universal Blue, rebase the machine. From anything else, boot the
          ISO and install. Either way the image arrives whole and the previous deployment stays
          selectable in the boot menu.
        </p>
        <CommandBlock label="bootc" :text="command" />
        <CommandBlock label="rpm-ostree — older Silverblue" :text="ostreeCommand" />

        <h2 id="install-iso">Install from the ISO</h2>
        <p>
          The installer is Anaconda, the one Fedora ships, so partitioning and dual-boot work the way
          the Fedora documentation describes. A live image is around 7 GB and ships split into parts of
          about 1.9 GB; join them, verify the checksum, then write the result.
        </p>
        <ul>
          <li><strong>Join:</strong> <code>cat …iso.part-* &gt; name.iso</code>, or <code>copy /b</code> on Windows.</li>
          <li><strong>Verify:</strong> compare against the release's <code>-CHECKSUM</code> asset before writing.</li>
          <li><strong>Write:</strong> Media Writer, Etcher or Rufus in ISO mode; Ventoy just needs the file.</li>
          <li><strong>Without a stick:</strong> QEMU can boot the image directly, and the file can be mounted read-only to look inside it.</li>
        </ul>

        <h2 id="channels">Channels and editions</h2>
        <p>
          <code>stable</code> follows Fedora 44 and is the recommended channel. <code>latest</code>
          moves with every successful build and <code>gts</code> follows Silverblue's slower tag. The
          team tags and <code>dx</code> are retired — the security lab and the developer toolchains
          ship in every desktop edition — and each desktop edition has a <code>-macintosh</code>
          variant with the drivers an Apple laptop needs.
        </p>

        <h2 id="updates">Updates and rollback</h2>
        <p>
          An update is a new image. The automatic timers are enabled, so it often happens on its own;
          Flatpaks update separately.
        </p>
        <CommandBlock label="Update" text="sudo bootc update&#10;systemctl reboot" />
        <p>
          Images are split into content-based layers with chunkah after the build, so an update only
          downloads the layers whose files changed. Roll back from the boot menu, or:
        </p>
        <CommandBlock label="Roll back" text="sudo bootc rollback&#10;systemctl reboot" />
        <p>
          The previous deployments are kept. Layered packages and <code>/etc</code> changes survive an
          update; <code>/usr</code> is replaced wholesale. After a big update,
          <code>/usr/libexec/floatblue/theme-setup --force</code> rewrites the GTK4 links if the image
          changed them.
        </p>

        <h2 id="theming">Colours and wallpapers</h2>
        <p>
          Eight Flat Remix accents, each with a light and a dark sheet. Pick a colour in
          <strong>Settings → Appearance</strong>, or from the shell:
        </p>
        <CommandBlock label="Theme" text="yogurt theme color teal&#10;yogurt theme mode auto&#10;yogurt theme apply" />
        <p>
          Wallpapers live in <code>/usr/share/backgrounds/floatblue</code>. <code>wallpaper set</code>
          accepts any path, and <code>--recolour</code> takes the accent from the picture in the same
          step:
        </p>
        <CommandBlock label="Wallpaper" text="yogurt wallpaper next&#10;yogurt wallpaper set wallhaven-0q7jgl.jpg --recolour" />
        <p>
          The default is Lençóis Maranhenses in the day version. The login screen starts on a darkened
          graphic instead, because a full-bleed image sits behind the password field better than a
          photograph does; <code>yogurt gdm apply</code> points it at the desktop wallpaper.
        </p>

        <h2 id="yogurt">The yogurt command</h2>
        <p>
          <code>yogurt</code> is the CLI. It was called <code>floatblue</code> before the project was
          split into separate repositories, and <code>/usr/bin/floatblue</code> is still installed as a
          shim, so older notes keep working.
        </p>
        <ul>
          <li><code>yogurt doctor</code> checks the theme, its shell stylesheet, the colour and the extensions, and exits non-zero if something is missing.</li>
          <li><code>yogurt diag --stdout</code> prints a read-only support report: image, kernel, bootc status, desktop settings, graphics driver and failed services.</li>
          <li><code>yogurt appearance layout gnome|macos|windows|tiling|android</code> rearranges the desktop in one step.</li>
          <li><code>yogurt performance on</code>, <code>yogurt tour</code>, <code>yogurt shortcuts</code>, <code>yogurt waydroid setup</code>.</li>
        </ul>

        <h2 id="home">Home, Flatpaks and Homebrew</h2>
        <p>
          <code>/home</code> is never part of the image. Homebrew comes from Universal Blue's
          <code>ublue-brew</code>: the first user to log in gets it in <code>/home/linuxbrew</code>, and
          a starter Brewfile ships in <code>/usr/share/floatblue/homebrew/</code>. System Flatpaks come
          from Flathub and appear in Software.
        </p>

        <h2 id="troubleshooting">Troubleshooting</h2>
        <ul>
          <li><strong>The panel keeps the old colour.</strong> Log out and back in; the shell stylesheet is read at session start. Check that <code>user-theme@gnome-shell-extensions.gcampax.github.com</code> is enabled.</li>
          <li><strong>A GTK app looks like plain Adwaita.</strong> It is reading <code>~/.config/gtk-4.0</code> instead of the theme; <code>yogurt theme ensure</code> rewrites the links.</li>
          <li><strong>Night light does nothing.</strong> It is GNOME's own setting and also lives in Settings → Displays.</li>
          <li><strong>Something else.</strong> Run <code>yogurt doctor</code>, then <code>yogurt diag</code>, and attach the report to an issue.</li>
        </ul>

        <h2 id="help">Getting help</h2>
        <p>
          Issues are in the repository, and the bug template asks for the diagnostic report. Contributions
          are recipe edits under <code>recipes/features/</code> rather than new layers of scripts — a
          feature should be one module that can be removed again.
        </p>
        <p>
          <a :href="site.issues" rel="noopener noreferrer">Open an issue</a> ·
          <a :href="site.repo" rel="noopener noreferrer">Read the source</a> ·
          <a :href="site.docs" rel="noopener noreferrer">Full user guide</a>
        </p>
      </div>
    </div>
  </div>
</template>
