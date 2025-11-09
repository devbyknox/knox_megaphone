local carMegaphoneActive = false
local carMegaphoneSubmix = nil
local playersWithCarMegaphone = {}

CreateThread(function()
    Wait(1000)
    carMegaphoneSubmix = CreateAudioSubmix('Megaphone')
    SetAudioSubmixEffectRadioFx(carMegaphoneSubmix, 0)
    SetAudioSubmixEffectParamInt(carMegaphoneSubmix, 0, GetHashKey('default'), 1)
    SetAudioSubmixEffectParamFloat(carMegaphoneSubmix, 0, GetHashKey('freq_low'), 300.0)
    SetAudioSubmixEffectParamFloat(carMegaphoneSubmix, 0, GetHashKey('freq_hi'), 6000.0)
    SetAudioSubmixOutputVolumes(
        carMegaphoneSubmix,
        0,
        1.0,
        1.0,
        0.0,
        0.0,
        1.0,
        1.0
    )
    AddAudioSubmixOutput(carMegaphoneSubmix, 0)
    exports['pma-voice']:registerCustomSubmix(function()
        return {'carmegaphone', carMegaphoneSubmix}
    end)
end)

local function isAllowedVehicle()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then
        return false
    end
    
    local vehicle = GetVehiclePedIsIn(ped, false)
    local vehicleModel = GetEntityModel(vehicle)
    
    for _, allowedCar in ipairs(Config.AllowedCars) do
        local allowedCarHash = joaat(allowedCar)
        if vehicleModel == allowedCarHash then
            return true
        end
    end
    
    return false
end

local function toggleCarMegaphone()
    local ped = PlayerPedId()
    
    if not IsPedInAnyVehicle(ped, false) then
        if carMegaphoneActive then
            carMegaphoneActive = false
            exports['pma-voice']:clearProximityOverride()
            LocalPlayer.state:set('submix', nil, true)
            LocalPlayer.state:set('carMegaphoneActive', false, true)
        end
        return
    end
    
    if not isAllowedVehicle() then
        return
    end
    
    if carMegaphoneActive then
        carMegaphoneActive = false
        exports['pma-voice']:clearProximityOverride()
        LocalPlayer.state:set('submix', nil, true)
        LocalPlayer.state:set('carMegaphoneActive', false, true)
        lib.notify({
            title = 'Notification',
            description = 'Megaphone deactivated.',
            type = 'error'
        })
    else
        carMegaphoneActive = true
        exports['pma-voice']:overrideProximityRange(30.0, true)
        LocalPlayer.state:set('submix', 'carmegaphone', true)
        LocalPlayer.state:set('carMegaphoneActive', true, true)
        lib.notify({
            title = 'Notification',
            description = 'Megaphone activated.',
            type = 'success'
        })
    end
end

RegisterKeyMapping('carmegaphone', Config.CarKeyBindDescription, 'keyboard', Config.CarKeyBind)
RegisterCommand('carmegaphone', function()
    toggleCarMegaphone()
end, false)

AddStateBagChangeHandler('carMegaphoneActive', nil, function(bagName, key, value)
    local serverId = tonumber(bagName:gsub('player:', ''), 10)
    local localServerId = GetPlayerServerId(PlayerId())
    if serverId and serverId ~= localServerId then
        if value then
            playersWithCarMegaphone[serverId] = true
        else
            playersWithCarMegaphone[serverId] = nil
            MumbleSetVolumeOverrideByServerId(serverId, -1.0)
        end
    end
end)

CreateThread(function()
    while true do
        Wait(100)
        for serverId, _ in pairs(playersWithCarMegaphone) do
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
        if carMegaphoneActive then
            exports['pma-voice']:clearProximityOverride()
            LocalPlayer.state:set('submix', nil, true)
            LocalPlayer.state:set('carMegaphoneActive', false, true)
        end
    end
end)