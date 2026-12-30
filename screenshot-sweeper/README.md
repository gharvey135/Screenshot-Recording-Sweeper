# Screenshot sweeper

A small macOS background job that keeps your Desktop tidy. Screenshots and screen recordings older than an hour are moved into a folder organized by month.

```
Desktop/
  Screenshots | Recordings/
    December 2026/
    January 2027/
```

The month comes from each file's own date, so a screenshot taken late on December 31 stays in December even if it is moved on January 1.

## Install

```bash
./install.sh
```

Options:

| Option | Default | Meaning |
| --- | --- | --- |
| `--interval SECONDS` | `1800` | How often the job checks the Desktop |
| `--delay MINUTES` | `60` | Minimum file age before it is moved |
| `--month-format FORMAT` | `%B %Y` | Month folder name (`%B` for just `December`, `%Y-%m %B` for `2026-12 December`) |

Example: check every 10 minutes, move files after 30 minutes.

```bash
./install.sh --interval 600 --delay 30
```

Run `./install.sh` again with new options to change settings.

## How it works

1. `install.sh` copies `sweep-screenshots.sh` to `~/bin` and registers a launch agent.
2. macOS runs the script at login and then every interval, even with Terminal closed.
3. The script finds files on the Desktop starting with `Screenshot` or `Screen Recording` that are older than the delay, creates the month folder if needed, and moves them. Existing files are never overwritten.

The job only runs while the Mac is awake. After sleep, it catches up on the next check.

## Permissions

The first run may trigger a macOS prompt to let bash access your Desktop. Click Allow. If files are not moving, add `/bin/bash` under System Settings > Privacy & Security > Full Disk Access.

## Test it

Create fake files older than an hour and run the script by hand:

```bash
touch -t 202612290800 "$HOME/Desktop/Screenshot test.png"
bash ~/bin/sweep-screenshots.sh
ls -R "$HOME/Desktop/Screenshots | Recordings"
```

To check that the job is loaded:

```bash
launchctl list | grep sweep-screenshots
```

## Uninstall

```bash
./uninstall.sh
```

This stops the job and removes the script and launch agent. Your organized folders stay where they are.
