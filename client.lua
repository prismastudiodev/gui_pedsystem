
local currentPedModel = nil
local originalPedModel = nil
local currentOutfitIndex = 0
local isDead = false
local isSettingModel = false
local maxHealth = 600
local lastExpressionApplied = 0
local temporaryPedTimer = nil
local isTemporaryPed = false
local isInCharacterSelection = false
local currentCharacterId = nil

RegisterNetEvent('vorpcharacter:openMenu')
AddEventHandler('vorpcharacter:openMenu', function()
    isInCharacterSelection = true
    TriggerServerEvent("setped:requestAllCharacterPeds")
end)

local currentPedModel = nil
local originalPedModel = nil
local currentOutfitIndex = 0
local isDead = false
local isSettingModel = false
local maxHealth = 600
local lastExpressionApplied = 0
local temporaryPedTimer = nil
local isTemporaryPed = false
local isInCharacterSelection = false
local currentCharacterId = nil

RegisterNetEvent('vorpcharacter:openMenu')
AddEventHandler('vorpcharacter:openMenu', function()
    isInCharacterSelection = true
    TriggerServerEvent("setped:requestAllCharacterPeds")
end)

RegisterNetEvent('vorpcharacter:closeMenu')
AddEventHandler('vorpcharacter:closeMenu', function()
    isInCharacterSelection = false
    currentCharacterId = nil
    local ped = PlayerPedId()
    local sex = Citizen.InvokeNative(0x8E684FCE6D9D1E1E, ped)
    local defaultModel = (sex == 1) and "mp_female" or "mp_male"
    SetPlayerModel(defaultModel, 0)
end)

RegisterNetEvent('vorpcharacter:characterFocused')
AddEventHandler('vorpcharacter:characterFocused', function(characterData)
    if not characterData or not characterData.charIdentifier then return end
    currentCharacterId = characterData.charIdentifier
    TriggerServerEvent("setped:requestCharPed", currentCharacterId)
end)

function ApplyPedInCharacterSelection(model, outfitIndex)
    if isSettingModel or not isInCharacterSelection then return false end
    isSettingModel = true
    local modelHash = GetHashKey(model)
    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do Wait(50) end
    Citizen.InvokeNative(0xED40380076A31506, PlayerId(), modelHash, false)
    Wait(1000)
    local ped = PlayerPedId()
    Citizen.InvokeNative(0xAEB40615337EF1E3, ped, true, true)
    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
    Citizen.InvokeNative(0xCC8CA3E88256E58F, ped, 0, 1, 1, 1, false)
    Citizen.InvokeNative(0xAAB86462966168CE, ped, 1)
    if outfitIndex and tonumber(outfitIndex) then
        Citizen.InvokeNative(0x77FF8D35EEC6BBC4, ped, tonumber(outfitIndex), 0)
    end
    Citizen.InvokeNative(0x89F5E7ADECCCB49C, ped, "default")
    SetModelAsNoLongerNeeded(modelHash)
    currentPedModel = model
    currentOutfitIndex = tonumber(outfitIndex) or 0
    isSettingModel = false
    return true
end

RegisterNetEvent("setped:receiveCharPed")
AddEventHandler("setped:receiveCharPed", function(pedModel, outfitIndex)
    if not isInCharacterSelection then return end
    if pedModel then
        ApplyPedInCharacterSelection(pedModel, outfitIndex or 0)
    else
        local ped = PlayerPedId()
        local sex = Citizen.InvokeNative(0x8E684FCE6D9D1E1E, ped)
        local defaultModel = (sex == 1) and "mp_female" or "mp_male"
        SetPlayerModel(defaultModel, 0)
    end
end)

RegisterNetEvent("setped:receiveAllCharacterPeds")
AddEventHandler("setped:receiveAllCharacterPeds", function(characterPeds)
    -- received character ped info (UI can use this)
end)

RegisterNetEvent('vorpcharacter:characterSelected')
AddEventHandler('vorpcharacter:characterSelected', function(characterData)
    if not characterData or not characterData.charIdentifier then return end
    currentCharacterId = characterData.charIdentifier
    if currentPedModel then
        Citizen.Wait(2000)
        SetPlayerModel(currentPedModel, currentOutfitIndex)
    end
    TriggerServerEvent("setped:characterSelected", currentCharacterId)
end)

function SetPlayerModel(model, outfitIndex, preserveAppearance)
    if isSettingModel then return false end
    isSettingModel = true
    local modelHash = GetHashKey(model)
    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do Wait(50) end
    local ped = PlayerPedId()
    local preserve = preserveAppearance or false
    if preserve then
        ApplyPedAppearance(ped, true)
    else
        Citizen.InvokeNative(0xED40380076A31506, PlayerId(), modelHash, false)
        Wait(1000)
    end
    Citizen.InvokeNative(0xED40380076A31506, PlayerId(), modelHash, false)
    Wait(1000)
    ped = PlayerPedId()
    Citizen.InvokeNative(0xAEB40615337EF1E3, ped, true, true)
    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
    Citizen.InvokeNative(0xCC8CA3E88256E58F, ped, 0, 1, 1, 1, false)
    Citizen.InvokeNative(0xAAB86462966168CE, ped, 1)
    if outfitIndex and tonumber(outfitIndex) then
        Citizen.InvokeNative(0x77FF8D35EEC6BBC4, ped, tonumber(outfitIndex), 0)
    end
    SetEntityHealth(ped, maxHealth)
    RestorePedStamina(ped, 1065330373)
    Citizen.InvokeNative(0x89F5E7ADECCCB49C, ped, "default")
    SetModelAsNoLongerNeeded(modelHash)
    currentPedModel = model
    currentOutfitIndex = tonumber(outfitIndex) or 0
    isSettingModel = false
    return true
end

function RestoreOriginalPed()
    if originalPedModel and not isSettingModel then
        isTemporaryPed = false
        SetPlayerModel(originalPedModel, currentOutfitIndex)
        if temporaryPedTimer then
            temporaryPedTimer = nil
        end
    end
end

function SetTemporaryPlayerModel(model, outfitIndex, duration)
    if isSettingModel then return false end
    if not originalPedModel then
        originalPedModel = GetEntityModel(PlayerPedId())
    end
    SetPlayerModel(model, outfitIndex)
    isTemporaryPed = true
    if temporaryPedTimer then temporaryPedTimer = nil end
    if duration and duration > 0 then
        temporaryPedTimer = Citizen.SetTimeout(duration * 1000, function()
            RestoreOriginalPed()
        end)
    end
end

Citizen.CreateThread(function()
    while true do
        Wait(1000)
        if currentPedModel and not isSettingModel then
            local ped = PlayerPedId()
            local current = GetEntityModel(ped)
            local expected = GetHashKey(currentPedModel)
            if current ~= expected then
                SetPlayerModel(currentPedModel, currentOutfitIndex)
            end
        end
    end
end)

Citizen.CreateThread(function()
    local ped = PlayerPedId()
    local lastHealth = GetEntityHealth(ped)
    while true do
        Wait(1000)
        ped = PlayerPedId()
        local currentHealth = GetEntityHealth(ped)
        if currentPedModel and not isSettingModel and currentHealth < lastHealth and not isDead then
            Citizen.InvokeNative(0xAEB40615337EF1E3, ped, true, true)
            Citizen.InvokeNative(0x89F5E7ADECCCB49C, ped, "default")
        end
        lastHealth = currentHealth
    end
end)

RegisterNetEvent("setped:receiveTemporaryPed")
AddEventHandler("setped:receiveTemporaryPed", function(pedModel, outfitIndex, duration)
    if not pedModel or pedModel == "" then return end
    SetTemporaryPlayerModel(pedModel, outfitIndex, duration)
end)

RegisterNetEvent("setped:receivePedModel")
AddEventHandler("setped:receivePedModel", function(pedModel, outfitIndex)
    if not pedModel or pedModel == "" then return end
    if isTemporaryPed then
        originalPedModel = pedModel
        isTemporaryPed = false
    end
    currentPedModel = pedModel
    currentOutfitIndex = tonumber(outfitIndex) or 0
    Wait(500)
    SetPlayerModel(currentPedModel, currentOutfitIndex)
end)

AddEventHandler("vorp:onPlayerDeath", function()
    isDead = true
    if temporaryPedTimer then
        Citizen.ClearTimeout(temporaryPedTimer)
        temporaryPedTimer = nil
    end
end)

AddEventHandler("vorp:resurrectPlayer", function()
    isDead = false
    Wait(1000)
    if isTemporaryPed then
        RestoreOriginalPed()
    else
        SetPlayerModel(currentPedModel, currentOutfitIndex)
    end
end)

RegisterNetEvent("vorp:SelectedCharacter", function()
    isDead = false
    isTemporaryPed = false
    if temporaryPedTimer then
        Citizen.ClearTimeout(temporaryPedTimer)
        temporaryPedTimer = nil
    end
    TriggerServerEvent("setped:requestCurrentPed")
end)

RegisterNetEvent("setped:resetPedToDefault")
AddEventHandler("setped:resetPedToDefault", function()
    currentPedModel = nil
    TriggerServerEvent("setped:solicitarModeloPadrao")
    local ped = PlayerPedId()
    local sex = Citizen.InvokeNative(0x8E684FCE6D9D1E1E, ped)
    local defaultModel = (sex == 1) and "mp_female" or "mp_male"
    SetPlayerModel(defaultModel, currentOutfitIndex)
end)

RegisterNetEvent("setped:forcarModeloPadrao")
AddEventHandler("setped:forcarModeloPadrao", function(defaultModel)
    SetPlayerModel(defaultModel, 0)
    local ped = PlayerPedId()
    Wait(1000)
    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
    Citizen.InvokeNative(0xCC8CA3E88256E58F, ped, 0, 1, 1, 1, false)
    Citizen.InvokeNative(0xAAB86462966168CE, ped, 1)
    Citizen.InvokeNative(0x77FF8D35EEC6BBC4, ped, 0, 0)
    Citizen.InvokeNative(0x923583741DC87BCE, ped, "default")
    Citizen.InvokeNative(0x89F5E7ADECCCB49C, ped, "default")
end)

RegisterCommand("outfit", function(source, args)
    if not currentPedModel then
        TriggerEvent("vorp:TipRight", Config.GetMessage("no_custom_ped"), 5000)
        return
    end

    local index = tonumber(args[1])
    if not index or index < 0 or index > 100 then
        TriggerEvent("vorp:TipRight", Config.GetMessage("outfit_usage"), 5000)
        return
    end

    local ped = PlayerPedId()
    Citizen.InvokeNative(0x77FF8D35EEC6BBC4, ped, index, 0)
    currentOutfitIndex = index
    TriggerServerEvent("setped:saveOutfit", index)
    TriggerEvent("vorp:TipRight", Config.GetMessage("outfit_saved", index), 5000)
end)

function ApplyPedAppearance(ped, preserveComponents)
    if preserveComponents then
        local components = {}
        for i = 0, 12 do
            components[i] = {
                drawable = GetPedDrawableVariation(ped, i),
                texture = GetPedTextureVariation(ped, i),
                palette = GetPedPaletteVariation(ped, i)
            }
        end

        local props = {}
        for i = 0, 7 do
            props[i] = {
                drawable = GetPedPropIndex(ped, i),
                texture = GetPedPropTextureIndex(ped, i)
            }
        end

        local skinColor = GetPedHeadBlendData(ped)
        SetPlayerModel(currentPedModel, currentOutfitIndex)
        Wait(500)

        for i, data in pairs(components) do
            SetPedComponentVariation(ped, i, data.drawable, data.texture, data.palette)
        end

        for i, data in pairs(props) do
            if data.drawable ~= -1 then
                SetPedPropIndex(ped, i, data.drawable, data.texture, true)
            end
        end

        if skinColor then
            SetPedHeadBlendData(ped, skinColor[1], skinColor[2], skinColor[3], skinColor[4], skinColor[5], skinColor[6], skinColor[7], skinColor[8], skinColor[9], skinColor[10])
        end
    else
        SetPlayerModel(currentPedModel, currentOutfitIndex)
    end
end