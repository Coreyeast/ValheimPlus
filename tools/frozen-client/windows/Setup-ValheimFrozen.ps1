<#
.SYNOPSIS
    Makes a frozen copy of Valheim that Steam never updates, with BepInEx and ValheimPlus installed.

.DESCRIPTION
    Copies Valheim out of the Steam library into its own folder, installs the ValheimPlus release
    (BepInExPack and ValheimPlus) into that copy, and puts a shortcut on the desktop. Start the game
    from that shortcut, with Steam running. Steam keeps updating its own copy, which you don't use.

    Running it again keeps the copy and reinstalls the mod files, e.g. to move to a new ValheimPlus
    release with -Version.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\Setup-ValheimFrozen.ps1
#>
param(
    # Where the frozen copy goes.
    [string]$Destination = "$env:SystemDrive\Games\Valheim-1.0.32",
    # ValheimPlus release tag to install.
    [string]$Version = "10.4.1.0",
    # GitHub repository the release comes from.
    [string]$Repo = "Coreyeast/ValheimPlus",
    # Steam build of Valheim this release is for (1.0.32). Steam's build ID is the same on every platform.
    [string]$ExpectedBuildId = "27032906",
    # Copy the game even if Steam's copy is a different build.
    [switch]$SkipBuildCheck
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue" # Invoke-WebRequest is very slow with the progress bar.
$AppId = "892970"

function Write-Step($Text) { Write-Host "==> $Text" -ForegroundColor Cyan }
function Stop-Setup($Text) { Write-Host "ERROR: $Text" -ForegroundColor Red; exit 1 }

# --- Find Steam's Valheim ---------------------------------------------------------------------
Write-Step "Looking for Valheim in your Steam libraries"
$steamPath = $null
foreach ($key in "HKCU:\Software\Valve\Steam", "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam", "HKLM:\SOFTWARE\Valve\Steam") {
    $props = Get-ItemProperty -Path $key -ErrorAction SilentlyContinue
    if ($props.SteamPath) { $steamPath = $props.SteamPath; break }
    if ($props.InstallPath) { $steamPath = $props.InstallPath; break }
}
if (-not $steamPath) { Stop-Setup "Steam doesn't seem to be installed." }
$steamPath = $steamPath -replace "/", "\"

$libraries = @($steamPath)
$libraryFile = Join-Path $steamPath "steamapps\libraryfolders.vdf"
if (Test-Path $libraryFile) {
    foreach ($match in [regex]::Matches((Get-Content $libraryFile -Raw), '"path"\s+"([^"]+)"')) {
        $libraries += $match.Groups[1].Value -replace "\\\\", "\"
    }
}

$source = $null
$manifest = $null
foreach ($library in ($libraries | Select-Object -Unique)) {
    $candidate = Join-Path $library "steamapps\common\Valheim"
    if (Test-Path (Join-Path $candidate "valheim.exe")) {
        $source = $candidate
        $manifest = Join-Path $library "steamapps\appmanifest_$AppId.acf"
        break
    }
}
if (-not $source) { Stop-Setup "Valheim isn't installed through Steam. Install it, start it once, then run this again." }
Write-Host "    Found $source"

# --- Make the frozen copy ----------------------------------------------------------------------
if (Test-Path (Join-Path $Destination "valheim.exe")) {
    Write-Step "Frozen copy already at $Destination, keeping it"
} else {
    if (-not $SkipBuildCheck) {
        $buildId = $null
        if ($manifest -and (Test-Path $manifest)) {
            $m = [regex]::Match((Get-Content $manifest -Raw), '"buildid"\s+"(\d+)"')
            if ($m.Success) { $buildId = $m.Groups[1].Value }
        }
        if ($buildId -ne $ExpectedBuildId) {
            Stop-Setup ("Steam's Valheim is build '$buildId', but this release is for build $ExpectedBuildId. " +
                "Steam has probably updated Valheim already. Ask the server owner which version to use " +
                "before freezing this one. To copy it anyway, run again with -SkipBuildCheck.")
        }
    }
    Write-Step "Copying Valheim to $Destination (a few GB, this takes a minute)"
    New-Item -ItemType Directory -Force -Path $Destination | Out-Null
    # Copy the plain game only: leave out mod loader files from any earlier manual install.
    robocopy $source $Destination /E /NFL /NDL /NJH /NJS /NP `
        /XD "BepInEx" "doorstop_libs" `
        /XF "winhttp.dll" "doorstop_config.ini" ".doorstop_version" "start_game_bepinex.sh" "start_server_bepinex.sh" "changelog.txt" | Out-Null
    if ($LASTEXITCODE -ge 8) { Stop-Setup "Copying the game failed (robocopy exit code $LASTEXITCODE)." }
    if (-not (Test-Path (Join-Path $Destination "valheim.exe"))) { Stop-Setup "The copy has no valheim.exe." }
}

# Lets the copy talk to Steam directly instead of asking Steam to start its own copy.
Set-Content -Path (Join-Path $Destination "steam_appid.txt") -Value $AppId -NoNewline -Encoding ascii

# --- Install BepInEx and ValheimPlus -----------------------------------------------------------
$zipUrl = "https://github.com/$Repo/releases/download/$Version/WindowsClient.zip"
$zipFile = Join-Path $env:TEMP "ValheimPlus-$Version-WindowsClient.zip"
Write-Step "Downloading ValheimPlus $Version"
try {
    Invoke-WebRequest -Uri $zipUrl -OutFile $zipFile -UseBasicParsing
} catch {
    Stop-Setup "Couldn't download $zipUrl. Check the version number and your internet connection."
}
Write-Step "Installing BepInEx and ValheimPlus into the copy"
# Your own settings in BepInEx\config are kept: the release only ships BepInEx.cfg.
Expand-Archive -Path $zipFile -DestinationPath $Destination -Force
Remove-Item $zipFile -Force
if (-not (Test-Path (Join-Path $Destination "BepInEx\plugins\ValheimPlus.dll"))) { Stop-Setup "ValheimPlus.dll is missing after installing." }

# --- Desktop shortcut ---------------------------------------------------------------------------
Write-Step "Creating the desktop shortcut"
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut((Join-Path ([Environment]::GetFolderPath("Desktop")) "Valheim (ValheimPlus).lnk"))
$shortcut.TargetPath = Join-Path $Destination "valheim.exe"
$shortcut.WorkingDirectory = $Destination
$shortcut.IconLocation = (Join-Path $Destination "valheim.exe") + ",0"
$shortcut.Description = "Frozen Valheim with ValheimPlus $Version"
$shortcut.Save()

Write-Host ""
Write-Host "Done." -ForegroundColor Green
Write-Host "  * Start Steam, then start Valheim with the 'Valheim (ValheimPlus)' shortcut on your desktop."
Write-Host "  * The title screen should show 'ValheimPlus $Version ($($Repo.Split('/')[0]))'."
Write-Host "  * Don't use Steam's Play button for Valheim: that starts Steam's copy, which may be a newer version."
