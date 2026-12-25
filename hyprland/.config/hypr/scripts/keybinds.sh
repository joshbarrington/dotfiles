#!/usr/bin/env bash
# Show Hyprland's live keybinds in the Noctalia launcher. Type to filter;
# picking one just closes the list.

# List order: regexes matched against the bind descriptions, first match wins.
# Anything that matches nothing goes at the end.
order=(
    # Windows
    "^Close window" "^Focus (left|right|up|down)" "^Window switcher" "^Cycle to"
    "^Fullscreen" "^Maximize" "^Toggle floating"
    "^Move window (left|right|up|down)" "^Drag window" "^Resize window"
    "^Toggle split" "^Toggle scratchpad" "^Move window to scratchpad"
    "^Move window to workspace [0-9]+ on this monitor$"
    "^Move window to (next|previous) workspace" "^Move window to workspace"
    "^Move window to .*monitor" "^Kill a window"
    # Workspaces and monitors
    "^Go to workspace [0-9]+$" "^(Next|Previous) workspace" "^Next empty"
    "^Go to workspace" "^Focus monitor"
    # Apps and tools
    "^App launcher" "^Terminal" "^Browser" "^File manager" "^Clipboard"
    "^Screenshot region" "^Screenshot" "^Lock screen" "^Notifications"
    "^Control center" "^Text editor" "^Calculator" "^Emoji" "^Session menu"
    "^Color picker" "^System monitor" "^Noctalia settings" "^Wallpaper"
    "^Zoom" "^Show keybinds"
)

hyprctl binds -j | jq -r '
    ($ARGS.positional) as $order |
    def has_mod($bit): (.modmask / $bit | floor) % 2 == 1;
    def key_name:
        if .keycode >= 10 and .keycode <= 19 then (.keycode - 9) % 10 | tostring
        elif .keycode == 82 then "Keypad -"
        elif .keycode == 86 then "Keypad +"
        elif .keycode > 0 then "code:\(.keycode)"
        else {
            "mouse:272": "Left drag", "mouse:273": "Right drag",
            "mouse_up": "Scroll up", "mouse_down": "Scroll down",
            "period": ".", "Minus": "-", "Plus": "+"
        }[.key] // (.key | sub("^XF86"; ""))
        end;
    def rank: .description as $d
        | first(range($order | length) | select(. as $i | $d | test($order[$i])))
          // ($order | length);
    map(select(.has_description)) | sort_by(rank) | .[]
    | [ (if has_mod(64) then "Super" else empty end),
        (if has_mod(4) then "Ctrl" else empty end),
        (if has_mod(8) then "Alt" else empty end),
        (if has_mod(1) then "Shift" else empty end),
        key_name ] as $keys
    | "\(.description)  —  \($keys | join(" + "))"
' --args "${order[@]}" | noctalia dmenu --prompt "Keybinds" >/dev/null
