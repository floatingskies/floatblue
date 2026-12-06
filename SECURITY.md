# Security policy

## Reporting a vulnerability

Report privately, through GitHub:
**[Report a vulnerability](https://github.com/float-labs-devel/floatblue/security/advisories/new)**
(the *Security* tab → *Advisories* → *Report a vulnerability*). Private
reporting is enabled on this repository, so the report, the discussion and the
fix stay invisible until an advisory is published.

Please do not open a public issue for a vulnerability, and do not paste an
exploit into a pull request.

What helps: the image tag or ISO you used (`stable`, `latest`, `gts`, `deckstation`,
`serverblue`, `homecore`, or a Macintosh tag), the package and version the problem is in, and the shortest reproduction
you have. A crash in one of the Floatblue scripts can usually be reproduced
with `yogurt` and the script named in the traceback.

## What this project can fix

Floatblue is a layer on top of Universal Blue's `silverblue-main`, which is a
layer on Fedora. In scope here:

- the recipes in `recipes/` and the modules they pull in,
- the payload in `files/` (the apps, `yogurt`, the helper scripts, the dconf
  defaults, the systemd units, the `/etc` drop-ins),
- the workflows, the installer under `installer/` and the release artifacts,
- anything the image ships that lets a local user become root, or that starts a
  network service nobody asked for.

Usually out of scope, and better reported upstream: GNOME and its extensions,
the Fedora packages themselves, Flatpaks, and the Universal Blue base. I will
still help you work out where a problem belongs if you are unsure.

## Supported versions

Only the newest build of each channel gets fixes:

| Channel | Fedora base | Supported |
| :--- | :--- | :--- |
| `latest` | newest | yes |
| `stable` | 44 | yes |
| `gts` | 44, Universal Blue's slowest tag | yes |
| `deckstation` | newest Kinoite | yes |
| `serverblue`, `homecore` | newest Fedora Atomic | yes |
| `*-macintosh` | the edition they are built from | yes |

An image older than the last successful daily build is not supported; rebase or
reinstall with `rpm-ostree rebase` (see the README).

## Verifying what you run

Images are signed with cosign. The public key is `cosign.pub` in this
repository, and the private key exists only as a repository secret:

```bash
cosign verify --key https://raw.githubusercontent.com/float-labs-devel/floatblue/main/cosign.pub \
  ghcr.io/floatingskies/floatblue:stable
```

Release ISOs ship with a `-CHECKSUM` file; check it after reassembling the
parts (`cat *.part-* > image.iso && sha256sum -c image.iso-CHECKSUM`).
