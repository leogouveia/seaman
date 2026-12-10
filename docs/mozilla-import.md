# Importing search engines from Firefox and Zen

Seaman can import the search engines a user added in Firefox or Zen from the
profile's `search.json.mozlz4`. The file is only read: Seaman never writes to
a browser profile.

## Choosing the file

Main menu → *Import from Firefox or Zen…*, then pick `search.json.mozlz4`
inside a profile folder. The dialog opens in the first of these folders that
exists:

| Browser | Profiles folder |
|---|---|
| Firefox (XDG layout, seen with Firefox 160 on NixOS) | `$XDG_CONFIG_HOME/mozilla/firefox/` |
| Firefox (traditional layout) | `~/.mozilla/firefox/` |
| Zen | `$XDG_CONFIG_HOME/zen/`, `~/.zen/` |
| Firefox Flatpak | `~/.var/app/org.mozilla.firefox/.mozilla/firefox/` |
| Zen Flatpak | `~/.var/app/app.zen_browser.zen/.zen/` |
| Firefox Snap | `~/snap/firefox/common/.mozilla/firefox/` |

Only the first and third rows were seen on a real system (Firefox 160 and
Zen 1.25.1b on NixOS); the others are the usual locations and are not
verified. Hidden folders can be reached with Ctrl+L or Ctrl+H in the file
dialog. A decompressed `search.json` is accepted too.

## File format

`search.json.mozlz4` is an internal Firefox format without a public
specification:

| Offset | Size | Content |
|---|---|---|
| 0 | 8 | magic `mozLz40\0` |
| 8 | 4 | decompressed size, unsigned 32-bit little-endian |
| 12 | … | one raw LZ4 block (not the LZ4 frame format) |

Seaman decodes it with its own LZ4 block decoder
(`lib/integrations/mozilla/mozlz4_decoder.dart`), which treats the input as
untrusted: the file may be at most 16 MiB, the declared size at most 64 MiB,
every offset and length is checked, and the output must have exactly the
declared size.

The decompressed JSON (version 14 in Firefox 160 and Zen 1.25.1b) is parsed
tolerantly: unknown keys are ignored and malformed entries are skipped. A
version other than 14 is imported with a warning in the preview.

## What is imported

| Firefox field | Seaman field |
|---|---|
| `_name` | name |
| `_metaData.alias`, else the first of `_definedAliases` | alias, exactly as stored |
| first `_urls` entry of type `text/html` (or no type) using GET, with its `params` appended as a query string | URL template |
| first `http(s)` or `data:` URL in `_iconMapObj` (smallest size first) | icon URL |

Firefox does not store a description for search engines (`SearchEngine.toJSON`
in Firefox 160 writes only `id`, `_name`, `_loadPath`, `_iconMapObj`,
`_metaData`, `_urls`, `_filePath` and `_definedAliases`), so imported engines
have none. `_definedAlias`, used before Firefox 80, is read as well.

Only engines added by the user (`_loadPath` starting with `[user]`) are
importable. The preview lists the others with the reason:

- built-in engines, and engines added by a policy or an extension;
- engines without a search results URL;
- engines that search with POST (Seaman only supports GET).

## Preview and conflicts

Nothing is written until the user confirms. Each importable engine shows its
status and what will happen to it:

| Status | Initially | Choices |
|---|---|---|
| New | selected (create) | create, leave out, edit |
| Already in the collection (same alias and values) | not selected | nothing to do |
| Alias used by another engine (aliases compared case-insensitively) | not selected | replace that engine (its id and position are kept), edit the alias, leave out |
| Invalid (e.g. an alias without `@`, common in Firefox) | not selected | *Add @* (explicit, per engine), edit, leave out |

Two selected engines with the same alias block the import until one is left
out or edited. The import is applied in a single atomic write; every item is
checked again against the stored collection at that moment, so if another
window changed it, nothing is written and the preview is refreshed. A report
shows how many engines were added, replaced, skipped and could not be
imported.

## Verification status

- The decoder is tested with fixtures compressed by the reference `liblz4`
  (via python-lz4, `tool/gen_mozlz4_fixture.py`) and with hand-built blocks
  for each edge case and corruption.
- Manually checked, without storing any data: the real `search.json.mozlz4`
  of Firefox 160 and Zen 1.25.1b decode byte for byte like `liblz4`, and
  their engines are classified as expected.
