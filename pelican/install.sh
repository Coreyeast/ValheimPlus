#!/bin/bash
# Pelican egg install script: Valheim dedicated server, pinned BepInExPack_Valheim, pinned ValheimPlus.
#
# Runs on "Reinstall" and when the server is created. World saves (in .config/unity3d) and
# BepInEx/config are never touched. Variables come from the egg:
#   BEPINEX_VERSION        BepInExPack_Valheim version from Thunderstore, e.g. 5.4.2360
#   VPLUS_REPO             GitHub repo with ValheimPlus releases, e.g. Coreyeast/ValheimPlus
#   VPLUS_VERSION          ValheimPlus release tag, e.g. 10.4.1.0
#   EXPECTED_BUILDID       Steam build of the dedicated server the mods are pinned to
#   SRCDS_APPID            896660 (Valheim dedicated server)
#   SKIP_GAME_INSTALL      1 to leave the game files alone and only (re)install the mods
# SERVER_DIR defaults to /mnt/server, where Pelican mounts the server's files during install.

set -euo pipefail

SERVER_DIR="${SERVER_DIR:-/mnt/server}"
BEPINEX_VERSION="${BEPINEX_VERSION:-5.4.2360}"
VPLUS_REPO="${VPLUS_REPO:-Coreyeast/ValheimPlus}"
VPLUS_VERSION="${VPLUS_VERSION:-10.4.1.0}"
SRCDS_APPID="${SRCDS_APPID:-896660}"

section() { echo "-------------------------------------------------------"; echo "$1"; echo "-------------------------------------------------------"; }

if command -v apt >/dev/null 2>&1 && [ "$(id -u)" = "0" ]; then
    apt -y update
    apt -y --no-install-recommends --no-install-suggests install curl ca-certificates unzip
fi

mkdir -p "$SERVER_DIR"
cd "$SERVER_DIR"

# --- Game ----------------------------------------------------------------------------------------
if [ "${SKIP_GAME_INSTALL:-0}" != "1" ]; then
    section "Installing the Valheim dedicated server with SteamCMD"
    : "${STEAM_USER:=anonymous}"
    mkdir -p "$SERVER_DIR/steamcmd"
    curl -fsSL https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz | tar -xz -C "$SERVER_DIR/steamcmd"
    # SteamCMD fails otherwise for some reason, even running as root.
    chown -R root:root /mnt 2>/dev/null || true
    export HOME="$SERVER_DIR"
    # SteamCMD always installs Steam's current build. The startup check compares it with EXPECTED_BUILDID.
    "$SERVER_DIR/steamcmd/steamcmd.sh" +force_install_dir "$SERVER_DIR" +login "$STEAM_USER" ${STEAM_PASS:-} ${STEAM_AUTH:-} +app_update "$SRCDS_APPID" +quit
    mkdir -p "$SERVER_DIR/.steam/sdk32" "$SERVER_DIR/.steam/sdk64"
    cp -v "$SERVER_DIR/steamcmd/linux32/steamclient.so" "$SERVER_DIR/.steam/sdk32/steamclient.so"
    cp -v "$SERVER_DIR/steamcmd/linux64/steamclient.so" "$SERVER_DIR/.steam/sdk64/steamclient.so"
else
    section "Skipping the game install (SKIP_GAME_INSTALL=1)"
fi

installed_build=$(grep -oP '"buildid"\s+"\K[0-9]+' "$SERVER_DIR/steamapps/appmanifest_${SRCDS_APPID}.acf" 2>/dev/null || echo unknown)
echo "Installed Valheim dedicated server build: $installed_build"
if [ -n "${EXPECTED_BUILDID:-}" ] && [ "$installed_build" != "$EXPECTED_BUILDID" ]; then
    echo "WARNING: expected build $EXPECTED_BUILDID. Steam has a newer Valheim than ValheimPlus $VPLUS_VERSION was made for."
fi

# --- BepInEx -------------------------------------------------------------------------------------
section "Installing BepInExPack_Valheim $BEPINEX_VERSION"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/bepinex.zip" "https://thunderstore.io/package/download/denikson/BepInExPack_Valheim/${BEPINEX_VERSION}/"
unzip -q "$tmp/bepinex.zip" -d "$tmp/bepinex"
# Keep the server's own BepInEx settings if it already has them.
if [ -f "$SERVER_DIR/BepInEx/config/BepInEx.cfg" ]; then
    rm -f "$tmp/bepinex/BepInExPack_Valheim/BepInEx/config/BepInEx.cfg"
fi
cp -r "$tmp/bepinex/BepInExPack_Valheim/." "$SERVER_DIR/"
chmod +x "$SERVER_DIR/start_server_bepinex.sh" "$SERVER_DIR/start_game_bepinex.sh" 2>/dev/null || true
mkdir -p "$SERVER_DIR/BepInEx/plugins"

# --- ValheimPlus ---------------------------------------------------------------------------------
section "Installing ValheimPlus $VPLUS_VERSION from github.com/$VPLUS_REPO"
curl -fsSL -o "$tmp/ValheimPlus.dll" "https://github.com/${VPLUS_REPO}/releases/download/${VPLUS_VERSION}/ValheimPlus.dll"
# Remove any other copy (e.g. the renamed ValheimPlus<Owner>.dll) so only this version loads.
find "$SERVER_DIR/BepInEx/plugins" -maxdepth 2 -iname 'ValheimPlus*.dll' -delete
cp "$tmp/ValheimPlus.dll" "$SERVER_DIR/BepInEx/plugins/ValheimPlus.dll"
echo "$VPLUS_VERSION" > "$SERVER_DIR/BepInEx/plugins/ValheimPlus.version"

section "Installation completed: build $installed_build, BepInExPack $BEPINEX_VERSION, ValheimPlus $VPLUS_VERSION"
