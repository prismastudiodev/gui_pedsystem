local VORPcore = {}

TriggerEvent("getCore", function(core)
    VORPcore = core
end)

local function sendLog(webhook, title, desc, color)
    if not Config.Logs.Enabled then return end
    PerformHttpRequest(webhook, function() end, "POST", json.encode({
        username = "Sistema de PEDs",
        embeds = { {
            title = title,
            description = desc,
            color = color,
            footer = { text = "SYSTEM PED" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }}
    }), { ["Content-Type"] = "application/json" })
end

local function sendLogEntrou(pedModel, playerName, identifier, charidentifier)
    local msg = ("👤 **%s** (`%s`) entrou com o PED `%s` (Char: %s)"):format(playerName, identifier, pedModel, charidentifier)
    sendLog(Config.Logs.WebhookEntrou, "Jogador Entrou com PED", msg, 3066993)
end

local function sendLogSaiu(pedModel, playerName, identifier, charidentifier)
    local msg = ("🚪 **%s** (`%s`) saiu com o PED `%s` (Char: %s)"):format(playerName, identifier, pedModel, charidentifier)
    sendLog(Config.Logs.WebhookSaiu, "Jogador Saiu com PED", msg, 15105570)
end

local function sendLogAusente(pedModel, identifier, charidentifier, diasAusente)
    local msg = ("⚠️ O jogador `%s` (Char: %s) está há **%d dias** sem entrar com o PED `%s`"):format(identifier, charidentifier, diasAusente, pedModel)
    sendLog(Config.Logs.WebhookAusente, "PED Inativo", msg, 16753920)
end

local function sendLogADM(acao, adminName, adminId, targetName, targetId, modelo, charId)
    local charInfo = charId and ("(Char: %s)"):format(charId) or ""
    local msg = ("🛠️ **%s** (`%s`) %s o PED `%s` do jogador **%s** (`%s`) %s"):format(
        adminName, adminId, acao, modelo, targetName, targetId, charInfo
    )
    sendLog(Config.Logs.WebhookADM, "LOG ADMIN PED", msg, 3447003)
end

RegisterServerEvent("setped:requestCharPed")
AddEventHandler("setped:requestCharPed", function(charidentifier)
    local _source = source
    local User = VORPcore.getUser(_source)
    if not User then return end

    local Character = User.getUsedCharacter
    local identifier = Character.identifier

    exports.ghmattimysql:execute('SELECT ped_model, outfit_index FROM user_peds WHERE identifier = ? AND charidentifier = ? AND is_permanent = 1', 
    {identifier, charidentifier}, function(result)
        if result[1] then
            print("[PED] Enviando PED para char " .. charidentifier .. ": " .. result[1].ped_model)
            TriggerClientEvent('setped:receiveCharPed', _source, result[1].ped_model, result[1].outfit_index or 0)
        else
            print("[PED] Nenhum PED encontrado para char " .. charidentifier)
            TriggerClientEvent('setped:receiveCharPed', _source, nil, nil)
        end
    end)
end)

-- Evento para buscar todos os PEDs dos personagens de um jogador
RegisterServerEvent("setped:requestAllCharacterPeds")
AddEventHandler("setped:requestAllCharacterPeds", function()
    local _source = source
    local User = VORPcore.getUser(_source)
    if not User then return end

    local identifier = User.getUsedCharacter.identifier

    exports.ghmattimysql:execute('SELECT charidentifier, ped_model, outfit_index FROM user_peds WHERE identifier = ? AND is_permanent = 1', {identifier}, function(result)
        local characterPeds = {}
        for _, row in ipairs(result) do
            characterPeds[row.charidentifier] = {
                ped_model = row.ped_model,
                outfit_index = row.outfit_index or 0
            }
        end
        TriggerClientEvent("setped:receiveAllCharacterPeds", _source, characterPeds)
    end)
end)

-- Evento quando um personagem é selecionado
RegisterServerEvent("setped:characterSelected")
AddEventHandler("setped:characterSelected", function(charidentifier)
    local _source = source
    local User = VORPcore.getUser(_source)
    if not User then return end

    local Character = User.getUsedCharacter
    local identifier = Character.identifier

    -- Atualiza o last_login para este personagem
    exports.ghmattimysql:execute('UPDATE user_peds SET last_login = CURRENT_TIMESTAMP WHERE identifier = ? AND charidentifier = ?', 
    {identifier, charidentifier})
end)

-- Evento principal para solicitar PED atual
RegisterServerEvent("setped:requestCurrentPed")
AddEventHandler("setped:requestCurrentPed", function()
    local _source = source
    local User = VORPcore.getUser(_source)
    if not User then return end

    local Character = User.getUsedCharacter
    local identifier = Character.identifier
    local charidentifier = Character.charIdentifier

    exports.ghmattimysql:execute('SELECT ped_model, outfit_index FROM user_peds WHERE identifier = ? AND charidentifier = ? AND is_permanent = 1', {identifier, charidentifier}, function(result)
        if result[1] then
            TriggerClientEvent('setped:receivePedModel', _source, result[1].ped_model, result[1].outfit_index or 0)
            sendLogEntrou(result[1].ped_model, GetPlayerName(_source), identifier, charidentifier)
        end
    end)
end)

-- Evento quando jogador desconecta
AddEventHandler("playerDropped", function(reason)
    local _source = source
    local User = VORPcore.getUser(_source)
    if not User then return end

    local Character = User.getUsedCharacter
    local identifier = Character.identifier
    local charidentifier = Character.charIdentifier

    exports.ghmattimysql:execute('SELECT ped_model FROM user_peds WHERE identifier = ? AND charidentifier = ? AND is_permanent = 1', {identifier, charidentifier}, function(result)
        if result[1] then
            sendLogSaiu(result[1].ped_model, GetPlayerName(_source), identifier, charidentifier)
        end
    end)
end)

-- Comando setped (atualizado para usar charidentifier)
RegisterCommand("setped", function(source, args)
    local User = VORPcore.getUser(source)
    if not User then return end

    local targetId = tonumber(args[1])
    local pedModel = args[2]
    local permanence = string.lower(args[3] or "") == "permanente"
    local tempoSegundos = tonumber(args[4])

    if not targetId or not pedModel then
        TriggerClientEvent("vorp:TipRight", source, Config.GetMessage("setped_usage"), 7000)
        return
    end

    local targetUser = VORPcore.getUser(targetId)
    if not targetUser then
        TriggerClientEvent("vorp:TipRight", source, Config.GetMessage("invalidPlayer"), 5000)
        return
    end

    local targetChar = targetUser.getUsedCharacter
    local identifier = targetChar.identifier
    local charidentifier = targetChar.charIdentifier
    local adminName = GetPlayerName(source)
    local targetName = GetPlayerName(targetId)

    if permanence then
        exports.ghmattimysql:execute("REPLACE INTO user_peds (identifier, charidentifier, ped_model, is_permanent, expires_at) VALUES (?, ?, ?, 1, NULL)", {
            identifier, charidentifier, pedModel
        }, function()
            TriggerClientEvent("setped:receivePedModel", targetId, pedModel)
            TriggerClientEvent("vorp:TipRight", source, Config.GetMessage("setped_permanent_applied"), 4000)
            sendLogADM("setou", adminName, source, targetName, targetId, pedModel, charidentifier)
        end)
    else
        if not tempoSegundos or tempoSegundos <= 0 then
            TriggerClientEvent("vorp:TipRight", source, Config.GetMessage("setped_temporary_time_invalid"), 6000)
            return
        end

        local expiresAt = os.date("%Y-%m-%d %H:%M:%S", os.time() + tempoSegundos)

        exports.ghmattimysql:execute("REPLACE INTO user_peds (identifier, charidentifier, ped_model, is_permanent, expires_at) VALUES (?, ?, ?, 0, ?)", {
            identifier, charidentifier, pedModel, expiresAt
        }, function()
            TriggerClientEvent("setped:receivePedModel", targetId, pedModel)
            TriggerClientEvent("vorp:TipRight", source, Config.GetMessage("setped_temporary_applied", tempoSegundos), 5000)
            sendLogADM("setou temporariamente", adminName, source, targetName, targetId, pedModel, charidentifier)
        end)
    end
end)

-- Comando removeped (atualizado para usar charidentifier)
RegisterCommand("removeped", function(source, args)
    local _source = source
    local User = VORPcore.getUser(_source)
    if not User then return end

    if not args[1] then
        TriggerClientEvent("vorp:TipRight", _source, Config.GetMessage("removeped_no_target"), 5000)
        return
    end

    local targetId = tonumber(args[1])
    if not targetId then
        TriggerClientEvent("vorp:TipRight", _source, Config.GetMessage("removeped_invalid_id"), 5000)
        return
    end

    if User.getGroup ~= Config.AdminGroup then
        TriggerClientEvent("vorp:TipRight", _source, Config.GetMessage("removeped_no_permission"), 5000)
        return
    end

    local TargetUser = VORPcore.getUser(targetId)
    if not TargetUser then
        TriggerClientEvent("vorp:TipRight", _source, Config.GetMessage("invalidPlayer"), 5000)
        return
    end

    local targetChar = TargetUser.getUsedCharacter
    local identifier = targetChar.identifier
    local charidentifier = targetChar.charIdentifier

    exports.ghmattimysql:execute('SELECT ped_model FROM user_peds WHERE identifier = ? AND charidentifier = ?', {identifier, charidentifier}, function(result)
        if not result[1] then
            TriggerClientEvent("vorp:TipRight", _source, Config.GetMessage("removeped_not_found"), 5000)
            return
        end

        local pedModel = result[1].ped_model

        exports.ghmattimysql:execute('DELETE FROM user_peds WHERE identifier = ? AND charidentifier = ?', {identifier, charidentifier}, function()
            TriggerClientEvent("vorp:TipRight", _source, Config.GetMessage("removeped_removed", targetId), 5000)
            TriggerClientEvent("vorp:TipRight", targetId, Config.GetMessage("removeped_target_notified"), 5000)
            TriggerClientEvent("setped:resetPedToDefault", targetId)

            local adminName = GetPlayerName(source)
            local targetName = GetPlayerName(targetId)
            sendLogADM("removeu", adminName, source, targetName, targetId, pedModel, charidentifier)
        end)
    end)
end)

-- Função para remover PEDs expirados
function removerPedsExpirados()
    exports.ghmattimysql:execute("SELECT identifier, charidentifier, ped_model FROM user_peds WHERE is_permanent = 0 AND expires_at IS NOT NULL AND expires_at <= NOW()", {}, function(result)
        for _, row in ipairs(result) do
            local identifier = row.identifier
            local charidentifier = row.charidentifier
            local pedModel = row.ped_model

            -- Procurar o jogador online com esse identifier
            for _, playerId in ipairs(GetPlayers()) do
                local user = VORPcore.getUser(tonumber(playerId))
                if user then
                    local char = user.getUsedCharacter
                    if char.identifier == identifier and char.charIdentifier == charidentifier then
                        TriggerClientEvent("setped:resetPedToDefault", tonumber(playerId))
                        TriggerClientEvent("vorp:TipRight", tonumber(playerId), Config.GetMessage("temporary_expired"), 5000)
                        break
                    end
                end
            end

            -- Log de expiração
            sendLogADM("teve o PED expirado", "Sistema", "0", identifier, "-", pedModel, charidentifier)

            -- Remover do banco
            exports.ghmattimysql:execute('DELETE FROM user_peds WHERE identifier = ? AND charidentifier = ?', {identifier, charidentifier}, function()
                print(("[EXPIRAÇÃO] PED temporário %s do %s (char %s) foi removido."):format(pedModel, identifier, charidentifier))
            end)
        end
    end)
end

-- Thread para verificar PEDs expirados
Citizen.CreateThread(function()
    while true do
        removerPedsExpirados()
        Citizen.Wait(60 * 1000) -- Checa a cada 1 minuto
    end
end)

-- Função para checar ausência de PEDs
function checarAusenciaPED()
    exports.ghmattimysql:execute("SELECT * FROM user_peds WHERE is_permanent = 1", {}, function(peds)
        for _, ped in ipairs(peds) do
            local lastLoginRaw = ped.last_login

            if type(lastLoginRaw) == "number" then
                local timestamp = math.floor(lastLoginRaw / 1000)
                local lastLoginDate = os.date("*t", timestamp)

                local diasAusente = os.difftime(os.time(), os.time(lastLoginDate)) / 86400

                if diasAusente >= Config.Logs.DiasPermitidosAusente then
                    sendLogAusente(ped.ped_model, ped.identifier, ped.charidentifier, math.floor(diasAusente))
                end
            end
        end
    end)
end

-- Evento para salvar outfit
RegisterServerEvent("setped:saveOutfit")
AddEventHandler("setped:saveOutfit", function(outfitIndex)
    local _source = source
    local User = VORPcore.getUser(_source)
    if not User then return end

    local Character = User.getUsedCharacter
    local identifier = Character.identifier
    local charidentifier = Character.charIdentifier

    exports.ghmattimysql:execute('UPDATE user_peds SET outfit_index = ? WHERE identifier = ? AND charidentifier = ?', {
        outfitIndex, identifier, charidentifier
    })
end)

-- Evento para solicitar modelo padrão
RegisterServerEvent("setped:solicitarModeloPadrao")
AddEventHandler("setped:solicitarModeloPadrao", function()
    local _source = source
    local User = VORPcore.getUser(_source)
    if not User then return end

    local Character = User.getUsedCharacter
    local sex = Character.sex -- "m" ou "f"

    local defaultModel = (sex == "f") and "mp_female" or "mp_male"
    TriggerClientEvent("setped:forcarModeloPadrao", _source, defaultModel)
end)

-- Comando para limpar PEDs expirados manualmente
RegisterCommand("limparpeds", function(source)
    if source ~= 0 then
        local User = VORPcore.getUser(source)
        if not User or User.getGroup ~= Config.AdminGroup then
            TriggerClientEvent("vorp:TipRight", source, Config.GetMessage("noPermission"), 5000)
            return
        end
    end
    
    removerPedsExpirados()
    print("🧹 PEDs temporários expirados foram limpos.")
    
    if source ~= 0 then
        TriggerClientEvent("vorp:TipRight", source, Config.GetMessage("peds_cleared"), 5000)
    end
end)


RegisterServerEvent("setped:solicitarModeloPadrao")
AddEventHandler("setped:solicitarModeloPadrao", function()
    local _source = source
    local User = VORPcore.getUser(_source)
    if not User then return end

    local Character = User.getUsedCharacter
    local sex = Character.sex

    local defaultModel = (sex == "f") and "mp_female" or "mp_male"
    TriggerClientEvent("setped:forcarModeloPadrao", _source, defaultModel)
end)