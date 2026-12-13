local pending = {}
-- A station reopens its menu straight after each craft (client/craft.lua
-- OpenCrafting loop). A recipe may be shorter than Cooldowns.menu, so one
-- finished craft earns one menu request that skips the menu cooldown.
local reopenAllowed = {}

local function tooFast(src, key)
    if onCooldown(src, key) then
        return true
    end
    startCooldown(src, key, Cooldowns[key])
    return false
end

local function notify(src, message, kind)
    Kora.notify.send(src, { title = Kora.lang('title'), message = message, type = kind or 'error' })
end

local function resolveStation(src, stationId, key)
    local station = validId(stationId) and Stations[stationId]
    local location = station and type(key) == 'number' and station.locations[key]
    if not location then
        return nil, Kora.lang('error.station_unavailable')
    end
    if not isNear(src, location.coords) then
        return nil, Kora.lang('error.too_far')
    end
    if not locationAllowed(src, location) then
        return nil, Kora.lang('error.cannot_use_station')
    end
    return station, location
end

local function itemLabel(shared, name)
    local info = itemEntry(shared, name)
    return info and info.label or name
end

local function craftable(src, station, recipeId)
    if not validId(recipeId) then
        return nil, Kora.lang('error.unknown_recipe')
    end

    local onStation = false
    for _, id in ipairs(station.data.recipes) do
        if id == recipeId then
            onStation = true
            break
        end
    end
    local recipe = Recipes[recipeId]
    if not (onStation and recipe and recipeComplete(recipe)) then
        return nil, Kora.lang('error.recipe_unavailable')
    end

    local shared = allItems()
    if type(shared[recipe.receive.item]) ~= 'table' then
        return nil, Kora.lang('error.result_item_missing')
    end

    if recipe.skill and (recipe.level or 0) > 0 then
        local has = HasSkillLevel(src, recipe.skill, recipe.level)
        if has == nil then
            return nil, Kora.lang('error.skills_unavailable')
        end
        if not has then
            return nil, Kora.lang('error.need_level', recipe.level)
        end
    end

    local missing = {}
    for _, entry in ipairs(recipe.give) do
        if not Kora.bridge.hasItem(src, entry.item, entry.amount) then
            missing[#missing + 1] = ('%dx %s'):format(entry.amount, itemLabel(shared, entry.item))
        end
    end
    if #missing > 0 then
        return nil, Kora.lang('error.need_items', table.concat(missing, ', '))
    end

    return recipe
end

local function takeItems(src, give)
    local taken = {}
    for _, entry in ipairs(give) do
        if not entry.keep then
            if not Kora.bridge.removeItem(src, entry.item, entry.amount) then
                for _, back in ipairs(taken) do
                    Kora.bridge.addItem(src, back.item, back.amount)
                end
                return false
            end
            taken[#taken + 1] = entry
        end
    end
    return true, taken
end

Kora.callback.register('kora_crafting:menu', function(src, stationId, key)
    if reopenAllowed[src] then
        reopenAllowed[src] = nil
    elseif tooFast(src, 'menu') then
        return false, Kora.lang('error.slow_down')
    end
    if not DataLoaded then
        return false, Kora.lang('error.loading')
    end
    local station, err = resolveStation(src, stationId, key)
    if not station then
        return false, err
    end

    local shared, skills, levels = allItems(), GetSkills() or {}, {}
    local list = {}

    for _, id in ipairs(station.data.recipes) do
        local recipe = Recipes[id]
        if recipe and recipeComplete(recipe) then
            local made = itemEntry(shared, recipe.receive.item)
            local entry = {
                id = id,
                label = recipe.label,
                makes = {
                    item = recipe.receive.item,
                    label = made and made.label or recipe.receive.item,
                    image = made and made.image or nil,
                    amount = recipe.receive.amount,
                },
                give = {},
                missing = false,
                xp = recipe.xp,
                level = recipe.level,
            }

            for _, material in ipairs(recipe.give) do
                local info = itemEntry(shared, material.item)
                local has = Kora.bridge.hasItem(src, material.item, material.amount) and true or false
                if not has then
                    entry.missing = true
                end
                entry.give[#entry.give + 1] = {
                    item = material.item,
                    label = info and info.label or material.item,
                    amount = material.amount,
                    keep = material.keep,
                    has = has,
                }
            end

            if recipe.skill then
                entry.skill = tostring(skills[recipe.skill] or recipe.skill)
                if (recipe.level or 0) > 0 then
                    if levels[recipe.skill] == nil then
                        levels[recipe.skill] = SkillLevel(src, recipe.skill) or false
                    end
                    local level = levels[recipe.skill]
                    if not level then
                        entry.locked = Kora.lang('error.skills_unavailable')
                    elseif level < recipe.level then
                        entry.locked = Kora.lang('error.skill_level', entry.skill, recipe.level, level)
                    end
                end
            end

            list[#list + 1] = entry
        end
    end

    return { label = station.data.label, recipes = list }
end)

Kora.callback.register('kora_crafting:begin', function(src, stationId, key, recipeId)
    if tooFast(src, 'begin') then
        return false, Kora.lang('error.slow_down')
    end
    if not DataLoaded then
        return false, Kora.lang('error.loading')
    end

    local now = GetGameTimer()
    if pending[src] and now < pending[src].expires then
        return false, Kora.lang('error.already_crafting')
    end

    local station, err = resolveStation(src, stationId, key)
    if not station then
        return false, err
    end
    local recipe, why = craftable(src, station, recipeId)
    if not recipe then
        return false, why
    end

    local duration = recipe.progress.time
    pending[src] = {
        station = stationId,
        key = key,
        recipe = recipeId,
        started = now,
        duration = duration,
        expires = now + duration + 15000,
    }

    local anim = recipe.anim.dict ~= ''
            and recipe.anim.clip ~= ''
            and { dict = recipe.anim.dict, clip = recipe.anim.clip, flag = recipe.anim.flag }
        or nil
    return {
        time = duration,
        label = recipe.progress.label ~= '' and recipe.progress.label or DefaultProgress.label,
        disable = recipe.progress.disable,
        anim = anim,
    }
end)

Kora.callback.register('kora_crafting:finish', function(src)
    local job = pending[src]
    pending[src] = nil
    if not job then
        return false, Kora.lang('error.nothing_crafting')
    end
    reopenAllowed[src] = true

    local now = GetGameTimer()
    if now > job.expires then
        return false, Kora.lang('error.took_too_long')
    end
    if now - job.started < job.duration - 1000 then
        Kora.logging.warn(
            'craft.finished_too_quickly',
            'Player finished a craft faster than its duration',
            { playerId = src, recipe = job.recipe, elapsedMs = now - job.started, durationMs = job.duration }
        )
        return false, Kora.lang('error.too_quick')
    end

    local station, err = resolveStation(src, job.station, job.key)
    if not station then
        return false, err
    end
    local recipe, why = craftable(src, station, job.recipe)
    if not recipe then
        return false, why
    end

    local took, taken = takeItems(src, recipe.give)
    if not took then
        return false, Kora.lang('error.take_materials')
    end

    if not Kora.bridge.addItem(src, recipe.receive.item, recipe.receive.amount) then
        for _, back in ipairs(taken) do
            Kora.bridge.addItem(src, back.item, back.amount)
        end
        return false, Kora.lang('error.inventory_full')
    end

    if recipe.skill and (recipe.xp or 0) > 0 then
        GiveSkillXp(src, recipe.skill, recipe.xp)
    end
    notify(src, Kora.lang('player.made', recipe.receive.amount, itemLabel(allItems(), recipe.receive.item)), 'success')
    return true
end)

RegisterNetEvent('kora_crafting:server:cancel', function()
    if pending[source] then
        reopenAllowed[source] = true
    end
    pending[source] = nil
end)

AddEventHandler('playerDropped', function()
    pending[source] = nil
    reopenAllowed[source] = nil
end)
