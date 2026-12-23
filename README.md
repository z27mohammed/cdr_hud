# cdr_hud: free FiveM HUD for Qbox, QBCore and ESX
> **v1.0.0, free.** Made by Cedar Scripts. Support, feedback and bug reports: https://discord.gg/N7MJxzhPAS

A light, good-looking HUD that only *reads* your game: no money, items or server-side actions. One NUI loop, throttled updates, no `Wait(0)` spam.

<p><img src=".github/media/hud.png" width="49%" alt="HUD while driving"> <img src=".github/media/hud-arabic.png" width="49%" alt="HUD while driving, Arabic, right to left"></p>

*UI renders: English and Arabic.*

- **Frameworks:** Qbox, QBCore, ESX (auto-detected)
- **Languages:** English, Italiano, العربية (full RTL layout)
- **Dependencies:** [ox_lib](https://github.com/overextended/ox_lib) only. Everything else is optional and auto-detected.
- **License:** MIT, free

## Features
- **Player:** health, armor, hunger, thirst, stress (if your framework provides it), stamina, oxygen underwater, voice indicator with talking state, range level and radio (needs pma-voice or anything that fills `LocalPlayer.state.proximity`)
- **Vehicle:** speed (km/h or mph), fuel, gear (N / R / 1-8), seatbelt, engine health, optional harness flag
- **Compass:** heading tape with N/NE/E... in your language, street and area name
- **Own seatbelt:** toggle with `B` (rebindable in the FiveM key bindings). Client-side only: while buckled you can't open the door, and a soft chime reminds you when you drive unbuckled. Nothing is ever forced server-side.
- **Settings menu (`/hud`):** toggle every element, km/h <-> mph, scale 70-130%, accent colour, left/right layout. Saved on the player's own PC (client KVP). Optional per-character server storage.
- Auto-hide: armor/stress hide at 0, stamina while full, oxygen out of water, the HUD hides with the pause menu.
- Fuel auto-detected: ox_fuel statebag, LegacyFuel, ps-fuel, cdn-fuel, or the native fuel level.

## Install
**[Download cdr_hud.zip](https://github.com/z27mohammed/cdr_hud/releases/latest/download/cdr_hud.zip)** and unpack it.

1. Drop `cdr_hud` in your resources and `ensure cdr_hud` **after** your framework and ox_lib.
2. Language: `setr ox:locale "en"` (or `it`, `ar`) in server.cfg.
3. Turn off other HUD resources (qb-hud, esx_hud...) so they don't double up.
4. Optional: tweak `config.lua`, then use `/hud` in game.

## Config
`config.lua`: update intervals, default settings per element, auto-hide rules, compass street/zone, fuel source, seatbelt (key, exit block, warning speed, excluded vehicle classes), `PersistServerSide`.

## Server-side persistence (optional)
`Config.PersistServerSide = true` stores each player's HUD settings per character (citizenid / ESX identifier) in `data/settings.json` inside the resource. Input is validated and rate-limited. Off by default; the server is otherwise completely idle.

## For developers
Client exports:
```lua
exports.cdr_hud:OpenMenu()            -- open the settings menu
exports.cdr_hud:IsSeatbeltOn()        -- belt or harness
exports.cdr_hud:SetHarness(true)      -- show the harness flag (also counts as belted)
exports.cdr_hud:SetVisible(false)     -- hide the HUD (cinematic / photo mode)
```
State (client-local statebags): `LocalPlayer.state.seatbelt`, `LocalPlayer.state.harness`.

## More from Cedar Scripts
**HUD Pro** is the big version of this HUD: players drag every element where they want it, you publish a default layout for the whole server and lock what should stay put. 8 status styles, 7 speedometers, instruments for aircraft and boats. Players can import their settings from this free HUD. **[Drive with it in your browser](https://z27mohammed.github.io/cedar-demos/hud-pro/)**, nothing to install.

[![HUD Pro: seven speedometers, editor, status styles](.github/media/hud-pro.gif)](https://z27mohammed.github.io/cedar-demos/hud-pro/)

*3D render with the real interface. Click to drive with it in your browser.*

- **Free:** [cdr_loading](https://github.com/z27mohammed/cdr_loading), a loading screen you can play
- [HUD Pro](https://cedarscripts.gumroad.com/l/cdr-hud-pro), €19.99: HUD that players rearrange by dragging, with a server default and locks. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/hud-pro/)**
- [Cedar UI](https://cedarscripts.gumroad.com/l/cdr-ui), €19.99: notifications, menus, dialogs, progress and 8 skill checks in 6 themes. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/ui/)**
- [Cedar Arcade](https://cedarscripts.gumroad.com/l/cdr-arcade), €24.99: 8 original arcade games on cabinets you place, with tickets and tournaments. **[Play 2 of the games in your browser](https://z27mohammed.github.io/cedar-demos/arcade/)**
- [Excavation](https://cedarscripts.gumroad.com/l/cdr-excavation), €22.99: co-op archaeology job. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/excavation/)**
- [Paparazzi](https://cedarscripts.gumroad.com/l/cdr-paparazzi), €17.99: celebrity photo job. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/paparazzi/)**
- [Busking Pro](https://cedarscripts.gumroad.com/l/cdr-busking-pro), €7.99: bands, rhythm charts and a leaderboard for `cdr_busking`. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/busking/)**

Full store: https://cedarscripts.gumroad.com

## Support
Discord: https://discord.gg/N7MJxzhPAS (#support, #bug-reports). English, Italiano, العربية.
Made by Cedar Scripts.
