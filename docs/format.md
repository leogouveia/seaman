# Seaman collection format

Seaman stores its search engines in `$XDG_DATA_HOME/seaman/engines.json`
(default `~/.local/share/seaman/engines.json`). Backups (main menu →
*Export backup…*) use exactly the same format, so a backup is also a valid
`engines.json` and vice versa.

## Version 1

```json
{
  "format": "seaman.engines",
  "version": 1,
  "engines": [
    {
      "id": "0f8e6b8e-3c1d-4b0a-9f5e-2a7c1d9e4b6f",
      "name": "GitHub",
      "alias": "@gh",
      "urlTemplate": "https://github.com/search?q={searchTerms}",
      "description": null,
      "iconUrl": null
    }
  ]
}
```

| Key | Type | Notes |
|---|---|---|
| `format` | string | always `"seaman.engines"` |
| `version` | integer | format version; currently `1` |
| `engines` | array | in storage order |
| `engines[].id` | non-empty string | unique in the file; random UUID v4 for new engines |
| `engines[].name` | non-empty string | |
| `engines[].alias` | non-empty string | starts with `@`, no whitespace, unique case-insensitively |
| `engines[].urlTemplate` | non-empty string | `http`/`https` URL containing `{searchTerms}` |
| `engines[].description` | string or `null` | |
| `engines[].iconUrl` | string or `null` | `http`, `https` or `data:` URL |

Files are UTF-8, indented with two spaces, and end with a newline. Unknown
keys are ignored when reading and are not kept when the file is written.

### Reading rules

- Reading checks the structure only: the keys above, their types and unique
  ids. The business rules (alias, URL) are checked whenever something is
  changed, so a hand-edited file with, for example, a duplicated alias still
  opens and can be fixed in the application.
- A file with a newer `version` is refused, never rewritten: Seaman shows an
  error and keeps the file untouched.
- An invalid `engines.json` is never replaced silently. The application
  shows the problem and offers to move it aside as
  `engines.json.invalid-<timestamp>` and start empty, only on request.

### Writing rules

Writes are atomic: the new content goes to `<file>.tmp`, the current file is
copied to `<file>.bak`, then the temporary file is renamed over it. Changes to
`engines.json` take an exclusive lock on `engines.json.lock` and re-read the
file first, so two windows do not overwrite each other's changes.

## Restoring a backup

*Import backup…* goes through the same preview as the Firefox import (see
[mozilla-import.md](mozilla-import.md)): engines already present are left
alone, alias conflicts are resolved one by one, and nothing is written before
confirmation. Restored engines keep their `id` unless another engine already
uses it, in which case they get a new one.

## Future versions

A new format version gets its own `version` number and a migration from the
previous one in `EngineCollectionCodec.decode`; older files keep being
readable.
