# Battery Monitor Daemon

A laptop battery monitor for X11 (dwm) on Linux, written in C with GTK 3: it watches the battery through sysfs and pops up a dialog when the charge gets low or critical.

[![CI](https://github.com/kleinpanic/bat0daemon/actions/workflows/ci.yml/badge.svg)](https://github.com/kleinpanic/bat0daemon/actions/workflows/ci.yml)

---

## Table of Contents

- [Features](#features)
- [Installation](#installation)
  - [Dependencies](#dependencies)
  - [Building and Installing the Application](#building-and-installing-the-application)
- [Configuration](#configuration)
  - [Adjusting Battery Thresholds](#adjusting-battery-thresholds)
  - [Configuring Process Management](#configuring-process-management)
- [Logging](#logging)
- [Known Limitations](#known-limitations)
- [Uninstallation](#uninstallation)
- [Contributing](#contributing)
- [License](#license)

## Features

- **Battery readings from sysfs**: reads `capacity` and `status` from the first `/sys/class/power_supply/BAT*` device.

- **Configurable thresholds**: shows a GTK dialog once when the level drops to `threshold_low` and again at `threshold_critical`. The flags reset when the level climbs back above a threshold or the battery starts charging, and an open dialog closes itself as soon as charging starts.

- **Dialog actions**:
  - **OK** dismisses the dialog.
  - **Battery Saving Mode** sets the screen backlight (`/sys/class/backlight/*`) to 50% and runs the process-suspension step (see [Configuring Process Management](#configuring-process-management)).
  - **Sleep** (critical dialog only) suspends the machine with `systemctl suspend`, `pm-suspend` or `loginctl suspend`, depending on the detected init system.

- **Dynamic check interval**: every 5 minutes while charging or above `threshold_high`, every 30 seconds at or below `threshold_critical`, and every minute otherwise.

- **Systemd user service**: `battery_monitor.service` runs `battery_daemon.sh`, which waits for the X server and for `dwm` to be running, then starts `battery_monitor`.

- **Version flags**: `battery_monitor --version` and `battery_daemon.sh --version` (both 1.0.1). `install.sh` only replaces an installed copy when the new version is higher.

---

## Installation

### Dependencies

- **gcc**, **make**, **pkg-config**
- **GTK 3 development libraries**
- At runtime: an X11 session running **dwm**, plus `xset` and `pgrep` (used by `battery_daemon.sh`)

**On Debian/Ubuntu:**

```bash
sudo apt-get update
sudo apt-get install build-essential pkg-config libgtk-3-dev x11-xserver-utils procps
```

**On Fedora:**

```bash
sudo dnf install gcc make pkgconf-pkg-config gtk3-devel
```

**On Arch Linux:**

```bash
sudo pacman -S base-devel pkgconf gtk3
```

### Building and Installing the Application

1. **Clone the Repository**

   ```bash
   git clone https://github.com/kleinpanic/bat0daemon.git
   cd bat0daemon
   ```

2. **Run the Installation Script** (Debian/Ubuntu; it uses `apt-get` and `dpkg`)

   ```bash
   ./install.sh
   ```

   The `install.sh` script will:

   - Install `gcc`, `make`, `pkg-config` and `libgtk-3-dev` with `apt-get` if they are missing.
   - Build the application with `make`.
   - Install `battery_monitor` and `battery_daemon.sh` to `/usr/local/bin` (with `sudo`) if they are newer than what is installed.
   - Create `~/.config/battery_monitor/config.conf` from the repo's `config.conf` if it does not exist.
   - Copy `battery_monitor.service` to `~/.config/systemd/user/`, then enable and restart it.

To build without installing:

```bash
make            # produces ./battery_monitor
make clean
```

`sudo make install` copies only the binary to `/usr/local/bin`.

---

## Configuration

The application reads `~/.config/battery_monitor/config.conf` when it starts. Restart the service after editing it:

```bash
systemctl --user restart battery_monitor.service
```

### Adjusting Battery Thresholds

```ini
# ~/.config/battery_monitor/config.conf

threshold_low=25
threshold_critical=5
threshold_high=80
```

- **threshold_low**: percentage at or below which the low-battery dialog appears.
- **threshold_critical**: percentage at or below which the critical dialog (with **Sleep**) appears.
- **threshold_high**: percentage above which the battery is checked only every 5 minutes.

Values must be whole numbers from 0 to 100; anything else is ignored. Without a config file the built-in defaults are `15`, `5` and `70`.

### Configuring Process Management

Battery Saving Mode looks for processes to pause with `SIGSTOP` (and resumes them with `SIGCONT` once the battery is charging or back above `threshold_low`):

- non-root processes using at least 1% CPU, and
- your own processes with no controlling terminal (user daemons).

A built-in list of desktop essentials (`systemd`, `Xorg`, `dwm`, `pipewire`, `bash`, `st`, and others in `src/process_monitor.c`) is always skipped. Add more names per step:

```ini
ignore_processes_for_kill=firefox, code
ignore_processes_for_sleep=dropbox, slack
```

- **ignore_processes_for_kill**: skipped when pausing high-CPU processes.
- **ignore_processes_for_sleep**: skipped when pausing user daemons.

> **Note:** `dry_run` is set to `true` in `src/process_monitor.c`, so as shipped this step only prints which processes it *would* pause. Set it to `false` and rebuild to actually pause them.

---

## Logging

`battery_monitor` and `battery_daemon.sh` write to `/tmp/battery_monitor.log`. The wrapper's own startup messages also go to the journal:

```bash
journalctl --user -u battery_monitor.service
```

## Known Limitations

- While a dialog is open the monitor loop waits for it to be closed (or for charging to start).
- Writing the backlight needs write access to `/sys/class/backlight/*/brightness`; without it Battery Saving Mode logs an error.
- `battery_daemon.sh` waits for `dwm` specifically; on another window manager it will wait forever.

---

## Uninstallation

1. **Stop and Disable the Systemd Service**

   ```bash
   systemctl --user stop battery_monitor.service
   systemctl --user disable battery_monitor.service
   ```

2. **Remove Installed Files**

   ```bash
   sudo rm /usr/local/bin/battery_monitor
   sudo rm /usr/local/bin/battery_daemon.sh
   ```

3. **Remove the Systemd Service File**

   ```bash
   rm ~/.config/systemd/user/battery_monitor.service
   ```

4. **Reload the Systemd Daemon**

   ```bash
   systemctl --user daemon-reload
   ```

5. **Remove Configuration and Log Files (Optional)**

   ```bash
   rm -rf ~/.config/battery_monitor
   rm /tmp/battery_monitor.log
   ```

6. **Clean Up Build Files**

   ```bash
   make clean
   ```

---

## Contributing

Ideas, improvements and bug fixes are welcome: fork the repository and open a pull request.

## License

MIT. See [LICENSE](LICENSE).
