#!/bin/bash
# run from the ValheimPlus repo root dir

# Update this as necessary:
BEPINEXPACK_VALHEIM_VERSION="5.4.2360"

# Constants
TEMP_DIR="temp"

BEPINEXPACK_VALHEIM_DOWNLOAD_URL="https://gcdn.thunderstore.io/live/repository/packages/denikson-BepInExPack_Valheim-$BEPINEXPACK_VALHEIM_VERSION.zip"
BEPINEXPACK_VALHEIM_ZIP_FILE="$TEMP_DIR/denikson-BepInExPack_Valheim.zip"
BEPINEXPACK_VALHEIM_TEMP_DIR="$TEMP_DIR/denikson-BepInExPack_Valheim"
BEPINEXPACK_VALHEIM_CONTENT_DIR="$BEPINEXPACK_VALHEIM_TEMP_DIR/BepInExPack_Valheim"


YELLOW='\033[0;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

if [[ -z "$VALHEIM_INSTALL" ]]; then
    echo -e "${RED}The VALHEIM_INSTALL environment variable must be set.${NC}" 1>&2
    exit 1;
fi

echo "This will set up the ValheimPlus dev environment with the following options:"
echo -en "${YELLOW}"
echo "Valheim Install Location    = $VALHEIM_INSTALL"
echo "BepInExPack_Valheim version = $BEPINEXPACK_VALHEIM_VERSION"
echo -en "${NC}"
while true; do # todo flip to true
    read -p "Proceed? [y/n] " yn
    case $yn in
        [Yy]* ) break;;
        [Nn]* ) exit 1;;
        * ) echo "Please answer yes or no.";;
    esac
done

rm -rf "$TEMP_DIR"
mkdir "$TEMP_DIR"

# Create Bepinex bundle
curl -fso "$BEPINEXPACK_VALHEIM_ZIP_FILE" "$BEPINEXPACK_VALHEIM_DOWNLOAD_URL"
if [ $? -ne 0 ]; then
    echo -e "${RED}Couldn't download BepInExPack_Valheim version $BEPINEXPACK_VALHEIM_VERSION${NC}" 1>&2
    exit 1
fi

unzip -q "$BEPINEXPACK_VALHEIM_ZIP_FILE" -d "$BEPINEXPACK_VALHEIM_TEMP_DIR"
rm "$BEPINEXPACK_VALHEIM_ZIP_FILE"

# copy bepinex pack to valheim install
cp -r "$BEPINEXPACK_VALHEIM_CONTENT_DIR/." "$VALHEIM_INSTALL"
chmod +x "$VALHEIM_INSTALL/start_game_bepinex.sh" "$VALHEIM_INSTALL/start_server_bepinex.sh" 2>/dev/null
mkdir -p "$VALHEIM_INSTALL/BepInEx/plugins"

# Game assemblies are publicized during `dotnet build` (BepInEx.AssemblyPublicizer.MSBuild), so nothing more to do.
echo "BepInExPack_Valheim $BEPINEXPACK_VALHEIM_VERSION installed. Build with: dotnet build ValheimPlus/ValheimPlus.csproj"

rm -rf "$TEMP_DIR"
