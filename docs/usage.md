# Usage

## What You Need

- World of Warcraft: Forever.
- Daylight UI, DaylightMogul, or both. YoDaylight shows nothing without
  either. The CurseForge app installs Daylight UI with YoDaylight.
- The Yo addons you want in them: YoMissingRecipes, YoMissingSkills, or both.
  The CurseForge app installs both with YoDaylight; turn off the one you don't
  want in the AddOns list. YoMissingRecipes brings its own recipe data, and
  YoMissingSkills takes who teaches each skill and where they stand from
  QuestieDB.

There is nothing to set. YoDaylight looks for each Yo addon when you log in:
one that is installed shows up in Daylight UI and DaylightMogul, one that isn't
doesn't. YoDaylight has no options page in Daylight UI; General > Plugins in
Daylight UI's options lists it, with a switch to turn it off. The Yo addons
have no settings windows either: what you pick in YoMissingRecipes's Filter
menu over the game's recipe list applies in Daylight UI and DaylightMogul too,
and YoMissingSkills has nothing to set.

## Missing Recipes in Daylight UI

With YoMissingRecipes, open a profession in Daylight UI's profession window.
The recipes you haven't learned appear greyed out in its recipe list, at the
end of their category. Categories you have learned nothing in yet appear too.
Each row shows the skill the recipe needs on the right.

![Daylight UI's Cooking window with YoDaylight: the Missing recipes and Learnable now chips, the missing recipes greyed out with their source and skill, and one recipe's sources](media/after.webp)

By default, only the recipes you can learn now show: your skill is high enough,
and a trainer, vendor or quest of your faction, or a drop, gives them.
YoMissingRecipes's **Learnable now** filter is on until you turn it off. With
it off, every missing recipe shows, marked as in YoMissingRecipes: the skill in
red when you need more, "Only the other faction has it" when only the other
faction's NPCs give it, and "Source unknown" when no source is known.

- The "Missing recipes" chip after the list's other chips shows or hides them.
  It is YoMissingRecipes's own "Show missing recipes" setting, so the game's
  profession window follows it too.
- The "Learnable now" chip after it, there while the missing recipes show,
  turns that filter on or off. It is YoMissingRecipes's own filter too, the
  same as the one in the game's Filter menu.
- The list's search box finds them as YoMissingRecipes's does: by name, the
  item they make, their materials, the vendors and enemies that have them, and
  the quests that give them.
- Daylight UI's chips for what you can make, such as Skill-ups and Have
  materials, leave them out while they are on.
- Hover a row for every source, click it to pin the nearest one on the map, and
  right-click it to pick which source to pin, as in YoMissingRecipes.
- `/dui missingrecipes` shows or hides them in the open profession window.

## Missing Recipes in DaylightMogul

With YoMissingRecipes, open a profession in DaylightMogul's profession window.
The "Missing recipes" chip beside the search box shows the recipes you haven't
learned in place of the list; click it again to get the list back. The search
box searches the missing recipes while they show.

## Missing Skills in Daylight UI

With YoMissingSkills, open Daylight UI's character window at its Skills page.
The weapon skills, armor, secondary skills and riding you can still learn
appear greyed out at the end of their groups, with "Learnable", "Level N" or
"Not learned" on the right. A folded group shows none. If you have learned no
secondary skill yet, they come under a Secondary Skills header of their own,
which folds too.

![Daylight UI's Skills page with YoDaylight: the skills left to learn greyed out, and who teaches the one picked and where they stand](media/skills-after.webp)

Click a missing skill, and the pane on the right says when you can learn it,
who teaches it, what it costs, and where each trainer stands. Click a trainer
to set a waypoint to them. Without QuestieDB, the pane says what it costs but
not where to go, as YoMissingSkills's own pane does.

## When a Window Can't Be Reached

Daylight UI and DaylightMogul offer no way for other addons to add rows to their
lists, so YoDaylight reaches into them. If an update changes a profession window
so that YoDaylight can't find its way in, it docks a list of the missing
recipes beside the window instead. If an update changes the Skills page that
way, the page shows only Daylight UI's own skills until YoDaylight is updated.

[Back to the README](../README.md)
