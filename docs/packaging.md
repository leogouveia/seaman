# Packaging

## Application identity

| | |
|---|---|
| Application ID | `dev.leogouveia.Seaman` (GApplication id, Wayland app id and X11 `WM_CLASS`) |
| Executable | `seaman` |
| Desktop entry | `linux/packaging/dev.leogouveia.Seaman.desktop` |
| AppStream metadata | `linux/packaging/dev.leogouveia.Seaman.metainfo.xml` |
| Icon | `linux/packaging/icons/dev.leogouveia.Seaman.svg` (scalable) and PNGs in `linux/packaging/icons/hicolor/` |

The desktop entry passes `desktop-file-validate`. `appstreamcli validate`
still reports the missing homepage URL, developer and project license, which
have to be filled in before publishing.

## Icons

The sources are the scalable SVG above and `packaging/icon/seaman-small.svg`,
a simplified drawing used at 32 px and below. All other files are generated
from them; after changing a source, run:

```sh
nix shell nixpkgs#librsvg nixpkgs#imagemagick nixpkgs#libicns -c tool/gen_icons.sh
```

| Platform | Files | Use |
|---|---|---|
| Linux | `linux/packaging/icons/` | Installed into the `hicolor` icon theme |
| Windows | `packaging/windows/app_icon.ico` | Replaces `windows/runner/resources/app_icon.ico` |
| macOS | `packaging/macos/AppIcon.appiconset/` | Replaces `macos/Runner/Assets.xcassets/AppIcon.appiconset/` |
| macOS | `packaging/macos/AppIcon.icns` | For bundles assembled without Xcode |

The project has no Windows or macOS runner yet, so those files have not been
tried in a build.

## Nix (verified)

`nix/package.nix` builds with nixpkgs' `flutter.buildFlutterApplication`,
reading `pubspec.lock` directly (`autoPubspecLock`), and installs the desktop
entry, metadata and icons. The flake exposes it as `packages.<system>.default`:

```sh
nix build .
nix run .
```

Built and started on NixOS (x86_64-linux) with the flake's nixpkgs; the
package is about 26 MiB.

## Builds made inside the Nix development shell are not portable

`flutter build linux` inside `nix develop` produces a bundle whose
executable uses the dynamic loader and libraries from `/nix/store`
(interpreter `/nix/store/…-glibc-…/lib/ld-linux-x86-64.so.2`, RPATH into the
store). It runs on that machine only. Flatpak and AppImage builds must be
made with a regular Flutter SDK outside Nix (for example in a container or
CI runner) or inside the Flatpak SDK.

## Flatpak (not verified)

Notes for a future manifest:

- Runtime `org.freedesktop.Platform` (it provides GTK 3), SDK
  `org.freedesktop.Sdk`.
- Flathub requires building from source without network access during the
  build, so the Flutter SDK and every pub package must be listed as sources.
  Generators exist for this (for example flatpak-flutter and
  [flutpak](https://pub.dev/packages/flutpak)); none has been tried yet.
- Permissions: `--share=ipc`, `--socket=wayland`, `--socket=fallback-x11`,
  `--device=dri`. No file system permission is needed: the file dialogs of
  `file_selector_linux` use `GtkFileChooserNative`, which goes through the
  file chooser portal inside a sandbox, and chosen files are reachable
  through the document portal. Opening search URLs goes through the OpenURI
  portal.
- Inside the sandbox the collection lives in
  `~/.var/app/dev.leogouveia.Seaman/data/seaman/engines.json`, separate from
  a non-Flatpak installation (move it with *Export backup* / *Import
  backup*).
- The file dialog cannot start in the browser profile folders (they are not
  visible in the sandbox); the user navigates to them in the portal dialog.
- The desktop accent colour is read from dconf files, which are not visible
  in the sandbox; Seaman then uses Yaru's default orange.

## AppImage (not verified)

A bundle from `flutter build linux --release` on an older non-Nix
distribution (to keep the glibc requirement low), plus the desktop entry,
icon and an `AppRun` that starts `seaman`, packaged with an AppImage tool.
GTK 3 is usually taken from the host. Not tried yet.
