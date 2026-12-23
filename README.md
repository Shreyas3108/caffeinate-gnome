# caffeinate-gnome

Keep the computer working while the screen turns off normally. Use `-d`
when you need the display to stay on. Press **Ctrl+C** to release the hold.

| Command | Effect |
| --- | --- |
| `caffeinate` or `caffeinate -i` | Prevent automatic suspend. Allow normal screen blanking and locking. |
| `caffeinate -d` | Keep the display awake. This may delay automatic locking. |
| `caffeinate -di` | Hold both the display and the system awake. |
| `caffeinate -t 3600` | Prevent automatic suspend for one hour. |
| `caffeinate -d -w 1234` | Hold the display until process 1234 exits. |
| `caffeinate -s` | Block system sleep on AC power, including some manual suspend requests. |
| `caffeinate -u` | Request display wake for five seconds, or use `-t` for a different duration. |
| `caffeinate -- make test` | Prevent suspend until the command exits and return its status. |

Options can be combined. With both a PID and a timeout the first event wins.
A command takes precedence over `-w` and `-t`. Arguments after the command
are passed through. See [Apple's manual](https://github.com/apple-oss-distributions/PowerManagement/blob/main/caffeinate/caffeinate.8)
for the original interface.

## Install on Ubuntu or Debian with GNOME

Download the Debian package, then run these commands from its directory.

```sh
sudo apt install ./caffeinate-gnome_0.2.0_all.deb
mkdir -p "$HOME/.local/bin"
ln -s /usr/bin/caffeinate-gnome "$HOME/.local/bin/caffeinate"
export PATH="$HOME/.local/bin:$PATH"
hash -r
```

The package installs `caffeinate-gnome`. The optional link gives you the shorter
command without changing Ubuntu's existing /usr/bin/caffeinate. If the link
already exists, inspect it before making changes. Keep ~/.local/bin first in
your PATH in new shells. For the alternate spelling, create a second link
named `caffiendate`.

## Build from source

Run `make test` for argument tests or `make deb` for tests and a package in
`build/`. Building requires make, dpkg-dev and standard Unix utilities.
The tests use Python 3.9+ and a mock desktop. To run from source use
`./bin/caffeinate-gnome -d` in GNOME with python3-gi, gnome-session-bin,
UPower and systemd-logind installed. PID tracking requires Linux 5.3+.

## Linux behavior

GNOME session inhibitors are released on exit. Use
`gnome-session-inhibit --list` to inspect them. Lock manually when away.
The `-s` option uses logind and checks UPower every two seconds. Inspect
it with `systemd-inhibit --list`. The `-u` option uses Mutter display power
management and a temporary idle inhibitor. It does not unlock the session
or generate input. Waking a powered-down monitor depends on hardware support.

GNOME has no equivalent disk-sleep inhibitor. The macOS `-m` flag alone
reports an error. In combinations such as `-dimsu` it warns and applies
the remaining flags. No disk settings are changed.

## Uninstall

Remove only the links that point to this package, then uninstall it.

```sh
for name in caffeinate caffiendate; do
    link="$HOME/.local/bin/$name"
    if [ "$(readlink "$link")" = /usr/bin/caffeinate-gnome ]; then rm "$link"; fi
done
sudo apt remove caffeinate-gnome
hash -r
```

Released under the MIT license.
