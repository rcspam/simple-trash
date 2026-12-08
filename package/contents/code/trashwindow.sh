#!/bin/sh
# Helper for the trash widget: drives the Dolphin window the widget owns
# through KWin scripting. That window is kept out of the task bar, so the
# Dolphin task never sees it. Its KWin uuid is stored in $XDG_RUNTIME_DIR
# so it survives a plasmashell restart.
#
#   toggle        minimize the window if active, raise it otherwise;
#                 exit 3 when there is no such window (caller opens one)
#   adopt UUID    remember UUID and hide that window from the task bar
#   release       show the window in the task bar again so the widget can
#                 republish its icon geometry; prints the uuid, exit 3 if none

runtime="${XDG_RUNTIME_DIR:-/tmp}"
state="$runtime/org.rapha.trash.window"
uuid=$(cat "$state" 2>/dev/null)

window_exists() {
    [ -n "$uuid" ] && [ -n "$(qdbus6 org.kde.KWin /KWin org.kde.KWin.getWindowInfo "$uuid" 2>/dev/null)" ]
}

# Runs a KWin script; ours() returns the owned window or null.
run_kwin() {
    file=$(mktemp "$runtime/org.rapha.trash.XXXXXX.js") || exit 1
    cat > "$file" <<EOF
const UUID = "$uuid".replace(/[{}]/g, "").toLowerCase();
function ours() {
    for (const w of workspace.windowList()) {
        if (String(w.internalId).replace(/[{}]/g, "").toLowerCase() === UUID) {
            return w;
        }
    }
    return null;
}
const w = ours();
if (w) {
$1
}
EOF
    name="org.rapha.trash.$$"
    id=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$file" "$name")
    qdbus6 org.kde.KWin "/Scripting/Script$id" org.kde.kwin.Script.run
    # KWin loads the file asynchronously: unload a bit later.
    ( sleep 2; qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript "$name" >/dev/null; rm -f "$file" ) >/dev/null 2>&1 &
}

case "$1" in
toggle)
    if ! window_exists; then
        rm -f "$state"
        exit 3
    fi
    run_kwin '
    if (workspace.activeWindow === w && !w.minimized) {
        w.minimized = true;
    } else {
        w.minimized = false;
        workspace.activeWindow = w;
    }'
    ;;
adopt)
    uuid="$2"
    [ -n "$uuid" ] || exit 2
    printf '%s\n' "$uuid" > "$state"
    run_kwin '    w.skipTaskbar = true;'
    ;;
release)
    if ! window_exists; then
        rm -f "$state"
        exit 3
    fi
    printf '%s\n' "$uuid"
    run_kwin '    w.skipTaskbar = false;'
    ;;
*)
    exit 2
    ;;
esac
