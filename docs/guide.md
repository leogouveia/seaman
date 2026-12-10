# Walkthrough: managing search engines

This guide builds a small collection of real search engines in Seaman,
then uses it in Firefox or Zen. It covers every everyday task: adding,
trying, fixing mistakes, finding, editing, deleting, exporting, importing
and backing up.

The interface follows the system language; labels are quoted here in
English. In Brazilian Portuguese the same items are in the same places.

## The example collection

| Name | Alias | Search URL | Searches |
|---|---|---|---|
| YouTube | `@yt` | `https://www.youtube.com/results?search_query={searchTerms}` | videos |
| GitHub | `@gh` | `https://github.com/search?q={searchTerms}&type=repositories` | repositories |
| NixOS Packages | `@nix` | `https://search.nixos.org/packages?channel=unstable&query={searchTerms}` | packages in nixpkgs unstable |
| pub.dev | `@pub` | `https://pub.dev/packages?q={searchTerms}` | Dart and Flutter packages |
| Wikipedia (PT) | `@wp` | `https://pt.wikipedia.org/w/index.php?search={searchTerms}` | articles in the Portuguese Wikipedia |

Every search engine has:

- a **name**, shown in the list and in the browser;
- an **alias**, the keyword typed before the search terms in the browser's
  address bar. It must start with `@`, can't contain spaces and must be
  unique, ignoring case (`@GH` and `@gh` are the same alias);
- a **search URL**, with `{searchTerms}` where the search terms go. Only
  `http` and `https` addresses are accepted.

A description and an icon URL are optional.

### Finding the search URL of any site

1. Search the site for a word that appears nowhere else in the address, such
   as `seamantest`.
2. Copy the address of the results page. On YouTube:
   `https://www.youtube.com/results?search_query=seamantest`.
3. Replace the word with `{searchTerms}`:
   `https://www.youtube.com/results?search_query={searchTerms}`.

Keep the other parameters if they matter: on GitHub, `type=repositories`
chooses what is searched (`code`, `issues`, `users` and others work as
well); on search.nixos.org, `channel=unstable` chooses the nixpkgs channel.

## 1. Add the first search engine

1. Press **Ctrl+N**, or click **+** (*Add search engine*) at the left of the
   title bar. The *New search engine* dialog opens.
2. Fill in:
   - **Name**: `YouTube`
   - **Alias**: `@yt`
   - **Search URL**:
     `https://www.youtube.com/results?search_query={searchTerms}`
3. Under **Try it**, type `flutter yaru` in *Search terms* and click
   **Open in browser**. The default browser opens
   `https://www.youtube.com/results?search_query=flutter%20yaru`: the
   terms are encoded for the address (a space becomes `%20`).
4. Click **Save**. The dialog closes and a message confirms
   *“YouTube” added*.

The collection is saved at once, in `~/.local/share/seaman/engines.json`;
there is nothing else to save.

## 2. Add the other four

Repeat step 1 with the remaining rows of the table. Some terms to try
before saving:

| Search engine | Try | Opens |
|---|---|---|
| GitHub | `yaru` | `https://github.com/search?q=yaru&type=repositories` |
| NixOS Packages | `firefox` | `https://search.nixos.org/packages?channel=unstable&query=firefox` |
| pub.dev | `file_selector` | `https://pub.dev/packages?q=file_selector` |
| Wikipedia (PT) | `Linux` | `https://pt.wikipedia.org/w/index.php?search=Linux` |

Wikipedia goes straight to the article when one has exactly that title,
and lists results otherwise.

## 3. When Seaman refuses a value

An error appears under a field once you leave it, or for every field when
you click **Save**, which keeps the dialog open until they are fixed. Common mistakes, with the YouTube example:

| You type | Message | Fix |
|---|---|---|
| Alias `yt` | *The alias must start with @.* | `@yt` |
| Alias `@` | *Add a keyword after @.* | `@yt` |
| Alias `@you tube` | *The alias can't contain spaces.* | `@youtube` |
| Alias `@GH`, while GitHub uses `@gh` | *Another search engine already uses this alias.* | another alias |
| URL `www.youtube.com/results?search_query={searchTerms}` | *Enter a complete URL, starting with https://.* | add `https://` |
| URL `https://www.youtube.com/results?search_query=` | *The URL must contain {searchTerms}.* | add `{searchTerms}` at the end |
| URL with a space in it | *The URL can't contain spaces.* | remove it, or write it as `%20` |

Seaman never adds the `@` or changes the case of an alias by itself: what
you type is what is stored.

## 4. Find and sort

- Press **Ctrl+F**, or click **Search** in the title bar, and type part of
  a name, alias, URL or description: `nix` finds NixOS Packages (by its
  name, alias and URL), `wiki` finds Wikipedia. The clear button at the
  end of the field empties the search.
- The sort button next to the search field switches between **Sort by
  name** and **Sort by alias**.

## 5. Edit

Say GitHub should search code instead of repositories:

1. Select the GitHub row (click it, or move to it with the arrow keys) and
   press **Enter**; or click its **Edit** button; or right-click it and
   choose **Edit**.
2. In **Search URL**, change `type=repositories` to `type=code`:
   `https://github.com/search?q={searchTerms}&type=code`.
3. Try it with `ClipRRect`, then click **Save**: *“GitHub” saved*.

Pressing **Esc** or **Cancel** with unsaved changes asks *Discard changes?*
first.

## 6. Delete

1. Select the pub.dev row and press **Delete**; or use its **Delete**
   button, or the right-click menu.
2. Confirm in *Delete “pub.dev”?*.

Only Seaman's copy is removed. A browser that already has the search
engine keeps it until the browser's own copy is changed (see below).

## 7. Use the collection in Firefox or Zen

Browsers don't read Seaman's file. Seaman exports the collection as a
Firefox *enterprise policy* (`policies.json`), which Firefox and Zen load at
startup. Installing it needs administrator rights, which Seaman never asks
for: it only saves the file where you choose, and you copy it.

### Export

1. If the browser already has a policy file, copy it to your home folder
   first, so that the export updates it instead of replacing it:

   ```sh
   cp /etc/firefox/policies/policies.json ~/policies.json   # Firefox
   cp /etc/zen/policies/policies.json ~/policies.json       # Zen
   ```

2. Open the main menu (**☰**) and choose **Export Firefox policy…**.
3. Leave all search engines selected (or pick some), then click
   **Choose file…**.
4. Save as `policies.json` in your home folder and click **Export**.
   - If the file exists, Seaman shows what will change (*Added*,
     *Replaced*, *Other search engines kept*, *Other policies kept*) and
     asks *Update the existing policy file?*. Everything that is not one of
     the exported search engines stays as it was, and the previous version
     is kept as `policies.json.bak`.
5. The *Install the policy* dialog lists where each browser reads the file.

For the example collection (with GitHub edited to search code and pub.dev
deleted), the new file is:

```json
{
  "policies": {
    "SearchEngines": {
      "Add": [
        {
          "Name": "GitHub",
          "URLTemplate": "https://github.com/search?q={searchTerms}&type=code",
          "Alias": "@gh"
        },
        {
          "Name": "NixOS Packages",
          "URLTemplate": "https://search.nixos.org/packages?channel=unstable&query={searchTerms}",
          "Alias": "@nix"
        },
        {
          "Name": "Wikipedia (PT)",
          "URLTemplate": "https://pt.wikipedia.org/w/index.php?search={searchTerms}",
          "Alias": "@wp"
        },
        {
          "Name": "YouTube",
          "URLTemplate": "https://www.youtube.com/results?search_query={searchTerms}",
          "Alias": "@yt"
        }
      ]
    }
  }
}
```

### Install

Firefox from your distribution's packages:

```sh
sudo install -Dm644 ~/policies.json /etc/firefox/policies/policies.json
```

Zen Browser:

```sh
sudo install -Dm644 ~/policies.json /etc/zen/policies/policies.json
```

On NixOS `/etc` comes from the system configuration: keep
`policies.json` next to `configuration.nix` and add

```nix
# Firefox
programs.firefox.policies =
  (builtins.fromJSON (builtins.readFile ./policies.json)).policies;

# Zen
environment.etc."zen/policies/policies.json".source = ./policies.json;
```

then run `sudo nixos-rebuild switch`. Flatpak and other installations are
listed in the *Install the policy* dialog and in
[mozilla-policies.md](mozilla-policies.md).

### Check and search

1. Restart the browser and open `about:policies`: `SearchEngines` is listed
   as active.
2. In the address bar, type `@yt flutter yaru` and press Enter: YouTube
   opens with the results. `@gh ClipRRect`, `@nix firefox` and `@wp Linux`
   work the same way.

Search engines added by a policy can't be edited or removed in the
browser. To change them, edit them in Seaman, export again over the same
`policies.json` and install it again; removing one from the file removes
it from the browser at the next start.

## 8. Import what you already have in Firefox or Zen

Search engines you added in the browser itself (in *Settings > Search*)
can be brought into Seaman:

1. Main menu (**☰**) → **Import from Firefox or Zen…**.
2. Choose `search.json.mozlz4` in your profile folder, for example
   `~/.mozilla/firefox/<profile>/search.json.mozlz4`, or
   `~/.config/mozilla/firefox/<profile>/` (newer Firefox), or
   `~/.zen/<profile>/` (Zen). **Ctrl+H** shows hidden folders and **Ctrl+L**
   lets you type a path. The file is only read.
3. *Import search engines* lists each one with its status:
   - *New*: selected;
   - *Already in your collection*: nothing to do;
   - *The alias is used by “YouTube”*: not selected; select it to replace
     YouTube (*Replaces “YouTube”, which uses this alias*), or edit it to
     use another alias;
   - an error such as *The alias must start with @.*: Firefox allows
     aliases like `yt`; click **Add @** to make it `@yt`, or edit it.

   Built-in search engines, and those added by a policy or an extension,
   are listed separately as *cannot be imported*.
4. Click **Import**. A summary shows how many were added, replaced and
   skipped.

## 9. Back up and restore

- Main menu → **Export backup…** saves the whole collection to a file
  named like `seaman-backup-2026-12-10.json`.
- On another computer, or after a reinstall, **Import backup…** shows the
  same preview as the Firefox import, so nothing in the current collection
  is replaced without being selected.

## Shortcuts

| Key | Action |
|---|---|
| Ctrl+N | Add a search engine |
| Ctrl+F | Search the list |
| Enter (on a row) | Edit |
| Delete (on a row) | Delete, after confirmation |
| Esc | Close a dialog (asks first if there are unsaved changes) |
