# mpv-fish — Design

A [fish](https://fishshell.com/) script that plays the audio of a multimedia URL
with `mpv` in a stacked [zellij](https://zellij.dev/) pane.

## Requirements

`fish`, `zellij`, `mpv` and `yt-dlp` on `PATH`. Must run inside a zellij session.

## Usage

```fish
mpv-fish <URL>
```

## Behavior

1. Read one argument: the multimedia URL.
2. Switch to the zellij tab `multimedia`, creating it if it does not exist.
3. Open a stacked pane named after the URL. In a newly created tab, the pane
   replaces the default shell pane.
4. Run `mpv --no-video <URL>` in the pane.
5. Exit, leaving `mpv` playing.
6. When playback starts, rename the pane to the media title reported by `mpv`.
7. Keep the pane open after `mpv` exits.

## Structure

| Path                      | Role |
|---------------------------|------|
| `functions/mpv-fish.fish` | The `mpv-fish` function, which does all the work |
| `bin/mpv-fish`            | Standalone script that sources and calls the function |
| `lua/zellij-title.lua`    | mpv script that renames the pane on `playback-restart` |

Paths are resolved through symlinks, so both entry points can be linked elsewhere
(e.g. `~/.config/fish/functions`, `~/.local/bin`).
