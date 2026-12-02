# zellij CLI (verified with 0.46.0)

All commands below are `zellij action <command>` run from inside a session.

## Tabs

- `query-tab-names` prints one tab name per line.
- `go-to-tab-name --create <name>` switches to the tab, creating it if needed.
  It prints the tab ID **every time**, even when the tab already existed, although
  `--help` says it prints only on creation. Don't use its output to detect
  creation; check `query-tab-names` before switching instead.
- `go-to-tab-name <name>` without `--create` also prints the tab ID.
- `close-tab-by-id <id>` closes a tab without focusing it first.
- A newly created tab starts with one default shell pane.

## Panes

- `new-pane [options] -- <cmd> <args...>` prints the new pane ID (`terminal_<id>`).
  - `--stacked` adds the pane to a stack in the focused tab.
  - `--name <name>` sets the pane title.
  - `--in-place --close-replaced-pane` replaces the focused pane (e.g. the default
    shell pane of a new tab) instead of adding one.
  - `--close-on-exit` closes the pane when the command exits. Without it, the pane
    stays open with zellij's "exited" prompt.
  - `--tab-id`, `--no-focus` and `--near-current-pane` control where it opens.
- `rename-pane --pane-id <id> <name>` renames a specific pane. A bare number means a
  terminal pane. Without `--pane-id` it renames the *focused* pane, which is wrong
  as soon as the user has moved focus.

## Environment

- `$ZELLIJ` is set inside a session (its value can be `0`; test with `set -q`).
- `$ZELLIJ_PANE_ID` is the current pane's ID as a bare number, so a process can
  rename its own pane.

## Checking results

`dump-layout` prints the whole session as KDL. Filter one tab with:

```sh
zellij action dump-layout | sed -n '/name="multimedia"/,/status-bar/p' | grep -E 'pane|stack|name='
```

Stacked panes appear inside `pane stacked=true { ... }`. `start_suspended true` on
command panes is how the layout is serialized; the commands do run.
