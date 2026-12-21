--[[ ============================================================
     ODYSSEY PROJECT — LOADER SANS KEY
     - Télécharge main.lua depuis GitHub raw
     - Vérifie la version distante (version.txt)
     - Anti-double-charge (variable globale)
     - Affiche une popup de chargement
     ============================================================ ]]

-- URL de base de TON repo GitHub raw
-- ⚠️ REMPLACE "TonUser" par ton pseudo GitHub réel
local BASE_URL = "https://raw.githubusercontent.com/TonUser/odyssey-project/main/"

local ODYSSEY_VERSION = "1.0.0"
local LOADER_NAME = "ODYSSEY LOADER"

-- Anti-double-charge : si déjà chargé, on stoppe
if _G._ODYSSEY_LOADED then
    warn("[ODYSSEY] Déjà chargé — annulation du 2e lancement.")
    return
end
_G._ODYSSEY_LOADED = true

-- UI de chargement (popup simple)
local function ShowLoader(text)
    local ok, pcall_result = pcall(function()
        local sg = game:GetService("StarterGui")
        sg:SetCore("SendNotification", {
            Title = LOADER_NAME,
            Text = text,
            Duration = 3,
        })
    end)
    if not ok then
        warn("[ODYSSEY] Notification échouée : " .. tostring(pcall_result))
    end
end

-- Vérification de version distante (optionnel, non bloquant)
local function CheckVersion()
    local ok, res = pcall(function()
        return game:HttpGet(BASE_URL .. "version.txt")
    end)
    if ok and res then
        local remoteVersion = tostring(res):gsub("%s+", "")
        if remoteVersion ~= ODYSSEY_VERSION then
            ShowLoader(("⚠️ Version distante (%s) ≠ locale (%s)"):format(remoteVersion, ODYSSEY_VERSION))
        end
    end
end

-- Téléchargement principal de main.lua
local function LoadMain()
    ShowLoader("Chargement en cours…")
    local ok, source = pcall(function()
        return game:HttpGet(BASE_URL .. "main.lua")
    end)
    if not ok then
        ShowLoader("❌ Impossible de télécharger main.lua")
        warn("[ODYSSEY] Erreur HttpGet : " .. tostring(source))
        return
    end
    if #source < 10 then
        ShowLoader("❌ main.lua vide ou invalide")
        warn("[ODYSSEY] Source trop courte.")
        return
    end

    local fn, err = loadstring(source, "ODYSSEY_MAIN")
    if not fn then
        ShowLoader("❌ Erreur syntaxique dans main.lua")
        warn("[ODYSSEY] Erreur loadstring : " .. tostring(err))
        return
    end

    local runOk, runErr = pcall(fn)
    if not runOk then
        ShowLoader("❌ main.lua a planté à l'exécution")
        warn("[ODYSSEY] Erreur run : " .. tostring(runErr))
        return
    end

    ShowLoader("✅ Chargé (v" .. ODYSSEY_VERSION .. ")")
end

-- Démarrage
task.spawn(function()
    CheckVersion()
    LoadMain()
end)
