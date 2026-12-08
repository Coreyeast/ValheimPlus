# Joining the server (Windows)

Our server runs **Valheim 1.0.32** with **ValheimPlus 10.4.1.0**. Your game has to match it exactly,
so you play from a *frozen* copy of Valheim: a copy outside your Steam library that Steam never
updates. Steam keeps its own copy up to date as usual; you just don't play that one.

You set this up once. It takes about 15 minutes. You keep managing mods with **r2modman** as usual;
it just starts the frozen copy instead of Steam's.

## What you need

* Windows 10 or 11.
* Valheim on Steam, **at version 1.0.32**. Valheim's main menu shows the version in the bottom
  left corner. If it shows something newer, ask before going further.
* About 4 GB of free disk space.
* [r2modman](https://thunderstore.io/c/valheim/p/ebkr/r2modman/), with Valheim selected.
  (No r2modman? See [Without r2modman](#without-r2modman) at the end.)

## 1. Stop Steam from updating Valheim in the background

In Steam, right-click **Valheim** → **Properties** → **Updates**, and set
**Automatic Updates** to **Only update this game when I launch it**.

This only protects Steam's copy until you've made the frozen one. After that, it doesn't matter.

## 2. Make the frozen copy

Use the script (easiest), **or** do it by hand.

### With the script

1. Download [`Setup-ValheimFrozen.ps1`](https://github.com/Coreyeast/ValheimPlus/releases/download/10.4.1.0/Setup-ValheimFrozen.ps1)
   from the [10.4.1.0 release](https://github.com/Coreyeast/ValheimPlus/releases/tag/10.4.1.0).
   Save it in your **Downloads** folder.
2. Open the Start menu, type `powershell`, and open **Windows PowerShell**.
3. Paste this and press Enter:

   ```powershell
   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Setup-ValheimFrozen.ps1"
   ```

The script:

* finds Valheim in your Steam libraries and checks that it's version 1.0.32. If Steam has already
  updated it, the script stops and changes nothing.
* copies the game to `C:\Games\Valheim-1.0.32`.
* downloads ValheimPlus 10.4.1.0 from GitHub and installs it, with BepInEx, into that copy.
* puts a **Valheim (ValheimPlus)** shortcut on your desktop.

To use a different folder, add `-Destination "D:\Games\Valheim-1.0.32"` to the end of the command.

### By hand

1. In Steam, right-click **Valheim** → **Manage** → **Browse local files**. Copy everything in that
   folder to `C:\Games\Valheim-1.0.32`.
2. Download `WindowsClient.zip` from the [10.4.1.0 release](https://github.com/Coreyeast/ValheimPlus/releases/tag/10.4.1.0)
   and extract it into `C:\Games\Valheim-1.0.32`, so that `winhttp.dll` sits next to `valheim.exe`.
3. In `C:\Games\Valheim-1.0.32`, create a text file named `steam_appid.txt` containing only `892970`.
   (Check that Windows didn't name it `steam_appid.txt.txt`.)
4. Right-click `valheim.exe` → **Show more options** → **Send to** → **Desktop (create shortcut)**.

## 3. Point r2modman at the frozen copy

r2modman copies BepInEx's loader files (`winhttp.dll`, `doorstop_config.ini`) into the Valheim folder
set in its settings. Make that the frozen copy:

In r2modman: **Settings** → **Locations** → **Change Valheim directory**, and pick
`C:\Games\Valheim-1.0.32`.

## 4. Make Steam start the frozen copy

r2modman's **Start modded** asks Steam to start Valheim, so Steam needs to start the frozen copy
instead of its own. In Steam, right-click **Valheim** → **Properties** → **General**, and paste this
into **Launch Options**:

```
"C:\Games\Valheim-1.0.32\valheim.exe" %command%
```

(If you used `-Destination`, use that folder instead.)

## 5. Set up your r2modman profile

1. Uninstall or disable any other ValheimPlus (for example Grantapher's), and any mod the server
   owner hasn't asked for.
2. Make sure **BepInExPack_Valheim** is version **5.4.2360**. If r2modman offers to update it, don't.
3. Download **Thunderstore.zip** from the [10.4.1.0 release](https://github.com/Coreyeast/ValheimPlus/releases/tag/10.4.1.0).
4. In r2modman: **Settings** → **Import local mod**, and pick `Thunderstore.zip`. It appears as
   **ValheimPlus_Coreyeast**. Make sure it's enabled.

## 6. Play

1. Start **Steam** (it has to be running).
2. In r2modman, click **Start modded**.
3. Check the main menu: the bottom left corner should show **ValheimPlus 10.4.1.0 (Coreyeast)**.
4. Join the server with the address and password you were given.

You don't need to set up any ValheimPlus options. The server sends its settings when you join.

Steam's Play button also starts the frozen copy now, with the ValheimPlus the setup script put in
it, but not your other r2modman mods. The **Valheim (ValheimPlus)** desktop shortcut does the same.

## When the server updates

When we move to a new Valheim or ValheimPlus version, you'll get a new release link. Then:

1. Delete `C:\Games\Valheim-1.0.32`.
2. Clear Valheim's **Launch Options** in Steam, let Steam update Valheim (press Play once, then
   quit).
3. Run the setup again with the new release's script. The folder name includes the new Valheim
   version.
4. Redo steps 3 and 4 with the new folder, and in r2modman import the new release's
   `Thunderstore.zip` (and the BepInExPack version its notes give).

## Troubleshooting

* **The main menu doesn't show ValheimPlus.** Check the Launch Options (step 4) and r2modman's
  Valheim directory (step 3). `winhttp.dll` must be next to `valheim.exe` in the frozen folder:
  some antivirus programs remove it. If yours did, allow it and click **Start modded** again.
  If it still doesn't work, send the r2modman log (**Settings** → **Debugging** → **Copy log file
  contents to clipboard**). Meanwhile you can play with the desktop shortcut.
* **The main menu shows ValheimPlus but your other mods are missing.** You started the game from
  Steam or the shortcut. Use r2modman's **Start modded**.
* **"Incompatible version" when joining.** Your game or mod version doesn't match the server's.
  Check both versions on the main menu.
* **The game starts Steam's copy anyway**, or Steam asks to update. The Launch Options are missing,
  `steam_appid.txt` is missing from the frozen folder, or Steam wasn't running.
* **PowerShell says running scripts is disabled.** Use the exact command above. It allows this one
  script without changing your settings.
* **Windows protected your PC (SmartScreen).** Click **More info** → **Run anyway**. The script is
  [in this repository](tools/frozen-client/windows/Setup-ValheimFrozen.ps1) if you want to read it first.

## Without r2modman

Do steps 1 and 2, skip steps 3 to 5, and play with the **Valheim (ValheimPlus)** desktop shortcut,
with Steam running. Don't use Steam's Play button unless you've done step 4: it starts Steam's own
copy.
