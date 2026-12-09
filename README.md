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

```bash
# 1. Get the code
sudo git clone https://github.com/rreinhardt9/screen-lock-button.git /opt/screen-lock-button
cd /opt/screen-lock-button

# 2. Set up a virtual environment and install dependencies
sudo python3 -m venv venv
sudo ./venv/bin/pip install -r requirements.txt

# 3. Install and start the systemd service
sudo cp screen-lock-button.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now screen-lock-button
```

Check it's running:

```bash
sudo systemctl status screen-lock-button
```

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
sudo systemctl disable --now screen-lock-button
sudo rm /etc/systemd/system/screen-lock-button.service
sudo systemctl daemon-reload
sudo rm -rf /opt/screen-lock-button
```
