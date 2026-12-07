#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
[[ $(uname -m) == x86_64 ]] || { echo 'This bundle is for Linux amd64.' >&2; exit 1; }
[[ $(id -u) -eq 0 ]] || exec sudo bash "$0" "$@"
PYTHON="$(command -v python3.13 || command -v python3 || true)"
[[ -n "$PYTHON" ]] || { echo 'Python 3.13 or newer is required.' >&2; exit 1; }
"$PYTHON" - <<'PY'
import sys
assert sys.version_info >= (3, 13), 'Python 3.13 or newer is required'
PY
command -v go >/dev/null || { echo 'Go 1.24 or newer is required.' >&2; exit 1; }
"$PYTHON" - "$(go env GOVERSION | sed 's/^go//')" <<'PY'
import sys
v=tuple(int(x) for x in sys.argv[1].split('.')[:2])
assert v >= (1,24), 'Go 1.24 or newer is required'
PY
printf '[1/6] Verifying NXC offline bundle...\n'
[[ -f "$ROOT/MANIFEST.sha256" ]] || { echo 'MANIFEST.sha256 is missing.' >&2; exit 1; }
(cd "$ROOT" && sha256sum -c MANIFEST.sha256 >/dev/null)
[[ -f "$ROOT/repo/killshot_cli.py" && -f "$ROOT/repo/killshot_module_catalog.py" ]] || { echo 'NXC Killshot source is missing.' >&2; exit 1; }
[[ -d "$ROOT/repo/wiki" ]] || { echo 'Killshot Wiki is missing.' >&2; exit 1; }
[[ $(find "$ROOT/repo/tools" -type f 2>/dev/null | wc -l) -ge 26 ]] || { echo 'Tool catalog is incomplete.' >&2; exit 1; }
printf '[2/6] Installing bundled cross-compilers...\n'
mapfile -t TOOL_DEBS < <(find "$ROOT/debs" -maxdepth 1 -type f \( -name 'binutils-mingw-w64-*.deb' -o -name 'gcc-mingw-w64-*.deb' -o -name 'mingw-w64-*.deb' -o -name 'nasm_*.deb' \) -print | sort)
((${#TOOL_DEBS[@]})) || { echo 'Bundled MinGW/NASM packages missing.' >&2; exit 1; }
dpkg -i "${TOOL_DEBS[@]}"
printf '[3/6] Installing Python dependencies without network access...\n'
rm -rf /opt/killshot
mkdir -p /opt/killshot
cp -a "$ROOT/repo"/. /opt/killshot/
"$PYTHON" -m venv --system-site-packages /opt/killshot/.venv
/opt/killshot/.venv/bin/pip install --ignore-installed --no-index --find-links "$ROOT/wheels" --find-links "$ROOT/wheels-nxc" -r /opt/killshot/requirements-ops.txt donut-shellcode pytest
printf '[4/6] Installing local build helpers...\n'
install -m 0755 "$ROOT/bin/garble" /usr/bin/garble
cat >/usr/local/bin/killshot <<'EOF'
#!/usr/bin/env bash
export PATH="/opt/killshot/.venv/bin:$PATH"
exec /opt/killshot/killshot.sh "$@"
EOF
chmod 0755 /usr/local/bin/killshot /opt/killshot/killshot.sh
printf '[5/6] Verifying NXC CLI, modules, Wiki, and toolchain...\n'
command -v nxc >/dev/null || { echo 'NetExec (nxc) is required for live protocol operations.' >&2; exit 1; }
/usr/local/bin/killshot -M godpotato help | grep -F 'killshot <ssh|winrm|smb>' >/dev/null
/usr/local/bin/killshot -M help >/dev/null
test -f /opt/killshot/wiki/index.md
/opt/killshot/.venv/bin/python -c 'import textual, pexpect, cryptography, pypsrp, donut; print("[+] Python dependencies ready")'
/usr/bin/garble version | sed -n '1p'
x86_64-w64-mingw32-gcc --version | sed -n '1p'
printf '[6/6] Running safe automated tests...\n'
cd /opt/killshot
/opt/killshot/.venv/bin/python -m pytest -q --disable-warnings \
  tests/test_nxc_adapter.py \
  tests/test_nxc_compatibility.py \
  tests/test_nxc_validation.py \
  tests/test_module_specs.py \
  tests/test_catalog_help_wiki.py
printf '\nNXC Killshot offline install complete. Run: killshot -M help\n'
