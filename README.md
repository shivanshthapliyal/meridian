# Meridian

A lightweight, beautiful world clock for your macOS menu bar — built with SwiftUI and Liquid Glass.

~600 KB, zero dependencies, pure Apple frameworks.

<p align="left">
  <img src="assets/demo.gif" alt="Meridian — macOS menu bar world clock demo" width="660">
</p>

## Install

### Download (recommended)

Grab the latest `.dmg` from the [Releases](https://github.com/shivanshthapliyal/meridian/releases) page. Open it, drag **Meridian.app** to `/Applications`, and launch.

### Build from source

See [DEVELOPMENT.md](DEVELOPMENT.md) for build instructions.

## Features

- **Menu bar app** — lives in your menu bar with an optional inline time display
- **Liquid Glass UI** — native macOS frosted glass cards, buttons, and badges
- **Analog clock faces** — miniature working clocks for each timezone with day/night styling
- **Time-travel slider** — scrub forward or backward up to 12 hours in configurable steps (5m / 15m / 30m / 1h)
- **60+ timezones** — searchable database covering all major cities worldwide
- **Drag to reorder** — arrange your timezones in any order you prefer
- **DST indicators** — see which zones are in daylight saving time, with upcoming transition warnings
- **Smart day labels** — Today, Yesterday, Tomorrow, or the date relative to your local time
- **Time difference badges** — see offset from your local time at a glance (+5.5h, -8h, etc.)
- **12h / 24h toggle** — switch time format from the popover or right-click menu
- **Pin popover** — keep the clock open while you work
- **Menu bar time** — optionally show any timezone's time right in the menu bar
- **Launch at login** — one-click toggle in the right-click settings menu
- **Keyboard shortcut** — `Cmd+Shift+W` to toggle the popover from anywhere
- **Persistent settings** — your zones, order, format, and preferences survive restarts

## Usage

| Action | How |
|---|---|
| Open clock | Left-click the globe icon or press `Cmd+Shift+W` |
| Settings | Right-click the globe icon |
| Add timezone | Click `+` in the popover header |
| Reorder zones | Click the pencil icon, then drag to reorder |
| Remove a zone | Click the pencil icon, then click the red minus |
| Time travel | Drag the slider at the bottom |
| Pin open | Click the pin icon in the header |
| Show time in menu bar | Right-click > Show in Menu Bar > pick a zone |
| Change slider step | Right-click > Slider Step > pick 5m/15m/30m/1h |
| Toggle 12h/24h | Click the format button in the footer, or right-click |
| Launch at login | Right-click > Launch at Login |
| Quit | Right-click > Quit Meridian, or click the power icon |

## Default Timezones

Meridian ships with four default zones (customizable at any time):

- New York (USA East)
- UTC
- Dubai (UAE)
- India (Mumbai)

## Requirements

| Requirement | Minimum |
|---|---|
| **macOS** | 26.0 (Tahoe) or later |
| **Architecture** | Apple Silicon and Intel |

Meridian uses the Liquid Glass APIs introduced in macOS 26 (Tahoe).

## License

[MIT](LICENSE)
