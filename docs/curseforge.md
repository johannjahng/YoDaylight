# CurseForge Listing

The text of the project's page on CurseForge
([yodaylight-daylightui-plugin](https://www.curseforge.com/wow/addons/yodaylight-daylightui-plugin),
project 1876746), kept here so that it changes with the addon. When a change
alters what the page says, update this document in the same change, and paste
the description into the project's settings on CurseForge after the release.

## Project Settings

- **Name:** YoDaylight (DaylightUI Plugin), as Daylight UI's naming rules ask
  (see [Design Rules](design-rules.md#name))
- **Summary:** Brings YoMissingRecipes and YoMissingSkills into Daylight UI and
  DaylightMogul, with nothing to set.
- **Main category:** Plugins
- **License:** AGPL-3.0-only
- **Source:** <https://github.com/johannjahng/YoDaylight>
- **Relations:** set by `.pkgmeta` on each uploaded file: Daylight UI,
  YoMissingRecipes and YoMissingSkills required, DaylightMogul optional.

## Description

Paste this into the description in Markdown mode. The images at the top are the
before and after screenshots of the Cooking window and of the Skills page,
uploaded to CurseForge.

```markdown
![](https://media.forgecdn.net/attachments/description/1876746/description_1f02b570-98e9-486b-8fca-abd7377c34fc.webp) ![](https://media.forgecdn.net/attachments/description/1876746/description_059255a6-7ddd-4888-916b-53e8da6dd8fb.webp)

![](https://media.forgecdn.net/attachments/description/1876746/description_8a2ca11d-2bf2-4aaf-8507-4a47d0525eb8.webp) ![](https://media.forgecdn.net/attachments/description/1876746/description_348d8938-c036-474a-8eef-859b88dbfa47.webp)

**YoDaylight** brings the Yo addons into **[Daylight UI](https://www.curseforge.com/wow/addons/daylightui)** and **[DaylightMogul](https://www.curseforge.com/wow/addons/daylightmogul)**, with nothing to set. It works with Daylight UI, DaylightMogul, or both, and shows the Yo addons you have turned on: **[YoMissingRecipes](https://www.curseforge.com/wow/addons/yomissingrecipes)**, **[YoMissingSkills](https://www.curseforge.com/wow/addons/yomissingskills)**, or both. The CurseForge app installs Daylight UI and both Yo addons along with it; DaylightMogul is optional.

## With [YoMissingRecipes](https://www.curseforge.com/wow/addons/yomissingrecipes)

- **Daylight UI's profession window:** the recipes you haven't learned appear greyed out at the end of their category in its recipe list, with the skill they need on the right. A **Missing recipes** chip shows or hides them, and a **Learnable now** chip beside it keeps to the ones you can learn now (on by default); turn it off to see every missing recipe. The list's search box finds them. Hover a row for every source, click to pin the nearest one on your map, right-click to pick which source to pin. `/dui missingrecipes` shows or hides them too.
- **DaylightMogul's profession window:** a **Missing recipes** chip beside the search box shows the recipes you haven't learned in place of the list.

## With [YoMissingSkills](https://www.curseforge.com/wow/addons/yomissingskills)

- **Daylight UI's Skills page:** the weapon skills, armor, secondary skills and riding you can still learn appear greyed out at the end of their groups. Click one, and the pane says when you can learn it, who teaches it, what it costs and where each trainer stands; click a trainer to set a waypoint.

## Good to know

- There are no settings. YoDaylight finds the Yo addons at login; the Yo addons' own choices, such as YoMissingRecipes's filters, apply here too. Daylight UI lists YoDaylight under General > Plugins, with a switch to turn it off.
- If an update changes a profession window so that YoDaylight can't find its way in, it docks a list of the missing recipes beside the window instead.
- It speaks every language the game does.
- YoDaylight is a plugin of its own: it isn't made by the authors of Daylight UI or DaylightMogul, and it holds none of their code or art.
- Found a problem? Report it on [GitHub](https://github.com/johannjahng/YoDaylight/issues).

## License

YoDaylight is free software under the [GNU Affero General Public License, version 3](https://www.gnu.org/licenses/agpl-3.0.html) (AGPL-3.0-only).
```

[Back to the README](../README.md)
