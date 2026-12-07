# Offline Killshot

A completely separate, self-contained offline distribution of Killshot for amd64 Kali.

This repository is not the online `p3ta00/killshot` project. It contains a frozen copy of Killshot, its Windows tool catalog, vendored Go dependency, Garble, the CPython 3.13 Donut wheel, and local MinGW/NASM packages.

## Prerequisites

- Kali Linux amd64
- Python 3.13
- Go 1.24 or newer
- root or sudo access

No internet connection is used during installation.

## Install

Transfer the complete folder, then run only the installer at this repository's root:

```bash
cd offline-killshot
sudo ./install.sh
```

Do not run `repo/install.sh`; that is the frozen online-project installer retained for Killshot's own status check.

The root installer verifies `MANIFEST.sha256` before installing, then validates every Killshot component.

## Installed locations

- Killshot: `/opt/killshot`
- Launcher: `/usr/local/bin/killshot`
- Garble: `/usr/bin/garble`

## Verify

```bash
bash /opt/killshot/install.sh --check
```

Expected final result:

```text
[+] All components present. Toolkit is ready for offline use.
```
