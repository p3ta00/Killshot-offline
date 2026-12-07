# Killshot Offline

A completely separate offline distribution of Killshot for **amd64 Kali**.

This repository does not modify or replace the online [p3ta00/killshot](https://github.com/p3ta00/killshot) project. The complete offline package is distributed as a release archive because GitHub push protection correctly blocks some embedded credential-pattern test strings inside third-party enumeration binaries such as winPEAS.

## Requirements

- Kali Linux amd64
- Python 3.13
- Go 1.24 or newer
- Root or sudo access

## Download

Download `killshot-offline-amd64.tar.gz` from this repository's latest release. Do not use GitHub's automatic **Source code** ZIP or tarball; those are only repository metadata.

## Install without internet

Transfer the one release archive to Kali, then run:

```bash
tar -xzf killshot-offline-amd64.tar.gz
cd killshot-offline-amd64
sudo ./install.sh
```

Use only the `install.sh` at the front of the extracted folder. Do not run `repo/install.sh`.

The installer verifies every bundled file against its internal `MANIFEST.sha256` before installation. It then installs only local packages and performs Killshot's full component check.

Expected final result:

```text
[+] All components present. Toolkit is ready for offline use.
Killshot offline install complete. Run: killshot help
```

## Verified bundle

- SHA-256: `42c0927df2338f55a8f47efb20fe937f568ec6e64b8903c5da89a191e08212e0`
- Tested on a Kali VMware guest with new outbound network connections blocked
- Contains the complete 26-file tool catalog, including Windows enumeration tools, Ligolo agent, Chisel, Potato binaries, Garble, Donut for CPython 3.13, vendored Go dependencies, MinGW-w64, and NASM
