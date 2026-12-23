# caffeinate-gnome

Keep your GNOME display awake from the terminal. Run `caffeinate -d` or just
`caffeinate` and press **Ctrl+C** when you are done. You can also keep the
screen awake for one command, such as `caffeinate -d make test`.

## Install on Ubuntu or Debian with GNOME

Download the Debian package, then run these commands from its directory.

```sh
sudo apt install ./caffeinate-gnome_0.1.0_all.deb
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
To run directly without packaging, install gnome-session-bin and use
`./bin/caffeinate-gnome -d` from a GNOME terminal.

## Behavior

The program requests an idle inhibitor through gnome-session-inhibit.
This can postpone automatic screen locking. Lock the desktop manually when
leaving it unattended. Explicit suspend, lid events and other macOS flags
are outside its scope. Run `gnome-session-inhibit --list` to check active
inhibitors.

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
