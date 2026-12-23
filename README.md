# Caffeinate Idle

Run `caffeinate` to keep a long build running while your screen turns off, or use `caffeinate -d` to keep the display on during a presentation. Both commands run silently. Press **Ctrl+C** to stop. No permanent changes to power settings.

**[Download the Debian package](https://github.com/Shreyas3108/caffeinate-gnome/releases/download/v0.2.3/caffeinate-idle_0.2.3_all.deb)** · [Release notes and checksums](https://github.com/Shreyas3108/caffeinate-gnome/releases/tag/v0.2.3) · [MIT license](LICENSE)

For Ubuntu and Debian desktops running GNOME. Tested on Ubuntu 26.04 with GNOME 50. The package is architecture-independent. Other desktop environments and headless sessions are outside its scope.

## Install

1. Download **caffeinate-idle_0.2.3_all.deb** using the link above.
2. Double-click the file in Downloads. In Ubuntu App Center, choose **Install** or **Update** and authenticate when prompted.
3. Open a terminal and run `caffeinate --version`. You should see `caffeinate-idle 0.2.3`.

If your desktop opens an archive viewer or has no graphical package installer, run these commands in the download folder instead.

```sh
sudo apt install ./caffeinate-idle_0.2.3_all.deb
caffeinate --version
```

APT installs the required system packages. Run the utility as your **regular desktop user**. Only package installation or removal needs administrator access.

To check the download first, save `SHA256SUMS` from the same release beside the package and run `sha256sum -c SHA256SUMS`. The checksum detects file corruption. It is not a digital signature.

## Choose what stays awake

| Goal | Command |
| --- | --- |
| Keep the computer awake and let the screen blank | `caffeinate` |
| Keep the display on | `caffeinate -d` |
| Keep both the computer and display awake | `caffeinate -di` |
| Prevent idle suspend for one hour | `caffeinate -t 3600` |
| Keep the display on for 15 minutes | `caffeinate -d -t 900` |
| Stay awake while a build runs | `caffeinate -- make test` |
| Stay awake until an existing process exits | `caffeinate -w 1234` |

Replace `1234` with the process ID. Use `--` before a command to separate its arguments from the utility's options. The utility returns the command's exit status. With a command, `-t` and `-w` are ignored. With both a timeout and a PID, the first event ends the hold.

**Screen locking:** Keeping the display awake can delay automatic locking. Lock the screen manually before stepping away.

## Command compatibility

Both `caffeinate` and `caffeinate-idle` work immediately after installation.
No alias, shell edits or restart are required. If a previous alias or a
personal script takes precedence, use `type -a caffeinate` to locate it.
You can always run `/usr/bin/caffeinate` directly.

If another package such as Ubuntu's `caffeine` provides `/usr/bin/caffeinate`,
the installer uses a [Debian diversion](https://www.debian.org/doc/debian-policy/ap-pkg-diversions.html)
to keep that command available as `/usr/bin/caffeinate.distrib`. Removing
Caffeinate Idle restores the distribution command if still installed.
This changes what existing scripts calling `caffeinate` run. Use the
distribution path for scripts that require its exact behavior.

## Options and limits

- `-i` prevents automatic suspend. This is the default when no other power option is selected.
- `-d` prevents display idleness. Combine it with `-i` to request both holds.
- `-s` uses systemd-logind to block sleep on AC power. This can also block manual suspend. Power status is checked every two seconds.
- `-u` requests a display wake through Mutter and holds the screen awake for five seconds by default. Use `-t` to set a duration. It does not unlock the session. Monitor wake support varies.
- `-m` cannot prevent disk sleep through GNOME. Used alone it returns an error. In a combination it warns and applies the other flags.
- `-w` requires Linux 5.3 or newer and a positive PID. `-t` takes a positive integer in seconds.
- `--help` lists the options. `--version` prints the installed version.

To see active holds, run `gnome-session-inhibit --list` or, for `-s`, `systemd-inhibit --list`. If the screen stays on unexpectedly, look for another application holding an idle inhibitor.

## Build and test

From a source checkout, install the build tools and build the package.

```sh
sudo apt install make dpkg-dev python3
make test
make deb
```

The tests use a simulated desktop and Python 3.9 or newer. The package appears under `build/`. For a live check in GNOME, run `caffeinate -di -t 30` after installation and inspect the holds in a second terminal. Both holds should disappear after 30 seconds.

## Remove

Run `sudo apt remove caffeinate-idle`. If you previously added the v0.2.1 Bash alias, remove that line from `~/.bashrc` and open a new terminal.

## License and attribution

Released under the [MIT license](LICENSE). Keep the copyright and license notice with copies or substantial portions of the software.

This independent implementation takes inspiration from the [caffeinate command on macOS](https://github.com/apple-oss-distributions/PowerManagement/blob/main/caffeinate/caffeinate.8). It is unaffiliated with Apple Inc. and the GNOME Foundation. GNOME is a trademark of the GNOME Foundation. macOS is a trademark of Apple Inc. Ubuntu is a trademark of Canonical Ltd. This project is not affiliated with Debian. Debian is a registered trademark owned by Software in the Public Interest, Inc.
