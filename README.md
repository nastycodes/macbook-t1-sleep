# Sleep for the 2017 13-inch MacBook Pro on Debian

Lets the MacBookPro14,2 (13-inch, 2017, with Touch Bar) sleep and wake up again on Debian 13 (trixie) and systems based on it. A small Debian package, nothing to compile. It does nothing on any other model.

**Early days.** Tested on one Mac with [Wild OS](https://github.com/wildorigins/wildos) 0.1 Beta 2 and Linux 7.3.8, not on plain Debian.

## What went wrong, and what this does

| Without it | With it |
|---|---|
| After waking, the Apple SSD (`106b:2003`) stops answering and programs freeze one after the other | A udev rule sets `d3cold_allowed` to 0 for the SSD, so it doesn't lose all power |
| The Wi-Fi chip (BCM43602, brcmfmac) can stop answering after sleep and then refuse the next one | A systemd sleep hook unloads its driver before sleep and loads it again after |
| The kernel picks deep sleep, which hung | The same udev rule picks light sleep (s2idle). Deep sleep with the SSD setting has not been tried |
| The T1 chip (Touch Bar, light sensor, camera) counts as a keyboard and may wake the Mac. It most likely did so once, after 6 minutes | The sleep hook takes that permission away before each sleep |

Light sleep costs battery: roughly 3 to 4 % per hour, from a single sleep of 53 minutes on a worn battery (82 % of its original capacity). That is about a quarter to a third of a charge overnight. Shut down or plug in for longer breaks.

Only sleep started through systemd (menu, lid, `systemctl suspend`) runs the Wi-Fi and T1 parts. Writing to `/sys/power/state` directly does not.

## Installing

```sh
sudo apt install build-essential debhelper
dpkg-buildpackage -us -uc -b
sudo apt install ../macbook-t1-sleep_0.1.1_all.deb
```

Then restart. Before the first sleep, check that this prints `0` and `[s2idle] deep`:

```sh
cat /sys/class/nvme/nvme0/device/d3cold_allowed /sys/power/mem_sleep
```

To remove it: `sudo apt purge macbook-t1-sleep`, then restart.

## Tests on a MacBookPro14,2 (25 Dec 2026)

| Test | Result |
|---|---|
| The same settings by script: five sleeps of 40 seconds in a row; SSD, Wi-Fi and Touch Bar there each time | passed |
| The package, after a restart: `systemctl suspend`, woken by a key | passed |
| The package: lid closed and opened | passed |
| Version 0.1.1: 53 minutes on battery; the T1 didn't wake it, SSD and Wi-Fi there afterwards | passed |
| Sleeping for several hours | not tested yet |

The Touch Bar was running with [macbook-t1-touchbar](https://github.com/nastycodes/macbook-t1-touchbar).

## Licence

GPL-3 or later, see `LICENSES`. Written with the help of Claude Code. Not connected with Apple.
