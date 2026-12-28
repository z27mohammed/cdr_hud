Config = {}

-- Language comes from ox_lib: `setr ox:locale "en"` in server.cfg. There are "en", "it", "ar", "de", "fr", "es", "pt-br", "tr", "pl", "nl".

Config.Debug = false
Config.Command = 'hud'              -- /hud opens the settings menu (set false to disable the command)
Config.AccentColor = '#4fd1c5'      -- default accent colour (players can change it in the menu)

-- How often the HUD refreshes (ms). Natives are cheap, but there is no reason to run them every frame.
Config.Interval = {
    onFoot = 200,
    vehicle = 100,                  -- faster so the speedometer and compass feel smooth
}

-- Default per-player settings. Every player can change these with /hud; they are saved on the player's
-- own PC (resource KVP) unless Config.PersistServerSide is on.
Config.Defaults = {
    show = {
        health = true, armor = true, hunger = true, thirst = true, stress = true,
        stamina = true, oxygen = true, voice = true,
        speedo = true, fuel = true, gear = true, seatbelt = true, engine = true,
        compass = true,
    },
    mph = false,                    -- false = km/h
    scale = 100,                    -- 70..130 (%)
    layout = 'auto',                -- 'left' | 'right' | 'auto' (auto = right for Arabic, left otherwise)
    accent = Config.AccentColor,
}

-- Hide gauges while they carry no information (keeps the screen clean).
Config.AutoHide = {
    armor = true,                   -- hide at 0
    stress = true,                  -- hide at 0
    stamina = true,                 -- hide while full
    oxygen = true,                  -- only shown underwater / while the oxygen bar is not full
}

Config.HideWhenPaused = true        -- hide while the pause menu is open

Config.Compass = {
    street = true,                  -- show the street name below the compass bar
    zone = true,                    -- show the area name (e.g. "Vinewood") next to it
}

Config.Voice = {
    -- Voice indicator is only shown when pma-voice (or any resource that fills LocalPlayer.state.proximity) runs.
    -- Set to true to show a plain "talking" indicator even without a proximity statebag.
    alwaysShow = false,
}

Config.Fuel = {
    -- 'auto' tries the entity statebag (ox_fuel), LegacyFuel / ps-fuel exports, then the native fuel level.
    -- Or force one of: 'statebag' | 'LegacyFuel' | 'ps-fuel' | 'cdn-fuel' | 'native'
    source = 'auto',
}

Config.Seatbelt = {
    enabled = true,
    -- Scripts with a belt of their own. While one of them runs, the key and the exit block below stay off and the HUD
    -- only shows that belt. Two belt scripts on one key can lock players in their car.
    scripts = { 'qbx_seatbelt', 'qb-smallresources' },
    key = 'B',                      -- default key; every player can rebind it in Settings > Key Bindings > FiveM
    blockExit = true,               -- cannot leave the vehicle while the belt is on (client-side only)
    warn = true,                    -- soft chime while driving unbuckled
    warnSpeed = 30,                 -- km/h
    sounds = true,
    -- Vehicle classes without belts: 8 motorcycles, 13 cycles, 14 boats, 15 helicopters, 16 planes, 21 trains
    excludeClasses = { 8, 13, 14, 15, 16, 21 },
}

-- Optional: keep each player's settings on the server too (per character, JSON file in this resource's data/ folder).
-- Off by default: the server stays completely read-only and settings live in the player's client KVP.
Config.PersistServerSide = false
