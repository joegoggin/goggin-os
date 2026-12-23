{
    config,
    lib,
    pkgs,
    ...
}:
let
    lua = lib.generators.mkLuaInline;
    toLua = lib.generators.toLua { };
    call = name: argument: lua "hl.${name}(${toLua argument})";
    callWithoutArgs = name: lua "hl.${name}()";
    bind = key: action: {
        _args = [
            key
            action
        ];
    };
    screenshotCursorSize = 32;
    cursor = config.goggin-os.theme.cursor;
    screenshotNotifications = config.services.swaync.enable;
    swayncClient = lib.getExe' config.services.swaync.package "swaync-client";
    imv = config.programs.imv;
    openScreenshot = imv.enable && imv.package != null;
    screenshotCursor =
        pkgs.runCommand "goggin-os-screenshot-cursor"
            {
                nativeBuildInputs = [
                    pkgs.librsvg
                    pkgs.xcursorgen
                ];
            }
            ''
                cat > crosshair.svg <<'SVG'
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
                  <path d="M16 6V26 M6 16H26" fill="none" stroke="${cursor.outline}" stroke-width="8" stroke-linecap="round"/>
                  <path d="M16 6V26 M6 16H26" fill="none" stroke="${cursor.fill}" stroke-width="4" stroke-linecap="round"/>
                </svg>
                SVG
                for scale in 1 2 3 4; do
                    size=$((${toString screenshotCursorSize} * scale))
                    rsvg-convert -w "$size" -h "$size" -o "crosshair-$size.png" crosshair.svg
                    hotspot=$((size / 2))
                    printf '%s %s %s crosshair-%s.png\n' "$size" "$hotspot" "$hotspot" "$size" >> crosshair.conf
                done
                mkdir -p "$out/share/icons/GogginOS-Screenshot/cursors"
                xcursorgen crosshair.conf "$out/share/icons/GogginOS-Screenshot/cursors/crosshair"
            '';
    screenshot = pkgs.writeShellApplication {
        name = "hyprland-screenshot";
        runtimeInputs =
            with pkgs;
            [
                coreutils
                grim
                slurp
                wl-clipboard
                xdg-user-dirs
            ]
            ++ lib.optional screenshotNotifications pkgs.libnotify;
        text = ''
            if ! geometry=$(XCURSOR_PATH=${screenshotCursor}/share/icons \
                XCURSOR_THEME=GogginOS-Screenshot XCURSOR_SIZE=${toString screenshotCursorSize} slurp) || [[ -z $geometry ]]; then
                exit 0
            fi

            pictures=$(xdg-user-dir PICTURES)
            if [[ -z $pictures || $pictures == "$HOME" ]]; then
                pictures="$HOME/Pictures"
            fi
            directory="$pictures/Screenshots"
            mkdir -p -- "$directory"

            timestamp=$(date +%Y-%m-%d_%H-%M-%S)
            image=$(mktemp -- "$directory/Screenshot-$timestamp-XXXXXX.png")
            trap 'rm -f -- "$image"' EXIT
            grim -g "$geometry" "$image"
            trap - EXIT

            clipboard_status=0
            wl-copy --type image/png < "$image" || clipboard_status=$?
        ''
        + lib.optionalString screenshotNotifications ''

            notify_args=(--app-name=Screenshot --expire-time=8000
                --hint=boolean:transient:true --hint="string:image-path:$image")
        ''
        + lib.optionalString (screenshotNotifications && openScreenshot) ''
            if action=$(notify-send "''${notify_args[@]}" --action=default=Open "Screenshot saved") &&
                [[ $action == default && -f $image ]]; then
                ${lib.getExe imv.package} "$image" &
            fi
        ''
        + lib.optionalString (screenshotNotifications && !openScreenshot) ''
            notify-send "''${notify_args[@]}" "Screenshot saved" || true
        ''
        + ''
            exit "$clipboard_status"
        '';
    };
    volume = pkgs.writeShellApplication {
        name = "hyprland-volume";
        runtimeInputs = [
            pkgs.wireplumber
            pkgs.util-linux
            config.services.swayosd.package
        ];
        text = ''
            export LC_ALL=C
            exec 9>"$XDG_RUNTIME_DIR/hyprland-volume.lock"
            flock 9

            sink=@DEFAULT_AUDIO_SINK@
            case "$1" in
                up) wpctl set-volume --limit 1.0 "$sink" 5%+ ;;
                down) wpctl set-volume --limit 1.0 "$sink" 5%- ;;
                mute) wpctl set-mute "$sink" toggle ;;
                *) exit 2 ;;
            esac

            status=$(wpctl get-volume "$sink")
            [[ $status =~ ^Volume:[[:space:]]([0-9]+)\.([0-9]{2})([[:space:]]\[MUTED\])?$ ]] || exit 1
            percent=$((10#''${BASH_REMATCH[1]} * 100 + 10#''${BASH_REMATCH[2]}))
            percent=$((percent > 100 ? 100 : percent))
            printf -v progress '%d.%02d' "$((percent / 100))" "$((percent % 100))"
            label="$percent%"
            icon="sink-volume-high-symbolic"
            if [[ -n ''${BASH_REMATCH[3]} ]]; then
                label=Muted
                icon="sink-volume-muted-symbolic"
                progress=0.0
            fi
            swayosd-client --custom-progress "$progress" --custom-progress-text "$label" --custom-icon "$icon"
        '';
    };
    volumeBind = key: action: repeating: {
        _args = [
            key
            (call "dsp.exec_cmd" "${lib.getExe volume} ${action}")
            { inherit repeating; }
        ];
    };
in
{
    wayland.windowManager.hyprland.settings.bind = [
        (bind "Print" (call "dsp.exec_cmd" (lib.getExe screenshot)))
        (volumeBind "XF86AudioRaiseVolume" "up" true)
        (volumeBind "XF86AudioLowerVolume" "down" true)
        (volumeBind "XF86AudioMute" "mute" false)
        (bind "ALT + Return" (call "dsp.exec_cmd" "ghostty"))
        (bind "ALT + Space" (call "dsp.exec_cmd" "fuzzel"))
        (bind "ALT + V" (call "dsp.exec_cmd" "vivaldi"))
        (bind "SUPER + Q" (callWithoutArgs "dsp.window.close"))
        (bind "ALT + SHIFT + C" (callWithoutArgs "dsp.window.close"))
        (bind "SUPER + SHIFT + E" (call "dsp.exec_cmd" "uwsm stop"))
        (bind "SUPER + V" (call "dsp.window.float" { action = "toggle"; }))
        {
            _args = [
                "SUPER + mouse:272"
                (callWithoutArgs "dsp.window.drag")
                { mouse = true; }
            ];
        }
        {
            _args = [
                "SUPER + mouse:273"
                (callWithoutArgs "dsp.window.resize")
                { mouse = true; }
            ];
        }
    ]
    ++ lib.optionals (config.services.swaync.enable && config.services.swaync.package != null) [
        (bind "SUPER + O" (
            call "dsp.exec_cmd" "${lib.getExe pkgs.python3} ${./open-notification.py} ${swayncClient}"
        ))
        (bind "SUPER + D" (call "dsp.exec_cmd" "${swayncClient} --skip-wait --close-latest"))
    ]
    ++ lib.concatLists (
        lib.mapAttrsToList
            (key: direction: [
                (bind "ALT + ${key}" (call "dsp.focus" { inherit direction; }))
                (bind "ALT + SHIFT + ${key}" (call "dsp.window.move" { inherit direction; }))
            ])
            {
                H = "left";
                J = "down";
                K = "up";
                L = "right";
            }
    );
}
