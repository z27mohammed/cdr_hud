lib.locale()

local lang = GetConvar('ox:locale', 'en')
local KVP = 'cdr_hud:settings'

local settings = {}
local visible = false          -- last visibility pushed to the NUI
local forcedHidden = false     -- set by exports.cdr_hud:SetVisible(false)
local belt = false
local blockRunning = false
local lastWarn = 0
local lastJson = ''
local street, zone, lastStreetAt = '', '', 0
local saveToken = 0

local function dbg(...)
    if Config.Debug then print('^5[cdr_hud]^0', ...) end
end

-- Keys sent to the NUI (everything the HUD itself prints); menu/notification strings stay on the Lua side.
local uiKeys = {
    'dir_n', 'dir_ne', 'dir_e', 'dir_se', 'dir_s', 'dir_sw', 'dir_w', 'dir_nw',
    'unit_kmh', 'unit_mph', 'ui_belt', 'ui_engine', 'ui_fuel', 'ui_harness',
    'ui_gear_n', 'ui_gear_r', 'ui_radio', 'ui_voice_1', 'ui_voice_2', 'ui_voice_3',
    'el_health', 'el_armor', 'el_hunger', 'el_thirst', 'el_stress', 'el_stamina', 'el_oxygen', 'el_voice',
}

local function uiStrings()
    local t = {}
    for i = 1, #uiKeys do t[uiKeys[i]] = locale(uiKeys[i]) end
    return t
end

-- ---------------------------------------------------------------- settings

local function deepCopy(t)
    local out = {}
    for k, v in pairs(t) do out[k] = type(v) == 'table' and deepCopy(v) or v end
    return out
end

local function mergeSettings(base, saved)
    if type(saved) ~= 'table' then return base end
    for k, v in pairs(base.show) do
        if type(saved.show) == 'table' and type(saved.show[k]) == 'boolean' then base.show[k] = saved.show[k] else base.show[k] = v end
    end
    if type(saved.mph) == 'boolean' then base.mph = saved.mph end
    if type(saved.scale) == 'number' then base.scale = math.max(70, math.min(130, math.floor(saved.scale))) end
    if saved.layout == 'left' or saved.layout == 'right' or saved.layout == 'auto' then base.layout = saved.layout end
    if type(saved.accent) == 'string' and saved.accent:match('^#%x%x%x%x%x%x') then base.accent = saved.accent:sub(1, 7) end
    return base
end

local function sendSettings()
    SendNUIMessage({ action = 'settings', settings = settings })
end

local function sendInit()
    SendNUIMessage({
        action = 'init',
        lang = lang,
        rtl = lang == 'ar',
        strings = uiStrings(),
        settings = settings,
    })
end

local function persist()
    SetResourceKvp(KVP, json.encode(settings))
    sendSettings()
    if Config.PersistServerSide then
        saveToken += 1
        local token = saveToken
        CreateThread(function()
            Wait(1500) -- debounce: save once the player stops clicking
            if token == saveToken then lib.callback.await('cdr_hud:save', false, settings) end
        end)
    end
end

local function loadSettings()
    settings = mergeSettings(deepCopy(Config.Defaults), json.decode(GetResourceKvpString(KVP) or '') or nil)
    if Config.PersistServerSide then
        CreateThread(function()
            while not Bridge.IsLoaded() do Wait(1000) end
            local remote = lib.callback.await('cdr_hud:load', false)
            if remote then
                settings = mergeSettings(deepCopy(Config.Defaults), remote)
                SetResourceKvp(KVP, json.encode(settings))
                sendSettings()
            end
        end)
    end
end

-- ---------------------------------------------------------------- seatbelt

-- Scripts with a belt of their own. Two belt scripts on one key can lock a player in the car (one opens the belt with
-- the same press that closes the other), so ours steps back while one of these runs and the HUD only shows their belt.
local BELT_SCRIPTS = Config.Seatbelt.scripts or { 'qbx_seatbelt', 'qb-smallresources' }
local outside = { belt = false, harness = false, at = 0 } -- what qb-smallresources reports

local function beltScript()
    for i = 1, #BELT_SCRIPTS do
        local state = GetResourceState(BELT_SCRIPTS[i])
        if state == 'started' or state == 'starting' then return BELT_SCRIPTS[i] end
    end
end

-- qb-smallresources keeps its belt to itself and only offers exports
local function pollOutside()
    if GetGameTimer() - outside.at < 300 then return end
    outside.at = GetGameTimer()
    outside.belt, outside.harness = false, false
    if GetResourceState('qb-smallresources') ~= 'started' then return end
    local ok, on = pcall(function() return exports['qb-smallresources']:HasSeatbeltOn() end)
    outside.belt = ok and on == true
    ok, on = pcall(function() return exports['qb-smallresources']:HasHarness() end)
    outside.harness = ok and on == true
end

---@return boolean belted, boolean harness
local function beltState()
    pollOutside()
    local harness = LocalPlayer.state.harness == true or outside.harness
    return belt or harness or outside.belt or (beltScript() ~= nil and LocalPlayer.state.seatbelt == true), harness
end

local function classHasBelt(veh)
    local class = GetVehicleClass(veh)
    for i = 1, #Config.Seatbelt.excludeClasses do
        if Config.Seatbelt.excludeClasses[i] == class then return false end
    end
    return true
end

local function startExitBlock()
    if blockRunning or not Config.Seatbelt.blockExit then return end
    blockRunning = true
    CreateThread(function()
        -- needs to run every frame: DisableControlAction only lasts one frame
        while belt and cache.vehicle do
            DisableControlAction(0, 75, true)
            Wait(0)
        end
        blockRunning = false
    end)
end

local function setBelt(value)
    belt = value
    LocalPlayer.state:set('seatbelt', value, false)
    if belt then startExitBlock() end
end

local function toggleBelt()
    local veh = cache.vehicle
    if not Config.Seatbelt.enabled or not veh or beltScript() then return end
    if not belt and not classHasBelt(veh) then return end -- opening the belt always works
    setBelt(not belt)
    if Config.Seatbelt.sounds then
        PlaySoundFrontend(-1, belt and 'TOGGLE_ON' or 'TOGGLE_OFF', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    end
    if not settings.show.seatbelt then
        lib.notify({ title = locale('title'), description = belt and locale('seatbelt_on') or locale('seatbelt_off'), type = 'inform', duration = 1500 })
    end
end

if Config.Seatbelt.enabled then
    lib.addKeybind({
        name = 'cdr_hud_seatbelt',
        description = locale('kb_seatbelt'),
        defaultKey = Config.Seatbelt.key,
        onPressed = toggleBelt,
    })
end

lib.onCache('vehicle', function()
    -- Also when a script moves the player straight into another vehicle: he could not leave a motorcycle with a belt on
    if belt then setBelt(false) end
end)

-- ---------------------------------------------------------------- readers

local function clamp(v, lo, hi)
    if v < lo then return lo elseif v > hi then return hi end
    return v
end

local function round(v) return math.floor(v + 0.5) end

local function getFuel(veh)
    local src = Config.Fuel.source
    if src == 'auto' or src == 'statebag' then
        local s = Entity(veh).state.fuel
        if type(s) == 'number' then return clamp(s, 0, 100) end
        if src == 'statebag' then return nil end
    end
    if src == 'auto' or src == 'LegacyFuel' or src == 'ps-fuel' or src == 'cdn-fuel' then
        local names = src == 'auto' and { 'LegacyFuel', 'ps-fuel', 'cdn-fuel' } or { src }
        for i = 1, #names do
            if GetResourceState(names[i]) == 'started' then
                local ok, v = pcall(function() return exports[names[i]]:GetFuel(veh) end)
                if ok and type(v) == 'number' then return clamp(v, 0, 100) end
            end
        end
    end
    return clamp(GetVehicleFuelLevel(veh), 0, 100)
end

local function getVoice()
    local prox = LocalPlayer.state.proximity
    if type(prox) ~= 'table' then
        if not Config.Voice.alwaysShow then return nil end
        return { t = NetworkIsPlayerTalking(PlayerId()), l = 2 }
    end
    local radio = LocalPlayer.state.radioChannel
    return {
        t = NetworkIsPlayerTalking(PlayerId()),
        l = clamp(tonumber(prox.index) or 2, 1, 3),
        d = tonumber(prox.distance),
        r = type(radio) == 'number' and radio > 0 or nil,
    }
end

local function getCompass(ped)
    local rot = GetGameplayCamRot(0)
    local heading = (360.0 - rot.z) % 360.0
    local now = GetGameTimer()
    if (Config.Compass.street or Config.Compass.zone) and now - lastStreetAt > 500 then
        lastStreetAt = now
        local pos = GetEntityCoords(ped)
        if Config.Compass.street then
            local h1 = GetStreetNameAtCoord(pos.x, pos.y, pos.z)
            street = GetStreetNameFromHashKey(h1) or ''
        end
        if Config.Compass.zone then
            zone = GetLabelText(GetNameOfZone(pos.x, pos.y, pos.z)) or ''
            if zone == 'NULL' then zone = '' end
        end
    end
    return { hd = round(heading), st = street, zn = zone }
end

local function buildPayload()
    local ped = cache.ped
    local show = settings.show
    local p = {}

    if Bridge.IsDead() then
        p.h = 0
    else
        local max = GetEntityMaxHealth(ped) - 100
        p.h = max > 0 and clamp(round((GetEntityHealth(ped) - 100) / max * 100), 0, 100) or 100
    end

    local armor = GetPedArmour(ped)
    if not (Config.AutoHide.armor and armor <= 0) then p.a = armor end

    local hunger, thirst, stress = Bridge.GetNeeds()
    p.hu = hunger and round(hunger) or nil
    p.th = thirst and round(thirst) or nil
    if stress and not (Config.AutoHide.stress and stress <= 0) then p.st = round(stress) end

    if show.stamina then
        local stamina = 100 - GetPlayerSprintStaminaRemaining(PlayerId())
        if not (Config.AutoHide.stamina and stamina >= 99) then p.sta = clamp(round(stamina), 0, 100) end
    end

    if show.oxygen then
        local under = IsPedSwimmingUnderWater(ped)
        local ox = clamp(round(GetPlayerUnderwaterTimeRemaining(PlayerId()) * 10), 0, 100)
        if under or not Config.AutoHide.oxygen or ox < 99 then p.ox = ox end
    end

    if show.voice then p.v = getVoice() end
    if show.compass then p.c = getCompass(ped) end

    local veh = cache.vehicle
    if veh and veh ~= 0 then
        local ms = GetEntitySpeed(veh)
        local class = GetVehicleClass(veh)
        local belted, harness = beltState()
        local hasBelt = Config.Seatbelt.enabled and classHasBelt(veh)
        local gear = GetVehicleCurrentGear(veh)
        if gear == 0 then
            gear = GetEntitySpeedVector(veh, true).y < -0.5 and 'R' or 'N'
        end
        p.veh = {
            s = round(ms * (settings.mph and 2.236936 or 3.6)),
            f = (show.fuel and class ~= 13) and round(getFuel(veh)) or nil,
            g = show.gear and gear or nil,
            hn = harness or nil,
            e = show.engine and clamp(round(GetVehicleEngineHealth(veh) / 10), 0, 100) or nil,
            on = GetIsVehicleEngineRunning(veh) or nil,
        }
        if show.seatbelt and hasBelt then p.veh.b = belted end -- false = open, the page shows that too
        if Config.Seatbelt.warn and hasBelt and not belted
            and ms * 3.6 > Config.Seatbelt.warnSpeed and GetGameTimer() - lastWarn > 4000 then
            lastWarn = GetGameTimer()
            PlaySoundFrontend(-1, 'Beep_Red', 'DLC_HEIST_HACKING_SNAKE_SOUNDS', true)
        end
    end
    return p
end

-- ---------------------------------------------------------------- main loop (one thread, throttled)

local function setVisible(value)
    if value == visible then return end
    visible = value
    SendNUIMessage({ action = 'visible', value = value })
    if not value then lastJson = '' end
end

CreateThread(function()
    loadSettings()
    Wait(1000)
    sendInit()
    while true do
        local wait = cache.vehicle and Config.Interval.vehicle or Config.Interval.onFoot
        if belt and beltScript() then setBelt(false) end -- a belt script was started later: it takes over
        local show = not forcedHidden and Bridge.IsLoaded()
            and not (Config.HideWhenPaused and IsPauseMenuActive())
        setVisible(show)
        if show then
            local payload = buildPayload()
            local encoded = json.encode(payload)
            if encoded ~= lastJson then
                lastJson = encoded
                SendNUIMessage({ action = 'tick', data = payload })
            end
        end
        Wait(wait)
    end
end)

RegisterNUICallback('ready', function(_, cb)
    sendInit()
    lastJson = ''
    cb({})
end)

-- ---------------------------------------------------------------- settings menu (ox_lib context)

local PLAYER_EL = { 'health', 'armor', 'hunger', 'thirst', 'stress', 'stamina', 'oxygen', 'voice', 'compass' }
local VEHICLE_EL = { 'speedo', 'fuel', 'gear', 'seatbelt', 'engine' }
local ICONS = {
    health = 'heart-pulse', armor = 'shield-halved', hunger = 'burger', thirst = 'glass-water', stress = 'brain',
    stamina = 'person-running', oxygen = 'lungs', voice = 'microphone', compass = 'compass',
    speedo = 'gauge-high', fuel = 'gas-pump', gear = 'gears', seatbelt = 'user-shield', engine = 'oil-can',
}

local function onOff(v) return v and locale('on') or locale('off') end

local openMain

local function elementGroup(id, title, list)
    local options = {}
    for i = 1, #list do
        local key = list[i]
        options[#options + 1] = {
            title = locale('el_' .. key),
            description = onOff(settings.show[key]),
            icon = ICONS[key],
            iconColor = settings.show[key] and settings.accent or '#6b7280',
            onSelect = function()
                settings.show[key] = not settings.show[key]
                persist()
                lastJson = ''
                lib.registerContext({ id = id, title = title, menu = 'cdr_hud_main', options = elementGroup(id, title, list) })
                lib.showContext(id)
            end,
        }
    end
    return options
end

local function openGroup(id, title, list)
    lib.registerContext({ id = id, title = title, menu = 'cdr_hud_main', options = elementGroup(id, title, list) })
    lib.showContext(id)
end

local LAYOUTS = { 'auto', 'left', 'right' }

function openMain()
    lib.registerContext({
        id = 'cdr_hud_main',
        title = locale('hud_menu'),
        options = {
            {
                title = locale('group_player'), description = locale('group_player_desc'),
                icon = 'user', arrow = true,
                onSelect = function() openGroup('cdr_hud_player', locale('group_player'), PLAYER_EL) end,
            },
            {
                title = locale('group_vehicle'), description = locale('group_vehicle_desc'),
                icon = 'car', arrow = true,
                onSelect = function() openGroup('cdr_hud_vehicle', locale('group_vehicle'), VEHICLE_EL) end,
            },
            {
                title = locale('units'), description = settings.mph and locale('units_mph') or locale('units_kmh'),
                icon = 'gauge',
                onSelect = function()
                    settings.mph = not settings.mph
                    persist()
                    lastJson = ''
                    openMain()
                end,
            },
            {
                title = locale('scale'), description = settings.scale .. '%', icon = 'up-right-and-down-left-from-center',
                onSelect = function()
                    local input = lib.inputDialog(locale('scale'), {
                        { type = 'slider', label = locale('scale_label'), min = 70, max = 130, step = 5, default = settings.scale },
                    })
                    if input and tonumber(input[1]) then
                        settings.scale = clamp(math.floor(tonumber(input[1])), 70, 130)
                        persist()
                    end
                    openMain()
                end,
            },
            {
                title = locale('accent'), description = settings.accent, icon = 'palette', iconColor = settings.accent,
                onSelect = function()
                    local input = lib.inputDialog(locale('accent'), {
                        { type = 'color', label = locale('accent_label'), format = 'hex', default = settings.accent },
                    })
                    if input and type(input[1]) == 'string' and input[1]:match('^#%x%x%x%x%x%x') then
                        settings.accent = input[1]:sub(1, 7)
                        persist()
                    end
                    openMain()
                end,
            },
            {
                title = locale('layout'), description = locale('layout_' .. settings.layout), icon = 'table-columns',
                onSelect = function()
                    for i = 1, #LAYOUTS do
                        if LAYOUTS[i] == settings.layout then
                            settings.layout = LAYOUTS[i % #LAYOUTS + 1]
                            break
                        end
                    end
                    persist()
                    openMain()
                end,
            },
            {
                title = locale('reset'), description = locale('reset_desc'), icon = 'rotate-left',
                onSelect = function()
                    settings = deepCopy(Config.Defaults)
                    persist()
                    lastJson = ''
                    lib.notify({ title = locale('title'), description = locale('reset_done'), type = 'success' })
                    openMain()
                end,
            },
        },
    })
    lib.showContext('cdr_hud_main')
end

if Config.Command then
    RegisterCommand(Config.Command, function() openMain() end, false)
    TriggerEvent('chat:addSuggestion', '/' .. Config.Command, locale('cmd_help'))
end

-- ---------------------------------------------------------------- exports for other resources

exports('OpenMenu', openMain)
exports('IsSeatbeltOn', function() return (beltState()) end)
exports('SetHarness', function(value) LocalPlayer.state:set('harness', value and true or false, false) end)
exports('SetVisible', function(value) forcedHidden = not value end)
