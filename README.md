# mpv-fish

Play the audio of a multimedia URL with `mpv` in a stacked pane of a zellij
`multimedia` tab. The pane is renamed to the media title once playback starts.

Requires `fish`, `zellij`, `mpv` and `yt-dlp`. See [DESIGN.md](DESIGN.md).

## Install

```fish
# as a fish function
ln -s $PWD/functions/mpv-fish.fish ~/.config/fish/functions/
# and/or as a standalone command
ln -s $PWD/bin/mpv-fish ~/.local/bin/
```

## Usage

Inside a zellij session:

```fish
mpv-fish 'https://www.youtube.com/watch?v=...'
```
