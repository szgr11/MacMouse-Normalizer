# MacMouse Normalizer

A small setup pack for traditional, predictable mouse behavior on macOS, powered by [LinearMouse](https://linearmouse.app/).

- Traditional vertical wheel direction.
- Fixed three-line wheel steps.
- Disabled mouse pointer acceleration.
- Rules match **mice only**. Trackpad preferences and gestures stay as configured in macOS.

## Install

Requires macOS and an internet connection. Tested by the author on a MacBook Air M3.

1. Download this repository as a ZIP and extract it.
2. Open Terminal, type `bash `, drag `Apply.command` into the window, and press Return. Alternatively, double-click `Apply.command` if Finder allows it.
3. Approve LinearMouse under **System Settings → Privacy & Security → Accessibility**.
4. Optionally enable **Launch at login** in LinearMouse.

The installer downloads the latest official LinearMouse release if the app is absent, checks it with macOS Gatekeeper, and installs it in your user Applications folder. Existing installations are reused. No Homebrew or administrator password is needed.

The preset reads the current macOS natural-scroll preference and chooses the corresponding mouse-only reversal. It does not write system pointer or scrolling preferences. If you change natural scrolling later, run Apply again.

## Tuning

Adjust your mouse hardware DPI or LinearMouse mouse settings to taste. Fixed wheel steps target discrete wheel mice; smooth wheels and individual applications can behave differently. Quit conflicting utilities such as Scroll Reverser or Mos before using this pack.

This pack configures LinearMouse; it does not replace its event handling or provide an exact Windows input implementation. No game-specific settings or button remappings are applied.

## Existing LinearMouse users

Applying this pack **replaces the active LinearMouse configuration**, after backing it up beside the configuration file. Original backups are preserved across repeated runs. Review your existing per-device settings first if you want to keep them.

## Undo

Run `bash Undo.command` from this folder (or double-click it). This quits LinearMouse and restores the configuration saved before the first application. If no configuration existed, it removes the generated one. Disable LinearMouse launch at login in its settings if desired; the app itself remains installed.

## Validation

Shell syntax, JSON parsing, mouse-only rule scope, direction selection, repeated application, and undo were checked on Linux with mocked macOS commands. The original setup pack was tested successfully by the author on a MacBook Air M3. The publishing revision adds automatic scroll-direction detection and changes backup filenames; those changes passed mocked checks but still need a Mac retest. Please report your macOS version and mouse model with issues.

## Credits

[LinearMouse](https://github.com/linearmouse/linearmouse) provides the underlying functionality and is separately licensed. This repository contains only setup scripts and a preset; it does not bundle LinearMouse.
