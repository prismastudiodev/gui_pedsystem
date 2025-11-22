Config = {}

-- Grupo que tem permissão para definir PEDs permanentes/remover
Config.AdminGroup = "admin"

-- Configuração para integração com Murphy_Creator
Config.MurphyCreator = {
    Enabled = true,
    ApplyInSelection = true, -- Aplicar PEDs na tela de seleção
    UpdateOnSelect = true    -- Atualizar last_login ao selecionar personagem
}

-- Messages
-- Localization / Messages
-- Set Config.Locale to "pt" (Português) or "en" (English)
Config.Locale = "pt"

Config.Messages = {
    pt = {
        prefix = "^3[SETPED]^0 ",
        success = "PED alterado com sucesso para %s",
        successPermanent = "PED permanente definido como %s",
        successTemporary = "PED temporário definido como %s",
        error = "Erro ao alterar PED",
        invalidModel = "Modelo de PED inválido ou não encontrado",
        noPermission = "Você não tem permissão para usar este comando",
        invalidPlayer = "Jogador não encontrado",
        adminOnly = "Apenas administradores podem definir PEDs permanentes",
        usage = "Uso: /setped [id] [modelo] [permanente/temporario]",
        no_custom_ped = "[PED] Você não está usando um PED customizado!",
        outfit_usage = "[PED] Use: /outfit",
        outfit_saved = "[PED] Outfit %d salvo e aplicado.",
        setped_temporary_time_invalid = "Defina um tempo válido em segundos para o PED temporário.",
        setped_usage = "Uso correto: /setped [id] [modelo] [permanente/temporario] [segundos]",
        setped_permanent_applied = "PED permanente aplicado!",
        setped_temporary_applied = "PED temporário aplicado! Expira em %d segundos.",
        temporary_expired = "[PED] Seu PED temporário expirou.",
        removeped_no_target = "[PED] Uso: /removeped [id]",
        removeped_invalid_id = "[PED] ID inválido!",
        removeped_no_permission = "[PED] Sem permissão para remover PEDs.",
        removeped_not_found = "[PED] Nenhum PED encontrado para o jogador alvo.",
        removeped_removed = "[PED] PED permanente removido do ID %d",
        removeped_target_notified = "[PED] Seu PED foi removido por um administrador.",
        peds_cleared = "[PED] PEDs expirados limpos com sucesso.",
    },
    en = {
        prefix = "^3[SETPED]^0 ",
        success = "PED changed successfully to %s",
        successPermanent = "Permanent PED set to %s",
        successTemporary = "Temporary PED set to %s",
        error = "Error changing PED",
        invalidModel = "Invalid or missing PED model",
        noPermission = "You do not have permission to use this command",
        invalidPlayer = "Player not found",
        adminOnly = "Only administrators can set permanent PEDs",
        usage = "Usage: /setped [id] [model] [permanent/temporary]",
        no_custom_ped = "[PED] You are not using a custom PED!",
        outfit_usage = "[PED] Use: /outfit",
        outfit_saved = "[PED] Outfit %d saved and applied.",
        setped_temporary_time_invalid = "Please provide a valid duration in seconds for temporary PEDs.",
        setped_usage = "Correct usage: /setped [id] [model] [permanent/temporary] [seconds]",
        setped_permanent_applied = "Permanent PED applied!",
        setped_temporary_applied = "Temporary PED applied! Expires in %d seconds.",
        temporary_expired = "[PED] Your temporary PED has expired.",
        removeped_no_target = "[PED] Usage: /removeped [id]",
        removeped_invalid_id = "[PED] Invalid ID!",
        removeped_no_permission = "[PED] No permission to remove PEDs.",
        removeped_not_found = "[PED] No PED found for the target player.",
        removeped_removed = "[PED] Permanent PED removed from ID %d",
        removeped_target_notified = "[PED] Your PED was removed by an administrator.",
        peds_cleared = "[PED] Expired PEDs cleared successfully.",
    }
}

-- Helper: get localized message and support format strings
function Config.GetMessage(key, ...)
    local lang = Config.Locale or "pt"
    local msgs = Config.Messages[lang] or Config.Messages["pt"]
    local template = msgs and msgs[key] or key
    if not template then return key end
    if select('#', ...) > 0 then
        return string.format(template, ...)
    end
    return template
end

Config.Logs = {
    Enabled = true,

    -- Webhooks separados
    WebhookEntrou = "YOUR WEBHOOK HERE - WELCOME",
    WebhookSaiu = "YOUR WEBHOOK HERE - EXIT",
    WebhookAusente = "YOUR WEBHOOK HERE - AFK",
    WebhookADM = "YOUR WEBHOOK HERE - ADM",

    DiasPermitidosAusente = 3,       -- Quantos dias a pessoa pode ficar sem logar
    NotificarAusencia = true         -- Ativar checagem automática de ausência
}
