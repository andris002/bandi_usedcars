local ESX = exports['es_extended']:getSharedObject()

CreateThread(function()
    exports.oxmysql:execute([=[
        CREATE TABLE IF NOT EXISTS `used_cars` (
        `owner` varchar(50) DEFAULT NULL,
        `plate` varchar(50) NOT NULL,
        `name` varchar(50) DEFAULT NULL,
        `location` varchar(50) DEFAULT NULL,
        `price` INT DEFAULT '0',
        PRIMARY KEY (`plate`)
        )
    ]=])
end)

lib.callback.register('usedcar:getvehicles', function(src, l)
    local p = ESX.GetPlayerFromId(src)
    if not p then return end

    local vehs = MySQL.query.await('SELECT * FROM owned_vehicles WHERE owner = ?', {p.identifier})
    local s = MySQL.query.await('SELECT * FROM used_cars WHERE location = ?', {l})

    local user = {
        money = p.getMoney(),
        identifier = p.identifier
    }

    return vehs, {veh = s, name = l}, user
end)

lib.callback.register('usedcar:sellveh', function(src, data, loc)
    local p = ESX.GetPlayerFromId(src)
    if not p then return end

    MySQL.insert.await('INSERT INTO used_cars (owner, plate, location, price, name) VALUES (?, ?, ?, ?, ?)', {data.owner, data.plate, loc, data.price, data.name})
    MySQL.update.await('UPDATE owned_vehicles SET owner = NULL WHERE owner = ? AND plate = ?', {data.owner, data.plate})
end)

lib.callback.register('usedcar:removecar', function(src, data)
    local p = ESX.GetPlayerFromId(src)
    if not p then return end

    if data.owner ~= p.identifier then return DropPlayer(src, "Cheater") end

    MySQL.query.await('DELETE FROM used_cars WHERE owner = ? AND plate = ?', {data.owner, data.plate})
    MySQL.update.await('UPDATE owned_vehicles SET owner = ? WHERE plate = ?', {p.identifier, data.plate})
end)

lib.callback.register('usedcar:getModel', function(src, data)
    local vehicle = MySQL.scalar.await('SELECT vehicle FROM owned_vehicles WHERE plate = ?', {data.plate})
    local model = json.decode(vehicle).model

    SetPlayerRoutingBucket(src, src)

    return model
end)

lib.callback.register('usedcar:reloadrouting', function(src)
    SetPlayerRoutingBucket(src, 0)
end)

lib.callback.register('usedcar:buycar', function(src, data)
    local p = ESX.GetPlayerFromId(src)
    if not p then return end

    if p.getMoney() >= data.price then
        MySQL.query.await('DELETE FROM used_cars WHERE owner = ? AND plate = ?', {data.owner, data.plate})
        MySQL.update.await('UPDATE owned_vehicles SET owner = ? WHERE plate = ?', {p.identifier, data.plate})
        p.removeMoney(data.price)
        
        local target = ESX.GetPlayerFromIdentifier(data.owner)
        if target then 
            target.addAccountMoney('bank', data.price)
            Config.Notify("Megvették az autódat", 3000, 'info', target.source)
        else 
            local acc = json.decode(MySQL.scalar.await('SELECT accounts FROM users WHERE identifier = ?', {data.owner}))
            acc.bank = acc.bank + data.price
            MySQL.update.await('UPDATE users SET accounts = ? WHERE identifier = ?', {json.encode(acc), data.owner})
        end
    else
        Config.Notify("Nincs elég pénzed", 3000, 'error', src)
    end
end)