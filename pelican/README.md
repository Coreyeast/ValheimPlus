# Pelican egg: Valheim + BepInEx + ValheimPlus, pinned

[`egg-valheim-plus-pinned.json`](egg-valheim-plus-pinned.json) runs a Valheim dedicated server
whose versions only change when you change them:

| What | How it's pinned |
|---|---|
| Valheim | `Auto Update` is `0`, so restarts never run SteamCMD. |
| BepInExPack_Valheim | `BepInEx Version` (default `5.4.2360`), installed on Reinstall. |
| ValheimPlus | `ValheimPlus Version` (default `10.4.1.0`), downloaded from this repo's GitHub release on Reinstall. |

On startup the console warns if the installed server build isn't `Expected Server Build`
(`27032955` is Valheim 1.0.32).

It's based on the [Valheim BepInEx egg](https://github.com/pelican-eggs/games-steamcmd/tree/main/valheim/valheim_bepinex)
and uses the same Docker image, startup command and settings (server name, world, password,
crossplay, backups). The host's OS doesn't matter: everything runs in that image.

## Install the egg

1. In the Pelican admin area, go to **Eggs** → **Import**.
2. Upload `egg-valheim-plus-pinned.json` (download it from GitHub with the **Raw** button),
   or import from this URL:
   `https://raw.githubusercontent.com/Coreyeast/ValheimPlus/main/pelican/egg-valheim-plus-pinned.json`

## Move an existing server to this egg

1. **Back up the server** (Backups tab, or download `.config/unity3d/IronGate/Valheim/` from Files).
2. Admin area → **Servers** → your server → **Egg** (or "Startup"): pick
   **Valheim BepInEx + ValheimPlus (pinned)**. Keep the Docker image it suggests.
3. Check the variables, which may reset to the egg's defaults when switching:
   `Server Name`, `World Name`, `Server Password`, `Public Server`, `Enable Crossplay`.
4. On the server's **Settings** page, click **Reinstall**. This installs BepInEx and ValheimPlus.
   It doesn't touch world saves or `BepInEx/config`. With `Skip Game Install` set to `1` it also
   leaves the game files alone.
5. Start the server. The console should show `Loading [Valheim Plus 10.4.1.0]` and no build warning.
6. ValheimPlus creates `BepInEx/config/org.bepinex.plugins.valheim_plus.cfg` on first start. Edit it
   in **Files**, then restart. With `[Server] serverSyncsConfig = true` (the default), players get
   these settings when they join.

## Updating later

Everyone (server and players) must move together: a player on another Valheim build can't join.

**New ValheimPlus release, same Valheim:**
1. Set `ValheimPlus Version` to the new tag, and `Skip Game Install` to `1`.
2. Reinstall, then start. Players install the same release.

**New Valheim version:**
1. Wait for a ValheimPlus release that supports it.
2. Back up the server.
3. Set `ValheimPlus Version`, `BepInEx Version` and `Expected Server Build` to the values in that
   release's notes. Set `Auto Update` to `1` and `Skip Game Install` to `0`.
4. Reinstall (or just restart, which updates Valheim with Auto Update on), then set `Auto Update`
   back to `0`.
5. Players redo [FRIENDS_SETUP.md](../FRIENDS_SETUP.md) with the new release.

## Editing the egg

The install script lives in [`install.sh`](install.sh). After changing it, or the pinned versions
in [`build_egg.py`](build_egg.py), regenerate the egg and re-import it:

```
python3 pelican/build_egg.py
```

To test the mod part of the install script without SteamCMD:

```
SERVER_DIR=/tmp/egg-test SKIP_GAME_INSTALL=1 bash pelican/install.sh
```
