Config = {}

Config.Locations = {
    {
        name = 'Sandy Used Cars',
        ped = {
            model = 'ig_bankman',
            coord = vec4(1777.3042, 3327.6545, 40.4333, 309.1315)
        },
        testCoord = vec4(1705.2633, 3250.8906, 41.0029, 104.6394)
    }
}

Config.TesztTime = 1 -- min

Config.Notify = function(msg, time, type, source)
    if source then 
        return TriggerClientEvent('ox_lib:notify', source, {
        description = msg,
        type = type,
        time = time
    })
    end

    lib.notify({
        description = msg,
        type = type,
        time = time
    })
end

Config.Opentype = 'target' -- textui, target 