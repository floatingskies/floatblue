# Floatblue

Four Fedora Atomic images built with [BlueBuild](https://blue-build.org): a
GNOME Workstation, a KDE Deckstation, Serverblue and HomeCore. The themes, apps
and services are already in place on first boot, and every update is an atomic
bootc switch.

## What it is

Fedora Atomic with its configuration baked in. Defaults live in `/etc`, themes
in `/usr/share`, no Fedora package is patched. The previous deployment stays in
the boot menu and `sudo bootc rollback` returns to it.

## Editions

One project, four images. All of them are signed by the same key and built by
the same workflows:

| Edition | Tag | Base | For |
| :--- | :--- | :--- | :--- |
| Workstation | `stable`, `latest`, `gts` | Silverblue main, GNOME | The desk or laptop someone works on |
| Deckstation | `deckstation` (draft) | Kinoite main, Plasma 6 | The same machine, with KDE instead of GNOME |
| Serverblue | `serverblue` | Fedora Atomic, no desktop | A company server: automation, containers, VMs |
| HomeCore | `homecore` | Fedora Atomic, no desktop | A home server: media, home automation, a share |

The server images have no installer ISO: install any Fedora Atomic or Universal
Blue image and switch the tag, or boot one of the Workstation ISOs and switch
afterwards.

## What it includes

- **Desktop**: GNOME with a dock, Flat Remix in eight accents (light and dark),
  the blue icon set, 54 wallpapers, Inter and JetBrains Mono, five one-command
  layouts, and a boot splash carrying the Floatblue mark.
- **Apps**: Firefox, Ptyxis, Files, LibreOffice, Thunderbird, VSCodium, GIMP,
  Inkscape, OBS Studio, Steam, Heroic, Lutris, RetroArch, plus Bazaar, Flatseal
  and Warehouse for software.
- **Security**: AIDE, auditd, rkhunter, Lynis, ClamAV, YARA, Suricata, OpenSCAP,
  nmap, Wireshark, firejail, and kernel hardening adapted from
  [secureblue](https://secureblue.dev): hardened sysctls, a blacklist of unused
  kernel modules, no core dumps, and MAC addresses hidden while scanning for
  Wi-Fi. A corporate layer adds an audit baseline, hardened SSH defaults and the
  AD/FreeIPA identity packages.
- **Tools**: `floatblue` for themes, wallpapers, layouts, updates and a system
  check; a GTK4 control centre, Appearance app and first-login tour.
- **Shell**: fish, Starship, eza, bat, ripgrep, fzf, zoxide, helix, btop.

The full command reference and the wallpaper credits are in
[docs.md](docs.md).

## Channels (Workstation)

| Channel | Base | Image |
| :--- | :--- | :--- |
| `gts` | Silverblue main, the `gts` tag | `ghcr.io/floatingskies/floatblue:gts` |
| `stable` | Silverblue main, Fedora 44 | `ghcr.io/floatingskies/floatblue:stable` |
| `latest` | Silverblue main, newest tag | `ghcr.io/floatingskies/floatblue:latest` |

All three carry the same desktop; they differ only in how fast the Fedora base
moves.

## One desktop, one toolset

The `red-team`, `blue-team`, `purple-team` and `dx` tags are retired. They split
one experience into seven permutations of the same image, and a machine had to
be reinstalled to gain a toolbox. Workstation and Deckstation now both ship the
whole set, and `/etc/floatblue/lab` records that the lab is present:

- **Attack**: ettercap, dsniff, medusa, sslscan, swaks, SNMP and LDAP tooling, crack
- **Defend**: logwatch, psacct, dcfldd, OpenSCAP helpers, YARA, and the pandas/
  Jinja/WeasyPrint report chain
- **Both at once**: checksec for binary mitigations and bpftrace for tracing a host
- **Build**: GCC, Clang/LLD/LLDB, CMake, Meson, Node/TypeScript, .NET, Python, Go,
  Rust, the GTK4 headers, Android tools, Godot and Blender

Serverblue keeps the security packages and the fleet tooling; HomeCore keeps the
hardening and the services it can actually run. The larger red and blue stacks --
Metasploit, Caldera, Sliver, BloodHound, Wazuh, TheHive, MISP, Volatility and the
rest -- are still reached through `yogurt lab`, which asks for authorisation
before it starts anything and keeps the tools in containers. **This is not a
toy:** use them only on systems you own or have written permission to test.

## Firefox

Every desktop edition ships Betterfox (pinned by commit) as a system-wide
defaults file, plus a `policies.json` under `/etc/firefox/policies`: telemetry,
studies, sponsored new-tab content and the AI sidebar are off, and the Amazon,
eBay and Perplexity search engines are removed. Nothing is locked — change a
preference in `about:config` and it stays changed.

## Deckstation (KDE, draft)

`floatblue:deckstation` is the same desktop image on Kinoite main: Plasma 6 with
the Flat Remix colour scheme, the aurorae window decorations, the look-and-feel
package and the Flat Remix icons, plus the GTK sheet so GTK apps match Plasma.
The terminal setup, codecs, fonts, developer tools, gaming stack, security
packages and the Floatblue splash are the same as Workstation. It is a draft:
the Plasma theme is the part most likely to need a fix, and there is no ISO yet.

## Server editions

`serverblue` and `homecore` have no desktop. Both boot into a working sshd,
podman and Cockpit on port 9090, and both ship `floatblue-server`, which does
the parts that survive rebases instead of layering packages:

```bash
floatblue-server status                  # image, services, containers, disk
floatblue-server setup podman            # rootless podman, docker-compatible
floatblue-server setup docker            # docker -> podman, DOCKER_HOST included
floatblue-server setup cockpit           # the browser console, enabled now
floatblue-server setup kvm               # Serverblue: libvirt and its group
floatblue-server setup samba             # HomeCore: /srv/floatblue as a share
floatblue-server setup backup            # a restic configuration to fill in
floatblue-server quadlet install jellyfin --user
floatblue-server ports open 8096/tcp
floatblue-server backup run
floatblue-server checkup                 # non-zero exit if something is wrong
```

Serverblue adds Ansible, OpenTofu, kubectl, `podman-docker`, docker-compose,
libvirt and the reverse-proxy packages. HomeCore adds Samba, avahi, restic and
the quadlet catalogue (Jellyfin, Home Assistant, Uptime Kuma, Vaultwarden) with
automatic container updates.

Fedora CoreOS ships no package manager, so BlueBuild cannot layer on it. HomeCore
keeps the CoreOS model instead — one purpose, services as container units,
automatic updates — on the Fedora Atomic base, and that is the difference the
tag is named for.

## Macintosh tags

The MacBook tags are now the Macintosh tags: `macintosh` (latest),
`stable-macintosh`, `gts-macintosh` on Workstation, and
`deckstation-macintosh` on KDE. They add the Broadcom Wi-Fi and FaceTime HD
drivers, and are `linux/amd64` only.

## Install

From any Fedora Atomic, bootc or Universal Blue system:

```bash
sudo bootc switch ghcr.io/floatingskies/floatblue:stable
systemctl reboot
```

Home is untouched. Verify a published image with:

```bash
cosign verify --key cosign.pub ghcr.io/floatingskies/floatblue:stable
```

## Where the code lives

The project is published by [Float Labs](https://github.com/float-labs-devel) as
separate repositories:

| Repository | What is in it |
| :--- | :--- |
| [floatblue](https://github.com/float-labs-devel/floatblue) | this repository: the recipes, modules, workflows, installer and the site |
| [floatblue-apps](https://github.com/float-labs-devel/floatblue-apps) | the nine GTK4 apps, their desktop entries and icons, the translation catalogues |
| [yogurt](https://github.com/float-labs-devel/yogurt) | the command line (it was the `floatblue` command; that name still works) |
| [floatblue-components](https://github.com/float-labs-devel/floatblue-components) | the desktop payload: GNOME defaults, helper scripts, wallpapers, boot and greeter files |

Until the image build pulls them as submodules, this repository carries a copy
of each under `files/`, so a build never depends on another repository being
reachable. Change the copy here when you change a component, and mirror it to
the component's repository.

## Build

```bash
bluebuild build recipes/floatblue-stable.yml
# or
./build-image.sh recipes/floatblue-stable.yml
```

## Credits

[Fedora](https://fedoraproject.org),
[Universal Blue](https://universal-blue.org), GNOME,
[BlueBuild](https://blue-build.org) and
[secureblue](https://secureblue.dev) for the hardening.
[Flat Remix](https://github.com/daniruiz/flat-remix-gtk) and
[Flat Remix for KDE](https://github.com/daniruiz/flat-remix-kde) by Daniel Ruiz
de Toledo (GPL-3.0; icons CC-BY-NC-SA), [Inter](https://rsms.me/inter/) by Rasmus
Andersson, [JetBrains Mono](https://www.jetbrains.com/lp/mono/) by JetBrains.
A personal project, not a distribution; not affiliated with Fedora or Universal
Blue.
