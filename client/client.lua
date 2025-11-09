local megaphoneActive = false
local megaphoneProp = nil
local megaphoneSubmix = nil
local playersWithMegaphone = {}

CreateThread(function()
    Wait(1000)
    megaphoneSubmix = CreateAudioSubmix('Megaphone')
    SetAudioSubmixEffectRadioFx(megaphoneSubmix, 0)
    SetAudioSubmixEffectParamInt(megaphoneSubmix, 0, GetHashKey('default'), 1)
    SetAudioSubmixEffectParamFloat(megaphoneSubmix, 0, GetHashKey('freq_low'), 300.0)
    SetAudioSubmixEffectParamFloat(megaphoneSubmix, 0, GetHashKey('freq_hi'), 6000.0)
    SetAudioSubmixOutputVolumes(
        megaphoneSubmix,
        0,
        1.0,
        1.0,
        0.0,
        0.0,
        1.0,
        1.0
    )
    AddAudioSubmixOutput(megaphoneSubmix, 0)
    exports['pma-voice']:registerCustomSubmix(function()
        return {'megaphone', megaphoneSubmix}
    end)
end)

local function loadAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Wait(10)
    end
end

local function loadModel(model)
    local modelHash = joaat(model)
    if not HasModelLoaded(modelHash) then
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do
            Wait(10)
        end
    end
    return modelHash
end

local function attachMegaphone()
    local ped = PlayerPedId()
    local modelHash = loadModel("prop_megaphone_01")
    local coords = GetEntityCoords(ped)
    
    megaphoneProp = CreateObject(modelHash, coords.x, coords.y, coords.z, true, true, true)
    AttachEntityToEntity(megaphoneProp, ped, GetPedBoneIndex(ped, 28422), 0.0500, 0.0540, -0.0060, -71.8855, -13.0889, -16.0242, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(modelHash)
end

local function removeMegaphone()
    if megaphoneProp and DoesEntityExist(megaphoneProp) then
        DeleteEntity(megaphoneProp)
        megaphoneProp = nil
    end
end

local function toggleMegaphone()
    local ped = PlayerPedId()
    
    if IsPedInAnyVehicle(ped, false) then
        if megaphoneActive then
            megaphoneActive = false
            ClearPedTasksImmediately(ped)
            removeMegaphone()
            exports['pma-voice']:clearProximityOverride()
            LocalPlayer.state:set('submix', nil, true)
            LocalPlayer.state:set('megaphoneActive', false, true)
        end
        return
    end
    
    if megaphoneActive then
        megaphoneActive = false
        ClearPedTasksImmediately(ped)
        removeMegaphone()
        exports['pma-voice']:clearProximityOverride()
        LocalPlayer.state:set('submix', nil, true)
        LocalPlayer.state:set('megaphoneActive', false, true)
    else
        megaphoneActive = true
        loadAnimDict("molly@megaphone")
        TaskPlayAnim(ped, "molly@megaphone", "megaphone_clip", 8.0, -8.0, -1, 49, 0, false, false, false)
        attachMegaphone()
        exports['pma-voice']:overrideProximityRange(30.0, true)
        LocalPlayer.state:set('submix', 'megaphone', true)
        LocalPlayer.state:set('megaphoneActive', true, true)
    end
end

if Config.UseItem then
    AddEventHandler('ox_inventory:usedItem', function(itemName, slot, metadata)
        if itemName == Config.MegaphoneItem then
            toggleMegaphone()
        end
    end)
end

if Config.UseCommand then
    RegisterCommand(Config.CommandName, function()
        toggleMegaphone()
    end, false)
end

CreateThread(function()
    while true do
        Wait(0)
        if megaphoneActive then
            local ped = PlayerPedId()
            if not IsEntityPlayingAnim(ped, "molly@megaphone", "megaphone_clip", 3) then
                TaskPlayAnim(ped, "molly@megaphone", "megaphone_clip", 8.0, -8.0, -1, 49, 0, false, false, false)
            end
        else
            Wait(500)
        end
    end
end)

AddStateBagChangeHandler('megaphoneActive', nil, function(bagName, key, value)
    local serverId = tonumber(bagName:gsub('player:', ''), 10)
    local localServerId = GetPlayerServerId(PlayerId())
    if serverId and serverId ~= localServerId then
        if value then
            playersWithMegaphone[serverId] = true
        else
            playersWithMegaphone[serverId] = nil
            MumbleSetVolumeOverrideByServerId(serverId, -1.0)
        end
    end
end)

CreateThread(function()
    while true do
        Wait(100)
        for serverId, _ in pairs(playersWithMegaphone) do
            local player = GetPlayerFromServerId(serverId)
            if player ~= -1 then
                if NetworkIsPlayerTalking(player) then
                    MumbleSetVolumeOverrideByServerId(serverId, 3.0)
                else
                    MumbleSetVolumeOverrideByServerId(serverId, 2.5)
                end
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        if megaphoneActive then
            local ped = PlayerPedId()
            ClearPedTasksImmediately(ped)
            removeMegaphone()
            exports['pma-voice']:clearProximityOverride()
            LocalPlayer.state:set('submix', nil, true)
        end
    end
end)