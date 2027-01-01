# cdr_hud: free FiveM HUD for Qbox, QBCore and ESX
> **v1.1.1, free.** Made by Cedar Scripts. Support, feedback and bug reports: https://discord.gg/N7MJxzhPAS

**[▶ Drive with it in your browser](https://z27mohammed.github.io/cedar-demos/hud/)**, nothing to install.

A light, good-looking HUD that only *reads* your game: no money, items or server-side actions. One NUI loop, throttled updates, no `Wait(0)` spam.

<p><a href="https://z27mohammed.github.io/cedar-demos/hud/"><img src=".github/media/hud.png" width="49%" alt="HUD while driving"></a> <a href="https://z27mohammed.github.io/cedar-demos/hud/ar/"><img src=".github/media/hud-arabic.png" width="49%" alt="HUD while driving, Arabic, right to left"></a></p>

*UI renders: English and Arabic. Click one to try it.*

**Want players to move every element themselves, or instruments for aircraft and boats?** That is HUD Pro, the paid big version: [compare the two](#this-hud-or-hud-pro) or [drive with it in your browser](https://z27mohammed.github.io/cedar-demos/hud-pro/).

- **Frameworks:** Qbox, QBCore, ESX (auto-detected)
- **Languages:** English, Italiano, العربية (full RTL layout), Deutsch, Français, Español, Português (Brasil), Türkçe, Polski, Nederlands. German, French, Spanish, Brazilian Portuguese, Turkish, Polish and Dutch are new. Better wording? Tell us on [Discord](https://discord.gg/N7MJxzhPAS)
- **Dependencies:** [ox_lib](https://github.com/overextended/ox_lib) only. Everything else is optional and auto-detected.
- **License:** MIT, free

## Features
- **Player:** health, armor, hunger, thirst, stress (if your framework provides it), stamina, oxygen underwater, voice indicator with talking state, range level and radio (needs pma-voice or anything that fills `LocalPlayer.state.proximity`)
- **Vehicle:** speed (km/h or mph), fuel, gear (N / R / 1-8), seatbelt, engine health, optional harness flag
- **Compass:** heading tape with N/NE/E... in your language, street and area name
- **Own seatbelt:** toggle with `B` (rebindable in the FiveM key bindings). Client-side only: while buckled you can't open the door, and a soft chime reminds you when you drive unbuckled. Nothing is ever forced server-side. If `qbx_seatbelt` or `qb-smallresources` runs, that script keeps the belt and the HUD only shows it.
- **Settings menu (`/hud`):** toggle every element, km/h <-> mph, scale 70-130%, accent colour, left/right layout. Saved on the player's own PC (client KVP). Optional per-character server storage.
- Auto-hide: armor/stress hide at 0, stamina while full, oxygen out of water, the HUD hides with the pause menu.
- Fuel auto-detected: ox_fuel statebag, LegacyFuel, ps-fuel, cdn-fuel, or the native fuel level.

## This HUD or HUD Pro?
| | cdr_hud | HUD Pro |
|---|---|---|
| Price | free, MIT | €19.99 per server, updates included |
| Status, speed, fuel, gear, belt, compass, voice | yes | yes |
| Position | left or right | every element dragged where the player wants it |
| Looks | one, with your accent colour | 8 status styles, 7 speedometers, 6 ready-made layouts |
| Aircraft and boats | same display as in a car | own instruments: horizon, climb rate, rudder, anchor |
| Money, job, clock, weapon, player ID | no | yes |
| For the server owner | `config.lua` | publish your layout for everyone in the game, lock elements |
| Colour blind palettes, streamer mode | no | yes |

This HUD stays free and complete, no element in it is locked. If you change later, your players can import their settings into HUD Pro.

**[▶ Try HUD Pro in your browser](https://z27mohammed.github.io/cedar-demos/hud-pro/)** · [Get HUD Pro](https://cedarscripts.gumroad.com/l/cdr-hud-pro) · [Docs](https://github.com/z27mohammed/cdr_hud_pro-docs) · [Film](https://youtu.be/Qk31o7mzP0w)

[![HUD Pro: seven speedometers, editor, status styles](.github/media/hud-pro.gif)](https://z27mohammed.github.io/cedar-demos/hud-pro/)

*3D render with the real interface. Click to drive with it in your browser.*

## Install
**[Download cdr_hud.zip](https://github.com/z27mohammed/cdr_hud/releases/latest/download/cdr_hud.zip)** and unpack it.

1. Drop `cdr_hud` in your resources and `ensure cdr_hud` **after** your framework and ox_lib.
2. Language: `setr ox:locale "en"` (or `it`, `ar`, `de`, `fr`, `es`, `pt-br`, `tr`, `pl`, `nl`) in server.cfg.
3. Turn off other HUD resources (qb-hud, qbx_hud, esx_hud...) so they don't double up. Your belt script (`qbx_seatbelt`, `qb-smallresources`) can stay, the HUD steps back by itself. Any other belt script: add its name to `Config.Seatbelt.scripts`.
4. Optional: tweak `config.lua`, then use `/hud` in game.

FiveM for GTAV Enhanced: the server side starts there (server build 182), the part that runs on the player's PC has not been tried yet.

**Stress on Qbox and QBCore:** the framework's stock HUDs (`qbx_hud`, `qb-hud`) also raise and lower stress. This HUD only shows the value, so without them stress stays where it is unless another script changes it. No stress on your server? Set `stress = false` in `Config.Defaults.show`.

## Config
`config.lua`: update intervals, default settings per element, auto-hide rules, compass street/zone, fuel source, seatbelt (key, exit block, warning speed, excluded vehicle classes, other belt scripts), `PersistServerSide`.

## Server-side persistence (optional)
`Config.PersistServerSide = true` stores each player's HUD settings per character (citizenid / ESX identifier) in `data/settings.json` inside the resource. Input is validated and rate-limited. Off by default; the server is otherwise completely idle.

**Keep the `data/` folder when you update**, the saved settings are in it. If the folder is missing, the server cannot save and says so in the console.

## For developers
Client exports:
```lua
exports.cdr_hud:OpenMenu()            -- open the settings menu
exports.cdr_hud:IsSeatbeltOn()        -- belt or harness
exports.cdr_hud:SetHarness(true)      -- show the harness flag (also counts as belted)
exports.cdr_hud:SetVisible(false)     -- hide the HUD (cinematic / photo mode)
```
State (client-local statebags): `LocalPlayer.state.seatbelt`, `LocalPlayer.state.harness`.

## Changelog
**1.1.1** (2026-12-28):
- Fixed: with `Config.PersistServerSide = true` nothing was saved, because the `data/` folder was missing in the download. Players keep the HUD they have now: it is on their own PC and goes to the server with their next change.
- If the server cannot write the file, the console says so.

Changed files: `server/main.lua`, `fxmanifest.lua`, new folder `data/`. Your old `config.lua` keeps working.

**1.1.0** (2026-12-28):
- Seven new languages: Deutsch, Français, Español, Português (Brasil), Türkçe, Polski, Nederlands. Set them with `setr ox:locale`, for example `"de"` or `"pt-br"`.

Your old `config.lua` keeps working.

**1.0.1** (2026-12-24), please update if you run Qbox or QBCore:
- Fixed: with `qbx_seatbelt` running, both scripts reacted to `B` and players could get locked in their car.
- Fixed: the red "Belt" light for an open seatbelt never showed.
- Fixed: a player moved straight from a car onto a motorcycle kept the belt on and could not get off.

Changed files: `client/main.lua`, `config.lua` (one new line, your old config keeps working), `fxmanifest.lua`.

## Italiano
HUD gratuito per FiveM, per Qbox, QBCore ed ESX: vita, armatura, fame, sete, stress, voce, tachimetro, carburante, marcia, cintura e bussola. Ogni giocatore sceglie con `/hud` cosa vedere, km/h o mph, dimensione, colore e lato dello schermo. Serve solo ox_lib. Lingua: `setr ox:locale "it"`. Disattiva gli altri HUD (qb-hud, qbx_hud, esx_hud).

## العربية
هود مجاني لسيرفرات FiveM يعمل مع Qbox و QBCore و ESX: الصحة والدرع والجوع والعطش والتوتر والصوت وعداد السرعة والوقود والغيار وحزام الأمان والبوصلة. يختار كل لاعب عبر الأمر `/hud` ما يظهر له، وكم/س أو ميل/س، والحجم واللون وجهة الشاشة. يحتاج إلى ox_lib فقط. اللغة: `setr ox:locale "ar"`. عطّل أي هود آخر (qb-hud أو qbx_hud أو esx_hud).

## More from Cedar Scripts
**HUD Pro** is the big version of this HUD: players drag every element where they want it, you publish a default layout for the whole server and lock what should stay put. 8 status styles, 7 speedometers, instruments for aircraft and boats. Players can import their settings from this free HUD. **[Drive with it in your browser](https://z27mohammed.github.io/cedar-demos/hud-pro/)**, nothing to install.

- **Free:** [cdr_fireworks](https://github.com/z27mohammed/cdr_fireworks), firework show designer with a New Year countdown. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/fireworks/)**
- **Free:** [cdr_chess](https://github.com/z27mohammed/cdr_chess), chess at a table, others can watch live. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/chess/)**
- **Free:** [cdr_boombox](https://github.com/z27mohammed/cdr_boombox), a boombox everybody nearby hears, with its own music. **[Hear it in your browser](https://z27mohammed.github.io/cedar-demos/boombox/)**
- **Free:** [cdr_chat](https://github.com/z27mohammed/cdr_chat), a chat theme with three looks and /me /do /ooc. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/chat/)**
- **Free:** [cdr_pocket](https://github.com/z27mohammed/cdr_pocket), a phone game for LB Phone and sd-phone. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/pocket/)**
- **Free:** [cdr_skyline](https://github.com/z27mohammed/cdr_skyline), an arcade cabinet game with leaderboards. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/skyline/)**
- **Free:** [cdr_loading](https://github.com/z27mohammed/cdr_loading), a loading screen you can play
- [HUD Pro](https://cedarscripts.gumroad.com/l/cdr-hud-pro), €19.99: HUD that players rearrange by dragging, with a server default and locks. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/hud-pro/)** · [Docs](https://github.com/z27mohammed/cdr_hud_pro-docs) · [Film](https://youtu.be/Qk31o7mzP0w)
- [Cedar UI](https://cedarscripts.gumroad.com/l/cdr-ui), €19.99: notifications, menus, dialogs, progress and 8 skill checks in 6 themes. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/ui/)** · [Docs](https://github.com/z27mohammed/cdr_ui-docs) · [Film](https://youtu.be/0Fn4ptUWkQo)
- [Cedar Arcade](https://cedar-scripts.tebex.store/package/7930388), €24.99 plus VAT: 8 original arcade games on cabinets you place, with tickets and tournaments. **[Play 2 of the games in your browser](https://z27mohammed.github.io/cedar-demos/arcade/)** · [Docs](https://github.com/z27mohammed/cdr_arcade-docs) · [Film](https://youtu.be/5OnKwcf_hT8)
- [Excavation](https://cedar-scripts.tebex.store/package/7851294), €22.99 plus VAT: co-op archaeology job. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/excavation/)** · [Docs](https://github.com/z27mohammed/cdr_excavation-docs) · [Film](https://youtu.be/oGSPEJMH6-c)
- [Paparazzi](https://cedarscripts.gumroad.com/l/cdr-paparazzi), €17.99: celebrity photo job. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/paparazzi/)** · [Docs](https://github.com/z27mohammed/cdr_paparazzi-docs) · [Film](https://youtu.be/LdhDZkJegWc)
- [Busking Pro](https://cedarscripts.gumroad.com/l/cdr-busking-pro), €7.99: bands, rhythm charts and a leaderboard for `cdr_busking`. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/busking/)** · [Docs](https://github.com/z27mohammed/cdr_busking_pro-docs) · [Film](https://youtu.be/WLuoBshfTTQ)

**All demos on one road:** [scroll to drive past every script](https://z27mohammed.github.io/cedar-demos/) and try it in your browser.

Cheaper together: [Interface Pack](https://cedarscripts.gumroad.com/l/cdr-interface-pack) (HUD Pro, Cedar UI) €29.99 · [Activity Pack](https://cedarscripts.gumroad.com/l/cdr-activity-pack) (Cedar Arcade, Excavation, Paparazzi, Busking Pro) €49.99 · [Cedar Complete](https://cedarscripts.gumroad.com/l/cdr-complete) (all six) €69.99

Full store: https://cedarscripts.gumroad.com

## Support
Discord: https://discord.gg/N7MJxzhPAS (#support, #bug-reports). English, Italiano, العربية.
Made by Cedar Scripts.
