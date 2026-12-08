# Joining the server (Windows)

Our server runs **Valheim 1.0.32** with **ValheimPlus 10.4.1.0**. Your game has to match it exactly,
so you play from a *frozen* copy of Valheim: a copy outside your Steam library that Steam never
updates. Steam keeps its own copy up to date as usual; you just don't play that one.

You set this up once. It takes about 10 minutes.

## What you need

* Windows 10 or 11.
* Valheim on Steam, **at version 1.0.32**. Valheim's main menu shows the version in the bottom
  left corner. If it shows something newer, ask before going further.
* About 4 GB of free disk space.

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

## 3. Play

1. Start **Steam** (it has to be running).
2. Start Valheim from the **Valheim (ValheimPlus)** desktop shortcut. **Don't** use Steam's Play
   button, which starts Steam's copy.
3. Check the main menu: the bottom left corner should show **ValheimPlus 10.4.1.0 (Coreyeast)**.
4. Join the server with the address and password you were given.

You don't need to set up any ValheimPlus options. The server sends its settings when you join.

## When the server updates

When we move to a new Valheim or ValheimPlus version, you'll get a new release link. Then:

1. Delete `C:\Games\Valheim-1.0.32`.
2. Let Steam update Valheim (press Play in Steam once, then quit).
3. Run the setup again with the new release's script.

## Troubleshooting

* **The main menu doesn't show ValheimPlus.** You started Steam's copy, or `winhttp.dll` isn't next
  to `valheim.exe` in the frozen folder. Some antivirus programs remove `winhttp.dll`; if yours did,
  allow it and extract `WindowsClient.zip` again.
* **"Incompatible version" when joining.** Your game or mod version doesn't match the server's.
  Check both versions on the main menu.
* **The game starts Steam's copy anyway**, or Steam asks to update. `steam_appid.txt` is missing
  from the frozen folder, or Steam wasn't running when you started the game.
* **PowerShell says running scripts is disabled.** Use the exact command above. It allows this one
  script without changing your settings.
* **Windows protected your PC (SmartScreen).** Click **More info** → **Run anyway**. The script is
  [in this repository](tools/frozen-client/windows/Setup-ValheimFrozen.ps1) if you want to read it first.
