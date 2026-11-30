# RuneScape on Linux (NVIDIA + Wayland, without Steam)

This is a guide for playing RuneScape (aka. "RuneScape 3") on Linux, specifically for computers with NVIDIA GPUs, running a [Wayland](https://wayland.freedesktop.org/) desktop, without needing to use Steam.

## Introduction

Playing RuneScape on Linux can be tricky, in large part because Jagex does not provide adequate support or maintenance for playing the game on Linux. The lackluster support has resulted in an increasing number of problems as the Linux ecosystem has evolved over time, particularly with the transition from x11 to Wayland. Several of these problems are specific to the combination of an NVIDIA GPU and a Wayland desktop.

The Jagex Launcher is not supported at Linux, which necessitates using a third-party alternative for authentication and character switching. For this, the [Bolt launcher](https://flathub.org/en/apps/com.adamcake.Bolt) can be used, it is free and open-source.

Bolt works very well, however it uses the Linux-native game client which defaults to CPU rendering on NVIDIA+Wayland systems, resulting in very poor performance. Attempts have been made to force the Linux-native game client to detect NVIDIA GPUs on Wayland, however this led to other problems including a memory leak which will eventually cause the computer to run out of memory.

A common solution is to play [RuneScape on Steam](https://store.steampowered.com/app/1343400/RuneScape/), using [Proton](https://en.wikipedia.org/wiki/Proton_(software)) to run the game. This solution works, but not everyone wishes to connect their Jagex account to a Steam account, and playing on multiple characters at the same time isn't trivial when playing through Steam. For these reasons, this guide will not make use of Steam.

## Remarks

- **May not be entirely safe for hardcore ironmen.** There exists an issue where the game client may very rarely lose connection to the server and be unable to reconnect, necessitating the client be closed and relaunched. This leaves the player character unresponsive, and if in a dangerous in-game situation, can result in death with no possibility for the player to intervene. The cause of this issue is currently unknown, though it happens fairly infrequently.
- If left running for several hours, the game may slowly reduce the speed of loading assets. This leads to slower asset load times when teleporting, and potential microstutters. To avoid this problem, simply restart the client so that it doesn't stay running for (roughly) more than 4-5 hours.
- This method requires using, and therefore also trusting, a third-party alternative to the Jagex Launcher.
- This method of running RuneScape on Linux is not compatible with Bolt plugins.
- Support for Alt1 or similar is untested and not guaranteed.
- On computers not using NVIDIA+Wayland, Bolt should work out-of-the-box and run its internal installation of RuneScape, without any performance issues, and without needing to install or use Bottles or Flatseal. Simply install Bolt with Flatpak, and the game should run as expected.
- This is intended for non-immutable Linux distributions. For immutable systems, additional work may be required to persist the changes to the system.
- This has only been tested on my own computer (KDE Plasma, Arch Linux, NVIDIA RTX 5080, `nvidia-open` GPU driver). This may not work on your computer.
- This is not the definitive way of getting the game to run on Linux, this is simply how I do it to make it run correctly on my computer.
- I am not affiliated with Jagex or with Bolt.

## Prerequisites

- A Jagex account
- A working Linux installation using Wayland
- Knowing how to install software using your Linux distribution's package manager
- An NVIDIA GPU with drivers installed and working

If you are unsure if your desktop is using Wayland, launch a terminal and run the following command:

```sh
echo $XDG_SESSION_TYPE
```

If you are using Wayland, it will say `wayland`.

## Installation guide

### Applications

- Install [Flatpak](https://flatpak.org/) with your Linux distribution's package manager. Flatpak is a cross-distribution package manager.
- Install the following Flatpaks:
    - [Bolt Launcher](https://flathub.org/en/apps/com.adamcake.Bolt) (third-party alternative to the Jagex Launcher)
        - `com.adamcake.Bolt`
    - [Bottles](https://flathub.org/en/apps/com.usebottles.bottles) (for managing [Wine](https://www.winehq.org/) environments to run Windows applications on Linux)
        - `com.usebottles.bottles`
    - [Flatseal](https://flathub.org/en/apps/com.github.tchx84.Flatseal) (for configuring Wine environments)
        - `com.github.tchx84.Flatseal`
- Notes
    - Once installed, these should appear in your application launcher. This may differ depending on your desktop environment or window manager. Alternatively, these can be launched from the terminal using `flatpak run FLATPAK_ID`
    - Depending on your system, you can either use graphical installers that support Flatpak (e.g. [Discover](https://apps.kde.org/discover/) from KDE), or you may need to use Flatpak's commandline.
    - If prompted to choose between "system" and "user", select "system" by entering `1`.
    - If prompted about permissions or additional dependencies, agree to do so.
    - As is always the case with software, it is strongly recommended that you install updates when they become available.

### Downloading the RuneScape installer

- Download the RuneScape game client (not the Jagex Launcher) installer for Windows
    - Download link: https://content.runescape.com/downloads/windows/RuneScape-Setup.exe
    - Note: This file used to be linked directly on https://www.runescape.com/download?force_test=control, but that is no longer the case.

###  Installing RuneScape using Bottles

Bolt will normally handle this on its own, however it will use the Linux-native game client. So the game client needs to be installed manually.

- Launch Bottles
- Create a new bottle ("+" button in the top-left corner)
    - Name: "RuneScape" (note: this is case sensitive)
    - Select "Gaming"
    - Make sure that the runner is set to UMU-Proton (if multiple versions are available, choose the latest)

![Bottles, creating a new bottle](assets/bottles-new-bottle.png)

- Click "Run Executable...", and select the `RuneScape-Setup.exe` file you downloaded
- Go through the installation process

![Launching the RuneScape installer with Bottles](assets/bottles-installing-runescape.png)

- Note: Do not change any options from their default values.

### Downloading the helper script

The helper script, `launch-client.sh`, tells Bolt how to launch the RuneScape game client you installed with Bottles, and passes your authentication IDs so the game will automatically sign into the character you've selected in Bolt.

The script is quite short, and as always, it is encouraged to read and understand the scripts you run on your system.

- Download the [`launch-client.sh`](launch-client.sh) script from this repository
- Save it to `$HOME/Games/RuneScape/Linux/`
    - Make sure to create the necessary directories
    - Note: If you did not name your bottle "RuneScape", open the script in a text editor and edit it accordingly
    - Note: `$HOME` is meant to be substituted for your Linux home directory, typically `/home/USERNAME`
    - Note: If you copy it to a different location, you will need to adjustments where the script is being referenced accordingly. This guide will mention when to do so.
- Note: If you're not sure if you did this correctly, launch a terminal and run the following script to validate that the script exists in the expected location:

```sh
[ -f "$HOME/Games/RuneScape/Linux/launch-client.sh" ] && echo "Script found" || echo "Script not found"
```

### Tweaking Bolt's flatpak

- Launch Flatseal
- Select "Bolt Launcher"
- Scroll down to "Filesystem"
    - Add a new entry under "Other files" with the text `~/Games/RuneScape/Linux/launch-client.sh`
        - This lets Bolt see the the `launch-client.sh` script
        - If you changed where `launch-client.sh` is located, make sure to change this accordingly
    - Add another new entry under "Other files" with the text `~/.var/app/com.usebottles.bottles/data/bottles/`
        - This lets Bolt launch Bottles' Wine executable

![Flatseal, showing the two added "Other files" entries](assets/flatseal-filesystem.png)

- Scroll down to "Session Bus"
    - Add a new entry under "Talks" with the text `org.freedesktop.Flatpak`
        - This lets Bolt launch processes outside of its Flatpak environment

![Flatseal, showing the added "Talks" entry](assets/flatseal-session-bus.png)

### Configuring Bolt

- Launch Bolt
- Sign into your Jagex account
    - Click "Login" in the top-right corner of the window, this will open a new window for authentication
        - This is the same login screen you see when you sign into your Jagex account on the Jagex Launcher
- Your account name will be visible in the top-right corner of the window
- Make sure "RS3" is selected from the top bar
- Click the settings button (round button with a cog icon)
- Select "RS3"
- Change the launch command to the following: `/bin/sh /home/USERNAME/Games/RuneScape/Linux/launch-client.sh`
    - Note: Make sure to change "USERNAME" to the username of your user on your Linux installation
        - This must be the fully qualified path. Bolt does not support `$HOME` or `~` as substitutes for the user's home directory
        - If you're not sure what your username is, launch a terminal window and run the command `whoami`
    - Note: This input field is fairly small, use the arrow keys to verify that this is the full text of the input field
- If you changed where `launch-client.sh` is located, make sure to change this accordingly
- Close the configuration menu

![Bolt launcher's configuration page, showing the custom launch command](assets/bolt-launch-command.png)

### Verifying that the game works correctly

- Using Bolt, select a character from the drop-down menu, and click "Play"
- The RuneScape splash screen should appear, followed by the game launching you into the lobby
- Launch the [developer console](https://runescape.wiki/w/Developer_console)
- The developer console contain some text, including "GPU Device" in green. This should say something similar to "NVIDIA GeForce RTX 5080/PCIe/SSE2" (specific to your GPU). In the bottom-right of the developer console, it should say "NXT-Windows-64 | OpenGL"

Example of the developer console with GPU rendering, running the Windows-native game client:

![RuneScape's developer console, showing the GPU being correctly detected, and running the Windows-native game client](assets/runescape-devconsole-correct.png)

- Note: If you wish to check your FPS using the `displayfps` command, make sure to fully log in. The lobby limits your FPS to 60. You might also need to change your "Foreground FPS" and "Background FPS" in the in-game graphics settings menu.

## Alternative installation (without Bottles, optionally without Flatpak)

While using Flatpak and Bottles makes the process of installing the Bolt launcher and the RuneScape game client easier, they are is not strictly necessary.

An alternative approach is to manually install the game client into a Wine prefix that you manually set up. If you also choose to install the Bolt Launcher without Flatpak (i.e. as a regular system package, such as the [`bolt-launcher`](https://aur.archlinux.org/packages/bolt-launcher) AUR package), this also removes the need for Flatpak and Flatseal. This approach might therefore be desireable if you wish to avoid Flatpak entirely.

This approach is also a bit more technical, as you will have to do more manual work, some of which will depend on your particular Linux distro. The steps are therefore more brief compared to the Bottles-based guide above. Make sure to also read the Bottles installation guide, as it goes into more details that might still be relevant.

### Installing Bolt and RuneScape

- Install Bolt, either with Flatpak or as a system package
- Download the RuneScape game client ([see above](#Downloading-the-RuneScape-installer))
- Install `RuneScape-Setup.exe` into your desired Wine prefix
  - `WINEPREFIX=path/to/wine/prefix wine path/to/RuneScape-Setup.exe`
  - Note: `path/to/wine/prefix` will depend on where you set it up

### Setting up the helper script

- Download the [`launch-client-without-bottles.sh`](launch-client-without-bottles.sh) script from this repository
- Save it to `$HOME/Games/RuneScape/Linux/`
    - Make sure to create the necessary directories
    - Note: `$HOME` is meant to be substituted for your Linux home directory, typically `/home/USERNAME`
    - Note: The save path is just a recommendation, but it is what this guide will assume.
- Note: If you're not sure if you did this correctly, launch a terminal and run the following script to validate that the script exists in the expected location:

```sh
[ -f "$HOME/Games/RuneScape/Linux/launch-client-without-bottles.sh" ] && echo "Script found" || echo "Script not found"
```

- If necessary, open the helper script in a text editor of your choosing, and make any modifications you might wish to make.
  - Change the value of `WINEPREFIX` if you wish to use a prefix located elsewhere.
  - Change the value of `WINE` if you wish to use a different Wine executable.

### Configuring Bolt

- Launch Bolt
- Sign into your Jagex account
    - Click "Login" in the top-right corner of the window, this will open a new window for authentication
        - This is the same login screen you see when you sign into your Jagex account on the Jagex Launcher
- Your account name will be visible in the top-right corner of the window
- Make sure "RS3" is selected from the top bar
- Click the settings button (round button with a cog icon)
- Select "RS3"
- Change the launch command to the following: `/bin/sh /home/USERNAME/Games/RuneScape/Linux/launch-client-without-bottles.sh`
    - Note: Make sure to change "USERNAME" to the username of your user on your Linux installation
        - This must be the fully qualified path. Bolt does not support `$HOME` or `~` as substitutes for the user's home directory
        - If you're not sure what your username is, launch a terminal window and run the command `whoami`
    - Note: This input field is fairly small, use the arrow keys to verify that this is the full text of the input field
- If you changed where `launch-client.sh` is located, make sure to change this accordingly
- Close the configuration menu

## Beta servers

To connect to a beta server, assuming one is currently active, open the helper script in a text editor, and replace `BETA=false` with `BETA=true`.

This variable toggles between the two assumed config URIs for normal- and beta servers.

The beta config URI can typically be found in newsposts regarding betas, as these newsposts tend to include links to configure the Jagex Launcher to use the necessary config URI.

Note: To connect to the normal servers, simply revert the change back so it once again says `BETA=false`.

## Troubleshooting

### Very poor performance (low FPS)

This is usually caused by the game not using your GPU, and instead using your CPU to render the game's graphics.

To verify that this is the case, launch the [developer console](https://runescape.wiki/w/Developer_console), and read the text in green that starts with "GPU Device". If this says "llvmpipe (LLVM 21.1.8, 256 bits)" or similar, it means the game is using your CPU instead of your GPU to render the game, which will result in very poor performance.

Also, check the text in the bottom-right corner of the developer console, and see if it reads "NXT-Linux | OpenGL".

If the above are true, the cause is likely that the launch command for Bolt has not been changed to point to `launch-client.sh`, and Bolt is therefore defaulting to running its internal (Linux-native) game client.

Example of the developer console with CPU rendering (`llvmpipe`), running the Linux-native game client:

![RuneScape's developer console, showing the GPU not being detected (fallback to llvmpipe), and running the Linux-native game client](assets/runescape-devconsole-incorrect.png)

To resolve this issue, change Bolt's launch command as specified in the installation guide.

### FPS capped at 60

This is usually related to Wine not being optimized/configured correctly for the game.

Verify that you are using Umu, and not regular Wine.

- Launch Bottles
- Click the "RuneScape" bottle
- Under "Options", click on "Settings"
- Under "Components", make sure the "Runner" is set to `UMU-Proton-9.0-4e` (or similar), and not `sys-wine-11.0` (or similar). Umu is the version of Proton that Bottles can utilize, which is better for running RuneScape than Proton without the need for Steam.

![Bottles settings page, showing "Umu" as the selected Runner](assets/bottles-settings-umu.png)

### The game does not launch when clicking "Play" in Bolt

This can be caused by a variety of things, and will require troubleshooting.

Start by launching Bolt from the terminal, using `flatpak run com.adamcake.Bolt`. This will let you see the console output, which may tell you what is going wrong.

If you are familiar with shell scripting on Linux, you can also try manual debugging by modifying `launch-client.sh` to, for example, echo variables to the console.
