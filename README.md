# 🎮 Black Ops with split-screen

With this, two people can play Black Ops on the same computer.
The screen splits in two: one half for each player. 🧑‍🤝‍🧑

---

## ✋ Before you start

You need 3 things:

1. 💻 A computer with Windows.
2. 🕹️ **Call of Duty: Black Ops** installed on **Steam**.
3. 🎮🎮 Two controllers (Xbox controllers are the easiest).

Got all 3? Let's go! 🚀

---

## 📦 Step 1: get the box

1. Press the green **Code** button up here.
2. Press **Download ZIP**.
3. A file downloads. It is a closed box. 📦

## 📂 Step 2: open the box

1. Find the file you downloaded (it is in your **Downloads** folder).
2. Click it with the **right** mouse button. 🖱️
3. Press **Extract All**.
4. Press **Extract**.
5. A new folder opens. The box is open! 🎉

## 🪄 Step 3: press the magic button

1. In the folder, find the file called **install** (it has a gear ⚙️).
2. Click it **two times**.
3. If a blue screen says "Windows protected your PC":
   press **More info**, then **Run anyway**.
4. A black window opens and writes lots of things. Let it work. ⏳
5. If it asks to close Steam, press the **Y** key and then **Enter**.
6. When you see **"Pronto"** in green ✅ (it means "done"), press any key. The window closes.

## 🎮 Step 4: plug in the controllers

1. Plug **both controllers** into the computer.
2. The first controller is **player 1**. The second one is **player 2**.

## ▶️ Step 5: open the game

1. Look at your **Desktop** (the screen with the icons).
2. There is a new icon: a skull 💀 with a little red dot 🔴.
3. Click **Black Ops Zumbis** 🧟 (zombies) or **Black Ops Multiplayer** 🔫 two times.
4. The first time, Windows asks if the game can use the internet. Press **Allow**.

## 🧑‍🤝‍🧑 Step 6: play together

1. In the game menu, choose **SPLIT SCREEN**.
2. Choose a map.
3. The screen splits in two. Each player plays on their half. 🎉

**Have fun!** 🥳

---

## 🆘 Something went wrong?

- **The controller does not work?**
  Open the game with the Desktop icon (it opens through Steam).
  In Steam, go to **Settings → Controller** and turn on your kind of controller.
- **It can't find the game?**
  Install Black Ops on Steam first, then do **Step 3** again.
- **New monitor or new computer?**
  Do **Step 3** again. It fixes everything by itself.
- **Want to remove everything?**
  Click **uninstall** 🧹 two times. Your Steam game is not deleted.

---

## 🌍 Play with someone in another house

1. Both of you do **Steps 1 to 3**, each on your own computer.
2. One opens the game and chooses **HOST MATCH** (they throw the party). 🏠
3. The other opens the game, chooses **SERVER BROWSER** and joins the party. 🚪
4. You both need **the same box** (the same download).

**Using the same Steam account on both computers?**
On one of them, open the game from **Start menu → Black Ops (OpenBLOPS)**, not from the Desktop icon.
Steam lets only one computer at a time open a game with the same account. 😉

---

<details>
<summary>🧑‍🔧 For grown-ups: technical details</summary>

- Installs [OpenBLOPS-NX](https://github.com/HDErick/OpenBLOPS-NX) (native Black Ops 1, GPL-3.0) to
  `%LOCALAPPDATA%\OpenBLOPS-BO1`. The `main` and `zone` folders are links to the game folder, which is never copied or changed.
- Fullscreen at the primary monitor's resolution and refresh rate, FPS capped to the refresh rate. To choose:
  `install.ps1 -Resolution 2560x1440 -Refresh 144`. Game in another folder: `-GameDir "D:\...\Call of Duty Black Ops"`.
  Leave Steam alone: `-NoSteam`.
- The split-screen icon and logo are generated at install time from the `BlackOps.exe` icon and the images Steam already
  has for the game. No game art is stored in this repository.
- Adds both executables to Steam as non-Steam games (capsule, logo, icon) and backs up `shortcuts.vdf` to `backup\`.
  Steam is closed and reopened for this.
- `uninstall.ps1` undoes everything and keeps `players\` (settings and progress) unless you pass `-RemoveSaves`.
- Split-screen works in zombies and multiplayer maps, not the campaign, and is experimental in OpenBLOPS. Online: HOST MATCH /
  SERVER BROWSER, or a LAN VPN (Radmin) and `connect <IP>:3074` in the console.
- `bin\` holds the compiled executables; `VERSION.txt` lists the commit and the SHA-256 of each. Everyone playing online
  together needs the same version. To rebuild: `build-from-source.ps1` (VS 2022 Build Tools with C++, git).
- The installer's messages are in Brazilian Portuguese.
- OpenBLOPS-NX is a community project with no affiliation with Activision. Black Ops is a trademark of Activision; each
  person needs their own copy of the game.

</details>
