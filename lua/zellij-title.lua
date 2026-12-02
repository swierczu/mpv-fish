-- mpv helper for mpv-fish: when playback starts, rename the zellij pane mpv
-- runs in from the URL to the media title reported by mpv.

local pane_id = os.getenv("ZELLIJ_PANE_ID")
local last_title = nil

local function rename_pane()
    if not pane_id then
        return
    end
    local title = mp.get_property("media-title")
    if not title or title == "" or title == last_title then
        return
    end
    last_title = title
    mp.command_native({
        name = "subprocess",
        args = { "zellij", "action", "rename-pane", "--pane-id", pane_id, title },
        playback_only = false,
        capture_stdout = true,
        capture_stderr = true,
    })
end

-- Fires when playback (re)starts; the last_title check skips repeats after seeks.
mp.register_event("playback-restart", rename_pane)
