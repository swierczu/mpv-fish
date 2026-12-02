# mpv Lua scripts (verified with mpv 0.42.0)

- `mpv --script=<path>` loads a Lua script for this run only, without installing it
  in `~/.config/mpv/scripts`.
- `mp.register_event("playback-restart", fn)` fires when playback starts, and again
  after every seek. Remember the last value acted on to avoid repeats.
- `mp.get_property("media-title")` gives the title, resolved by yt-dlp for web URLs.
  Before playback starts it may still be the URL.
- `mp.command_native({name = "subprocess", args = {...}, playback_only = false})`
  runs an external command. `playback_only = false` keeps it from being killed when
  playback stops. Add `capture_stdout`/`capture_stderr = true` so its output doesn't
  go to mpv's terminal.
- `os.getenv("NAME")` reads environment variables such as `ZELLIJ_PANE_ID`.

## Useful flags for testing

- `--no-config` ignores the user's mpv config.
- `--ao=null` plays without sound.
- `--length=1` stops after one second.
- `--force-media-title="..."` sets a known title.
- `av://lavfi:sine` is a generated tone, so no network or media file is needed.
