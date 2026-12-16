# Agent Instructions

Read [`docs/development.md`](docs/development.md) before you change anything.
It describes the tooling, how to build and test, and the conventions for code,
commits, branches, and pull requests.

## Project Overview

YoDaylight is an addon for World of Warcraft: Forever (the modern client,
Interface 16001). It is the one compatibility addon between the Yo addons and
two other addons' interfaces: Daylight UI and DaylightMogul. Each Yo addon it
supports is a part of its own, which turns on only when that addon is installed
and reads it only through the public API that addon documents.

It has no settings: no options page in Daylight UI, no saved variables. It
bridges each Yo addon it finds at login, and the Yo addons' own settings apply.
It doesn't register as a Daylight UI plugin, which would give it a section in
Daylight UI's options window; it uses Daylight UI's API through `API.For`, and
Daylight UI lists it under General > Plugins with a switch.

The YoMissingRecipes part (`Recipes/`):

- In Daylight UI's profession window it adds the missing recipes to Daylight
  UI's recipe list, greyed out at the end of their category, with a "Missing
  recipes" chip that flips YoMissingRecipes's own "Show missing recipes" and,
  while they show, a "Learnable now" chip that flips its "Learnable now"
  filter.
- In DaylightMogul's profession window it adds a "Missing recipes" chip beside
  the search box, which shows the missing recipes in place of the list.
- When either window can't be reached, it docks a list of them beside the
  window instead.

The YoMissingSkills part (`Skills/`):

- On Daylight UI's Skills page it adds the missing skills, greyed out at the end
  of their groups. Picking one shows in the page's pane who teaches it, what it
  costs and where they stand; clicking a trainer marks them on the map.

It is for players in every game language, so every text a player sees is
translated. Texts YoDaylight shares with a Yo addon come from that addon's
translations.

## File Structure

- `YoDaylight.toc`: the addon's metadata and the order its files load in. Its
  titles, `Category` and `Group` follow Daylight UI's naming rules for plugins
  (see [Design Rules](docs/design-rules.md#name)).
- `Locales/`: the translations of YoDaylight's own texts. `enUS.lua` makes
  `ns.L`, which returns the English key for any text not translated; every other
  file fills it for one game language (`esES.lua` also serves `esMX`).
- `Core.lua`: what the parts share: Daylight UI's API when a version that
  YoDaylight works with is installed, chat messages, chips, colours and
  tooltips.
- `Recipes/`: the YoMissingRecipes part.
  - `Recipes.lua`: checks YoMissingRecipes's API.
  - `Inline.lua`: the rows in Daylight UI's recipe list and their chips.
  - `Mogul.lua`: the chip and list in DaylightMogul's profession window.
  - `Pane.lua`: the fallback lists beside either window.
  - `Part.lua`: the part's events and wiring.
- `Skills/`: the YoMissingSkills part.
  - `Skills.lua`: checks YoMissingSkills's API.
  - `Page.lua`: the rows on Daylight UI's Skills page and its pane.
- `Plugin.lua`: starts the parts whose Yo addon is installed, at login.
- `tests/`: headless tests run with LuaJIT (see
  [Development](docs/development.md)).
- `.pkgmeta`: how the CurseForge packager builds the release zip.
- `.github/workflows/release.yml`: packages and uploads a release when a tag is
  pushed (see [Development](docs/development.md#releases)).

### What Not to Touch

- Do not edit vendored code, such as Git submodules and third-party
  directories. Change it upstream and update the pinned version instead.
- Do not edit `LICENSE`; it is the text of the GNU AGPL v3 as published.
- Do not copy code, data or art from other addons into this repository. Daylight
  UI, DaylightMogul and Glowey's Recipes are All Rights Reserved; their authors
  allow plugins, not copies. Read them only to learn what they do, and write
  YoDaylight's code and its tests' stand-ins for them in your own words.
- Do not reach into a Yo addon's internals. Use only the API its `docs/api.md`
  documents; when YoDaylight needs more, add it to that addon's API first.

## Design Rules

The agreed design rules live in `docs/design-rules.md`. Follow them, and do not
change them without asking.

## Documentation

`README.md` is the entry point. Keep it brief so that readers see at a glance
what the project is for. Besides a short description, include only what helps
with that: the project's logo, badges such as the build status, and a
screenshot if the program has a graphical interface.

Put everything else in documents under `docs/`:

- `docs/development.md`: the development environment, how to build and test,
  and the conventions to follow.
- `docs/usage.md`: how to use the project.
- `docs/design-rules.md`: the agreed design rules.
- Any other subject gets a document of its own, such as `docs/wiring.md` or
  `docs/configuration.md`.

`README.md` is also the index of these documents. It holds a table with one row
per document, which links to the document and says in one line what it covers.
Update the table whenever a document is added, renamed, or removed.

End every document under `docs/` with a link back to the README:

```markdown
[Back to the README](../README.md)
```

Write the documents in English. The addon's player-facing texts are translated
in `Locales/`, not in the documents.
