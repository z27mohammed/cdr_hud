-- cdr_hud server: read-only. The only thing it ever does is store/return a player's HUD settings,
-- and only when Config.PersistServerSide = true. No money, items or gameplay state is touched.
if not Config.PersistServerSide then return end

local FILE = 'data/settings.json'
local store = json.decode(LoadResourceFile(GetCurrentResourceName(), FILE) or '{}') or {}
local dirty = false
local lastSave = {}

local SHOW_KEYS = {}
for k in pairs(Config.Defaults.show) do SHOW_KEYS[k] = true end

-- Accepts only the known shape; anything else is dropped.
local function sanitize(s)
    if type(s) ~= 'table' then return nil end
    local out = { show = {} }
    if type(s.show) == 'table' then
        for k in pairs(SHOW_KEYS) do
            if type(s.show[k]) == 'boolean' then out.show[k] = s.show[k] end
        end
    end
    if type(s.mph) == 'boolean' then out.mph = s.mph end
    if type(s.scale) == 'number' then out.scale = math.max(70, math.min(130, math.floor(s.scale))) end
    if s.layout == 'left' or s.layout == 'right' or s.layout == 'auto' then out.layout = s.layout end
    if type(s.accent) == 'string' and s.accent:match('^#%x%x%x%x%x%x$') then out.accent = s.accent end
    return out
end

lib.callback.register('cdr_hud:load', function(source)
    local key = Bridge.GetCharKey(source)
    return key and store[key] or nil
end)

lib.callback.register('cdr_hud:save', function(source, settings)
    local now = os.time()
    if lastSave[source] and now - lastSave[source] < 2 then return false end
    lastSave[source] = now
    local key = Bridge.GetCharKey(source)
    local clean = sanitize(settings)
    if not key or not clean then return false end
    store[key] = clean
    dirty = true
    return true
end)

AddEventHandler('playerDropped', function()
    lastSave[source] = nil
end)

local told = false
local function save()
    local ok = SaveResourceFile(GetCurrentResourceName(), FILE, json.encode(store), -1)
    dirty = not ok or ok == 0 -- not written: try again in a minute
    if dirty and not told then
        print(('^1[cdr_hud] The HUD settings of the players cannot be saved: %s cannot be written. Does the folder "data" exist in this resource, and may the server write in it?^7'):format(FILE))
    end
    told = dirty
end

CreateThread(function()
    while true do
        Wait(60000)
        if dirty then save() end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and dirty then save() end
end)
