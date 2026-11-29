# 🎮 Black Ops Split-Screen Kit

**English** · [Português (Brasil)](README.pt-BR.md)

**Local split-screen for Call of Duty: Black Ops on PC: two players, two controllers, one screen.**

The Xbox 360 version of Black Ops had split-screen; the PC version never did. This kit installs
[OpenBLOPS-NX](https://github.com/HDErick/OpenBLOPS-NX), a community rebuild of Black Ops that runs natively on Windows and
adds local split-screen, on top of the copy you already own on Steam.

A single installer sets up fullscreen at your monitor's resolution and refresh rate, adds the game to your Steam library
with its own icon and artwork, and creates Desktop and Start menu shortcuts.

```mermaid
flowchart LR
    A["📦 Download"] --> B["📂 Extract"] --> C["⚙️ Run install"] --> D["🎮 Connect 2 controllers"] --> E["🧟 Play"]
```

**Contents:** [Requirements](#-requirements) ·
[Install](#-1-download) ·
[Split-screen](#-6-start-split-screen) ·
[Troubleshooting](#-troubleshooting) ·
[Online play](#-online-play) ·
[Advanced](#-advanced)

---

## ✅ Requirements

1. 💻 **Windows 10 or 11.**
2. 🕹️ [**Call of Duty: Black Ops**](https://store.steampowered.com/app/42700/) installed through
   [**Steam**](https://store.steampowered.com/about/). Zombie map packs (DLC) are supported if you own them.
3. 🎮 **Two controllers.** Xbox controllers work out of the box:
   [how to connect one to a PC](https://support.xbox.com/en-US/help/hardware-network/controller/connect-xbox-wireless-controller-to-pc).

---

## 📦 1. Download

[**Download the kit (ZIP)**](https://github.com/murilomattioli/bo1-splitscreen-kit/archive/refs/heads/main.zip),
or use the green **Code** button at the top of this page → **Download ZIP**.

## 📂 2. Extract

1. Open your **Downloads** folder.
2. Right-click the ZIP file → **Extract All** → **Extract**.
3. The extracted folder opens.

Microsoft's guide, if needed: [Zip and unzip files](https://support.microsoft.com/en-us/windows/zip-and-unzip-files-8d28fa72-f2f9-712f-67df-f80cf89fd4e5).

## ⚙️ 3. Run the installer

1. Double-click **`install`** (the file with the gear icon).
2. If Windows shows *"Windows protected your PC"*, click **More info** → **Run anyway**.
   Windows shows this for files downloaded from the internet that are not signed by a known publisher.
3. A console window opens and shows each step.
4. If Steam is open, the installer asks to close it so it can save the library shortcuts. Press **`Y`**, then **`Enter`**.
   Steam reopens automatically.
5. When **"Pronto"** appears in green (Portuguese for *"done"*), press any key to close the window.

## 🎮 4. Connect the controllers

Connect **both controllers**. The first one is **player 1**, the second one is **player 2**.

## ▶️ 5. Launch the game

1. On your **Desktop**, open **Black Ops Zumbis** 🧟 (campaign and zombies) or **Black Ops Multiplayer** 🔫.
   The icon is the Black Ops skull with a small red badge.
2. The first time, Windows Firewall asks whether the game can use the network. Click **Allow**
   (needed for online play; local split-screen works either way).

Both games also appear in your **Steam library** with their own artwork.

## 👥 6. Start split-screen

1. In the game menu, select **SPLIT SCREEN**.
2. Pick a map.
3. The screen splits in two, one half per player.

> Split-screen is available in **zombies** and **multiplayer** maps, not in the campaign.
> It is marked as experimental in OpenBLOPS-NX.

---

## 🆘 Troubleshooting

<details>
<summary><b>🎮 A controller does not respond</b></summary>

- **Xbox controller:** try another USB port, or follow the
  [Xbox connection guide](https://support.xbox.com/en-US/help/hardware-network/controller/connect-xbox-wireless-controller-to-pc).
- **PlayStation, Switch or other controllers:** launch from the **Desktop** shortcut (it starts the game through Steam).
  In Steam, open **Settings → Controller** and enable support for your controller type. To remap buttons, right-click the
  game in your library → **Manage → Controller layout**, or press **`Shift`+`Tab`** in game.

</details>

<details>
<summary><b>🔍 The installer can't find the game</b></summary>

Make sure [Black Ops is installed through Steam](https://store.steampowered.com/app/42700/), then run the installer again.

If the game is in a custom folder, open **PowerShell** in the kit folder and point to it (adjust the path):

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -GameDir "D:\Games\Call of Duty Black Ops"
```

</details>

<details>
<summary><b>🖥️ Wrong resolution or refresh rate (or a new monitor)</b></summary>

Run the installer again; it reads the primary monitor each time.

To set a specific mode, open **PowerShell** in the kit folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Resolution 2560x1440 -Refresh 144
```

</details>

<details>
<summary><b>📁 Where is it installed?</b></summary>

Paste this into the File Explorer address bar:

```
%LOCALAPPDATA%\OpenBLOPS-BO1
```

</details>

<details>
<summary><b>🧹 Uninstall</b></summary>

Double-click **`uninstall`**. Your Steam copy of the game is not touched, and settings and progress are kept.

To also delete settings and progress:

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1 -RemoveSaves
```

</details>

---

## 🌍 Online play

Each player needs their own PC with the kit installed, and **everyone must use the same kit version**
(compare [`VERSION.txt`](VERSION.txt)).

1. The host selects **HOST MATCH** (multiplayer) or **HOST MATCH - ZOMBIES**, optionally with a password.
2. The others open **SERVER BROWSER** and join.

No port forwarding is needed: if a direct connection fails, the game falls back to a community relay.

**Can't find the match?** Connect directly over a virtual LAN such as [Radmin VPN](https://www.radmin-vpn.com/):

1. All players install Radmin VPN and join the same network.
2. The host starts a match.
3. The others open the in-game console with the **`` ` ``** / **`~`** key (below `Esc`) and enter the host's Radmin IP:

```
connect 26.0.0.1:3074
```

Replace `26.0.0.1` with the IP Radmin shows next to the host's name.

**Same Steam account on two PCs:** Steam lets only one computer at a time launch games from an account. On the second PC,
launch from **Start menu → Black Ops (OpenBLOPS)**, which starts the game directly instead of through Steam.

---

## 🔧 Advanced

<details>
<summary>What the installer does, options, and rebuilding from source</summary>

**What it does**

- Finds Black Ops in any Steam library (`appmanifest_42700.acf`) and installs to `%LOCALAPPDATA%\OpenBLOPS-BO1`.
  `main` and `zone` are junctions to the game folder, which is never copied or modified.
- Fullscreen at the primary monitor's resolution and refresh rate, with the FPS cap set to the refresh rate.
- Generates the split-screen icon and logo at install time from the `BlackOps.exe` icon and the artwork Steam already
  caches for the game. No game art is stored in this repository.
- Adds both executables to Steam as non-Steam games (capsule, hero, logo, icon) and backs up `shortcuts.vdf` to
  `backup\` first. Steam is closed and reopened for this.
- Start menu shortcuts launch directly; Desktop shortcuts launch through Steam (for Steam Input).
- Installer messages are in Brazilian Portuguese.

**Options**

| Option | Effect |
|---|---|
| `-GameDir "<path>"` | Use this game folder instead of searching Steam |
| `-InstallDir "<path>"` | Install location (default `%LOCALAPPDATA%\OpenBLOPS-BO1`) |
| `-Resolution 1920x1080` | Fullscreen resolution (default: primary monitor) |
| `-Refresh 165` | Refresh rate and FPS cap (default: primary monitor) |
| `-NoSteam` | Leave Steam untouched; Desktop shortcuts launch directly |
| `-Yes` | Close Steam without asking |

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -NoSteam -Yes
```

**Rebuilding the binaries**

`bin\` contains the compiled executables; [`VERSION.txt`](VERSION.txt) lists the upstream commit and the SHA-256 of each.
Rebuilding requires [Visual Studio 2022 Build Tools](https://visualstudio.microsoft.com/downloads/) with the C++ workload,
and git:

```powershell
powershell -ExecutionPolicy Bypass -File .\build-from-source.ps1
```

Add `-Commit <hash>` to build a different upstream commit. Everyone playing online together needs the same build.

**License and credits**

[OpenBLOPS-NX](https://github.com/HDErick/OpenBLOPS-NX) is licensed under GPL-3.0
([`bin/LICENSE-OpenBLOPS-GPL3.txt`](bin/LICENSE-OpenBLOPS-GPL3.txt)) and is a community project not affiliated with
Activision. Black Ops is a trademark of Activision; each player needs their own copy of the game.

</details>
