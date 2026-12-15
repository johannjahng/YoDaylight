# Design Rules

## One Addon for the Family

- YoDaylight is the one compatibility addon between the Yo addons and Daylight
  UI and DaylightMogul. Each Yo addon gets a part of its own, which is on only
  when that addon is installed.
- Nothing to set. YoDaylight finds the Yo addons by itself and bridges each one
  that is installed. It has no settings and no options page of its own in
  Daylight UI; the Yo addons' own settings apply.
- A part uses only the public API its Yo addon documents. The Yo addons know
  nothing about Daylight UI or DaylightMogul.

## Show It Where the Player Already Looks

- Put what a Yo addon shows inside the window the player already uses: Daylight
  UI's and DaylightMogul's own windows and lists, in their own style. Do not
  open a window of its own for it.
- A control YoDaylight adds, such as the "Missing recipes" chip, works the Yo
  addon's own setting, not a copy that can differ.
- A list docked beside the window is only a fallback, for when the window's
  insides can't be found.

## Fit In With Daylight UI and DaylightMogul

- Use Daylight UI's promised plugin API wherever it offers what is needed. Reach
  into its internals, or DaylightMogul's, only where it offers nothing, check
  each part before using it, and fall back when it is missing.
- Never change how their own rows behave. Follow their filters and search.

## Every Language

- Translate every text a player sees into every language the game offers.
- Take the texts a Yo addon already has from its own translations.

## Others' Work

- Copy no code, data or art from Daylight UI, DaylightMogul or Glowey's
  Recipes. Their authors allow plugins, not copies.

## Name

- The addon's name starts with `Yo` and says where it shows: YoDaylight.
- Follow Daylight UI's naming rules for plugins (the Naming part of "A plugin of
  your own" in its `API.md`):
  - Every `.toc` title, the translated ones too, ends in `(DaylightUI Plugin)`:
    `YoDaylight (DaylightUI Plugin)`. Daylight UI leaves the tag off inside its
    own options.
  - The `.toc` says `## Category: DaylightUI Plugins`, untranslated, and
    `## Group: YoDaylight`, the folder's name.
  - The addon goes by the same name where it is uploaded: `YoDaylight
    (DaylightUI Plugin)` on CurseForge and Wago, and in the README's title and
    the description of the GitHub repository, whose own name stays `YoDaylight`.
  - Never name a folder `DaylightUI_` anything; those are Daylight UI's own.

[Back to the README](../README.md)
