# Known limitations and open verifications

This file tracks behaviour that is known to be limited or that still needs
verification on real systems. Entries move to the user documentation once
confirmed.

## Desktop integration

- **Accent color on NixOS (and other dconf profiles with `file-db`).** Yaru
  reads the GNOME accent color through the pure-Dart `gsettings` package,
  which only supports `user-db` and `system-db` dconf sources (version 0.2.9)
  and throws on others. NixOS writes `file-db:` lines to
  `/etc/dconf/profile/user` when dconf settings are configured. Seaman detects
  such profiles at startup (`lib/app/dconf_profile.dart`) and uses Yaru's
  default variant instead of following the accent color. Light/dark mode is
  unaffected: it comes from the Flutter engine, not from dconf.
- **Window decorations.** The runner installs a `GtkHeaderBar` so GTK uses
  client-side decorations, which `yaru_window` hides in favour of the
  Flutter-drawn `YaruWindowTitleBar`. Verified to start on GNOME (Wayland).
  Not yet verified on KDE Plasma, Hyprland or X11 sessions.
- **Rounded window corners.** GTK 3 rounds only the decoration (shadow and
  border); the window background and the Flutter view are rectangles. Since
  Flutter 3.50 the view is drawn, on Wayland, in a subsurface of its own,
  out of reach of GTK drawing: neither a cairo clip nor the corner mask of a
  libhandy window (the `handy_window` package, which the Ubuntu installer
  uses with Flutter 3.47) has any effect on it; both were tried. So, while
  the window floats, the runner makes the window background and the view
  transparent (`kWindowCss` in `linux/runner/my_application.cc`) and
  `WindowFrame` (`lib/app/window_frame.dart`) clips the content to
  `kYaruWindowRadius` (14 px), the radius also given to the decoration.
  Maximized and fullscreen windows are not clipped. A tiled window has
  square decorations, but `yaru_window` does not report tiling: Flutter
  still leaves its corners unpainted, and they show the native window
  background, which gets the page colour. Without a compositor
  (`solid-csd`) the corners stay square. Verified in a headless Weston
  session.
- **Wayland, HiDPI and fractional scaling** have not been verified yet.

## Storage

- Writes are atomic (temporary file + rename) and flushed, but the parent
  directory is not fsynced (Dart exposes no API for it), so a power loss right
  after a write may keep the previous version.
- Cross-process safety relies on an advisory `fcntl` lock on
  `engines.json.lock`. Within one process, a single `JsonEngineStore` instance
  must be used per file (POSIX locks are per process).

## Business rules

- Aliases must start with `@` and are unique case-insensitively, which
  matches how Firefox looks aliases up (see `docs/mozilla-policies.md`).

## Firefox policy export

- Installing an exported policy needs administrator rights and is left to
  the user. Seaman cannot update a policy it can read but not write (for
  example `/etc/firefox/policies/policies.json`): it reports the permission
  error, and the user has to export elsewhere and merge by hand.
- Snap Firefox and browsers other than Firefox and Zen are not verified.
- No end-to-end check yet (installing the policy and searching by alias).

## Import from Firefox and Zen

- `search.json.mozlz4` is an undocumented internal format. Only version 14
  (Firefox 160, Zen 1.25.1b) has been checked; other versions are imported
  with a warning.
- Engines that search with POST, built-in engines and engines added by
  policies or extensions are not imported.
- Profiles are not discovered automatically: the user picks the file. The
  Flatpak, Snap and traditional profile folders offered as starting points
  are not verified.

## Accessibility

- In the main window, the engine form and the import preview, every
  control has an accessible name and text contrast meets WCAG AA (4.5:1) in
  the dark theme and in both high-contrast themes, as checked by
  `test/features/accessibility_test.dart`. Other dialogs are not covered by
  that test.
- In the regular light theme, Yaru's accent colour used for text (for example
  orange buttons, 3.65:1 on white) and its field labels and placeholders are
  below 4.5:1. Seaman keeps the Yaru design there; GNOME's high-contrast
  setting switches to Yaru's high-contrast theme, which passes.
- Not yet tried with the Orca screen reader.

## Packaging

- **GSettings schemas on NixOS.** GTK aborts the process when the file
  chooser can't find its schema. `nix run`/`nix build` and `nix develop`
  provide it; a bundle from `flutter build` must be started from inside
  `nix develop`.
- Only the Nix package is built and verified. Flatpak and AppImage are
  documented in `docs/packaging.md` but not built.
- A bundle built inside `nix develop` depends on `/nix/store` and runs only
  on that machine.
- The AppStream metadata lacks a homepage, developer and project license.
