#!/bin/sh

# Helper script which tells Bolt how to launch RuneScape installed with Wine.

# Change the launch command for RS3 in Bolt to run this script.
# Example: /bin/sh /home/USERNAME/Games/RuneScape/Linux/launch-client-without-bottles.sh
# Note: This must be the fully qualified path. Bolt does not support "$HOME" or "~" as substitutes for the user's home directory.

# Whether or not the game should access beta servers.
# Change this accordingly if you wish to access normal servers (false) or beta servers (true).
# Note: If there is no ongoing beta, attempts to start the client will result in an error.
BETA=false

# The Wine prefix (the root directory of the Wine environment) where RuneScape is installed.
# Note: Change this if you wish to use a Wine prefix located elsewhere.
WINEPREFIX="$HOME/.wine"

# The Wine executable for the specified runner.
# Note: Change this if you wish to use a specific Wine executable.
WINE="/bin/wine"

# The RuneScape game client.
# Note: This assumes you did not change anything when installing "RuneScape-Setup.exe" with Wine.
RUNESCAPE_CLIENT="$WINEPREFIX/drive_c/Program Files/Jagex/RuneScape Launcher/RuneScape.exe"

# The config URI (determines if the game should access beta- or normal servers).
if [ "$BETA" = true ]; then
    CONFIG_URI="rs-launch://www.runescape.com/jav_config_beta.ws"
else
    CONFIG_URI="rs-launch://www.runescape.com/jav_config.ws"
fi

# Launches the game client.
# - Pass the Jagex authentication credential environment variables from Bolt (JX_DISPLAY_NAME is not necessary for authentication to work).
# - Specify the Wine prefix.
# - Run the RuneScape client, using the specified Wine runner, using the specified config URI.
JX_DISPLAY_NAME="$JX_DISPLAY_NAME" \
JX_CHARACTER_ID="$JX_CHARACTER_ID" \
JX_SESSION_ID="$JX_SESSION_ID" \
WINEPREFIX="$WINEPREFIX" \
"$WINE" "$RUNESCAPE_CLIENT" "--configURI" "$CONFIG_URI"
