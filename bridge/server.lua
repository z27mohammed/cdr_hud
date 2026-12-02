-- Server framework bridge. Only used to find a stable per-character key when Config.PersistServerSide is on.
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

---@param src number
---@return string? key stable per-character key (citizenid / ESX identifier), falls back to the licence
function Bridge.GetCharKey(src)
    if framework == 'qbx' then
        local p = exports.qbx_core:GetPlayer(src)
        if p and p.PlayerData then return p.PlayerData.citizenid end
    elseif framework == 'qb' then
        local p = QBCore.Functions.GetPlayer(src)
        if p and p.PlayerData then return p.PlayerData.citizenid end
    elseif framework == 'esx' then
        local x = ESX.GetPlayerFromId(src)
        if x then return x.identifier end
    end
    return GetPlayerIdentifierByType(src, 'license')
end
