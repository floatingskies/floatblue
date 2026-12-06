# Floatblue user guide

Floatblue is an immutable Fedora GNOME desktop built with
[BlueBuild](https://blue-build.org) on
[Universal Blue](https://universal-blue.org)'s Silverblue main. The desktop
comes set up: eight Flat Remix colours with a matching shell, the apps a normal day
needs, a gaming and retrogaming stack, and small tools for a system you cannot
edit by hand.

This is a personal project, not an official Fedora or Universal Blue image.

## Contents

- [Install](#install)
- [First login](#first-login)
- [The welcome tour](#the-welcome-tour)
- [The boot splash](#the-boot-splash)
- [The desktop](#the-desktop)
- [Colours and theming](#colours-and-theming)
- [Wallpapers](#wallpapers)
- [Security tools](#security-tools)
- [The security lab](#the-security-lab)
- [The security lab](#the-security-lab)
- [Developer toolchains](#developer-toolchains)
- [The Floatblue Appearance app](#the-floatblue-appearance-app)
- [Desktop layouts](#desktop-layouts)
- [The Floatblue apps](#the-floatblue-apps)
- [Web apps](#web-apps)
- [The Control Centre, news and the offline guide](#the-control-centre-news-and-the-offline-guide)
- [The yogurt command](#the-yogurt-command)
- [Applications](#applications)
- [Gaming and retrogaming](#gaming-and-retrogaming)
- [Android apps (Waydroid)](#android-apps-waydroid)
- [Older and low-memory hardware](#older-and-low-memory-hardware)
- [Updates and rollback](#updates-and-rollback)
- [Home, Flatpaks and Homebrew](#home-flatpaks-and-homebrew)
- [Boxes: Gentoo and Arch](#boxes-gentoo-and-arch)
- [Funtoo, ego and kits](#funtoo-ego-and-kits)
- [systemd tuning](#systemd-tuning)
- [Get involved](#get-involved)
- [Troubleshooting](#troubleshooting)
- [Building the image](#building-the-image)
- [Project layout](#project-layout)
- [Credits](#credits)

## Install

### From Fedora Atomic, bootc or Universal Blue

```bash
sudo bootc switch ghcr.io/floatingskies/floatblue:stable
systemctl reboot
```

`latest` is the other channel; it follows every successful build. The team tags
(`red-team`, `blue-team`, `purple-team`) and `dx` are retired: their toolchains
now ship in every desktop edition, so there is one Workstation and one
Deckstation. Each desktop edition has a Macintosh variant — `macintosh`,
`stable-macintosh`, `gts-macintosh` and `deckstation-macintosh` — with the
drivers these Apple laptops need (see below). Your home directory is not
touched. The previous deployment stays in the boot menu.

If you are on a non-bootc rpm-ostree system (an older Fedora Silverblue):

```bash
sudo rpm-ostree rebase ostree-image-signed:docker://ghcr.io/floatingskies/floatblue:stable
systemctl reboot
```

### Live ISO

Every run of the **Build Live ISOs** workflow attaches one ISO per channel to a
GitHub release, so there is a real download link instead of an artifact that
expires after seven days. The release and the file are both named after the
three facts that identify the ISO — the Fedora release inside it, the image
build number and the day it was built:

```
tag:   iso-44-12-2026.12.04
files: floatblue-44-12-2026.12.04-gts.iso
       floatblue-44-12-2026.12.04-stable.iso
       floatblue-44-12-2026.12.04-latest.iso
```

A live image is several gigabytes, and GitHub refuses a release asset of 2 GB
or more, so each ISO ships **split into numbered parts** of about 1.9 GB. A part
is a slice of a file, not an image: renaming `…part-00` to `.iso` gives you a
1.9 GB fragment under a name that looks bootable, nothing can install from it,
and writing it to a stick just erases the stick. Join the slices first.

There are two layouts on the releases page. Look at the asset names before you
start:

| Assets | What they are | Builds |
| :--- | :--- | :--- |
| `NAME.iso.part-00`, `-01`, … | the image, sliced | newer builds |
| `NAME.iso.zst.part-00`, `-01`, … | a zstd archive, sliced | earlier builds, and the releases published before the split change |

Reassembling briefly needs the parts, the joined archive and the image at the
same time, so keep about three times the image size free; the newest images are around
7 GB, so plan for about 20 GB and delete the parts once the checksum passes.

#### 1. Reassemble the parts

Put every part of one channel in the same folder, open a terminal there, and
join them in numbered order.

**Raw parts** (`…iso.part-NN`):

```bash
cat floatblue-49-30-2026.12.05-stable.iso.part-* > floatblue-49-30-2026.12.05-stable.iso
```

**Compressed parts** (`…iso.zst.part-NN`), which is what the current releases
have:

```bash
cat floatblue-44-29-2026.12.04-gts.iso.zst.part-* > floatblue-44-29-2026.12.04-gts.iso.zst
zstd -d --rm -f floatblue-44-29-2026.12.04-gts.iso.zst   # writes the .iso, deletes the archive
```

The `part-*` glob is safe because the parts are zero padded: `part-00`, `part-01`,
… `part-10` sort correctly. On Windows, `cmd.exe` has no glob, so `copy /b`
concatenates in the order you list — list every part, in order:

```bat
copy /b floatblue-44-29-2026.12.04-gts.iso.zst.part-00+floatblue-44-29-2026.12.04-gts.iso.zst.part-01+floatblue-44-29-2026.12.04-gts.iso.zst.part-02+floatblue-44-29-2026.12.04-gts.iso.zst.part-03 floatblue-44-29-2026.12.04-gts.iso.zst
```

Then decompress with [7-Zip](https://7-zip.org) (*Extract here*) or `zstd -d` if
you have it. Files joined with `copy /b` are byte-for-byte the same as with `cat`.

#### 2. Check what you got

The checksums say what they cover in their name; check the parts before joining
and the image after:

```bash
# raw parts
sha256sum -c floatblue-49-30-2026.12.05-stable.iso-PARTS-CHECKSUM
sha256sum -c floatblue-49-30-2026.12.05-stable.iso-CHECKSUM

# compressed parts
sha256sum -c floatblue-44-29-2026.12.04-gts.iso.zst-PARTS-CHECKSUM  # each part
sha256sum -c floatblue-44-29-2026.12.04-gts.iso.zst-CHECKSUM        # the archive
sha256sum -c floatblue-44-29-2026.12.04-gts.iso-CHECKSUM            # the image, after decompressing
```

On macOS use `shasum -a 256 -c`. If the parts check but the joined file does not,
they were concatenated out of order or one is missing: download again instead of
retrying the write.

#### 3. Write it to a stick

Every tool below wants the single reassembled `.iso`. Each one erases the target
stick, so pick the right device.

**Fedora Media Writer** (Linux, Windows, macOS) — *Select .iso file* → the
reassembled file → *Write*. It writes the image as-is, so the result is exactly
the ISO you checked.

**balenaEtcher** (Linux, Windows, macOS) — *Flash from file* → the `.iso` →
*Select target* → *Flash*. Etcher refuses a device smaller than the image, which
is a useful sanity check when you are not sure the join worked.

**Rufus** (Windows) — *Device* → *Select* → the `.iso` → *START*. If Rufus asks
between ISO and DD mode, take **DD** when the stick does not boot in ISO mode;
this is a hybrid image and DD writes it byte for byte.

**Ventoy** (Linux, Windows) — nothing is written per image: install Ventoy on the
stick once, then copy the `.iso` onto its data partition like any file and pick
it from the Ventoy menu. Its exFAT partition has no 4 GB file limit, so the
joined image fits; this is the easiest option when you keep several ISOs around.

**`dd`** — the classic, and the one that punishes a wrong device name:

```bash
lsblk                                   # find the stick; /dev/sdb, not /dev/sdb1
sudo dd if=floatblue-44-29-2026.12.04-gts.iso of=/dev/sdX bs=4M status=progress oflag=sync conv=fsync
```

```bash
# macOS: unmount first and write to the raw device
diskutil list
diskutil unmountDisk /dev/diskN
sudo dd if=floatblue-44-29-2026.12.04-gts.iso of=/dev/rdiskN bs=1m
```

The whole disk, never a partition: `of=/dev/sdb` works, `of=/dev/sdb1` produces
something that will not boot.

#### 4. Inspect or boot without a stick

To look inside the image, mount it read-only — this never produces anything
bootable, it only shows the files:

```bash
udisksctl loop-setup -f floatblue-44-29-2026.12.04-gts.iso   # prints the /dev/loopN
udisksctl mount -b /dev/loop0p1                              # the ISO9660 partition
```

On Windows, right-click the `.iso` → *Mount*; on macOS, `hdiutil attach
floatblue-…iso`. To boot it without writing anything, hand the file to a virtual
machine:

```bash
qemu-system-x86_64 -enable-kvm -m 4096 -cdrom floatblue-44-29-2026.12.04-gts.iso
```

The live session is a normal GNOME desktop with Anaconda. Install with the
installer and reboot into the installed system.

#### Installing: partitioning and space

The storage spoke no longer needs a disk cleaned in GParted first. The ISO's
Anaconda defaults start with `zerombr` and
`clearpart --all --initlabel --disklabel=gpt`, so a disk with an old partition
table, a Windows install, LVM or a BitLocker volume is re-labelled when you pick
it as the installation target. **This erases the selected disk.** Disconnect
drives whose data must survive.

The default layout is plain partitions, not LVM: `/` grows from 15 GiB to
70 GiB, `/boot` is 1 GiB (the size bootc needs), and `/home` takes the rest.
LVM, Btrfs and a custom layout are still in the storage spoke; choosing one is
supported, and the installer skips the ext4-only `/boot` label instead of
failing at the end when `/boot` is not ext4.

If an install fails with the live session running out of space, it was filling
the RAM-backed overlay: systemd-journald was keeping a persistent
`/var/log/journal` there, and the larger `/var/tmp` unit depended on a mount
option that only newer systemd releases understand. Both are bounded now: the
live journal is volatile and capped at 128 MB, and `/var/tmp` mounts with
portable tmpfs options (`size=50%`, `mode=1777`, `nr_inodes=1m`) at half of RAM.
The installer's own logs remain at `/tmp/anaconda.log`, `/tmp/storage.log` and
`/tmp/program.log`.

### On an existing Fedora GNOME

You do not need the image to try the look. On Fedora Workstation or Silverblue,
run the helper in this repository; it installs the themes, the icons and the
`floatblue` tools for the current user:

```bash
./apply-to-fedora-gnome.sh
```

It does not install packages, change repositories or rebuild the image.

### Macintosh

Macintosh is the tag family for Apple laptops: MacBook Air models from 2012 to
2017 need two drivers the stock kernel does not carry — the Broadcom
BCM4322/BCM4360 Wi-Fi card and the FaceTime HD camera, both from RPM Fusion.
`macintosh` is the `latest` Workstation image with those two modules built
against the shipped kernel, plus the module loading and power settings those
machines want. `stable-macintosh` and `gts-macintosh` are the same on the older
bases, and `deckstation-macintosh` is the KDE edition with the same drivers:

```bash
sudo bootc switch ghcr.io/floatingskies/floatblue:macintosh
systemctl reboot
```

The fans, keyboard backlight, sensors, trackpad and speakers already work:
`applesmc`, `bcm5974` and `snd_hda_intel` come with the kernel, and the image
loads the first two explicitly and turns off the codec's power saving, which is
what makes the speakers click on these machines. The camera's firmware cannot be
shipped, so the FaceTime HD module only helps if the firmware is present.

The panel flicker and suspend settings are written to
`/usr/lib/bootc/kargs.d/70-macbook-air.toml`, which only bootc based images read.
On an older rpm-ostree system, add them once by hand:

```bash
sudo rpm-ostree kargs --append=i915.enable_psr=0 --append=mem_sleep_default=deep
```

This channel is `linux/amd64` only. The Wi-Fi driver is rebuilt whenever the
kernel changes, so expect the image to follow the base a little behind `latest`.

## First login

Everything is already in place; three things happen once, per user, so that the
look belongs to the account rather than the read-only image:

1. The Flat Remix themes are used in place, and the GTK4
   stylesheets are linked into `~/.config/gtk-4.0`.
2. The User Themes extension is pointed at the theme, and the desktop
   extensions (Dash to Dock, AppIndicator, Caffeine, Just Perfection) are
   enabled.
3. Flatpak apps are granted read-only access to the GTK config and theme
   directories, so they follow the same theme instead of falling back to
   Adwaita.

The system ones run as `floatblue-theme-setup.service` in your user session and
write `~/.config/floatblue/theme-setup.done` when done. Re-run by hand with
`/usr/libexec/floatblue/theme-setup --force`.

The shell stylesheet is loaded at login. If the panel does not follow the
chosen colour on the very first boot, log out and back in once.

## The welcome tour

The first login opens **Floatblue Setup**, a wizard that changes things rather
than only describing them. In about two minutes:

1. **How updates work** — the system is one image, an update replaces it, the
   previous deployment stays in the boot menu, and `/home` is never touched.
2. **Where apps live** — Flatpaks from Bazaar or Warehouse first; a Fedora
   package is layered on top only when no Flatpak exists.
3. **The Flatpak selection** — Bazaar, Refine, Extension Manager, Flatseal,
   Warehouse and Mission Center, each with its real state. If the first login
   is still downloading them the page says so and follows along; if not, one
   button installs what is missing and the progress bar reports it.
4. **Colours** — the eight Flat Remix accents and follow the system, dark or
   light. Whatever GTK theme is in use is read back, so the page opens on the
   accent the desktop is actually showing.
5. **Desktop layout** — GNOME, macOS, Windows, Tiling or Android, the same
   five choices Appearance has.
6. **Speed** — performance mode, pre-selected on machines with less than about
   4.5 GB of memory.
7. **Extensions** — User Themes, Dash to Dock, AppIndicator, Caffeine and Just
   Perfection, each with a switch.
8. **Finishing** — a banner instead of a guess when a change needs a logout.

Every string on those pages is translated in Portuguese (Brazil), Spanish,
Japanese, Russian and Ukrainian, including the layout descriptions, the accent
names and the logout dialog; the catalogue is
`/usr/share/floatblue/i18n_extra_tour.py`.

GNOME's own Tour is not installed: the first-login offer in the app grid and its
autostart entry were removed with the package, so there is one welcome wizard
and it is this one.

It writes `~/.config/floatblue/tour.done` when it finishes, is skipped or is
closed, so it opens once per account and never on a later login. To see it
again, use **Launch the tour again** in the Control Centre, or:

```bash
yogurt tour            # open it now
floatblue-tour --reset    # open it at the next login too
```

The wizard needs no password: it only changes your own settings, through the
same commands the terminal uses. The one exception is the Flatpak button, which
asks for authorisation through the normal polkit dialog when it installs.

## The boot splash

The boot screen is Floatblue's own: **floatblue-glitch**, a Plymouth `script`
theme that plays twelve drawn frames of the mark — clean, colour-split into cyan
and magenta, torn into horizontal bands, clean again — in a fixed order at about
twelve frames a second. The splash reads like a signal finding its channel
rather than a spinner turning, and the animation keeps running behind a service
message or a passphrase prompt.

Nothing in it comes from another distribution: the flames are cut out of
`files/art/floatblue-logo.png`, and the near-black field, the analyser rules,
the text and the dialog's panel, entry slot and bullets are drawn for it. The
script is `/usr/share/plymouth/themes/floatblue-glitch/floatblue-glitch.script`
and it needs Plymouth's `script` plugin (`plymouth-plugin-script`), which is why
that package is in the image beside Fedora's `spinner`, kept as a quiet fallback
theme. The frames are quantised to 96 colours because they are carried inside
the initramfs, where every megabyte is felt at boot, and the field behind them
carries no grain, which PNG cannot compress: the whole theme is about 700 KB.

The theme is selected in `/etc/plymouth/plymouthd.conf`, which is what the
initramfs and the shutdown screen both read.

```bash
plymouth-set-default-theme -R floatblue-glitch   # the Floatblue splash (the default)
plymouth-set-default-theme -l          # every theme on this machine
```

`files/scripts/verify-splash-initramfs.sh` opens the rebuilt image after the
dracut module and fails the build when the `Theme=` line, the `script` plugin or
any picture the script names is missing; it takes that list from the script
itself, so adding a frame cannot leave the check behind. A silent fallback to the
text splash is otherwise only visible at the next boot.

## Languages

All nine Floatblue apps — Appearance, Control Centre, News, the setup tour,
Calculator, Clocks, Notes, Calendar and Web apps — follow the session language in
Portuguese (Brazil), Spanish, Japanese, Russian and Ukrainian: 259 strings per
language, plus the app names in the grid. Anything a future version adds falls
back to English. The catalogue is `/usr/share/floatblue/i18n.py`, a plain dict, so
adding a language is one more block and no build step; the `.desktop` entries
localise the app names on their own. Everything else — Files, Ptyxis, GNOME
Settings — is translated by the distribution as usual.

To try a language without logging out:

```bash
LANG=pt_BR.UTF-8 floatblue-calculator
LANG=ja_JP.UTF-8 floatblue-notes
```

## The desktop

GNOME on Wayland, with GDM as the login screen. Fedora's GNOME defaults are
untouched; Floatblue changes appearance, the dock and a few sensible settings:

- **Dash to Dock** at the bottom, auto-hiding, with the favourites a normal day
  starts with.
- **AppIndicator** for tray icons, **Caffeine** for keeping the screen awake,
  **Just Perfection** for hiding shell elements, **GSConnect** for phones.
- Dark mode by default, Inter 11 (JetBrains Mono 11 for anything
  monospaced), weekday and battery percentage in the
  clock, tap-to-click on touchpads.
- Night light off until you turn it on, screen blank after 5 minutes, suspend
  after 15 on AC.

Everything is a normal GNOME setting: **Settings**, **Refine** and
`gsettings` all work.

### Light, dark and auto

`yogurt appearance mode dark`, `light` or `toggle` switches the colour scheme.
`auto` follows whatever the system reports. The theme is designed dark-first,
but includes full light stylesheets.

### The terminal

The terminal is colourful, and every colour has a job. The Starship prompt puts
`floatblue` in the mark's blue, the directory in white, the branch in green,
uncommitted work in yellow, a crash in red, and each project version in its own
hue; `eza` keeps directories blue, executables green and links cyan; fzf
highlights in the same blue; fish's own syntax highlighting follows the same
palette, so a command reads blue on cyan on yellow before you run it. `bat` runs
with `BAT_THEME=ansi`, so it follows the terminal palette instead of imposing
one of its own.

fastfetch prints the Floatblue mark next to the machine's details with the keys
in that blue and the values in the terminal's own foreground: white on a dark
theme, black on a light one, so the card stays readable either way. A theme of
your own still wins: `~/.config/starship.toml` is read before
`/etc/starship.toml`.

The prompt is the same in bash, zsh and fish. The daily helpers are named after
the command, so they are easy to remember and cannot collide with a package:

| Function | What it does |
| :--- | :--- |
| `floatblue_cd` | pick a directory with fzf and go there |
| `floatblue_edit` | pick a file with fzf and open it in `$EDITOR` |
| `floatblue_mkcd` | create a directory and enter it |
| `floatblue_extract` | unpack tar, zip, 7z, rar, zst or gz |

### Keybindings

`/usr/share/floatblue/keybinds.txt` lists the shortcuts worth knowing, including
the yogurt commands, the daily shell helpers and the gaming launch options.
GNOME's own shortcuts are unchanged.

## Colours and theming

Four pieces make the look:

| Layer | Installed at | What it styles |
| :--- | :--- | :--- |
| Flat Remix GTK | `/usr/share/themes/Flat-Remix-GTK-<Colour>-<Mode>` | GTK3, GTK4 and libadwaita |
| Flat Remix shell | `/usr/share/themes/Flat-Remix-Dark` and `-Light` | the GNOME Shell |
| Flat Remix icons | `/usr/share/icons/Flat-Remix-Blue-Dark` and `-Light` | apps and folders |

The theme is [Flat Remix](https://github.com/daniruiz/flat-remix-gtk): eight
accents, each with a dark and a light GTK sheet. The GNOME Shell half is Flat
Remix's own sheet, which follows light and dark rather than the accent, and the
icons are Flat Remix's blue set. All three repositories are pinned by commit
and fetched at build time by `files/scripts/install-flat-remix-themes.sh`, so
nothing of the look is downloaded on first boot and Papirus stays installed as
the package fallback.

Flat Remix also ships the sheet libadwaita apps read, as
`libadwaita/gtk.css` with its assets beside it. That is the file `theme-setup`
and `yogurt theme flatpak` link into `~/.config/gtk-4.0`, the only place
libadwaita looks; `gtk-4.0/gtk.css` is used only for a theme that has no
libadwaita folder.

### Choose a colour

```bash
yogurt theme color                # list the eight colours
yogurt theme color teal           # apply one
```

Blue, Cyan, Green, Orange, Red, Teal, Violet and Yellow, each a
`Flat-Remix-GTK-<Colour>-Dark` and `-Light` pair. GTK apps change immediately;
the panel is completed at the next login, because GNOME on Wayland reads its
stylesheet once per session.

### Light or dark

```bash
yogurt theme mode dark            # dark, light or auto
```

The mode picks the dark or the light sheet of the same colour, and the shell
follows it through `Flat-Remix-Dark`/`Flat-Remix-Light`. `auto` follows the
system's day/night switch; `yogurt theme shell auto` is the default, so the
shell and the apps always agree.

### Apply it again

```bash
yogurt theme apply
```

Useful after changing GTK defaults by hand: it reads the colour and the mode
from `~/.config/floatblue/settings.conf` and writes both themes again.

### The shell theme

GNOME's User Themes extension loads one stylesheet per session, so the panel
cannot follow light and dark on its own the way GTK apps do. Floatblue ships
Flat Remix's sheet in both variants, and `yogurt theme mode` switches them:

```bash
yogurt theme shell                       # list the installed shell themes
yogurt theme shell Flat-Remix-Dark       # the dark sheet
yogurt theme shell Flat-Remix-Light      # the light sheet
yogurt theme shell auto                  # follow the app mode
yogurt theme shell default               # the shell's own stylesheet
```

One stylesheet per session also means a named sheet holds until you change it;
`auto` puts the panel back on following the mode.

### Wallpapers

The image ships 54 wallpapers in `/usr/share/backgrounds/floatblue`: twenty
photographs, eight abstract pieces from GNOME's own background set, eleven
pieces of Kali's own art and fifteen drawn for Floatblue, listed for the
Background picker by
`/usr/share/gnome-background-properties/floatblue.xml`:

- ten places in four countries, each with a day and a night or dusk picture:
  the Amazon, Iguazu Falls and the Lencois Maranhenses in Brazil; Sequoia, a
  pine forest and the redwoods in the United States; a birch grove and a bamboo
  grove in China; an Australian coast and the Bungle Bungles.
- four GNOME backgrounds -- Blobs, Morphogenesis, Blendpills and LCD rainbow --
  each in a light and a dark version, cropped to 16:9. They are GNOME's art,
  not generated images, and carry no logo.
- eleven of Kali's own wallpapers, each cropped to a part of the frame
  that leaves the dragon and the KALI wordmark outside the picture.
- six for the brand itself, drawn from the logo in `files/art/floatblue-logo.png`:
  two glitch pieces (the flame torn into bands with its colour split, and the
  same mark cut into sliding blocks), two hacker pieces (code rain, and a
  perspective wireframe with the mark on the horizon) and two geometry pieces
  (lit low-poly facets, and a blueprint sheet of construction lines).
- nine more in the four styles the desktop leans on: three geometric (an
  isometric lattice, an orbital diagram and diagonal slices), two professional
  (a soft blue mesh, and glass panels under a light band), two hacker (a terminal
  mid-boot, and a network map) and two indie (a two-ink risograph print, and a
  photocopied zine page).

The fifteen drawn wallpapers are code, not photography and not a model: each one
is a deterministic drawing over the same flame mark, at 3840x2160, so a rebuild
reproduces the exact file.

Plasma's wallpaper picker only lists wallpaper packages, so the KDE edition also
wraps every picture into one under `/usr/share/wallpapers/Floatblue-<name>` —
`metadata.json`, a 640x360 thumbnail and 16:9 crops at 1920x1080 and 3840x2160,
the format Plasma asks for. They are built from the same files, so the picker
and `/usr/share/backgrounds/floatblue` never disagree.

The photographs come from Wikimedia Commons under their own licences, which are
listed with the photographer and the file page in [Credits](#credits). The
default is `glitch-signal.jpg`, Floatblue's own mark; change it with
`yogurt wallpaper set`, `next` or `random`, in Settings, or in **Floatblue
Appearance**.

### Icons

`Flat-Remix-Blue-Dark` and `Flat-Remix-Blue-Light` are the icon themes, set for
GTK and for Flatpak apps; both inherit from Papirus and Adwaita, so a missing
icon falls back instead of going blank. Shipping all eight colours would add
about 120 MB for an icon set nobody switches.

The apps that need an icon of their own get a composition rather than a new
drawing: the Flat Remix icon that says what the app does — the calculator, the
notepad, the appearance swatches — sits slightly low and right of centre, and
the real Floatblue logo, whole and uncropped, holds the top-left corner. Both
halves are files that already exist, so an app icon cannot drift away from the
theme it sits in or from the mark the launcher uses, and there is no invented
tile behind them. The Flat Remix halves are vendored at 512 in
`/usr/share/floatblue/icons/objects`, which lets `render-floatblue-icons.py` in
`hicolor/scalable/apps` write every PNG size without an SVG renderer.
`floatblue-logo.png` is also copied to the pixmaps, the launcher icon, the
website and the terminal card by `render-floatblue-art.py`; the pixmap GNOME's
About page asks for gets the roundel itself, where a thresholded white mask used
to arrive on screen torn and transparent.

## Security tools

`features/security.yml` installs the toolset, and every package in it exists in
both Fedora 44 and Fedora 45, so the GTS and latest channels get the same list:

- **Blue team**: AIDE, auditd, rkhunter, chkrootkit, Lynis, ClamAV, YARA,
  Suricata, OpenSCAP with the Fedora compliance profiles, setools, firejail,
  fail2ban, ssdeep, Sleuth Kit, Foremost, Binwalk, ngrep, tcpdump, tcpflow,
  Wireshark and tshark.
- **Red team**: nmap, masscan, arp-scan, netcat, socat, hping3, dig and whois,
  dnsperf, aircrack-ng, Kismet, hostapd, macchanger, gobuster, ffuf, Hydra, John
  the Ripper, Hashcat, radare2, rizin with iaito, proxychains-ng, Tor and
  torsocks, plus impacket, Scapy and pwntools for Python.
- **Purple team**: strace, ltrace, gdb, valgrind, perf, cracklib, the Python
  cryptography module, OpenSSL, GnuPG, age, easy-rsa, OpenVPN, WireGuard,
  strongSwan, KeePassXC, Seahorse and Requests.
- **A lab**: libvirt, QEMU/KVM, virt-manager and podman-tui for throwaway guests.

Tools that are not in Fedora -- sqlmap, nikto, Metasploit, Burp, ZAP, Ghidra,
bettercap, SecLists -- are not layered into the base image, so an update never
has to resolve a third-party repository. They are reached through the lab
helper below, in a container or a Boxes guest.

### The security lab

`yogurt lab` covers the larger red and blue team stacks without touching the
immutable base. It reads `/usr/share/floatblue/security/lab.tsv` and picks the
cheapest backend for each tool: a command the image already ships (nmap,
Wireshark, Suricata, Impacket), a Kali rolling package installed on demand in a
throwaway container (Metasploit, Sliver, BloodHound, Zeek), a published
container image (Caldera, Splunk, Elasticsearch, TheHive), a pinned virtualenv
(Garak, Volatility), a Git checkout (Atomic Red Team), a GitHub release
(Stratus Red Team), or the official setup steps for a server stack that needs
its own database (Wazuh, MISP, Microsoft Sentinel).

```bash
yogurt lab list                  # the catalogue and what this host has
yogurt lab check                 # podman, workdir and native tool state
yogurt lab run nmap -- -sV 10.0.0.0/24
yogurt lab run metasploit        # Kali container, package installed on demand
yogurt lab run garak             # LLM red-teaming in its own virtualenv
yogurt lab run caldera --live    # host network, for a server that listens
yogurt lab shell                 # a Kali shell with ~/Security at /work
yogurt lab rules                 # the full authorised-use notice
```

**This is not a toy.** The first run of any tool prints the notice and asks you
to type `authorized`; `FLOATBLUE_AUTHORIZED=1` skips the prompt only for a
script that has already been reviewed. Containers run without new privileges,
with no host filesystem beyond `~/Security`, and bridge networking unless
`--live` is explicit. That is a speed bump, not a licence: use these tools only
on systems you own or have written permission to test, and read the scope
before the first packet. The full text is in
`/usr/share/floatblue/security/AUTHORIZED-USE.md` and on the login of every
team tag.

### The security lab

That list ships on every channel. The `red-team`, `blue-team` and `purple-team`
tags are gone: `features/security-lab.yml` is their union and it is part of
every desktop edition, so one machine runs the exercise, defends it and writes
it up. `/etc/floatblue/lab` records that the lab is present.

- **Attack**: ettercap and dsniff for layer 2, medusa for authentication,
  sslscan for TLS, swaks for SMTP, net-snmp-utils and python3-ldap3 for SNMP and
  directory queries, plus crack.
- **Defend**: logwatch for the daily digest, psacct for what ran and for how
  long, dcfldd for hashed forensic images, openscap-utils for the report
  helpers, and python3-yara, python3-pandas, python3-jinja2 and
  python3-weasyprint to turn scanner output into a PDF.
- **Both at once**: checksec for binary mitigations and bpftrace for tracing a
  host that is being attacked.

The feature checks every package with `rpm -q` after installing and fails the
build if one is missing, so an image never ships a toolset with holes in it.

## Developer toolchains

The `dx` tag is retired as well. `features/developer.yml` is part of Workstation
and Deckstation: the same idea as [bluefin-dx](https://projectbluefin.io) and
aurora-dx, extended to game and mobile development, with no separate image to
switch to.

- **Compilers and build tools**: GCC, Clang/LLD/LLDB, make, CMake, Meson, Ninja,
  autotools and pkg-config.
- **Node.js and TypeScript**: Node 22 with npm and pnpm from Fedora, so `npx tsc`
  and a project-local TypeScript work without a global install.
- **.NET and C#**: `dotnet-sdk-10.0` (and 9.0 where the channel has it) from
  Fedora, not a Microsoft repository.
- **Python, Go and Rust**: python3-devel, pip, virtualenv, pytest and mypy;
  golang; rust and cargo.
- **Native GNOME**: the GTK4, libadwaita, GtkSourceView, libsecret and JSON-GLib
  headers the Floatblue apps themselves are built against.
- **Mobile**: Android platform-tools (`adb`, `fastboot`), the KVM pieces
  Waydroid already uses, and `dotnet workload install android` for MAUI. Android
  Studio is installed from the JetBrains Toolbox Flatpak.
- **Game development**: Godot 4, Blender, plus the Steam, GameMode, Gamescope
  and MangoHud stack from the base image, so a game can be built and played on
  the same machine.
- **Everyday**: httpie, sqlite, jq, yq, shellcheck, git-lfs, tree, bc.

`yogurt dx` prints the version of every toolchain and where the projects live.
Container work uses the Podman and distrobox already in `features/devops.yml`;
there is no Docker daemon and no third-party repository in the image.

## Desktop layouts

Zorin-style layout presets: one choice moves the dock, the icon size and the
window buttons together, for people who would rather the desktop looked like
what they came from.

```bash
yogurt appearance layout              # list them and say what is in use
yogurt appearance layout macos        # apply one
yogurt appearance layout reset        # back to the image default
```

| Layout | Dock | Window buttons |
| :--- | :--- | :--- |
| `gnome` | bottom, hides itself, centred icons | right |
| `macos` | bottom, always visible, larger icons | left |
| `windows` | full-width bottom taskbar that never hides, left-aligned | right |
| `tiling` | compact bottom dock, plus Tiling Assistant's edge tiling | right |
| `android` | tall floating dock, biggest icons | none |

The dock changes immediately; the button layout applies to the next window.
Every value is a normal `gsettings` key (`org.gnome.shell.extensions.dash-to-dock`,
`org.gnome.desktop.wm.preferences button-layout`), so Refine or GNOME Settings
can still change one detail without losing the rest. **Appearance → Desktop**
has the same five choices with a description each, and the setup tour asks once.

The layout is also an extension decision. Dash to Dock, Dash to Panel and Tiling
Assistant all ship turned off, because each of them draws or claims part of the
screen and two taskbars at once is what makes a "layout" feel broken. Choosing a
shape switches on the one it needs and switches the others off; `windows` uses
Dash to Panel, whose taskbar is full-width and never hides, and `tiling` uses
Tiling Assistant, the tiler that still supports GNOME 51 (Forge and Pop Shell
stop at 50, so they are not offered).

### The top bar

The panel keeps Flat Remix's bar. `check-gnome-config.sh` asserts that each of the
eight shell stylesheets starts with the theme's `^#panel` rule, so a shell
stylesheet that fell back to the shell's own would fail the build instead of
shipping a panel that does not match.

## The Floatblue apps

Five GTK4/libadwaita apps are maintained with the image instead of borrowed:

- **Notes** (`floatblue-notes`) — a text editor, not just a notebook. The
  sidebar lists the plain files in `~/Documents/Floatblue Notes`, but any file
  can be opened with `Ctrl+O`: Markdown, `.txt`, and source files with
  GtkSourceView syntax highlighting, line numbers and current-line marks. There
  is a Markdown preview (`F9`), a find bar with wrap-around, word/line/cursor
  counts, autosave, rename in place, sort by date or title and Save a copy.
  ``Ctrl+` `` opens an embedded terminal (VTE) in the file's folder, so a build or
  a test runs beside the file. `Ctrl+N`, `Ctrl+O`, `Ctrl+F`, `Ctrl+S`,
  `Ctrl+Shift+S` and `Ctrl+R` do what they do everywhere else. It also opens
  files handed to it by the desktop.
- **Calculator** (`floatblue-calculator`) — a keypad with a scientific strip,
  history kept between sessions (click an entry to reuse its result), and unit
  conversion for length, mass, data, time, speed and temperature. Expressions
  are parsed with a whitelist; nothing is `eval`-ed blindly.
- **Clocks** (`floatblue-clocks`) — alarms that repeat on the weekdays you
  pick (a one-off alarm switches itself off after ringing), world clocks that
  say when a city is a day ahead, a countdown timer with 1/5/10/25/45-minute
  presets that notifies when it ends, and a stopwatch with laps. Alarms and
  cities are kept in `~/.config/floatblue/`.
- **Calendar** (`floatblue-calendar`) — a month grid, the selected day's events,
  add and delete, `Ctrl+N` for a new event on the selected day, and an `.ics`
  export for phones and other calendar programs. Events live in
  `~/.local/share/floatblue/calendar.json`, a plain file you can back up.
- **Web Apps** (`floatblue-webapps`) — see below.

They exist because the GNOME versions are no longer installed: Floatblue Text
Editor, Calculator and Clocks are removed from the image, and GNOME Calendar
never was (it carries evolution-data-server), so the app grid has one text
editor, one calculator, one clock and one calendar, all following the Flat
Remix theme.

## Web apps

**Web Apps** turns a website into an entry in the app grid. Give it a name, an
address and optionally an icon name or image URL; it writes a desktop entry and
a small config file, and the entry behaves like any other app.

```bash
yogurt webapps        # the manager
```

Where it opens depends on the browser: GNOME Web (`epiphany --application-mode`)
and Chromium-family browsers get a window without tabs or an address bar;
Firefox, which this image ships, gets an ordinary window. Installing GNOME Web
or Chromium upgrades every existing entry without recreating it, because the
launcher chooses the browser when the app starts.

Entries are removed from the same window. Nothing in the browser profile is
touched.

### Change the top bar

```bash
yogurt appearance layout              # list the layouts
yogurt appearance layout unified-pill
```

The chosen layout is copied over `active-layout.css`, which the shell
stylesheet imports at its end. Log out and back in to see it.

### Refresh the theme copy

After an image update, or if `gsettings` was changed by hand, this re-links the
GTK4 stylesheets and writes the GTK, icon and shell theme names from the colour
and mode in your state file:

```bash
/usr/libexec/floatblue/theme-setup --force
```

### Why the shell needs a logout

GNOME Shell on Wayland cannot be restarted like a normal process. The User
Themes extension reloads when its theme name changes, which Floatblue triggers,
and it also unloads the extension when dconf is unavailable, but the visible
panel needs a new session to be reliable. GTK apps never need a logout.

Because that split is confusing, every command that touches the shell says so:

- `floatblue` prints *Log out once to finish: …* after the change, and exits 0.
- **Floatblue Appearance** shows the same sentence in a banner with a **Log out**
  button, and the Control Centre shows it too.
- `yogurt session status` reports whether anything is waiting, and
  `yogurt session reload` asks the shell to re-read the stylesheet in place.
- The mark lives in `~/.config/floatblue/settings.conf` and
  `floatblue-session-refresh` clears it at the next login, so the banner never
  nags about something already applied.

### Flatpaks

Flatpak apps cannot see `~/.themes` unless the sandbox is allowed to. Floatblue
grants read-only access once per user:

```bash
flatpak override --user --filesystem=xdg-config/gtk-4.0:ro \
  --filesystem=xdg-config/gtk-3.0:ro --filesystem=xdg-data/themes:ro \
  --filesystem="$HOME/.themes:ro"
```

That is not enough on its own: a sandbox has the theme directories of its
runtime, never the host's, so `Flat-Remix-GTK-Blue-Dark` (which the settings portal does
pass through) resolves to nothing and GTK falls back to Adwaita. `/usr` is a
reserved path, so it cannot be shared either. `floatblue` therefore copies the
theme in use to `~/.local/share/themes`, which `xdg-data/themes` does expose,
and points the `~/.config/gtk-4.0` links at that copy — a link to `/usr/share`
would dangle in the sandbox. Icons need no copy: Flatpak already shows the
host's `/usr/share/icons` at `/run/host/share/icons`.

`yogurt theme flatpak` re-does the copy and the links by hand, and every colour
or mode change repeats it automatically. `yogurt gdm` and the image defaults
are unaffected; only Flatpak needed the home copy.

There is deliberately no `GTK_THEME` environment override: it breaks apps that
ignore it and freezes the theme for the rest.

## The Floatblue Appearance app

**Floatblue Appearance** (`floatblue-material`) is a GTK4/libadwaita window over
the same commands, with a category sidebar rather than one long scroll:

- **Wallpaper & colours** — one section, because they are one decision. The
  page opens with a preview of the wallpaper actually in use, read from GNOME,
  so a picture set elsewhere shows up here; then the shipped wallpapers or any
  image; then the colours: the eight Flat Remix colours, light or dark or follow the
  system, apply it again, and a row that holds the panel on the light or the
  dark Flat Remix sheet without touching the GTK theme.
- **Desktop** — the five desktop layouts with a description each, the GNOME
  Shell top-bar style, performance mode and night light with a temperature.
- **Fonts** — the four slots GNOME Settings edits (interface, documents,
  monospace, window titles) with a size each, plus the text scale. Any family
  fontconfig knows is accepted, and Inter and JetBrains Mono are installed.
- **Tools** — the tour, a shell reload and one-click access to Refine, Flatseal,
  Extension Manager and Disks.

It reads and writes user settings only. It never asks for a password and never
touches the immutable system.

## The Control Centre, news and the offline guide

**Floatblue Control Centre** (`floatblue-control-centre`) covers the system side
that usually needs a terminal on an immutable desktop. It has the same category
sidebar as the other apps: Welcome, System, Maintenance, Startup, Tools and Security.

- Edition, kernel, architecture and the current deployment, read from
  `bootc status` (or `rpm-ostree status` on an older deployment).
- Check for updates, download and stage an update, restart, or roll back to the
  previous deployment. The previous deployment always stays bootable.
- Firewall state, with a switch that enables `firewalld` (it is on in the
  image).
- Flatpak updates and removal of unused runtimes.
- Autostart entries from `~/.config/autostart` as switches.
- Per-user systemd services, enabled or disabled without root.
- **Welcome**: launch the tour again, check or set up Android apps, and open
  the release notes.
- The offline guide, searchable, with no browser and no network.

Every system change shows a confirmation dialog first, then asks for the
password through polkit. The app never builds a command from typed text.

**Floatblue News** (`floatblue-news`) opens the release notes bundled in the
image. The `floatblue-news.service` user unit shows one notification per image
version at login, and the notification opens the window. The news file is
`/usr/share/floatblue/news.json`.

The offline guide is also on disk at `/usr/share/floatblue/help/guide.md`, and
`docs.md` in the repository is the long version.

### Login screen wallpaper

GDM draws its background from its own account, from a file that account can
read, and from the system dconf database `/etc/dconf/db/gdm` — not from your
session. To put your wallpaper on the login screen:

```bash
yogurt gdm apply     # asks for your password once
yogurt gdm status    # what the login screen uses
yogurt gdm reset     # back to the image default
```

The helper copies the picture into `/var/lib/gdm/.local/share/backgrounds/`,
fixes its owner and SELinux label, writes
`/etc/dconf/db/gdm.d/99-floatblue-wallpaper` and recompiles the database with
`dconf update`. That path needs no gdm session bus, which is why it works from
a normal session. `yogurt gdm apply` reads the wallpaper from
`org.gnome.desktop.background picture-uri`, so it always matches what GNOME is
showing now. The Control Centre has the same two buttons.

The image also ships `/etc/dconf/db/gdm.d/01-floatblue-login`, so the greeter's
GTK theme, icons and background colour are Floatblue's before any user applies
their own. That default is a separate database: it never overrides your choice.

#### The login screen theme

The greeter is GNOME Shell in gdm mode. GNOME 51 paints its background with a
colour taken from the shell stylesheet, so a `picture-uri` in dconf sets the
colour but never the picture. Zorin OS handles this the same way a distribution
has to: the shell stylesheet is compiled into
`/usr/share/gnome-shell/gnome-shell-theme.gresource`, and the distribution ships
one with its own theme and wallpaper inside.

Floatblue's image rebuilds that bundle from Flat Remix's shell and a darkened copy
of `glitch-signal.jpg` (65% brightness, so the password field stays readable
over it), so the login screen matches the desktop's theme before anyone signs in,
on the same glitch mark the boot splash plays rather than on a photograph. The greeter's own widgets use Flat Remix too: `/etc/dconf/profile/gdm` loads
`/etc/dconf/db/gdm.d`, which sets `gtk-theme='Flat-Remix-GTK-Blue-Dark'`, Flat Remix icons and
Inter. On a running system:

```bash
yogurt gdm theme           # apply the theme and the default wallpaper
yogurt gdm theme status    # what the greeter is using
yogurt gdm theme reset     # the shell's own theme back
```

The installer unpacks the bundle the installed shell shipped with, replaces its
stylesheets with the theme's (including the separate light and dark ones on
newer shells), adds a `#lockDialogGroup` rule that points at the wallpaper
bundled as a resource, and packs it again. It installs the result only after
checking that every resource the original had is still present, so a mismatch
leaves the login screen alone instead of breaking it. The original stays as
`gnome-shell-theme.gresource.floatblue-orig`.

All of this happens in the image build, so the login screen is already themed
on first boot. Nothing has to be installed on the running system: the image
carries the GLib tools the command uses, and it only rebuilds a file from
content that is already there. On an immutable system, that is the whole point
— there is no `dnf install` and no RPM Fusion step involved.

A GNOME Shell update replaces the bundle, so re-run `yogurt gdm theme` after a
major shell upgrade; it rebuilds from the theme and wallpaper already in the
image.

The helper finds the account itself, so it works on Fedora (`gdm`,
`/var/lib/gdm`) and on Debian/Ubuntu (`Debian-gdm`, `/var/lib/gdm3`). Run it
directly if you prefer:

```bash
sudo /usr/libexec/floatblue/gdm-wallpaper
sudo /usr/libexec/floatblue/gdm-wallpaper --status
sudo /usr/libexec/floatblue/gdm-wallpaper --uri file:///home/you/Pictures/wall.png
sudo /usr/libexec/floatblue/gdm-wallpaper --dry-run
```

It does not run on every wallpaper change: that would ask for a password each
time. Apply it when you are happy with the wallpaper.

#### Deckstation's login screen

Fedora 45's Kinoite ships Plasma Login Manager rather than SDDM, and it does not
take SDDM's QML themes: the greeter keeps the Breeze layout and borrows the
Plasma appearance instead. Deckstation therefore themes it from the same files
as the desktop instead of from a copy. `/etc/xdg/kdeglobals` names the
`org.floatblue.deckstation` look-and-feel — Flat Remix Blue, Flat Remix icons,
Inter — and the greeter reads that file through the normal config path.
`/etc/plasmalogin.conf` adds what the greeter keeps for itself: the signal
glitch picture as the background, the clock, and no screen blanking while it
waits at the prompt. The greeter's own account can read
`/usr/share/backgrounds/floatblue`, so nothing is copied into a home directory.

**System Settings → Login Screen** writes the same keys, so picking another
picture or turning the clock off keeps that choice. The Control Centre's login
screen buttons are GDM-only: on Deckstation, use the Login Screen page.

#### The Deckstation defaults

Deckstation ships its look as defaults, not as a lock. The colour scheme, icon
theme, fonts and global theme live in `/etc/xdg/kdeglobals`, which Plasma reads
before the account's own `~/.config/kdeglobals`: a fresh account, and the login
screen, open in Flat Remix, and anything picked in System Settings or with
`apply-floatblue-appearance.sh` wins for that account and stays changed.

GTK applications get the same starting point from `GTK_THEME` in the session
environment, which points them at the Flat Remix sheet instead of Adwaita;
libadwaita apps ignore the variable and keep their own styling.

Only keys Plasma actually reads are named, and only settings the image carries
are named. The window decoration is a `kwinrc` key rather than a kdeglobals one,
so `/etc/xdg/kwinrc` names it for every account instead of waiting for Plasma to
apply the look-and-feel on a first login: `library=org.kde.kwin.aurorae.v2` with
`theme=__aurorae__svg__Flat-Remix-Dark`. Plasma 6.8 loads KDecoration3 plugins
from `org.kde.kdecoration3`, and the old library name there loads the retired
KDecoration2 plugin, which is what left the generic Breeze titlebars. flat-remix-kde ships colour schemes, aurorae window decorations and
look-and-feel packages — no Plasma style — so there is no `/etc/xdg/plasmarc`
and the desktop keeps Plasma's own style; the look-and-feel reaches the window
decoration the way KWin expects it, `library=org.kde.kwin.aurorae` with a
`__aurorae__svg__` theme name, and its wallpaper as a plain `[Wallpaper]
Image=`, the shape Breeze uses.

A build where the Flat Remix download failed does not ship a broken default: the
final script removes the GTK theme file when that sheet is missing and points
the look-and-feel at the Breeze decoration when the aurorae themes are missing.

## The yogurt command

`yogurt` is the CLI. It was called `floatblue` until the project was split into
separate repositories; `/usr/bin/floatblue` is still installed as a shim that
forwards to it, so older scripts and notes keep working, while new ones should
say `yogurt`.

```text
yogurt wallpaper list|current|set|next|random|default
yogurt theme color [name]
yogurt theme mode dark|light|auto
yogurt theme apply
yogurt theme shell [name]
yogurt appearance show|mode|theme|icons|reset
yogurt night on|off|toggle|set|show
yogurt keyboard show|list|set|reset
yogurt performance on|off|status
yogurt appearance layout [gnome|macos|windows|tiling|android|reset]
yogurt appearance fonts show|list|set <slot> <family> [size]|scale <factor>
yogurt appearance accent show|apply|set <name|#RRGGBB>
yogurt theme ensure
yogurt notes
yogurt calculator
yogurt clocks
yogurt webapps
yogurt session status|reload|logout
yogurt extensions list|enable|disable|toggle <name>
yogurt waydroid status|setup|start|stop|ui|diagnose
yogurt tour
yogurt doctor
yogurt diag [--stdout] [--output FILE]
yogurt shortcuts [--search] [word]
yogurt material
yogurt centre
yogurt news
yogurt gdm apply
```

Wallpapers live in `/usr/share/backgrounds/floatblue`; `wallpaper set` accepts
any path. Add `--recolour` to change the picture and take its palette in one
step, so the accent is never a leftover from the previous wallpaper:

```bash
yogurt wallpaper set wallhaven-0q7jgl.jpg --recolour
```

The colour is a choice of its own, so the wallpaper never changes it; a
recolour with `yogurt wallpaper set --recolour` only makes sure the desktop
matches the colour already chosen. The default is
`glitch-signal.jpg`: the desktop, the lock screen and the login screen all
start there, and `wallpaper default` returns to it after you have picked
something else. The greeter bundles the same file darkened to 65%, so the name
and the password field stay readable over it. `wallpaper set` and `wallpaper next` change the
desktop and the lock screen; the greeter follows only when you run
`yogurt gdm apply`, and `yogurt gdm reset` puts it back on the glitch wallpaper.
Nothing is locked, so **Settings → Appearance** works exactly the same way. Night light
is GNOME's own setting, so it also appears in **Settings → Displays**. Keyboard layouts use `gsettings` on
`org.gnome.desktop.input-sources`, which is what GNOME Settings edits.

`yogurt doctor` checks the GTK theme, its shell stylesheet, the colour, the
GTK4 links, the shell, the extension count and the login-screen reminder, and
exits non-zero if something is missing.

`yogurt diag` is the read-only half of support: it writes a plain-text report
with the image and kernel, bootc or rpm-ostree status, the desktop settings,
the login screen, memory and disks, the graphics driver, failed services, the
last critical journal lines, Flatpak and the `yogurt doctor` output. Nothing
is changed, and the file lands in `~/floatblue-diag-<date>.txt` unless you pass
`--output`. `--stdout` prints the report instead, for pasting it into a
question or piping it to `less`. It does contain your host name and wallpaper
path, so skim it before posting it publicly.

`yogurt shortcuts` pages `/usr/share/floatblue/keybinds.txt`, GNOME's own
shortcuts plus the Floatblue ones; `yogurt shortcuts lock` prints only the
lines that mention a word, and `--search` is the same thing.

Settings live in `~/.config/floatblue/` (`settings.conf`, plus
`theme-setup.done`).

## Applications

The image favours simple, native GTK4 apps, because a desktop with one visual
language is easier to use than a pile of toolkits:

- **Every day**: Files, Ptyxis, Notes, Papers (PDF), Loupe (images),
  Calculator, Characters, Clocks, Weather, Maps, Connections, Disks, Bazaar,
  Disk Usage, Firmware, Seahorse, File Roller, Simple Scan, GParted, Firefox,
  Clapper, MPV, Transmission.
- **Productivity**: LibreOffice, Thunderbird, CherryTree (notes), VSCodium
  (code), GIMP, Inkscape, OBS Studio, Snapshot.
- **Immutable-system tools**: Refine, Extension Manager, Flatseal, Warehouse,
  Mission Center, Cockpit (browser at `https://localhost:9090`).
- **Terminal**: fish as the login shell, Starship, fastfetch, eza, bat, ripgrep,
  fd, fzf, zoxide, atuin, btop, helix, distrobox, podman.

The set also covers what Kali Linux puts in front of a new install: CherryTree
for notes, VSCodium for code, and the command-line security tools -- `nmap`,
`masscan`, `aircrack-ng`, `hydra`, `john`, `hashcat`, `radare2`, `impacket`,
`scapy`, Wireshark and `tcpdump`, the full list in `features/security.yml`.
Tools that only live outside Fedora -- Metasploit, sqlmap, Burp, ZAP -- are not
layered into the base: they need a third-party repository, so `yogurt lab` runs
them in a container, Bazaar can install them from Flathub, or a Distrobox image
can carry them without touching the base.

For the system itself, **Floatblue Control Centre** handles updates, rollbacks,
the firewall, Flatpak maintenance, startup and the offline guide.

Install more apps with **Bazaar** (Flatpak, the store the image ships) or
**Warehouse**, which manages installed Flatpaks and their versions. Fedora
packages can be layered:

Bazaar is a libadwaita Flathub browser with screenshots, categories and editor
picks; it replaces GNOME Software, which is no longer installed.

```bash
sudo rpm-ostree install package-name
systemctl reboot
```

## Gaming and retrogaming

Installed: Steam, GameMode, Gamescope, MangoHud (with the 32-bit build), Vulkan
tools, Heroic, Lutris, Bottles, ProtonUp-Qt, GOverlay, RetroArch, and Universal
Blue's udev rules for 8BitDo, DualSense, DualShock, Switch Pro and Xbox pads.

Steam launch options that matter:

```text
mangohud %command%                                   # FPS overlay
gamescope -W 1920 -H 1080 -f -- %command%             # FSR, scaling, frame limit
gamemoderun %command%                                # priority (Steam does this)
```

Use ProtonUp-Qt for Proton-GE, GOverlay for MangoHud and vkBasalt profiles, and
RetroArch's **Online Updater** for emulator cores. Heroic handles Epic and GOG.

GameMode, MangoHud and Gamescope are native packages, so they match the kernel
and Mesa in the image. The launchers are Flatpaks, so a new Proton or emulator
release does not wait for an image build.

`yogurt doctor` reports which of the gaming tools and launchers are present,
so a missing MangoHud is a line in a report rather than a launch option that
silently does nothing.

## Android apps (Waydroid)

Waydroid runs Android in a container on the same kernel. On an immutable image
the fiddly parts are the binder device, the container service and firewalld, and
all three are handled for you.

```bash
yogurt waydroid status    # container, binder, firewall and images
yogurt waydroid setup     # the guided setup
yogurt waydroid start     # start the session
yogurt waydroid ui        # open the Android window
```

`setup` checks the parts that usually fail silently before it downloads
anything: a kernel without `binder_linux`, a stopped firewalld, and less than
5 GB free on `/var`. It then enables `waydroid-container.service`, loads the
binder module and writes `/etc/modules-load.d/waydroid.conf`, puts `waydroid0`
in the firewalld trusted zone with masquerade and forwarding, downloads the
Android images, and checks the result. It needs your password once, because
those files belong to the system.

The Control Centre has the same thing under **Welcome → Android apps**:
**Check** prints the same report, **Set up** runs the same helper through
polkit.

If Android starts but has no network, firewalld is the usual cause:

```bash
sudo systemctl enable --now firewalld
yogurt waydroid setup
```

If the binder check fails, the kernel does not provide `binder_linux`; no
amount of downloading will help until it does.

## Older and low-memory hardware

GNOME is comfortable on 4 GB with three additions, all in the image:

- **zram** (`/etc/systemd/zram-generator.conf`) gives compressed swap in RAM:
  half of memory, at most 4 GB, zstd.
- **earlyoom** (`/etc/default/earlyoom`) kills the largest offender when memory
  and swap are nearly gone, and is told never to prefer the shell, the session,
  PipeWire or systemd.
- **Performance mode** turns off GNOME animations and Dash to Dock animations:

```bash
yogurt performance on
```

The power profile switch in quick settings comes from Fedora's
`tuned-ppd`, which implements the `power-profiles-daemon` interface; `thermald`
handles Intel laptops that need it. For
weak GPUs, keep the default Fedora Mesa stack and use Gamescope's FSR rather
than upscaling in-game.

## Updates and rollback

Updates arrive as a new image:

```bash
sudo bootc update       # or: sudo rpm-ostree update
systemctl reboot
```

`rpm-ostreed-automatic.timer` and the Flatpak timers are enabled, so this can
also happen on its own. Flatpaks update separately through Software or
`flatpak update`.

Images are split into content-based layers with
[chunkah](https://github.com/coreos/chunkah) after the build, so an update only
downloads the layers whose files actually changed instead of the whole image.
That is also why update sizes stay small between daily builds.

Roll back from the boot menu, or:

```bash
sudo bootc rollback
systemctl reboot
```

The previous deployments are kept. Layered packages and `/etc` changes survive
an update; `/usr` is replaced wholesale.

After a big update, `/usr/libexec/floatblue/theme-setup --force` rewrites the
GTK4 links and the theme names if the image changed them.

## Home, Flatpaks and Homebrew

`/home` is never part of the image. Homebrew is available through Universal
Blue's `ublue-brew`: the first user to log in gets it in `/home/linuxbrew`, and
formulae are managed with `brew`. A starter Brewfile ships in
`/usr/share/floatblue/homebrew/floatblue-cli.Brewfile`.

Flatpaks installed system-wide come from Flathub and are listed in Software.

## Boxes: Gentoo and Arch

An immutable image cannot compile anything, which is exactly what Gentoo and
Arch are for. Floatblue gives both a container through Distrobox instead of
putting them in the image:

```bash
yogurt box            # what exists, and how to make one
yogurt box arch       # pacman, paru and yay for the AUR
yogurt box gentoo     # emerge and portage
yogurt box funtoo     # a Gentoo tree with Funtoo's ego and epro
yogurt box enter arch # a shell in it
yogurt box remove arch
```

A box shares your home directory, the display, the audio socket and the bus, so
what you build inside it runs like any other program, and the image itself is
untouched by the result. Arch arrives with `base-devel`, `paru` and `yay`; the
first `yogurt box arch` downloads a few hundred megabytes. Gentoo's tree is not
synced when the box is created, so run `sudo emerge --sync` inside it once.

Funtoo gets a box as well, but it is a Gentoo tree wearing Funtoo's tooling
rather than a Funtoo system: there is no Funtoo tree left to sync. The next
section is what that means.

## Funtoo, ego and kits

Funtoo ended in 2025, and two of its ideas are in this image anyway.

**Kits.** Funtoo split the tree into kits that could be pinned separately, so
you could say exactly what your system was made of. Floatblue is built the same
way, one module at a time, and the list ships with it:

```bash
yogurt kits            # the modules, in build order, with what each adds
yogurt kits gaming     # the recipe behind one of them, and its source
cat /usr/share/floatblue/kits.tsv
```

**ego.** Funtoo's personality tool replaced a pile of `eselect` modules with one
command, and kept `epro` as the shortcut people typed most. Both names work
here, aimed at the Gentoo tree in the Funtoo box:

```bash
yogurt box funtoo      # Gentoo stage3, synced, with gentoolkit
 ego                    # the modules
 ego sync               # emerge --sync, inside the box
 ego profile list       # eselect profile, inside the box
epro show              # the same as ego profile show
 ego query firefox      # emerge --search, inside the box
 ego doc colours        # search the offline guide; Funtoo's wiki is gone
```

`ego sync`, `profile` and `query` need the box and will say so if it is
missing; `ego kit` and `ego doc` work on their own. The box is labelled
honestly where it matters (it is Gentoo, not Funtoo), and `yogurt funtoo`
prints the story with the dates for anyone who wants that instead of the
software.

## systemd tuning

Floatblue ships two drop-ins rather than a patched systemd:

- `/etc/systemd/journald.conf.d/90-floatblue.conf` caps the journal at 128 MB on
disk and 64 MB in RAM, in 32 MB files, so a large-RAM desktop cannot watch the
journal grow without bound.
- `/usr/lib/systemd/system.conf.d/50-floatblue.conf` stops waiting 90 seconds for
a unit that has hung on stop; 30 seconds is enough for a desktop, and a unit
that genuinely needs longer can say so itself.

Neither is locked: an `/etc` file with a later name still wins, and `floatblue
tune` reports what is in effect and which file decided it.

```bash
yogurt tune              # journal cap, timeouts, boot time, failed units
yogurt tune slow         # the ten slowest units and the critical chain
sudo yogurt tune reset   # remove the journal cap
```

There are no systemd patches in the image, so nothing here fights an update and
nothing is hidden from `dnf`/`bootc` verification.

## Get involved

Floatblue is small on purpose: one recipe set, one desktop, and changes that can
be read in a sitting. That only works with people testing it on hardware the
maintainer does not have.

- Read [CONTRIBUTING.md](CONTRIBUTING.md) for the build, the checks and the
  conventions.
- Report a bug with `.github/ISSUE_TEMPLATE/bug_report.yml`; `yogurt diag
  --stdout` produces the report it asks for, with paths and settings, and no
  files from your home.
- Propose a change as a recipe edit under `recipes/features/` rather than a new
  layer of scripts. A feature should be one module that can be removed again.
- [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) is the Contributor Covenant; the
  short version is that this project is for people who want to help.
- Try a build before opening a pull request:

```bash
./build-image.sh --unsigned   # local only; never publish this one
```

## Troubleshooting

### The panel does not follow the colour

Log out and back in. The shell stylesheet loads when the session starts, and
the User Themes extension must be enabled:

```bash
gnome-extensions list --enabled
gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com
gsettings get org.gnome.shell.extensions.user-theme name   # 'Flat-Remix-Dark'
```

If the name is empty, the shell is using its own stylesheet: `yogurt theme
color teal` writes it again. To hold the panel on the other variant without
changing the GTK theme, `yogurt theme shell Flat-Remix-Light` is enough.

### A GTK app looks like Adwaita

Modern libadwaita apps read `~/.config/gtk-4.0`, not `~/.themes`. The file they
find there should be Flat Remix's own `libadwaita/gtk.css`; check the links and
recreate them:

```bash
ls -l ~/.config/gtk-4.0
/usr/libexec/floatblue/theme-setup --force
```

A Flatpak also needs the read-only grants; re-run
`/usr/libexec/floatblue/theme-setup --force`.

### The colours did not change

The Flat Remix themes may be missing, or the shell theme name may be empty:

```bash
yogurt doctor
yogurt theme color           # the current colour, and the eight to choose from
```

If `doctor` says the GTK theme is not installed, the image is incomplete; the
themes come from `files/scripts/install-flat-remix-themes.sh` at build time.

### Secondary text is hard to read

Every Flat Remix colour is a fixed palette, so this is a theme rather than a
palette problem: try another colour, or the light sheet with `yogurt theme mode
light`.

### Night light does nothing

It is GNOME's own setting. Check it in **Settings → Displays → Night Light**, or:

```bash
yogurt night show
```

### No dock

Dash to Dock is an extension:

```bash
gnome-extensions enable dash-to-dock@micxgx.gmail.com
```

### Reset an appearance setting

```bash
yogurt appearance reset
gsettings reset-recursively org.gnome.desktop.interface
```

Or delete `~/.config/gtk-4.0` and re-run `/usr/libexec/floatblue/theme-setup
--force`, then log in again.

### The firewall is blocking something

`firewalld` is on by default. Check the state and open a port only if you mean
to:

```bash
systemctl status firewalld
sudo firewall-cmd --add-service=mdns --permanent
```

Floatblue Control Centre shows the state and can enable the firewall if it was
turned off.

### Android has no network

Waydroid needs `waydroid0` in the trusted zone, and firewalld has to be running
when the container starts:

```bash
yogurt waydroid status
sudo firewall-cmd --zone=trusted --query-interface=waydroid0
yogurt waydroid setup     # re-applies the zone, masquerade and forwarding
```

### A web app does not open

The entry runs `/usr/libexec/floatblue/webapp-launch`, which picks the browser.
Check that the config exists and that a browser is installed:

```bash
ls ~/.config/floatblue/webapps/
/usr/libexec/floatblue/webapp-launch <slug>
```

GNOME Web or Chromium gives a window without tabs; Firefox opens a normal
window instead.

### Bazaar is missing

It is a Flatpak from the image's install list. If it did not arrive, install it
once:

```bash
flatpak install flathub io.github.kolunmi.Bazaar
```

### The tour does not open on a new account

The autostart entry only runs it once. Check the marker and the entry:

```bash
ls ~/.config/floatblue/tour.done
ls /etc/xdg/autostart/io.github.floatblue.Tour.desktop
floatblue-tour --reset
```

### The machine froze under memory pressure

`earlyoom` should have prevented it; check its log:

```bash
journalctl -u earlyoom -b
```

### Logs

```bash
journalctl -b -p err            # this boot's errors
journalctl --user -u floatblue-theme-setup -b
yogurt diag                  # a support report to attach to a question
```

## Building the image

```bash
./build-image.sh recipes/floatblue-stable.yml
```

Requires Podman and the `bluebuild` CLI (`cargo install bluebuild`, or use the
GitHub Actions workflows). `BUILD_DRIVER=docker` switches the driver,
`BB_SKIP_VALIDATION=1` skips schema validation.

`--unsigned` builds with `--no-sign`, for trying a change on your own machine:

```bash
./build-image.sh --unsigned recipes/floatblue-stable.yml
```

That image boots and runs, but nothing proves where it came from, so the script
refuses to push one and CI never builds that way. Published images are signed,
and the verification on your machine stays exactly as it was.

Build-time checks fail the image rather than ship a broken desktop: the GTK3
and GTK4 stylesheets, the Flat Remix shell sheets, the Flat Remix icons, the
dconf defaults, `floatblue` syntax and the GTK4 app compilation are all verified by
`check-gnome-config.sh`.

## Project layout

```text
recipes/
  floatblue-gts.yml                             the GTS channel (slowest base)
  floatblue-stable.yml / floatblue-latest.yml   the Fedora 44 and newest channels
  floatblue-macintosh.yml                       latest plus the Macintosh drivers
  floatblue-stable-macintosh.yml                the same on 44 and gts
  floatblue-gts-macintosh.yml
  floatblue-kde.yml                             Deckstation, KDE on Kinoite
  floatblue-deckstation-macintosh.yml           Deckstation plus the drivers
  floatblue-server.yml                          Serverblue, no desktop
  floatblue-homecore.yml                        HomeCore, no desktop
  features/
    floatblue.yml          the module list every channel shares
    gnome-desktop.yml     GNOME session tools, extensions, first-party apps
    flat-remix.yml        Flat Remix GTK, shell and icons, plus the GTK4 dependencies
    desktop-apps.yml      everyday and productivity apps
    gaming.yml            Steam, launchers, RetroArch
    low-end.yml           zram, earlyoom, power profiles
    overrides.yml         services, OS identity, build checks
    security-lab.yml      attack, defence and reporting, in every desktop edition
    developer.yml         the compiler and toolchain layer, in every desktop edition
    firefox.yml           Betterfox defaults plus the telemetry-off policy
    macintosh-drivers.yml the Broadcom and FaceTime HD step every Macintosh tag
                          shares
    ...                   codecs, fonts, terminal, devops, brew, cockpit,
                          virtualization, integration, universal-blue
files/
  scripts/                build-time installers and checks
  system/                 everything copied into the image:
    etc/dconf             Flat Remix theme and icons, dock and extension defaults
    etc/systemd           zram
    usr/bin/yogurt                 the command
    etc/xdg/autostart      the one-time welcome tour
    usr/bin/floatblue-material        the GTK4 appearance app
    usr/bin/floatblue-control-centre  system, updates, firewall, help
    usr/bin/floatblue-news            release notes and the login notice
    usr/bin/floatblue-tour            the first-run setup wizard
    usr/libexec/yogurt  first-login setup, session refresh, Waydroid helper
    usr/share/yogurt              ascii art, shortcuts, Brewfile, news, help
    usr/share/themes/Flat-Remix-Dark the shell sheet, fetched at build time (and -Light)
installer/                live ISO payload
.github/workflows/        daily builds, ISO builds, validation
```

## Credits

Fedora Project, Universal Blue, GNOME, BlueBuild.

[Flat Remix GTK](https://github.com/daniruiz/flat-remix-gtk),
[Flat Remix GNOME](https://github.com/daniruiz/flat-remix-gnome) and
[Flat Remix icons](https://github.com/daniruiz/flat-remix) by Daniel Ruiz de
Toledo, GPL-3.0 and CC-BY-SA/CC-BY-NC-SA as each repository states, with the
licences installed next to the themes. [Inter](https://rsms.me/inter/) by Rasmus
Andersson (OFL-1.1) and [JetBrains Mono](https://www.jetbrains.com/lp/mono/)
(Apache-2.0).

The Floatblue mark is `files/art/floatblue-logo.png`, the blue roundel with the
twin mark: the same file is the pixmap set, the launcher icon, the website logo
and the terminal card, so the branding is never redrawn. The twelve Kali
wallpapers are Kali's own art, cropped to 16:9 so the Kali badge, dragon and
wordmark are out of frame; the 2026 additions are cut from a corner or edge of
a 4K original, never redrawn.

Eight abstract wallpapers come from GNOME's own
[gnome-backgrounds](https://gitlab.gnome.org/GNOME/gnome-backgrounds) repository
(CC BY-SA 3.0), cropped to 16:9 with no logo: Blobs, Morphogenesis, Blendpills
and LCD rainbow, each in a light and a dark version. Nothing here is an
AI-generated image.

The remaining wallpapers are photographs from Wikimedia Commons, each under the
licence named below, with the file page as the source:

| Wallpaper | Name | Photographer | Licence | Source |
| --- | --- | --- | --- | --- |
| `australia-beach-day.jpg` | Australian coast, day | Dietmar Rabich | CC BY-SA 4.0 | [Princetown (AU), Port Campbell National Park, Twelve Apostle](https://commons.wikimedia.org/wiki/File:Princetown_(AU),_Port_Campbell_National_Park,_Twelve_Apostles_--_2019_--_0930.jpg) |
| `australia-beach-night.jpg` | Australian coast, night | Migo Santos | CC BY 3.0 | [Twelve apostles, Victoria, Australia (146405121).jpg](https://commons.wikimedia.org/wiki/File:Twelve_apostles,_Victoria,_Australia_(146405121).jpg) |
| `australia-canyon-badlands-day.jpg` | Bungle Bungles, day | BriMiDra | CC BY-SA 4.0 | [183. Beehives of the Bungle bungles.jpg](https://commons.wikimedia.org/wiki/File:183._Beehives_of_the_Bungle_bungles.jpg) |
| `australia-canyon-badlands-night.jpg` | Bungle Bungles, night | Dietmar Rabich | CC BY-SA 4.0 | [Petermann Ranges (AU), Uluru-Kata Tjuta National Park, Uluru](https://commons.wikimedia.org/wiki/File:Petermann_Ranges_(AU),_Uluru-Kata_Tjuta_National_Park,_Uluru_--_2019_--_3701.jpg) |
| `brazil-amazonia-day.jpg` | Amazonia, day | lubasi | CC BY-SA 2.0 | [Aerial view of the Amazon Rainforest.jpg](https://commons.wikimedia.org/wiki/File:Aerial_view_of_the_Amazon_Rainforest.jpg) |
| `brazil-amazonia-night.jpg` | Amazonia, night | flowcomm | CC BY 4.0 | [Sunset at Amazon rainforest, Brazil - 2026.jpg](https://commons.wikimedia.org/wiki/File:Sunset_at_Amazon_rainforest,_Brazil_-_2026.jpg) |
| `brazil-iguacu-falls-day.jpg` | Iguazu Falls, day | Acediscovery | CC BY 4.0 | [Iguazu-Falls-January-2013.jpg](https://commons.wikimedia.org/wiki/File:Iguazu-Falls-January-2013.jpg) |
| `brazil-iguacu-falls-night.jpg` | Iguazu Falls, night | Silvia do valle | CC BY-SA 3.0 | [Arco-íris de lua cheia em Foz do Iguaçu.JPG](https://commons.wikimedia.org/wiki/File:Arco-%C3%ADris_de_lua_cheia_em_Foz_do_Igua%C3%A7u.JPG) |
| `brazil-lencois-maranhenses-day.jpg` | Lencois Maranhenses, day | Jardelsliumba | CC BY-SA 3.0 | [Lençóis de Areia.JPG](https://commons.wikimedia.org/wiki/File:Len%C3%A7%C3%B3is_de_Areia.JPG) |
| `brazil-lencois-maranhenses-night.jpg` | Lencois Maranhenses, night | andresumida | CC BY 2.0 | [-Maranhão-19-06-25-19.jpg](https://commons.wikimedia.org/wiki/File:-Maranh%C3%A3o-19-06-25-19.jpg) |
| `china-bamboo-day.jpg` | Bamboo grove, day | Naokijp | CC BY-SA 4.0 | [2021 Sagano Bamboo forest in Arashiyama, Kyoto, Japan.jpg](https://commons.wikimedia.org/wiki/File:2021_Sagano_Bamboo_forest_in_Arashiyama,_Kyoto,_Japan.jpg) |
| `china-bamboo-night.jpg` | Bamboo grove, night | Choi2451 | CC BY-SA 3.0 | [Taehwa River Bamboo Grove(Seepri), Ulsan.jpg](https://commons.wikimedia.org/wiki/File:Taehwa_River_Bamboo_Grove(Seepri),_Ulsan.jpg) |
| `china-birch-day.jpg` | Birch grove, day | Valery Kraynov | CC BY 3.0 | [Autumn Birch Forest (129068501).jpeg](https://commons.wikimedia.org/wiki/File:Autumn_Birch_Forest_(129068501).jpeg) |
| `china-birch-night.jpg` | Birch grove, sunset | R J Higginson | CC BY 3.0 | [New Forest sunset birch 02](https://commons.wikimedia.org/wiki/File:New_Forest_sunset_birch_02.jpg) |
| `kali-actiniaria.png` | Kali actiniaria | Kali | Kali's own wallpaper art | [kali.org](https://www.kali.org/docs/policy/) |
| `kali-aqua.jpg` | Kali aqua | Kali | Kali's own wallpaper art | [kali.org](https://www.kali.org/docs/policy/) |
| `kali-blur.png` | Kali blur | Kali | Kali's own wallpaper art | [kali.org](https://www.kali.org/docs/policy/) |
| `kali-cubes.jpg` | Kali cubes | Kali | Kali's own wallpaper art | [kali.org](https://www.kali.org/docs/policy/) |
| `kali-grid.png` | Kali grid | Kali | Kali's own wallpaper art | [kali.org](https://www.kali.org/docs/policy/) |
| `kali-laminaria.png` | Kali laminaria | Kali | Kali's own wallpaper art | [kali.org](https://www.kali.org/docs/policy/) |
| `kali-cubes2.jpg` | Kali cubes 2 | Kali | Kali's own wallpaper art | [kali-wallpapers](https://gitlab.com/kalilinux/packages/kali-wallpapers/-/blob/kali/master/2026/backgrounds/kali/kali-cubes2-16x9.jpg) |
| `kali-cubes-purple.jpg` | Kali cubes, purple | Kali | Kali's own wallpaper art | [kali-wallpapers](https://gitlab.com/kalilinux/packages/kali-wallpapers/-/blob/kali/master/2026/backgrounds/kali/kali-cubes-purple-16x9.jpg) |
| `kali-maze.jpg` | Kali maze | Kali | Kali's own wallpaper art | [kali-wallpapers](https://gitlab.com/kalilinux/packages/kali-wallpapers/-/blob/kali/master/2025/backgrounds/kali/kali-maze-16x9.jpg) |
| `kali-waves.jpg` | Kali waves | Kali | Kali's own wallpaper art | [kali-wallpapers](https://gitlab.com/kalilinux/packages/kali-wallpapers/-/blob/kali/master/2025/backgrounds/kali/kali-waves-16x9.png) |
| `kali-oleo.jpg` | Kali oleo | Kali | Kali's own wallpaper art | [kali-wallpapers](https://gitlab.com/kalilinux/packages/kali-wallpapers/-/blob/kali/master/2025/backgrounds/kali/kali-oleo-16x9.png) |
| `usa-pine-day.jpg` | Pine forest, day | Vyacheslav Argenberg | CC BY 4.0 | [Ergaki, Artists' Lake and pine forest, Sayan Mountains, Russ](https://commons.wikimedia.org/wiki/File:Ergaki,_Artists%27_Lake_and_pine_forest,_Sayan_Mountains,_Russia.jpg) |
| `usa-pine-night.jpg` | Pine forest, night | mypubliclands | Public domain | [-mypubliclandsroadtrip 2016- Search for Solitude, Pine Fores](https://commons.wikimedia.org/wiki/File:-mypubliclandsroadtrip_2016-_Search_for_Solitude,_Pine_Forest_Range_Wilderness_(29174235536).jpg) |
| `usa-redwood-day.jpg` | Redwood, day | National Park Service Digital Image Archives | Public domain | [Redwood National Park REDW9356.jpg](https://commons.wikimedia.org/wiki/File:Redwood_National_Park_REDW9356.jpg) |
| `usa-redwood-night.jpg` | Redwood, fog | Michael Schweppe | CC BY-SA 2.0 | [Redwood National Park, fog in the forest](https://commons.wikimedia.org/wiki/File:Redwood_National_Park,_fog_in_the_forest.jpg) |
| `usa-sequoia-day.jpg` | Sequoia, day | Dietmar Rabich | CC BY-SA 4.0 | [Yosemite National Park (California, USA), Mariposa Grove of ](https://commons.wikimedia.org/wiki/File:Yosemite_National_Park_(California,_USA),_Mariposa_Grove_of_Giant_Sequoias_--_2012_--_4595.jpg) |
| `usa-sequoia-night.jpg` | Sequoia, sunset | H Matthew Howarth | CC BY-SA 2.0 | [Beetle Rock Sunset, Sequoia National Park](https://commons.wikimedia.org/wiki/File:Beetle_Rock_Sunset,_Sequoia_National_Park.jpg) |
| `abstract-blobs-day.jpg` | Blobs, day | GNOME Project | CC BY-SA 3.0 | [gnome-backgrounds/blobs](https://gitlab.gnome.org/GNOME/gnome-backgrounds/-/blob/main/backgrounds/blobs) |
| `abstract-blobs-night.jpg` | Blobs, night | GNOME Project | CC BY-SA 3.0 | [gnome-backgrounds/blobs](https://gitlab.gnome.org/GNOME/gnome-backgrounds/-/blob/main/backgrounds/blobs) |
| `abstract-morphogenesis-day.jpg` | Morphogenesis, day | GNOME Project | CC BY-SA 3.0 | [gnome-backgrounds/morphogenesis](https://gitlab.gnome.org/GNOME/gnome-backgrounds/-/blob/main/backgrounds/morphogenesis) |
| `abstract-morphogenesis-night.jpg` | Morphogenesis, night | GNOME Project | CC BY-SA 3.0 | [gnome-backgrounds/morphogenesis](https://gitlab.gnome.org/GNOME/gnome-backgrounds/-/blob/main/backgrounds/morphogenesis) |
| `abstract-blendpills-day.jpg` | Blendpills, day | GNOME Project | CC BY-SA 3.0 | [gnome-backgrounds/blendpills](https://gitlab.gnome.org/GNOME/gnome-backgrounds/-/blob/main/backgrounds/blendpills) |
| `abstract-blendpills-night.jpg` | Blendpills, night | GNOME Project | CC BY-SA 3.0 | [gnome-backgrounds/blendpills](https://gitlab.gnome.org/GNOME/gnome-backgrounds/-/blob/main/backgrounds/blendpills) |
| `abstract-lcd-rainbow-day.jpg` | LCD rainbow, day | GNOME Project | CC BY-SA 3.0 | [gnome-backgrounds/lcd-rainbow](https://gitlab.gnome.org/GNOME/gnome-backgrounds/-/blob/main/backgrounds/lcd-rainbow) |
| `abstract-lcd-rainbow-night.jpg` | LCD rainbow, night | GNOME Project | CC BY-SA 3.0 | [gnome-backgrounds/lcd-rainbow](https://gitlab.gnome.org/GNOME/gnome-backgrounds/-/blob/main/backgrounds/lcd-rainbow) |

Floatblue is an unofficial personal project and is not affiliated with the
Fedora Project or Universal Blue.
