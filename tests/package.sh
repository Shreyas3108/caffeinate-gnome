#!/bin/sh
# Run as an ordinary user in a temporary dpkg root, without changing the host.
set -eu
test "$(id -u)" -ne 0
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
root="$tmp/root"
mkdir -p "$root/var/lib/dpkg" "$root/usr/bin" "$tmp/fixture/usr/bin" "$tmp/fixture/DEBIAN"
touch "$root/var/lib/dpkg/status"
pkg() {
    fakeroot dpkg --log="$tmp/dpkg.log" --root="$root" --force-not-root,script-chrootless,depends "$@"
}
cat > "$tmp/fixture/DEBIAN/control" <<'CONTROL'
Package: caffeine
Version: 1
Architecture: all
Maintainer: Test <test@example.org>
Description: Test fixture
CONTROL
echo original > "$tmp/fixture/usr/bin/caffeinate"
dpkg-deb --root-owner-group --build "$tmp/fixture" "$tmp/fixture.deb"
deb=$1
size=$(dpkg-deb -f "$deb" Installed-Size)
test "$size" -gt 0
dpkg-deb -x "$deb" "$tmp/extracted"
expected=$(python3 - "$tmp/extracted" <<'PYTHON'
import pathlib, sys
print(sum((p.lstat().st_size + 1023) // 1024 if p.is_symlink() or p.is_file() else 1
          for p in pathlib.Path(sys.argv[1]).rglob('*')))
PYTHON
)
test "$size" = "$expected"
bin="$root/usr/bin"
verify() {
    test "$(readlink "$bin/caffeinate")" = caffeinate-idle
    test "$("$bin/caffeinate" --version)" = "$("$bin/caffeinate-idle" --version)"
}
pkg -i "$deb"
verify
pkg -i "$tmp/fixture.deb"
verify
test "$(cat "$bin/caffeinate.distrib")" = original
pkg -r caffeinate-idle
test "$(cat "$bin/caffeinate")" = original
if [ -n "${2:-}" ]; then pkg -i "$2"; fi
pkg -i "$deb"
pkg -i "$deb"
verify
test "$(cat "$bin/caffeinate.distrib")" = original
pkg -P caffeinate-idle
test "$(cat "$bin/caffeinate")" = original
test ! -e "$bin/caffeinate.distrib"
echo 'Installation, coexistence, reinstall and removal passed.'
