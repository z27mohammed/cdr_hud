-- Client framework bridge: Qbox (qbx_core), QBCore (qb-core), ESX (es_extended). Detected at start.
-- Read-only: only reads needs (hunger / thirst / stress) and "is the character loaded". Nothing is ever written.
Bridge = {}

local framework = 'none'
local QBCore, ESX

local function started(name)
    return GetResourceState(name) == 'started'
end

if started('qbx_core') then
    framework = 'qbx'
elseif started('qb-core') then
    framework = 'qb'
    QBCore = exports['qb-core']:GetCoreObject()
elseif started('es_extended') then
    framework = 'esx'
    ESX = exports.es_extended:getSharedObject()
end

Bridge.framework = framework

-- ESX: esx_status ticks the status list (name / val / percent) to every client script.
local esxStatus = {}
if framework == 'esx' then
    AddEventHandler('esx_status:onTick', function(list)
        if type(list) ~= 'table' then return end
        for i = 1, #list do
            local s = list[i]
            if s and s.name then esxStatus[s.name] = s.percent end
        end
    end)
end

local function clampPct(v)
    v = tonumber(v)
    if not v then return nil end
    return math.max(0, math.min(100, v))
end

---@return boolean
function Bridge.IsLoaded()
    if framework == 'qbx' or framework == 'qb' then
        return LocalPlayer.state.isLoggedIn == true
    elseif framework == 'esx' then
        return ESX.IsPlayerLoaded()
    end
    return true
end

---@return number? hunger 0-100 (100 = full)
---@return number? thirst 0-100 (100 = full)
---@return number? stress 0-100 (nil when the framework has no stress)
function Bridge.GetNeeds()
    if framework == 'qbx' then
        local pd = exports.qbx_core:GetPlayerData()
        local m = pd and pd.metadata
        if m then return clampPct(m.hunger), clampPct(m.thirst), clampPct(m.stress) end
    elseif framework == 'qb' then
        local pd = QBCore.Functions.GetPlayerData()
        local m = pd and pd.metadata
        if m then return clampPct(m.hunger), clampPct(m.thirst), clampPct(m.stress) end
    elseif framework == 'esx' then
        return clampPct(esxStatus.hunger), clampPct(esxStatus.thirst), clampPct(esxStatus.stress)
    end
    return nil, nil, nil
end

---@return boolean
function Bridge.IsDead()
    if framework == 'qbx' or framework == 'qb' then
        local pd = framework == 'qbx' and exports.qbx_core:GetPlayerData() or QBCore.Functions.GetPlayerData()
        local m = pd and pd.metadata
        if m and (m.isdead or m.inlaststand) then return true end
    elseif framework == 'esx' then
        if LocalPlayer.state.dead == true or LocalPlayer.state.isDead == true then return true end
    end
    return IsEntityDead(cache.ped)
end
