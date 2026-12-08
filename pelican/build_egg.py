#!/usr/bin/env python3
"""Writes the pinned ValheimPlus egg for Pelican.

Usage:
    python3 pelican/build_egg.py --base <upstream egg.json>   # first time, from pelican-eggs' Valheim BepInEx egg
    python3 pelican/build_egg.py                              # after editing install.sh or the values below

The egg keeps the upstream egg's image, startup and server settings, and changes what gets
installed and updated:
  * AUTO_UPDATE defaults to 0, so a restart never updates Valheim.
  * BepInExPack_Valheim and ValheimPlus are pinned by version (BEPINEX_VERSION, VPLUS_VERSION).
  * Startup warns when the installed server build isn't EXPECTED_BUILDID.
"""
import argparse
import datetime
import json
import pathlib

HERE = pathlib.Path(__file__).resolve().parent
EGG = HERE / "egg-valheim-plus-pinned.json"
INSTALL_SCRIPT = HERE / "install.sh"

# Bump these with each release. EXPECTED_BUILDID is the dedicated server's Steam build ID
# (steamapps/appmanifest_896660.acf), which differs from the game client's.
PINS = {
    "BEPINEX_VERSION": "5.4.2360",
    "VPLUS_REPO": "Coreyeast/ValheimPlus",
    "VPLUS_VERSION": "10.4.1.0",
    "EXPECTED_BUILDID": "27032955",  # Valheim 1.0.32
}

BUILD_CHECK = (
    'grep -q "{{EXPECTED_BUILDID}}" steamapps/appmanifest_896660.acf || '
    'echo "WARNING: this Valheim server build is not {{EXPECTED_BUILDID}}, the build ValheimPlus '
    '{{VPLUS_VERSION}} is pinned to. Clients on another build cannot join."; '
)

NEW_VARIABLES = [
    {
        "name": "BepInExPack Version",
        "description": "BepInExPack_Valheim version from Thunderstore. Applied on Reinstall.",
        "env_variable": "BEPINEX_VERSION",
        "rules": "required|string|max:20",
    },
    {
        "name": "ValheimPlus Repository",
        "description": "GitHub repository (owner/name) the ValheimPlus release is downloaded from.",
        "env_variable": "VPLUS_REPO",
        "rules": "required|string|max:100",
    },
    {
        "name": "ValheimPlus Version",
        "description": "ValheimPlus release tag. Applied on Reinstall. Players need the same version.",
        "env_variable": "VPLUS_VERSION",
        "rules": "required|string|max:20",
    },
    {
        "name": "Expected Server Build",
        "description": "Steam build ID of the dedicated server that ValheimPlus is pinned to. Startup warns if the installed build differs.",
        "env_variable": "EXPECTED_BUILDID",
        "rules": "nullable|string|max:20",
    },
    {
        "name": "Skip Game Install",
        "description": "1 = Reinstall only refreshes BepInEx and ValheimPlus, and leaves the game files alone.",
        "env_variable": "SKIP_GAME_INSTALL",
        "default_value": "0",
        "rules": "required|boolean",
    },
]

DROP_VARIABLES = {"BEPINEX_URL", "V_MODPACK", "SRCDS_BETAID", "SRCDS_BETAPASS"}


def from_base(base: dict) -> dict:
    egg = dict(base)
    egg["_comment"] = "Based on the Valheim BepInEx egg from https://github.com/pelican-eggs/games-steamcmd (MIT)."
    egg["name"] = "Valheim BepInEx + ValheimPlus (pinned)"
    egg["author"] = "noreply@github.com"
    egg["description"] = (
        "Valheim dedicated server with BepInExPack_Valheim and ValheimPlus pinned to fixed versions. "
        "The game doesn't update on restart unless Auto Update is 1. "
        "Source: https://github.com/Coreyeast/ValheimPlus/tree/main/pelican"
    )
    egg["startup"] = BUILD_CHECK + base["startup"]
    variables = [v for v in base["variables"] if v["env_variable"] not in DROP_VARIABLES]
    for v in variables:
        if v["env_variable"] == "AUTO_UPDATE":
            v["default_value"] = "0"
            v["description"] = (
                "0 = never update Valheim on restart (keeps the version ValheimPlus is pinned to). "
                "1 = update to Steam's latest on every restart."
            )
    for nv in NEW_VARIABLES:
        variables.append({
            "name": nv["name"],
            "description": nv["description"],
            "env_variable": nv["env_variable"],
            "default_value": nv.get("default_value", PINS.get(nv["env_variable"], "")),
            "user_viewable": True,
            "user_editable": True,
            "rules": nv["rules"],
            "field_type": "text",
        })
    egg["variables"] = variables
    return egg


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--base", type=pathlib.Path, help="upstream egg JSON to start from")
    args = parser.parse_args()

    egg = from_base(json.loads(args.base.read_text())) if args.base else json.loads(EGG.read_text())
    for v in egg["variables"]:
        if v["env_variable"] in PINS:
            v["default_value"] = PINS[v["env_variable"]]
    egg["scripts"]["installation"]["script"] = INSTALL_SCRIPT.read_text()
    egg["scripts"]["installation"]["container"] = "ghcr.io/parkervcp/installers:debian"
    egg["scripts"]["installation"]["entrypoint"] = "bash"
    egg["exported_at"] = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S+00:00")
    EGG.write_text(json.dumps(egg, indent=4, ensure_ascii=False) + "\n")
    print(f"Wrote {EGG}")


if __name__ == "__main__":
    main()
