# Screen Lock Button

A tiny web page with one button: press it, and an Ubuntu computer on your
home network goes back to its lock screen. Built so a parent can bookmark
the page on their phone and tap it instead of nagging a kid to get off the
computer when screen time is up.

No accounts, no app install on the phone — just a page served from the
Ubuntu machine itself over your home WiFi.

## How it works

A small Flask server runs on the Ubuntu computer as a background service.
It serves one page with a "LOCK NOW" button. Pressing it sends a request to
the server, which runs `loginctl lock-sessions` — the standard systemd
command for locking the active desktop session(s). No other command is
ever run, and no input from the page reaches the command, so there's no
injection surface.

By design, this only *locks* the screen — it can't unlock it, so there's no
real harm if a kid finds the URL and taps it themselves.

## Requirements

- Ubuntu with GNOME (the default desktop) — tested against `loginctl
  lock-sessions`, which GNOME's session manager honors out of the box
- Python 3 and `systemd` (both present on any standard Ubuntu desktop
  install)
- The computer and your phone on the same home network

## Install

Run these on the Ubuntu computer itself (open a terminal, or SSH in).

Grab the latest `.deb` from the
[Releases page](https://github.com/rreinhardt9/screen-lock-button/releases)
and install it:

```bash
curl -LO https://github.com/rreinhardt9/screen-lock-button/releases/latest/download/screen-lock-button.deb
sudo apt install ./screen-lock-button.deb
```

That's it — `apt` installs the app to `/opt/screen-lock-button`, pulls in
`python3-flask` as a dependency, and enables + starts the systemd service
automatically. The package is built straight from this repo but isn't
signed, since it's meant to be downloaded directly over HTTPS from a release
you trust rather than added as an ongoing `apt` source.

Check it's running:

```bash
sudo systemctl status screen-lock-button
```

### Updating

Same command as install — the `releases/latest/download/screen-lock-button.deb`
link always points at the newest release, so re-running it fetches whatever's
current:

```bash
curl -LO https://github.com/rreinhardt9/screen-lock-button/releases/latest/download/screen-lock-button.deb
sudo apt install ./screen-lock-button.deb
```

`apt` treats this as an upgrade in place (same package name, newer version),
and the package's postinst hook automatically restarts the service, so there's
no separate restart step.

### Find the computer's address

You need an address your phone can reach. Either works:

- **mDNS hostname** (usually simplest — Ubuntu desktop ships `avahi-daemon`
  already running): find the machine's hostname with `hostname`, then from
  your phone browse to `http://<hostname>.local:5000`.
- **LAN IP**: run `hostname -I` on the computer to get its current IP, then
  browse to `http://<ip>:5000`. This can change if your router reassigns
  IPs — set a DHCP reservation for this machine in your router's settings
  if you want it to stay put.

### Firewall

If `ufw` is enabled, allow the port on your LAN:

```bash
sudo ufw allow 5000/tcp
```

## Usage

1. On your phone, open `http://<hostname-or-ip>:5000` in the browser.
2. Tap **LOCK NOW**. The Ubuntu computer immediately drops to the lock
   screen (which the kids don't have the password for).
3. Use your phone browser's "Add to Home Screen" option — the page has an
   app icon and manifest, so it installs like a real app and opens full
   screen with no browser chrome.

## Optional: make the URL easier to find

The default `.local` hostname and port work fine, but a couple of small
tweaks make first-time setup (or re-adding the home screen icon on a new
phone) less fiddly:

- **Set a memorable hostname** so the address is predictable instead of
  whatever the installer picked:

  ```bash
  sudo hostnamectl set-hostname familypc
  ```

  The address becomes `http://familypc.local:5000`.

- **Generate a QR code for your own URL** once you've picked a hostname, so
  whoever's setting this up on a phone can scan it instead of typing
  anything:

  ```bash
  sudo apt install qrencode
  qrencode -o lock-button-qr.png "http://familypc.local:5000"
  ```

  AirDrop/text the resulting PNG to the phone, scan it, then use "Add to
  Home Screen" as above. There's no one-size-fits-all QR code to ship in
  this repo since the URL depends on the hostname you chose.

- **Drop the port number** by moving the service from `:5000` to port 80,
  so the URL is just `http://familypc.local`. Only do this if nothing else
  on the machine uses port 80 — check first with
  `sudo ss -tlnp | grep :80` (no output means it's free). This isn't done
  by default since it's a plain family desktop assumption that may not
  hold for everyone.

## Troubleshooting

- **Button does nothing / "Could not reach the computer"**: confirm the
  service is running (`sudo systemctl status screen-lock-button`) and that
  your phone is on the same WiFi network (not a guest network isolated
  from the main LAN).
- **"Failed: ..." message after tapping**: check the service logs —
  `sudo journalctl -u screen-lock-button -n 50`.
- **Screen doesn't actually lock**: confirm you're running GNOME
  (`echo $XDG_CURRENT_DESKTOP`) and that locking works manually via
  `loginctl lock-sessions` run as root from a terminal.

## Uninstall

```bash
sudo apt remove screen-lock-button
```

## Releasing a new version

The `.deb` is built in CI, not locally. Pushing a version tag triggers
`.github/workflows/release.yml`, which installs `fpm` on the runner, builds
the package, and attaches it to a new GitHub Release:

```bash
git tag v1.0.1
git push origin v1.0.1
```

(You can also trigger it manually from the Actions tab via
`workflow_dispatch` if you don't want to push a tag.)

If you want to build the `.deb` locally instead — e.g. to test a change
before tagging — install [fpm](https://fpm.readthedocs.io)
(`brew install fpm` / `gem install fpm`) and run
`./packaging/build-deb.sh 1.0.0`, which produces
`dist/screen-lock-button_1.0.0_all.deb`.
