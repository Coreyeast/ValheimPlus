# Contributing to ValheimPlus

## How to setup your environment for V+ development
How to setup the development environment to compile ValheimPlus yourself. This works on Windows, Linux and macOS.

1. Install the [.NET SDK](https://dotnet.microsoft.com/download) 8.0 or newer (on Fedora: `sudo dnf install dotnet-sdk-8.0`).
1. Install the [BepInEx for Valheim package](https://valheim.thunderstore.io/package/denikson/BepInExPack_Valheim/) (version `5.4.2360`) into your Valheim folder, or run `bin/setup_dev_env.sh`, which does it for you.
1. Set the `VALHEIM_INSTALL` environment variable to your Valheim folder (the one holding `valheim_Data`).
   - Linux/macOS: add `export VALHEIM_INSTALL="/path/to/steamapps/common/Valheim"` to `~/.bashrc`
   - Windows: `setx VALHEIM_INSTALL "C:\Program Files\Steam\steamapps\common\Valheim" /M`
1. Build: `dotnet build ValheimPlus/ValheimPlus.csproj -c Release`
   - The game's `assembly_*.dll` files are publicized during the build, so private game members can be used. No separate publicizer tool is needed.
   - The plugin is copied to `$VALHEIM_INSTALL/BepInEx/plugins`. To also copy it to a dedicated server, set `VALHEIM_SERVER_PLUGINS` to that server's `BepInEx/plugins` folder.
1. On Linux, start the game with BepInEx through `start_game_bepinex.sh` (Steam launch options: `./start_game_bepinex.sh %command%`), and a dedicated server through `start_server_bepinex.sh`.

## V+ Conventions
### C#
1. Please add all `Patch`ed methods to the file named for the type being patched. So if we patch a class type named `Humanoid`, add that patch to the `GameClasses/Humanoid.cs` file.
1. Patch naming convention update
   - Any new classes for patches will follow the following naming convention. Please make sure future classes are named appropriately. The objective is to simplify and avoid clashes of method patching and a potential refactor in the future. 

   ```csharp
   // File of patch == GameClass.cs file
 
   Class structure:
   [HarmonyPatch(typeof(GameClass), "MethodName")]
   {modifiers} class GameClass_MethodName_Patch
   {
     bool Prefix...
     void Postfix...
     // Etc...
   }
   ```
   - If you are planning to do a Transpiler, replace "Patch" with "Transpiler"
1. Please add a `///<summary>` above every patched method and add comments to parts of code that is more that just a simple assignment
1. Try to avoid using "magic strings/numbers" if possible, use class-defined `const`s especially if using the value more than once
1. Always try avoid returning `false` in a `Prefix()` method if possible. This will not only skip the original method but also other `Prefix`s and breaks compatibility with other mods. If you need to return `false` please include your reasoning as a comment in the code.

### Configuration .cfg
1. Add new configurations to the configuration class in `Configurations/Sections/`, binding them with the game's own default. The `.cfg` file is generated from those bindings, so it does not need editing.
   - It is easy to forget test values in your code when you make a PR. Please double check your default values when creating a PR
   - It is recommended when testing to test value inline with your code instead of altering the values on the .cfg/class to prevent this issue. If an inline hardcoded value gets pushed, it's easier to spot this mistake than a inaccurate cfg setting.
1. Try to find an appropriate existing configuration section before adding a new one. Generally, if your configuration changes something related to the player, for example, then add it to the `[Player]` section. Look at it from the perspective of a user who's looking for a specific configuration instead of the perspective of someone who's coding and looking for a class.
1. Check out our helpers in the /Utilities/ folder and use them where appropriate
1. For configuration modifiers that add a modification to the base value, always use a percentage configuration and use the `applyModifier()` utility.

## Making a Pull Request
1. Only make a pull request for finished work. Otherwise, if we pull the work down to test it and it doesn't work, we don't know if it's because it's unfinished or if there's an unintentional bug.
   - If you'd like a review on your work before something it's finished, send us a link to a compare via Discord or make a "Draft" PR.
1. If you want credit, add your credit to the `README.md` in your pull request if the work is more than a documentation update. We will not be able to track this ourselves and rely on you to add your preferred way of being credited.
