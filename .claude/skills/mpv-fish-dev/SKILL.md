---
name: mpv-fish-dev
description: How to change, test and commit the mpv-fish project (fish function + standalone script + mpv Lua helper that plays a URL's audio in a stacked zellij pane). Use it for any work in this repo, such as adding options, fixing pane, tab or title behaviour, editing functions/mpv-fish.fish, bin/mpv-fish or lua/zellij-title.lua, testing, or writing commits. Also use it when scripting zellij tabs and panes from fish or writing mpv Lua scripts, even if mpv-fish isn't named, because it records zellij 0.46 CLI behaviour that differs from its --help.
---

# Working on mpv-fish

`mpv-fish <URL>` switches to (or creates) the zellij tab `multimedia`, opens a pane
named after the URL running `mpv --no-video`, and exits. When playback starts, an mpv
Lua helper renames the pane to the media title. `DESIGN.md` is the specification:
keep it in sync when behaviour changes.

| Path | Role |
|------|------|
| `functions/mpv-fish.fish` | The `mpv-fish` function, which does all the work |
| `bin/mpv-fish` | Standalone script that sources and calls the function |
| `lua/zellij-title.lua` | mpv script that renames its own pane on `playback-restart` |

Verified with zellij 0.46.0, mpv 0.42.0, fish 4.9.3 and yt-dlp 2026.10.26 on macOS.
If installed versions differ, check `--help` and the behaviour before relying on the
notes here.

## Things that already caused bugs

- **`go-to-tab-name --create` prints the tab ID even for an existing tab.** Its
  `--help` says otherwise. To know whether the tab existed, check
  `zellij action query-tab-names` before switching. Relying on the output made a
  second run replace the playing pane instead of stacking a new one.
- **`rename-pane` without `--pane-id` renames the focused pane.** The user may have
  moved focus by the time a title arrives. That's why the Lua helper renames its own
  pane using `$ZELLIJ_PANE_ID`, rather than the fish script renaming the focused one.
- **A new tab comes with a shell pane.** For a new tab, the function opens mpv with
  `--in-place --close-replaced-pane`; for an existing tab it uses `--stacked`.

Read `references/zellij.md` before changing tab or pane handling, and
`references/mpv.md` before changing the Lua helper.

## Fish conventions

- Locate project files through symlinks with
  `path dirname (path dirname (path resolve (status filename)))` at the top level of
  the file. Both entry points are meant to be symlinked into
  `~/.config/fish/functions` and `~/.local/bin`.
- Test for the session with `set -q ZELLIJ`, since its value can be `0`.
- Pass the URL after `--` to mpv so a URL starting with `-` isn't read as an option.

## Checking a change

1. `fish -n functions/mpv-fish.fish && fish -n bin/mpv-fish` for syntax.
2. `env -u ZELLIJ bin/mpv-fish` should print usage and exit 2, and
   `env -u ZELLIJ bin/mpv-fish https://example.com` should exit 1.
3. `.claude/skills/mpv-fish-dev/scripts/test-lua-helper.sh` tests the Lua helper
   without zellij, using a fake `zellij` and a generated tone.
4. An end-to-end run in the user's real zellij session moves their focus, creates or
   changes the `multimedia` tab and plays audio. Ask before running one. Check the
   result with `dump-layout` (see `references/zellij.md`), test both the new-tab and
   the existing-tab paths, and return the user to their original tab afterwards.

## Commits

Use Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:` ...). `main` is pushed
to a public GitHub repo, so don't rewrite its history without asking. Details and the
root-commit reword recipe are in `references/git.md`.
