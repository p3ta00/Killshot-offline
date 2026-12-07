# Killshot Offline — NXC version

This repository is the standalone, disconnected distribution of the **NXC-compatible Killshot**. It is separate from the online generator-only [`p3ta00/killshot`](https://github.com/p3ta00/killshot) repository.

## What is in this Git repository

- `nxc-src/` — browsable NXC-compatible Killshot source, modules, tests, and Wiki
- `offline-install.sh` — the installer embedded as `install.sh` in the release archive
- Git history dedicated only to the offline NXC distribution

Large binary tools, Python wheels, Debian packages, `runner.exe`, Garble, and vendored Go modules are supplied in the release archive so one transfer is sufficient and GitHub source archives are not mistaken for the complete package.

## Download the complete offline package

Use the asset named:

```text
killshot-nxc-offline-amd64.tar.gz
```

Do **not** use GitHub's automatically generated “Source code” archives for an offline installation.

## Verify

```bash
sha256sum -c killshot-nxc-offline-amd64.tar.gz.sha256
```

## Install without network access

```bash
tar -xzf killshot-nxc-offline-amd64.tar.gz
cd killshot-offline-amd64
sudo ./install.sh
```

The root installer verifies the internal manifest, installs only local dependencies, installs the NXC source under `/opt/killshot`, creates `/usr/local/bin/killshot`, checks the NXC module interface, and runs focused automated tests.

## Expected NXC interface

```bash
killshot -M godpotato help
```

The help includes:

```text
killshot <ssh|winrm|smb> <target> -u USER -p PASS -M godpotato ...
```

## Validation

The exact release archive was installed in the VMware Kali VM while outbound traffic was blocked with nftables. Validation confirmed:

- outbound HTTP failed during installation;
- the internal SHA-256 manifest passed;
- all Python dependencies installed from bundled wheels;
- the current Go vendor tree and Windows runner were present;
- NXC CLI/module/Wiki tests passed;
- GodPotato exposed the NXC-compatible syntax.

The online Killshot repository does not contain this NXC offline distribution.