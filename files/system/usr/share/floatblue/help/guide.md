# Floatblue guide

Floatblue is an immutable Fedora GNOME desktop built with BlueBuild on Universal
Blue's Silverblue main. This guide is the offline copy: the same text is in the
control centre, under Offline guide, and on disk at
`/usr/share/floatblue/help/guide.md`.

## First login

Three things happen once per account so the look belongs to the user rather than
the read-only image:

- The Flat Remix themes are used in place, and the libadwaita sheet is linked into
  `~/.config/gtk-4.0` as `gtk.css` and `gtk-dark.css`.
- User Themes is pointed at the theme, and Dash to Dock, AppIndicator, Caffeine
  and Just Perfection are enabled.
- Flatpak apps get read-only access to the GTK config and theme directories.

The shell stylesheet loads at login. If the panel is not themed on the very
first boot, log out and back in once. Re-run the setup by hand with
`/usr/libexec/floatblue/theme-setup --force`.

The first login also opens **Floatblue Setup**. It is short, and it asks the
questions this guide would otherwise answer later: dark or light, which
palette, animations off on a slow machine, and which extensions to keep. It
also explains the two ideas behind an immutable desktop: the system is one image
that an update replaces, and apps come from Flatpak unless a Fedora package is
layered on top. Nothing it does needs a password.

One page lists the Flatpaks Floatblue ships (Bazaar, Refine, Extension Manager,
Flatseal, Warehouse, Mission Center) and their real state: installed, still
installing on this first login, or missing. If something is missing, one button
installs it and the progress bar shows the download; nothing is hidden behind a
spinner that never moves.

Open it again from the Control Centre (**Launch the tour again**) or with
`floatblue tour`. `floatblue-tour --reset` makes it appear at the next login too.

Every Floatblue app — Appearance, Control Centre, News, this tour, Calculator,
Clocks, Notes and Web apps — is translated into Portuguese (Brazil), Spanish,
Japanese, Russian and Ukrainian, and the app names in the grid follow too. `LANG=pt_BR.UTF-8 floatblue-calculator` tries one without logging out.

## Appearance

Floatblue Appearance (`floatblue-material`) is the GTK4 window for the look:

- Colour from the wallpaper, from a picked colour, or from a shipped palette.
- Light, dark or follow the system.
- Desktop layouts: GNOME, macOS, Windows or Android, which move the dock
  and the window buttons together.
- Top bar style.
- Night light and performance mode.
- A contrast check for the palette the wallpaper produced.

The window has a category sidebar (Colours, Wallpaper, Desktop, Layouts,
Tools), like the other Floatblue apps.

The same actions exist in the terminal:

- `floatblue theme color` lists the eight Flat Remix colours; `floatblue theme color teal`
  applies one.
- `floatblue theme mode light` switches Flat Remix's light and dark sheets.
- `floatblue theme shell Flat-Remix-Light` holds the panel on one Flat Remix
  sheet; `auto` sends it back to following the mode.
- `floatblue appearance layout macos` changes the desktop layout.
- `floatblue appearance mode light` switches the colour scheme.
- `floatblue performance on` disables animations on older hardware.

GNOME picks up GTK colours immediately; the shell needs the next login, because
GNOME Shell on Wayland cannot be restarted in place. Every command that changes
the shell says so afterwards, the appearance app shows the same sentence in a
banner with a Log out button, and `floatblue session status` answers whether
something is still waiting. The mark clears itself at your next login.

If secondary text is hard to read at low brightness, the colour may be too
close to the surfaces:

- Another Flat Remix colour, or `floatblue theme mode light`, usually separates them.
- `floatblue doctor` says whether the theme and its shell stylesheet are in place.

## Control Centre

Floatblue Control Centre is the ATT-style window for the system:

- Edition, kernel, architecture and the current deployment
  (`bootc status`, or `rpm-ostree status` on older systems).
- Check for updates, stage an update, restart, roll back.
- Firewall state, with a switch to enable firewalld.
- Flatpak updates and removal of unused runtimes.
- Autostart entries in `~/.config/autostart`.
- Per-user systemd services.
- **Welcome**: launch the tour again, check or set up Android apps, and open the
  release notes.
- The offline guide you are reading.

System actions ask for confirmation and then for your password through pkexec.
Nothing runs as root without that dialog.

## Login screen wallpaper

GDM reads its background from its own account and from the system database
`/etc/dconf/db/gdm`, and it cannot read your home directory. To use your
wallpaper there:

- `floatblue gdm apply` copies the picture into gdm's home, writes an override
  in `/etc/dconf/db/gdm.d/` and recompiles the database.
- `floatblue gdm status` shows what the login screen currently uses.
- `floatblue gdm reset` removes the copy and returns to the image default.

The Control Centre has the same actions under Login screen wallpaper. The image
ships a themed login screen with the Floatblue wallpaper, so it looks right even
if you never run the command. Applying your own picture needs your password
once, because GDM's files belong to another account.

## Applications

Everyday apps are simple GTK4 apps: Files, Ptyxis, Notes, Papers, Loupe,
Calculator, Clocks, Weather, Maps, Connections, Disks, Bazaar, Seahorse and
Simple Scan.

Notes, Calculator, Clocks and Web Apps are Floatblue's own:

- Notes is a text editor: it keeps Markdown files in `~/Documents/Floatblue
  Notes`, opens any text or source file with syntax highlighting, shows a live
  Markdown preview (F9), finds inside the file, and opens a terminal (Ctrl+`)
  in the file's folder. Autosave, rename and Save a copy are in the menu.
- Calculator has a keypad and a scientific strip, keeps history between
  sessions and converts units.
- Clocks has world clocks, a timer and a stopwatch.
- Web Apps turns a website into an app-grid entry; the launcher uses GNOME
  Web or Chromium app mode when one is installed, and a Firefox window
  otherwise.

Bazaar is the store: a libadwaita Flathub browser that replaces GNOME Software,
which is no longer installed.

Productivity and creative work: LibreOffice, Thunderbird, GIMP, Inkscape, OBS
Studio and Snapshot.

For an immutable system: Refine, Extension Manager, Flatseal, Warehouse,
Mission Center and Cockpit (https://localhost:9090).

## Gaming and retrogaming

Installed as native packages: Steam, GameMode, Gamescope, MangoHud with the
32-bit build, Vulkan tools, and Universal Blue's controller rules.

Installed as Flatpaks: Heroic, Lutris, Bottles, ProtonUp-Qt, GOverlay and
RetroArch.

Launch options worth knowing:

- `mangohud %command%` shows the FPS overlay.
- `gamescope -W 1920 -H 1080 -f -- %command%` scales and limits frames.
- `gamemoderun %command%` raises priority; Steam does this automatically.

RetroArch's Online Updater downloads emulator cores. Heroic handles Epic and
GOG, and ProtonUp-Qt installs Proton-GE.

`floatblue doctor` lists which of those tools and launchers are present.

## Android apps

Waydroid runs Android in a container. The parts that go wrong on an immutable
system — the binder device, the container service and firewalld — are handled by
one command:

- `floatblue waydroid status` reports container, binder, firewall and images.
- `floatblue waydroid setup` checks all three first, then configures them and
  downloads the Android images. It asks for your password once.
- `floatblue waydroid start` starts the session; `floatblue waydroid ui` opens it.

If Android has no network, firewalld was not running when the container
started: `sudo systemctl enable --now firewalld`, then `floatblue waydroid setup`.

## Older hardware

- zram gives compressed swap in RAM: half of memory, at most 4 GB, zstd.
- earlyoom kills the largest memory offender and is told never to prefer the
  shell, the session, PipeWire or systemd.
- Performance mode turns off GNOME and dock animations.

The power profile switch in quick settings comes from tuned-ppd, which
implements the power-profiles-daemon interface.

## Updates and rollback

Updates are a new image:

```
sudo bootc update
systemctl reboot
```

The previous deployment stays in the boot menu. Roll back from there, or:

```
sudo bootc rollback
systemctl reboot
```

After an update, `/usr/libexec/floatblue/theme-setup --force` rewrites the theme
names and the GTK4 links if the image changed them.

## Boxes, kits and Funtoo

Gentoo, Arch and Funtoo tooling live in containers, so the image stays
immutable. All of it shares your home directory:

```
floatblue box            what exists
floatblue box arch       pacman, paru and yay
floatblue box gentoo     emerge
floatblue box funtoo     emerge with Funtoo's ego and epro
floatblue box enter arch
```

`floatblue kits` lists the modules this image is built from, in build order, and
`floatblue kits <name>` prints the recipe behind one of them. That idea came from
Funtoo, which pinned its tree in separately versioned kits and replaced a pile
of eselect modules with a single `ego` command. Funtoo closed in 2025, so the
box is a Gentoo tree with that tooling kept working by `/usr/bin/ego`: `ego
sync`, `ego profile`, `ego query` and `ego doc`, with `epro` as the shortcut
for `ego profile`. `floatblue funtoo` tells the rest.

## Developer toolchains

Every desktop edition carries the toolchains, in the spirit of bluefin-dx and
aurora-dx: GCC, Clang, make, CMake, Meson and Ninja; Node.js with npm and pnpm;
.NET/C#; Python with pip and mypy; Go; Rust; the GTK4, libadwaita and
GtkSourceView headers; Android platform-tools; Godot and Blender. Podman and
distrobox are already there, so no Docker daemon is added. There is no separate
`dx` tag to switch to any more: the toolchain is part of the image.

```
yogurt dx
```

prints the version of each toolchain and says which ones this image has.
`dotnet workload install android` adds the MAUI/Android workloads; Android
Studio comes from the JetBrains Toolbox Flatpak.

## Security tools and the lab

Every desktop edition carries the whole native toolset: nmap, Wireshark,
Suricata, Impacket, Hydra, Hashcat, radare2, YARA, ClamAV, Lynis, OpenSCAP and
the rest, plus the lab layer (ettercap, medusa, sslscan, logwatch, psacct,
dcfldd, checksec, bpftrace and the report chain). The red, blue and purple team
tags are gone: the union ships in the image and `/etc/floatblue/lab` records it.

The tools Fedora does not package are reached through `yogurt lab`:
Metasploit, Caldera, Atomic Red Team, Sliver, BloodHound, Garak, Stratus Red
Team, Wazuh, Splunk, Elastic, TheHive, MISP, Zeek and Volatility.

```
yogurt lab list
yogurt lab run metasploit
yogurt lab shell
yogurt lab rules
```

The first run asks you to type `authorized`. **This is not a toy.** Use these
tools only on systems you own or have written permission to test. A scan of a
network you do not administer is not "just looking", and it may be illegal
where you are. The full notice is in `yogurt lab rules`.

The image also carries a corporate hardening baseline: an auditd rule set
(`/etc/audit/rules.d/60-floatblue.rules`), hardened sshd defaults, firewalld,
and the AD/FreeIPA identity packages. usbguard and fapolicyd are installed but
left off until an administrator decides a policy.

## Firewall and privacy

firewalld is enabled in the image. There is no telemetry, no crash uploader and
no account. Flatpak permissions are visible and editable in Flatseal.

## Troubleshooting

If the panel does not follow the colour, check that User Themes is enabled:

```
gnome-extensions list --enabled
gsettings get org.gnome.shell.extensions.user-theme name
```

If a GTK4 app looks like Adwaita, the links or the Flatpak grants are missing:

```
ls -l ~/.config/gtk-4.0
/usr/libexec/floatblue/theme-setup --force
```

If colours do not change, `floatblue doctor` checks the theme, its shell
stylesheet, the shell, the extensions and Android support, and says what is
missing.

Logs:

```
journalctl -b -p err
journalctl --user -u floatblue-theme-setup -b
```
