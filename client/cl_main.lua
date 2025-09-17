local currentLocation

local function OpenShop(name)
    currentLocation = name
    local vehs, shop, user = lib.callback.await('usedcar:getvehicles', false, name)
    SendNUIMessage({type='open', veh = vehs, s = shop, user = user})
    SetNuiFocus(true, true)
end

local function GetSpawn(lname)
    for _, v in ipairs(Config.Locations) do
        if v.name == lname then
            return v.testCoord
        end
    end
end

local function GetPedByLocation(lname)
    for _, v in ipairs(Config.Locations) do
        if v.name == lname then
            return v.ped.coord
        end
    end
end

CreateThread(function()
    for _, v in ipairs(Config.Locations) do
        local c = v.ped.coord
        local blip = AddBlipForCoord(c.x, c.y, c.z)
        SetBlipSprite(blip, 225)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, 0.8)
        SetBlipColour(blip, 54)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(v.name)
        EndTextCommandSetBlipName(blip)

        local model = v.ped.model
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(10)
        end

        local ped = CreatePed(0, model, c.x, c.y, c.z, c.w, false, false)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)

        if Config.Opentype == 'target' then 
            exports.ox_target:addLocalEntity(ped, {
                label = 'Open Shop',
                icon = 'fa-solid fa-cart-shopping',
                onSelect = function()
                    OpenShop(v.name)
                end
            })
        else
            while true do
                Wait(1)
                if #(vec3(c.x, c.y, c.z) - GetEntityCoords(cache.ped)) < 2 then
                    lib.showTextUI('[E] to open')
                    if IsControlJustReleased(0, 38) then 
                        OpenShop(v.name)
                        break
                    end
                end
            end
            lib.hideTextUI()
        end
    end
end)

RegisterNuiCallback('close', function(_, cb)
    SetNuiFocus(false, false)
    currentLocation = nil
    cb('ok')
end)

RegisterNuiCallback('refresh', function(_, cb)
    local vehs, shop = lib.callback.await('usedcar:getvehicles', false, currentLocation)
    cb({veh = vehs, s = shop})
end)

RegisterNuiCallback('sellveh', function(veh, cb)
    if not veh.price or veh.price < 1 then
        return Config.Notify('Állíts be árat!', 3000, 'error')
    end
    if not veh.name then 
        return Config.Notify('Állíts be nevet!', 3000, 'error')
    end
    lib.callback.await('usedcar:sellveh', false, veh, currentLocation)
    cb('ok')
end)

RegisterNuiCallback('remove', function(_, cb)
    lib.callback.await('usedcar:removecar', false, _)
    cb('ok')
end)

RegisterNuiCallback('tesztveh', function(data, cb)
    cb('ok')
    if not currentLocation then return end
    local model = lib.callback.await('usedcar:getModel', false, data)

    local ped = cache.ped
    local c = GetSpawn(data.location)

    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(1)
    end

    local veh = CreateVehicle(model, c.x, c.y, c.z, c.w, false, false)
    SetEntityCoords(ped, c.x, c.y, c.z, false, false, false, false)
    TaskWarpPedIntoVehicle(ped, veh, -1)

    local time = 60000 * Config.TesztTime

    while time ~= 0 do
        Wait(1000)
        if not IsPedInAnyVehicle(ped, false) then break end
        time = time - 1000
        lib.showTextUI(('%ss'):format(time/1000), {
            icon = 'clock'
        })
    end

    lib.hideTextUI()
    DeleteVehicle(veh)
    local pc = GetPedByLocation(data.location)

    SetEntityCoords(ped, pc.x, pc.y, pc.z, false, false, false, false)

    lib.callback.await('usedcar:reloadrouting', false)
end)

RegisterNuiCallback('buycar', function(data, cb)
    lib.callback.await('usedcar:buycar', false, data)
    cb('ok')
end)
