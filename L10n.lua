local _, ns = ...

-- Translations of BeastScout's own text.
--
-- Keys are the English text itself, so code reads like it always did:
--   ns.T("Attack speed")                          -> "Velocidade de ataque"
--   ns.T("Upgrade for %s: %s", pet, list)         -> string.format on the translation
-- A text with no translation shows in English, so a missing line never breaks
-- anything. Each language lives in Locales/<code>.lua and fills
-- ns.LOCALES[<code>] with { [English] = translation }.
--
-- Skill and family names come from the game itself (by spell ID and from the
-- beasts you've seen), so they follow the game's own words when the chosen
-- language is the game's language. Diet kinds are translated here.
--
-- The language is picked in the settings window (BeastScoutDB.language:
-- "auto" follows the game, or a code such as "enUS" or "ptBR"); it applies
-- after a /reload.

ns.LOCALES = ns.LOCALES or {}

-- Languages offered in the settings: code, name in that language.
ns.LANGUAGES = {
    { "auto", "Game language" },
    { "enUS", "English" },
    { "ptBR", "Português (Brasil)" },
}

local active = {}
ns.LANG = "enUS"

local L = setmetatable({}, { __index = function(_, key)
    local text = active[key]
    if text == nil then return key end
    return text
end })
ns.L = L

-- Translated text; with arguments, formatted like string.format.
function ns.T(key, ...)
    local text = L[key]
    if select("#", ...) > 0 then return text:format(...) end
    return text
end

local function GameLocale()
    local code = GetLocale and GetLocale() or "enUS"
    if code == "enGB" then code = "enUS" end
    return code
end

-- Picks the language from BeastScoutDB.language. Called once the saved
-- variables are loaded.
function ns.ApplyLanguage()
    local want = BeastScoutDB and BeastScoutDB.language or "auto"
    if want == "auto" then want = GameLocale() end
    if want ~= "enUS" and ns.LOCALES[want] then
        active, ns.LANG = ns.LOCALES[want], want
    else
        active, ns.LANG = {}, "enUS"
    end
end

-- The game speaks the chosen language, so its own names can be used.
local function GameSpeaksIt()
    return ns.LANG ~= "enUS" and GameLocale() == ns.LANG
end

-- A skill's name in the chosen language: the game's own name for its spell,
-- else the English key ("Bite").
function ns.AbilityLabel(english)
    if english and GameSpeaksIt() and ns.AbilityNames then
        for _, pair in ipairs(ns.AbilityNames()) do
            if pair[2] == english and pair[1] ~= english then return pair[1] end
        end
    end
    return english
end

-- A family's name in the chosen language: the game's name, learned from the
-- beasts you've seen (BeastScoutDB.familyNames), else the English key ("Cat").
function ns.FamilyLabel(english)
    if english and GameSpeaksIt() then
        for localName, key in pairs(BeastScoutDB and BeastScoutDB.familyNames or {}) do
            if key == english then return localName end
        end
    end
    return english
end

-- A diet kind ("Meat", "Raw Fish") in the chosen language.
function ns.DietLabel(kind)
    return L[kind]
end
