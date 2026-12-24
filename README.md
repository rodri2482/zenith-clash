# ZENITH CLASH

A free anime fighting game for Android, and the **screenpack** made for it. Both run on [Ikemen GO](https://github.com/ikemen-engine/Ikemen-GO).

> **Still in development.** Things change, break and get fixed. Read the [change log](CHANGELOG.md) before you update, and please [open an issue](../../issues) when something is wrong.

**[Try the menus in your browser](https://rodri2482.github.io/zenith-clash/)** (prototype) · **[Downloads](../../releases)** · **[Change log](CHANGELOG.md)** · **[Licence](LICENSE)**

![Main menu](images/menu.jpg)

## What is in the game

- 1 vs 1 and tag 2 vs 2, arcade, time attack, tournament, survival, training and watch mode
- **Missions**: 12 small challenges. **Crowd battle**: one fighter against an army
- **EVO** (change form), **SOUL BREAK**, an energy burst and a dodge behind the rival
- **How to play** in the battle menu: every move of the fighter you chose, its buttons, cost, damage and a moving preview
- A touch controller you can move and resize. Menus show only what they need
- **Update the game** from inside the game
- Automatic cooling: fewer effects when the phone gets hot or slow

## The screenpack

Use it, change it, put it in your own game. The [licence](LICENSE) allows it; what comes from other people is listed in [NOTICE.md](NOTICE.md).

| | |
|---|---|
| ![Fighter select](images/select.jpg) Fighter select with pixel faces | ![Versus](images/vs.jpg) Versus screen |
| ![How to play](images/howto.jpg) How to play | ![Missions](images/missions.jpg) Missions |
| ![Wiki](images/wiki.jpg) Wiki map | ![Roster](images/roster.jpg) Roster |
| ![Credits](images/credits.jpg) Creators | ![Update](images/update.jpg) Update and change log |
| ![Settings](images/settings.jpg) Settings | ![Result](images/result.jpg) Result |

### Install it in your own Ikemen GO

1. Get `zenith-clash-screenpack.zip` from [Downloads](../../releases) (or copy the folder [`screenpack/data/zenith`](screenpack/data/zenith)) and put `data/zenith` into the `data` folder of Ikemen GO **v1.0**.
2. Open `save/config.ini` and change these lines. Keep what is already there and add the new names:

   ```ini
   Motif  = data/zenith/system.def
   States = data/zenith/soul.zss, data/zenith/evo.zss, data/zenith/close.zss, data/zenith/escape.zss, data/functions.zss, ...
   Fx     = data/gofx/gofx.def, data/zenith/zfx.def
   ```
3. Add your fighters to `data/select.def` as always and start the game.

**Your own fighters** appear after the 61 that have pixel art here. They use their own portraits (sprites `9000,0` and `9000,1`). Fighters of the list that you do not have cannot be picked.

**Good to know**

- It is drawn for 16:9 in 1280x720 units and stays sharp at 1080p.
- The moving preview in *How to play*, the smart touch buttons and part of the automatic cooling need the engine inside the Zenith Clash app. On a normal Ikemen GO they are simply skipped.
- *Update the game* works in the Android app only.

### Change it

| File in `data/zenith` | What it does |
|---|---|
| `zenith.lua` | Menus, fighter select, stage select, versus. Colours are at the top, the list of modes is `local M` |
| `zfight.lua` | Life bars, round texts, combos, SOUL BREAK and everything drawn during a fight |
| `zpanel.lua`, `zhow.lua` | Pause, settings, and how to play |
| `zwiki.lua` | Wiki, about, credits, characters, roster |
| `zmission.lua` | Missions and crowd battle. A new mission is one line in the list |
| `zupdate.lua`, `zintro.lua` | Update screen and opening intro |
| `art.lua`, `*.sff` | Where every picture goes, and the pictures |
| `howto.lua` | The measured moves of each fighter |
| `soul.zss`, `evo.zss`, `close.zss`, `escape.zss` | Fight rules |

## Play on Android

You need a 64-bit phone with Android 5 or newer and OpenGL ES 3.2.

1. Download the APK from [Downloads](../../releases) and open it. Android asks if this source may install apps.
2. Start the game and allow access to files. The fighters are kept in a normal folder on the phone.
3. The game offers to download the game files, or asks where your copy is.

New versions: **main menu > UPDATE**. Only the parts that changed are downloaded, each one is checked, and your records and settings stay.

If the files are not on this page yet, the game tells you so. They follow as development goes on.

## Thank you

This game stands on the work of many fighter creators. Their names, pictures and channels are in the game under **WIKI > CREDITS**, and in [NOTICE.md](NOTICE.md). If your work is here and you want it credited differently or removed, open an issue and it will be done.

Zenith Clash is a free fan project. It is not connected to or approved by the owners of the characters.
