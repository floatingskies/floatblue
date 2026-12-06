<script setup lang="ts">
import CommandBlock from '../components/CommandBlock.vue'
import PageHero from '../components/PageHero.vue'
import {
  channels,
  command,
  editions,
  editionSwitch,
  isoPattern,
  ostreeCommand,
  quickSteps,
  site,
  verifyCommand,
} from '../content'
</script>

<template>
  <div class="wrap">
    <PageHero
      eyebrow="Download"
      title="Three commands to a different desktop"
      lede="Take the ISO if the machine has no Fedora on it, or rebase the atomic system you already run. Your home directory is untouched either way."
    >
      <div class="hero-actions">
        <a class="btn btn-primary btn-lg" :href="site.latestIso" rel="noopener noreferrer">Latest ISO release</a>
        <a class="btn btn-quiet btn-lg" :href="site.releases" rel="noopener noreferrer">All releases</a>
      </div>
    </PageHero>

    <section class="section">
      <div class="section-head">
        <h2 class="h-section">Which edition</h2>
        <p>Four tags, one base image. The command under each one switches an existing atomic system.</p>
      </div>

      <div class="edition-grid">
        <article v-for="edition in editions" :key="edition.slug" class="edition-card">
          <span class="card-tag">{{ edition.label }}</span>
          <h3>{{ edition.name }}</h3>
          <p>{{ edition.blurb }}</p>
          <span class="edition-meta">{{ edition.base }} · {{ edition.desktop }}</span>
          <code class="edition-command">bootc switch {{ site.image }}:{{ edition.tag }}</code>
          <RouterLink class="edition-link" :to="`/editions#${edition.slug}`">Details →</RouterLink>
        </article>
      </div>

      <div style="margin-top: 1.5rem">
        <CommandBlock label="Switch to Serverblue and reboot" :text="editionSwitch('serverblue')" />
      </div>
    </section>

    <section class="section">
      <div class="section-head">
        <h2 class="h-section">Choose your way in</h2>
        <p>Same image, three starting points.</p>
      </div>

      <div class="steps">
        <div v-for="step in quickSteps" :key="step.title" class="step">
          <h3>{{ step.title }}</h3>
          <p>{{ step.body }}</p>
        </div>
      </div>
    </section>

    <section id="switch" class="section">
      <div class="two-col">
        <div>
          <span class="eyebrow">Existing system</span>
          <h2 class="h-section">Switch with bootc</h2>
          <p style="margin-top: 1rem; color: var(--muted); font-size: 0.95rem">
            From any Fedora Atomic, bootc or Universal Blue install. <code>/home</code> is not part of
            the image, and the previous deployment stays in the boot menu.
          </p>
        </div>
        <div class="grid" style="gap: 1rem">
          <CommandBlock label="bootc" :text="command" />
          <CommandBlock label="rpm-ostree — older Silverblue" :text="ostreeCommand" />
          <CommandBlock label="Verify the signature" :text="verifyCommand" />
        </div>
      </div>
    </section>

    <section class="section">
      <div class="section-head">
        <h2 class="h-section">The live ISO</h2>
        <p>Installer images are attached to a release per channel, not to a workflow artifact that expires in seven days.</p>
      </div>

      <div class="two-col">
        <div class="prose">
          <p>
            Every release is named after the three facts that identify it: the Fedora release inside,
            the image build number and the day it was built.
          </p>
          <p><code>{{ isoPattern }}</code></p>
          <p>
            A live image is around 7 GB and GitHub refuses a release asset of 2 GB or more, so each ISO
            ships <strong>split into numbered parts</strong> of about 1.9 GB.
          </p>
        </div>

        <div class="note">
          <strong>A part is not an image.</strong>
          <span>
            Renaming <code>…part-00</code> to <code>.iso</code> gives you a 1.9 GB fragment under a
            name that looks bootable. Nothing can install from it, and writing it to a stick erases the
            stick. Join the parts first, check the checksum, then write the joined file.
          </span>
        </div>
      </div>

      <div class="grid grid-2" style="margin-top: 1.5rem">
        <div class="card card-flat">
          <span class="card-tag">Raw parts</span>
          <CommandBlock
            label="Reassemble"
            text="cat floatblue-49-30-2026.12.05-stable.iso.part-* > floatblue-49-30-2026.12.05-stable.iso"
          />
        </div>
        <div class="card card-flat">
          <span class="card-tag">Compressed parts</span>
          <CommandBlock
            label="Reassemble, then unpack"
            text="cat floatblue-44-29-2026.12.04-gts.iso.zst.part-* > floatblue-44-29-2026.12.04-gts.iso.zst&#10;zstd -d --rm -f floatblue-44-29-2026.12.04-gts.iso.zst"
          />
        </div>
      </div>

      <p style="margin-top: 1.5rem; font-size: 0.92rem; color: var(--muted)">
        Each release carries <code>…iso-CHECKSUM</code>, <code>…iso.zst-CHECKSUM</code> and
        <code>…iso.zst-PARTS-CHECKSUM</code> beside the parts. Reassembling needs about three times
        the image size free, so plan for roughly 20 GB and delete the parts once the checksum passes.
        <RouterLink to="/docs#install-iso">The full steps, including Windows and the writing tools →</RouterLink>
      </p>
    </section>

    <section id="tags" class="section">
      <div class="section-head">
        <h2 class="h-section">Channels</h2>
        <p>Each desktop edition has a <code>-macintosh</code> variant that adds the drivers an Apple laptop needs.</p>
      </div>

      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Channel</th>
              <th>Base</th>
              <th>Moves</th>
              <th>For</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="channel in channels" :key="channel.name">
              <td>
                <code>{{ channel.name }}</code>
                <span v-if="channel.recommended" class="pill">Recommended</span>
              </td>
              <td>{{ channel.base }}</td>
              <td>{{ channel.moves }}</td>
              <td>{{ channel.for }}</td>
            </tr>
          </tbody>
        </table>
      </div>

      <p style="margin-top: 1.5rem; font-size: 0.92rem">
        The <code>red-team</code>, <code>blue-team</code>, <code>purple-team</code> and <code>dx</code>
        tags are retired: their toolchains now ship in every desktop edition, so there is one
        Workstation and one Deckstation.
      </p>
    </section>

    <section class="section">
      <div class="two-col">
        <div>
          <span class="eyebrow">USB</span>
          <h2 class="h-section">Write the joined image</h2>
          <p style="margin-top: 1rem; font-size: 0.95rem; color: var(--muted)">
            Fedora Media Writer, balenaEtcher and Rufus all accept the reassembled
            <code>.iso</code> and write it in ISO mode. Ventoy only needs the file copied to its
            partition. On Linux and macOS, <code>dd</code> to the raw device is the shortest path.
          </p>
        </div>
        <CommandBlock
          label="Linux and macOS"
          text="sudo dd if=floatblue-44-29-2026.12.04-stable.iso of=/dev/sdX bs=8M status=progress oflag=sync"
        />
      </div>
    </section>
  </div>
</template>
