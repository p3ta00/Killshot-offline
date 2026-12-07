#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
[[ $(uname -m) == x86_64 ]] || { echo 'This bundle is for Linux amd64.' >&2; exit 1; }
[[ $(id -u) -eq 0 ]] || exec sudo bash "$0" "$@"
command -v python3.13 >/dev/null || { echo 'python3.13 is required by this bundle.' >&2; exit 1; }
command -v go >/dev/null || { echo 'Go is required (1.24+; your 1.26.8 is supported).' >&2; exit 1; }
printf '[1/5] Verifying the offline bundle...\n'
[[ -f "$ROOT/MANIFEST.sha256" ]] || { echo 'MANIFEST.sha256 is missing; re-extract the complete release archive.' >&2; exit 1; }
(cd "$ROOT" && sha256sum -c MANIFEST.sha256)
GO_VERSION="$(go env GOVERSION | sed 's/^go//')"
python3.13 - "$GO_VERSION" <<'PY'
import sys
parts = tuple(int(x) for x in sys.argv[1].split('.')[:2])
raise SystemExit(0 if parts >= (1, 24) else 'Go 1.24 or newer is required')
PY
[[ -x "$ROOT/bin/garble" ]] || { echo 'Bundled Garble binary is missing.' >&2; exit 1; }
[[ $(find "$ROOT/repo/tools" -type f 2>/dev/null | wc -l) -ge 26 ]] || { echo 'Bundled Windows tool catalog is incomplete.' >&2; exit 1; }
[[ -d "$ROOT/repo/vendor/golang.org/x/sys/windows" ]] || { echo 'Vendored Go dependency is missing.' >&2; exit 1; }
printf '[2/5] Installing bundled cross-compilers...\n'
# Do not feed bundled libc/GCC host-runtime snapshots to APT: Kali rolling may
# have an adjacent revision installed. Install only the cross-toolchain packages;
# their normal host runtime dependencies are already part of a working Kali.
mapfile -t TOOL_DEBS < <(find "$ROOT/debs" -maxdepth 1 -type f \( \
  -name 'binutils-mingw-w64-*.deb' -o \
  -name 'gcc-mingw-w64-*.deb' -o \
  -name 'mingw-w64-*.deb' -o \
  -name 'nasm_*.deb' \) -print | sort)
((${#TOOL_DEBS[@]})) || { echo 'Bundled MinGW/NASM packages missing.' >&2; exit 1; }
dpkg -i "${TOOL_DEBS[@]}"
printf '[3/5] Installing bundled Python and Go helpers...\n'
python3.13 -m pip install --no-index --find-links "$ROOT/wheels" --break-system-packages donut-shellcode
install -m 0755 "$ROOT/bin/garble" /usr/bin/garble
printf '[4/5] Installing Killshot and its bundled tools...\n'
rm -rf /opt/killshot
mkdir -p /opt/killshot
cp -a "$ROOT/repo"/. /opt/killshot/
cat >/usr/local/bin/killshot <<'EOF'
#!/usr/bin/env bash
exec /opt/killshot/killshot.sh "$@"
EOF
chmod 0755 /usr/local/bin/killshot /opt/killshot/killshot.sh
printf '[5/5] Verifying the installed toolkit...\n'
python3.13 -c 'import donut; print("[+] donut: ready")'
go version
/usr/bin/garble version
x86_64-w64-mingw32-gcc --version | sed -n '1p'
bash /opt/killshot/install.sh --check
printf '\nKillshot offline install complete. Run: killshot help\n'
