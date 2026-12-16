# Development

The addon is plain Lua and XML-free: the game loads the files listed in
`YoDaylight.toc`, in that order, and there is nothing to build. Each file starts
with `local ADDON, ns = ...` and shares state through `ns`.

## How It Fits Together

- `Core.lua` takes Daylight UI's plugin API (`DaylightUI.API`) when version 1.23
  or later of it is installed, and keeps `ns.me = API.For("YoDaylight")`.
  YoDaylight never calls `RegisterPlugin` or `RegisterModule`: either would give
  it a section in Daylight UI's options window, and it has no settings.
- Each part, such as `Recipes/` and `Skills/`, starts with a check that its Yo
  addon's API is there and returns at once when it isn't. When it is, it adds
  itself to `ns.parts` with an `Enable` function.
- `Plugin.lua` loads last and enables the parts at login.

## Where to Look

- Daylight UI's plugin API is described in its own `docs` folder, which comes
  with it in the game's `AddOns` folder. Use what it promises first.
- Daylight UI's profession window and Skills page, and DaylightMogul's
  profession window, promise plugins nothing for adding rows. What YoDaylight
  reaches for in them is listed at the top of `Recipes/Inline.lua`,
  `Recipes/Mogul.lua` and `Skills/Page.lua`. Read their code to learn what it
  does, never to copy it.
- Each Yo addon's API is described in its `docs/api.md`.

## Tooling

- World of Warcraft: Forever, the modern client (Interface 16001), to try the
  addon in the game, with Daylight UI and DaylightMogul installed.
- YoMissingRecipes with its API, and YoMissingSkills, checked out next to this
  repository. The tests load them from there, and the recipe data from
  YoMissingRecipes's own data addon, `YoMissingRecipes_Data`.
- [LuaJIT](https://luajit.org/) 2.1, for the tests.
- [uv](https://docs.astral.sh/uv/), whose `uvx` runs the Markdown formatter
  rumdl.

## Build and Test Commands

Run these from the repository root. `<recipes>` and `<skills>` stand for
checkouts of YoMissingRecipes and YoMissingSkills.

- `luajit tests/locales.lua`: checks the translations.
- `luajit tests/harness.lua <recipes> <skills> zhTW Horde dui`: the headless
  test of the addon. The arguments after the checkouts are the game language,
  the faction and the mode:
  - `dui`: Daylight UI's recipe list, its chips and search, and its Skills
    page.
  - `duifallback`: Daylight UI's recipe list can't be reached, so the panel
    docked beside its window shows.
  - `mogul`: DaylightMogul's chip, with Daylight UI installed.
  - `mogulfallback`: DaylightMogul's list can't be reached, so the pane beside
    its window shows.
  - `nodui`: DaylightMogul's chip without Daylight UI.
  - `recipesonly`, `skillsonly`: Daylight UI with only that Yo addon installed;
    the other's part stays off.
  - `none`: Daylight UI with neither; YoDaylight bridges nothing.
- `uvx rumdl@0.4.2 fmt .` and `uvx rumdl@0.4.2 check .`: format and check the
  Markdown files.

To try the addon in the game, link its folder into the game's `AddOns` folder
(`<AddOns>` below) once, then `/reload` in the game after each change. In
PowerShell:

```powershell
New-Item -ItemType Junction -Path "<AddOns>\YoDaylight" -Target "<repository>"
```

To try a worktree, point the link at the worktree instead, and back again when
you are done.

## Testing Instructions

- `tests/harness.lua` stands in for the game, Daylight UI and DaylightMogul. It
  stubs the client's API, loads YoMissingRecipes with the real recipe data and
  YoMissingSkills, and builds small models of the parts of Daylight UI and
  DaylightMogul that YoDaylight works with: Daylight UI's plugin API, its recipe
  list's functions and chips, its Skills page, and DaylightMogul's profession
  window. It also stands in for the few NPCs of QuestieDB that YoMissingSkills
  reads its trainers from. It then loads YoDaylight, opens each profession and
  the Skills page, and checks which Yo addons are bridged, the rows, their
  order, tooltips, clicks, chips, folds, search and commands.
- Write those models from what Daylight UI and DaylightMogul do, never by
  copying their code. When YoDaylight starts using another part of them, add it
  to the models and add checks for it.
- Run the harness in at least one Chinese and one English game language, for
  both factions, and in every mode before you commit.
- The harness also fails when the `.toc` breaks Daylight UI's naming rules
  for plugins: a title without `(DaylightUI Plugin)`, or the wrong `Category`
  or `Group`, or when YoDaylight registers with Daylight UI.
- `tests/locales.lua` fails when a translation lacks a text the code uses,
  keeps a text the code no longer uses, or changes the placeholders (`%d`,
  `%s`) of a text. Texts written as `YL["..."]` come from the Yo addon's own
  translations and are not checked here.
- The harness cannot show how the rows look. After changes to `Inline.lua`,
  `Mogul.lua`, `Pane.lua` or `Page.lua`, try the addon in the game as well,
  with both Daylight UI and DaylightMogul.

## Security Considerations

- Never taint the game's secure code. YoDaylight changes only Daylight UI's
  and DaylightMogul's own Lua, through `me.Wrap`, `hooksecurefunc` and
  `HookScript`, never the game's.
- Check that each part of Daylight UI and DaylightMogul exists before using it,
  and fall back to the docked list when it doesn't. Both change with their
  updates.
- A part's failure must not stop the others or break Daylight UI: parts are
  enabled through `pcall`, and errors are reported through
  `geterrorhandler()`.

## Code Style

- Do not add unnecessary comments; follow the Linux kernel's practice. Explain
  what a change does and why in the commit message, not in comments. Comment
  only where the code truly needs it, such as the list at the top of a file of
  what it reaches for in another addon.
- Indent with four spaces. Keep everything `local` or in `ns`; the only global
  is the frame name of the pane beside DaylightMogul's window.
- Every text a player sees goes through `L["..."]`, keyed by its English text,
  or `YL["..."]` for a text the Yo addon already translates. When you add or
  change an `L` text, add it to every file in `Locales/` and run
  `luajit tests/locales.lua`.

### Logging

Keep each log message short: a label, not a sentence.

- Start every message with a lowercase letter and do not end it with a period.
  Write `device not responding`, not `The device was not responding.`
- Exception: keep the original casing of a first word that is an acronym
  (`GPIO`, `UART`, `I2C`, `SPI`), an identifier, or a proper noun such as a
  brand name (`Linux`).

Messages the addon prints in the chat frame for the player are interface text,
not logs: write them as sentences and translate them.

## Workflow

- Make changes only in a git worktree of your own, never in the main checkout.
  Several AI sessions may work in the same file system at once, and their edits
  to a shared checkout would collide. Create a worktree with
  `git worktree add .agents/worktrees/<branch> -b <branch> origin/main`, work
  and commit there, and remove it with `git worktree remove` once the branch is
  merged. The repository's `.gitignore` excludes `/.agents/worktrees/`, so
  worktrees never show up as untracked files; keep that entry.
- Never commit directly to the default branch; create a feature branch instead
  (see [Branches](#branches)).
- Run the formatters before committing: `uvx rumdl@0.4.2 fmt .` for Markdown,
  then `uvx rumdl@0.4.2 check .` for what it cannot fix itself. rumdl uses its
  default rules unless the repository root contains a configuration file
  (`.rumdl.toml`, `rumdl.toml`, or a `[tool.rumdl]` section in
  `pyproject.toml`); add one to customize the rules.
- rumdl is pinned to version 0.4.2, its latest release when the project
  started. A new version can format the same files differently, so that an
  unpinned run would reformat files nobody changed. Bump the version only on
  purpose, in a commit of its own that also holds the reformatted files.
- Run formatters only over the files this repository owns, never over vendored
  code such as Git submodules or third-party directories. Exclude those paths
  in the formatter's configuration, such as `exclude` in `.rumdl.toml`, so
  that a plain run leaves them alone.

### Commits

- Write commit messages in the Conventional Commits format, using types such
  as `feat`, `fix`, `docs`, `chore`, and `refactor`. Other types are allowed
  when none of these fits. For guidance on writing good messages, see
  [Git commit message](https://github.com/joelparkerhenderson/git-commit-message)
  and [How to Write a Git Commit Message](https://cbea.ms/git-commit/).
- The first commit of the repository is an empty `chore: add placeholder`
  commit on the default branch. Keep it empty and never rewrite it. Every
  branch starts from it or from a later commit on the default branch.

### Branches

- Do not use a forward slash in a branch name; the slash already separates the
  remote name from the branch name, as in `origin/main`.
- Name feature branches `<type>-<description>`, where `<type>` is a
  Conventional Commits type, for example `docs-readme`.
- Prefix branches that are meant for pull requests with `pr-`, for example
  `pr-feat-flash-skip` or `pr-fix-crash-on-boot`. The prefix makes it easy to
  find and delete pull request branches that were left behind after merging.

### Pull Requests

- If the pull request belongs to a ticket in an issue tracker such as Jira,
  start the title with the ticket ID followed by a short summary, for example
  `FW-1000 Add WROVER support`, so that the tracker can link the pull request
  to the ticket. Separate multiple IDs with spaces, as in
  `FW-1000 FW-1001 Add WROVER support`, but a pull request that spans several
  tickets is usually a sign that it should be split; prefer one ticket per pull
  request.
- Pull request titles do not use the Conventional Commits format; the commit
  messages inside the pull request still do.
- Request reviews from the code owners listed in `CODEOWNERS`, excluding
  yourself if you are the author.

### Releases

- When a change alters what the CurseForge page says, update
  [CurseForge Listing](curseforge.md) in the same change, and paste its
  description into the project's settings on CurseForge after the release.
- Put the changelog in the release itself, such as a GitHub release, so that
  whoever downloads a version reads what changed in it on the same page.
- List the changes since the previous release, grouped by kind, such as
  Fixed, Added, Changed, and Documentation. Describe each change by what it
  means for the people who use the project, not by its commits, and link the
  pull request it came in.
- End the notes with a link that compares the previous release with this one,
  such as `https://github.com/<owner>/<repo>/compare/v1.0.1...v1.0.2`.
- Attach what the release ships, such as built programs, and say which
  systems each file is for.
- Raise `## Version` in `YoDaylight.toc` in the release's own commit. Name the
  CurseForge and Wago projects `YoDaylight (DaylightUI Plugin)`, as Daylight
  UI's naming rules ask (see [Design Rules](design-rules.md#name)). On
  CurseForge, list Daylight UI and each supported Yo addon as required
  dependencies, so that the CurseForge app installs them with YoDaylight, and
  DaylightMogul as an optional one: `required-dependencies` and
  `optional-dependencies` in `.pkgmeta`, by their CurseForge slugs. In the
  `.toc`, all four stay in `## OptionalDeps`: in the game, YoDaylight runs
  with either Yo addon alone, and with DaylightMogul alone.
- Tag the release `v<version>`, such as `v0.1.0`, with `git tag -a` (the
  packager reads annotated tags), and push the tag. That runs
  `.github/workflows/release.yml`: the
  [BigWigs packager](https://github.com/BigWigsMods/packager) builds the zip as
  `.pkgmeta` says, uploads it to the CurseForge project that
  `## X-Curse-Project-ID` in `YoDaylight.toc` names, and attaches it to a
  GitHub release of the tag. It needs the repository secret `CF_API_TOKEN`, a
  CurseForge API token. A tag with `alpha` or `beta` in it uploads an alpha or
  beta file. The packager writes the commits since the previous tag as the
  changelog; replace the GitHub release's notes with the ones above.

[Back to the README](../README.md)
