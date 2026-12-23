#!/bin/sh
set -eu
tmp=$(mktemp -d)
trap 'rm -f "$tmp/gnome-session-inhibit"; rmdir "$tmp"' EXIT
cat > "$tmp/gnome-session-inhibit" <<'STUB'
#!/bin/sh
printf '%s\n' "$@"
STUB
chmod +x "$tmp/gnome-session-inhibit"
export PATH="$tmp:$PATH"
cli=./bin/caffeinate-gnome
base='--app-id=caffeinate-gnome
--reason=Keep display awake
--inhibit=idle'
check() {
    expected=$1
    shift
    actual=$("$cli" "$@" 2>/dev/null)
    [ "$actual" = "$expected" ] || { echo "Unexpected arguments: $actual"; exit 1; }
}
check "$base
--inhibit-only"
check "$base
--inhibit-only" -d
check "$base
--
printf
%s
two words" -d -- printf '%s' 'two words'
check "$base
--
sleep
10" sleep 10
if "$cli" -x 2>/dev/null; then exit 1; else [ "$?" = 2 ]; fi
"$cli" --help | grep -q Usage
echo 'All command tests passed.'
