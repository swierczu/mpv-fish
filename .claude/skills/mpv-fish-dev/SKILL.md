---
name: mpv-fish-dev
description: Verified facts about the zellij CLI, mpv Lua scripts and fish for working on mpv-fish. Use when changing or debugging functions/mpv-fish.fish, bin/mpv-fish or lua/zellij-title.lua, or when scripting zellij panes and tabs from fish.
---

# mpv-fish development notes

Verified with zellij 0.46.0, mpv 0.42.0, fish 4.9.3 and yt-dlp 2026.10.26 on macOS.

## zellij CLI

- `zellij action go-to-tab-name --create <name>` switches to the tab, creating it if
  needed. **It prints the tab ID every time, even for an existing tab**, although
  `--help` says it prints only on creation. To know whether a tab already exists,
  check first: `contains -- <name> (zellij action query-tab-names)`.
- A newly created tab starts with a default shell pane. Use
  `new-pane --in-place --close-replaced-pane` to replace it instead of stacking on it.
- `zellij action new-pane --stacked --name <name> -- <cmd> <args...>` prints the new
  pane ID (`terminal_<id>`).
- `zellij action rename-pane --pane-id <id> <name>` renames a specific pane (a bare
  number means a terminal pane). Without `--pane-id` it renames the *focused* pane,
  which may not be the one you mean.
- Every pane gets `$ZELLIJ_PANE_ID` (a bare number), so a process can rename its own
  pane. `$ZELLIJ` is set inside a session.
- `zellij action dump-layout` shows tabs, panes, names and stacks. Use it to check
  results. `start_suspended true` on command panes in that output is just how the
  layout is written out; the panes do run.

## mpv

- Load a Lua script for one run only: `mpv --script=<path> ...`.
- `mp.register_event("playback-restart", fn)` fires when playback starts and again
  after seeks, so skip repeated titles.
- `mp.get_property("media-title")` gives the title resolved by yt-dlp.
- Run external commands with `mp.command_native({name = "subprocess", args = {...},
  playback_only = false})`.

## fish

- `path resolve (status filename)` at the top level of a sourced or autoloaded file
  gives its real path through symlinks. Use it to find files next to it.
- `fish -n <file>` checks syntax without running the file.

## Git

- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/):
  `<type>: <summary>`, e.g. `feat: ...`, `fix: ...`, `docs: ...`, `chore: ...`.
- `git rebase -i` is not available in this environment. To reword the root commit
  without it, keep its author and date, and rebase the branch onto a new root:

  ```sh
  old=$(git rev-list --max-parents=0 HEAD)
  export GIT_AUTHOR_NAME="$(git log -1 --format=%an $old)" \
         GIT_AUTHOR_EMAIL="$(git log -1 --format=%ae $old)" \
         GIT_AUTHOR_DATE="$(git log -1 --format=%aI $old)"
  new=$(printf 'chore: initial commit\n' | git commit-tree "$old^{tree}")
  unset GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_AUTHOR_DATE
  git rebase --onto "$new" "$old" main
  ```

  This changes every commit hash, so do it only before the branch is pushed.

## Testing

- Test the Lua helper without zellij: put a fake `zellij` script that logs its
  arguments first on `PATH`, then run
  `ZELLIJ_PANE_ID=42 mpv --no-config --no-video --ao=null --length=1 --script=lua/zellij-title.lua --force-media-title="Test Title" av://lavfi:sine`.
- An end-to-end test in a real session switches the user's focus, creates a
  `multimedia` tab and plays audio. Ask the user before running one.
