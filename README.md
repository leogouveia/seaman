# Seaman

Seaman keeps your custom browser search engines (a name, an alias such as
`@gh` and a search URL) in one place, independent of any browser, and moves
them between browsers. It is a Linux desktop application built with Flutter
and the [Yaru](https://pub.dev/packages/yaru) design library.

- Create, edit, delete, search and sort search engines, and try them in the
  browser.
- Import the search engines you added in Firefox or Zen from the profile's
  `search.json.mozlz4`, with a preview and conflict resolution.
- Export them as a Firefox/Zen enterprise policy (`policies.json`), merging
  into an existing policy without losing anything else.
- Back up and restore the collection.

Seaman works offline, collects no data and never writes to a browser
profile or installation.

> Status: 0.1.0, early development.

## Install

### Nix

```sh
nix run github:<owner>/seaman        # once published; locally: nix run .
nix build .                          # result/bin/seaman
```

The package installs the desktop entry, icon and AppStream metadata. In a
local checkout that is not a Git repository, Nix copies the whole folder
(including `build/`) before evaluating the flake; in a Git repository only
tracked files are copied.

### From source

Install the [Flutter SDK](https://docs.flutter.dev/get-started/install/linux)
3.50 or later (Dart 3.14) and the Linux desktop build dependencies listed
there (`clang`, `cmake`, `ninja`, `pkg-config`, GTK 3 development headers),
then:

```sh
flutter build linux --release
build/linux/x64/release/bundle/seaman
```

Other formats (Flatpak, AppImage) are discussed in
[docs/packaging.md](docs/packaging.md).

## Usage

A step-by-step walkthrough with real examples (YouTube, GitHub, NixOS
packages, pub.dev, Wikipedia), from adding a search engine to using it in
Firefox or Zen, is in [docs/guide.md](docs/guide.md).

Search engines are listed in the main window. An alias must start with `@`
and is unique regardless of case; the search URL must contain
`{searchTerms}` where the search terms go.

| Key | Action |
|---|---|
| Ctrl+N | Add a search engine |
| Ctrl+F | Search the list |
| Enter (on a row) | Edit |
| Delete (on a row) | Delete, after confirmation |
| Esc | Close a dialog (asks first if there are unsaved changes) |

Right-clicking a row opens the same actions. Import, export and backups are
in the main menu (☰):

- **Import from Firefox or Zen…**: see
  [docs/mozilla-import.md](docs/mozilla-import.md).
- **Import backup… / Export backup…**: see [docs/format.md](docs/format.md).
- **Export Firefox policy…**: see
  [docs/mozilla-policies.md](docs/mozilla-policies.md).

The interface follows the system language (English and Brazilian
Portuguese), light/dark style and GNOME's high-contrast setting.

## Data location

The collection is stored in `$XDG_DATA_HOME/seaman/engines.json`
(default `~/.local/share/seaman/engines.json`). Writes are atomic and the
previous version is kept as `engines.json.bak`. An invalid file is never
overwritten. The format is described in [docs/format.md](docs/format.md).

## Development

The flake provides Flutter and the tools needed to build for Linux (optional;
without Nix, install Flutter as described above):

```sh
nix develop        # or `direnv allow` with nix-direnv
```

```sh
flutter pub get
dart format .
flutter analyze
flutter test
flutter run -d linux
```

Localized strings live in `lib/l10n/*.arb`; the Dart accessors are generated
by `flutter gen-l10n` (also run automatically by `flutter pub get` and
builds). Test fixtures for the Firefox import are regenerated with
`tool/gen_mozlz4_fixture.py` (inside `nix develop`, which provides
python-lz4). The application icons are regenerated with `tool/gen_icons.sh`
(see [docs/packaging.md](docs/packaging.md#icons)).

## Limitations

See [docs/limitations.md](docs/limitations.md).
