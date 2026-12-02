# mpv-fish: play the audio of a multimedia URL with mpv in a stacked zellij pane.
#
# Project root, resolved through symlinks so the function still finds its Lua
# helper when this file is linked into ~/.config/fish/functions.
set -g __mpv_fish_root (path dirname (path dirname (path resolve (status filename))))

function mpv-fish --description 'Play the audio of a URL with mpv in a stacked zellij pane'
    if test (count $argv) -ne 1
        echo "Usage: mpv-fish <URL>" >&2
        return 2
    end
    set -l url $argv[1]

    if not set -q ZELLIJ
        echo "mpv-fish: must be run inside a zellij session" >&2
        return 1
    end

    for cmd in zellij mpv yt-dlp
        if not command -q $cmd
            echo "mpv-fish: required command not found: $cmd" >&2
            return 1
        end
    end

    set -l helper $__mpv_fish_root/lua/zellij-title.lua
    if not test -r $helper
        echo "mpv-fish: mpv helper not found: $helper" >&2
        return 1
    end

    # Note whether the "multimedia" tab exists before switching to it. (zellij
    # 0.46 prints the tab ID from go-to-tab-name --create even for an existing
    # tab, so its output cannot tell us whether the tab was created.)
    set -l tab_existed false
    if contains -- multimedia (zellij action query-tab-names)
        set tab_existed true
    end

    # Switch to the "multimedia" tab, creating it if it does not exist yet.
    zellij action go-to-tab-name --create multimedia >/dev/null
    or return

    # In a freshly created tab, replace its default shell pane with the player;
    # otherwise add the player to the tab's stack.
    set -l placement --stacked
    if test $tab_existed = false
        set placement --in-place --close-replaced-pane
    end

    # Pane named after the URL. The Lua helper renames it to the media title
    # once playback starts, so this function can return right away.
    zellij action new-pane $placement --name $url -- \
        mpv --no-video --script=$helper -- $url >/dev/null
end
