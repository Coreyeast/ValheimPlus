#!/bin/bash
# Runs a frozen copy of Valheim (a copy outside the Steam library, so Steam never updates it),
# loading BepInEx from an r2modman profile when r2modman started the launch.
#
# Install: copy to ~/.local/bin/valheim-frozen and make it executable, then set Valheim's
# Steam launch options to (one line, with your own home folder):
#     R2_WRAPPER="/home/you/.config/r2modmanPlus-local/Valheim/linux_wrapper.sh" /home/you/.local/bin/valheim-frozen %command%
# R2_WRAPPER is never used. r2modman only checks that the launch options mention its wrapper's
# path, and shows its Linux setup screen otherwise.
# r2modman's "Start modded" then runs the frozen copy with the selected profile, and "Start vanilla"
# or Steam's Play button run the frozen copy without mods. Steam may still update its own copy,
# which is never run.
#
# Settings (environment variables, or edit the defaults below):
#   VALHEIM_FROZEN_DIR    folder of the frozen copy (holds valheim.x86_64)
#   R2MODMAN_VALHEIM_DIR  r2modman's Valheim folder (holds profiles/)

GAME_DIR="${VALHEIM_FROZEN_DIR:-/mnt/SSD_Games/Valheim-1.0.32}"
R2_DIR="${R2MODMAN_VALHEIM_DIR:-$HOME/.config/r2modmanPlus-local/Valheim}"
LOG_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/valheim-frozen"
mkdir -p "$LOG_DIR"
# Only the launcher's own lines go to its log; the game gets the original output back below.
exec 3>&1 4>&2 >>"$LOG_DIR/launch.log" 2>&1
echo "=== $(date '+%F %T') launch: $*"

if [ ! -x "$GAME_DIR/valheim.x86_64" ]; then
    echo "No frozen Valheim at '$GAME_DIR'."
    command -v notify-send >/dev/null && notify-send "Valheim" "No frozen Valheim copy at $GAME_DIR"
    exit 1
fi

# Split Steam's %command% into: Steam's wrappers, the game it would run, and the game's arguments.
prefix=()
rest=()
found=0
for arg in "$@"; do
    if [ $found -eq 0 ]; then
        case "$arg" in
            */valheim.x86_64|valheim.x86_64) found=1 ;;
            *) prefix+=("$arg") ;;
        esac
    else
        rest+=("$arg")
    fi
done
# Not started through Steam (no game path in the arguments): everything is a game argument.
if [ $found -eq 0 ]; then
    rest=("${prefix[@]}")
    prefix=()
fi

# Pull out r2modman's profile; its other arguments (doorstop settings) pass through.
profile=""
game_args=()
i=0
while [ $i -lt ${#rest[@]} ]; do
    if [ "${rest[$i]}" = "--r2profile" ]; then
        profile="${rest[$((i + 1))]}"
        i=$((i + 2))
    else
        game_args+=("${rest[$i]}")
        i=$((i + 1))
    fi
done

cd "$GAME_DIR" || exit 1
export SteamAppId=892970 SteamGameId=892970

if [ -n "$profile" ]; then
    start_script="$R2_DIR/profiles/$profile/start_game_bepinex.sh"
    if [ ! -x "$start_script" ]; then
        echo "r2modman profile '$profile' has no executable start_game_bepinex.sh at '$start_script'."
        exit 1
    fi
    echo "modded: profile '$profile', game '$GAME_DIR', args: ${game_args[*]}"
    exec 1>&3 2>&4 3>&- 4>&-
    exec "${prefix[@]}" "$start_script" "$GAME_DIR/valheim.x86_64" "${game_args[@]}"
fi

echo "vanilla: game '$GAME_DIR', args: ${game_args[*]}"
exec 1>&3 2>&4 3>&- 4>&-
exec "${prefix[@]}" "$GAME_DIR/valheim.x86_64" "${game_args[@]}"
