set fish_greeting ""

set -U -x XDG_CONFIG_HOME $HOME/.config
set -U -x nvm_default_version lts

# Homebrew bottles installed by `mise bootstrap packages`; mise tools take precedence
fish_add_path --global --move --append --path /opt/homebrew/bin /opt/homebrew/sbin

if type -q devbox
    devbox global shellenv --init-hook | source
end

set -U -x PKG_CONFIG_PATH $DEVBOX_PACKAGES_DIR/lib/pkgconfig

# uv, mise
fish_add_path "$HOME/.local/bin"

if status is-interactive
    mise activate fish | source

    if type -q bat
        alias cat bat
    end

    if type -q bgrep
        alias rg bgrep
    end

    if type -q eza
        alias ls 'eza --long --icons --classify --all --header --git --no-user --tree --level 1'
        alias ll ls
    end

    if type -q nvim
        alias vim nvim
    end

    if type -q lazygit
        alias lg lazygit
    end

    if type -q lazydocker
        alias ld lazydocker
    end

    if type -q helix
        alias hx helix
    end

    if type -q starship
        starship init fish | source
    end

    if type -q zoxide
        zoxide init fish | source
    end

    if type -q z
        alias cd z
    end

    if type -q opencode2
        alias opencode opencode2
    end
else if not string match -q "$HOME/.local/share/mise/installs/*" -- $PATH
    mise env -s fish | source
end

if type -q nvim
    set -U -x EDITOR nvim
end

if type -q yt-dlp
    function mp4
        argparse --strict-longopts --ignore-unknown 'q/quality=' h/help -- $argv
        or return

        if set -q _flag_help
            echo 'Usage: mp4 [-q HEIGHT | --quality HEIGHT] [yt-dlp options] URL'
            echo 'Quality: maximum video height (e.g. 480, 720, 1080), or best (default).'
            echo 'Use mp4 -F URL to list available formats and sizes.'
            return 0
        end

        set -l format_args
        if set -q _flag_quality; and test "$_flag_quality" != best
            if not string match -qr '^[1-9][0-9]*$' -- "$_flag_quality"
                echo 'mp4: quality must be a positive height (e.g. 480 or 720), or best' >&2
                return 2
            end
            set format_args -f "bv[height<=$_flag_quality]+ba/b[height<=$_flag_quality]"
        end

        # The PATH ffmpeg may exist yet be unrunnable (stale dylib
        # link), which yt-dlp reports as "ffmpeg is not installed" and
        # leaves a silent video + orphan audio. Verify before use.
        set -l ffmpeg_bin
        for candidate in (command -s ffmpeg 2>/dev/null)
            if test -x "$candidate" && "$candidate" -version >/dev/null 2>&1
                set ffmpeg_bin "$candidate"
                break
            end
        end

        if test -z "$ffmpeg_bin"
            echo "mp4: no working ffmpeg found (binary present but won't run?) — try `mise install --force conda:ffmpeg`, then retry" >&2
            return 1
        end

        set -l ffmpeg_dir (path dirname "$ffmpeg_bin")
        set -l js_runtime

        if type -q deno
            set js_runtime --js-runtimes deno
        else if type -q node
            set js_runtime --js-runtimes node
        end

        # yt-dlp skips files that already exist, so download into a fresh
        # directory and move results into place with a "#N " prefix on clashes.
        set -l out_dir "$HOME/youtube"
        mkdir -p "$out_dir"
        set -l tmp_dir (mktemp -d "$out_dir/.mp4.XXXXXX")
        or return

        yt-dlp \
            $js_runtime \
            --ffmpeg-location "$ffmpeg_dir" \
            -S "vcodec:h264,lang,quality,res,fps,hdr:12,acodec:aac" \
            --merge-output-format mp4 \
            --remux-video mp4 \
            --sponsorblock-remove sponsor \
            --extractor-args "youtube:player-client=default,-tv_simply" \
            -P "$tmp_dir" \
            -o "%(title)s.%(ext)s" \
            --remote-components ejs:github \
            $format_args \
            $argv
        set -l yt_status $status

        for file in $tmp_dir/*
            if not test -f "$file"; or string match -qr '\.(part|ytdl)$' -- "$file"
                continue
            end
            set -l name (path basename "$file")
            set -l dest "$out_dir/$name"
            set -l n 0
            while test -e "$dest"
                set n (math $n + 1)
                set dest "$out_dir/#$n $name"
            end
            mv -n "$file" "$dest"
            and echo "mp4: saved $dest"
        end
        rm -rf "$tmp_dir"
        return $yt_status
    end
end

function y
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    yazi $argv --cwd-file="$tmp"
    if set cwd (command cat -- "$tmp"); and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init2.fish 2>/dev/null || :

fish_add_path "/Users/divaltor/.bun/bin"

set -U -x DO_NOT_TRACK 1

set -U -x AMP_DISABLE_AMP_COAUTHOR_TRAILER 1

export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1
export DISABLE_TELEMETRY=1
export DISABLE_ERROR_REPORTING=1
export CLAUDE_CODE_AUTO_CONNECT_IDE=0

export T3CODE_TELEMETRY_ENABLED=false
export T3CODE_OTEL_SDK_DISABLED=true
