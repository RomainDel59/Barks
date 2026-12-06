# Contributing to Barks

## Deploying to the game

`deploy.sh` copies the addon into the game's `Interface/AddOns` folder. It needs a Bash shell (Git Bash on Windows).

1. Copy `.env.example` to `.env`.
2. Set `WOW_ADDONS_DIR` in `.env` to the `Interface/AddOns` folder of your game installation. `.env` is ignored by git, so your local path stays private.
3. Run `./deploy.sh`, then type `/reload` in the game.

The script replaces the `Barks` folder in `Interface/AddOns` with the addon files: `Barks.toc`, the Lua files, `Lines/`, `Locales/` and `LICENSE`.

Instead of deploying after each change, you can also link your working copy into the game folder, for example on Windows (as administrator):

```
mklink /D "<game folder>\Interface\AddOns\Barks" "<working copy>"
```

## Translating Barks

Barks speaks English by default and ships with French. A translation has two parts:

- `Locales/<locale>.lua`: the interface (options, messages, help). Copy `Locales/frFR.lua`, change the locale code on its first line and translate the strings. A string left out falls back to English.
- `Lines/<locale>.lua`: the lines themselves. They are not a translation of the English ones: write lines that sound natural in your language, with its own references. The format is described at the top of `Lines/Lines.lua`. The same file lists the words of thanks of your language, the text the game shows when a player uses `/thank` or `/bow` on you, and the words that tell a heal in the description of a spell, so that Barks can tell when someone thanks the character and which spells heal.

Add both files to `Barks.toc`, after the English ones. A language without its own lines uses the English lines.

## Releases

Every pull request merged into `master` publishes a release on GitHub and on CurseForge; pushing directly to `master` publishes nothing. The CurseForge upload uses the `CF_API_TOKEN` secret of the repository and the project ID given in `Barks.toc`.

- **Version**: computed from the last tag. Label the pull request `major` or `minor` to choose the bump; without a label, it is a patch. The version in `Barks.toc` is filled in when packaging, so it is never edited by hand.
- **CurseForge description**: `CURSEFORGE.md`, updated in the same pull request as any change players would notice. Releases do not publish it: when a merged pull request changed it, the workflow leaves a reminder on the pull request to paste it in the project's *Description* tab.
- **Release notes**: the pull request description, published as is. Write it for players, describing what changes for them rather than how it was done; the pull request template gives the sections.
