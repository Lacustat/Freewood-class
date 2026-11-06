-- Freewood-Class: Klassen-Seiten mit fertigen Makros.
-- Die Makros stehen in MacroData.lua (FreewoodClassMacros[KLASSE] = Liste). Ins Makrobuch legen geht nur ausserhalb des Kampfes.
-- Je Makro gilt der Name (n) als Kennung: ein vorhandenes Makro mit demselben Namen wird aktualisiert statt doppelt angelegt.

local ADDON, NS = ...

local FW = _G.Freewood
if not FW or not FW:RequireAPI(1, ADDON) then
    return
end

local L = FW.L

local function GetMeta(field)
    local fn = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    if fn then
        local ok, value = pcall(fn, ADDON, field)
        if ok then
            return value
        end
    end
    return nil
end

local Class = FW:NewModule("Class", {
    version = GetMeta("Version") or "dev",
    title = L.CLASS_TITLE,
    description = L.CLASS_DESC,
    defaults = { settings = {} },
})
NS.Class = Class
FW.Class = Class

local MAX_ACCOUNT = _G.MAX_ACCOUNT_MACROS or 120
local MAX_CHAR = _G.MAX_CHARACTER_MACROS or 18

-- Reihenfolge der Klassen in der Liste
Class.ORDER = { "HUNTER", "WARRIOR", "MAGE", "ROGUE", "PRIEST", "PALADIN", "DRUID", "SHAMAN", "WARLOCK" }

-- Klassen mit Pet-Regler (Seite folgt)
Class.HAS_PET = { HUNTER = true, WARLOCK = true }

function Class.PlayerClass()
    local _, token = UnitClass("player")
    return token
end

function Class.ClassName(token)
    local names = _G.LOCALIZED_CLASS_NAMES_MALE or {}
    return names[token] or token
end

function Class.ClassColor(token)
    local c = _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[token]
    if c then
        return c.r, c.g, c.b
    end
    return 1, 1, 1
end

function Class:Macros(token)
    local all = _G.FreewoodClassMacros
    return (all and all[token]) or {}
end

-- Platz im Makrobuch des Charakters oder des Accounts: Index eines gleichnamigen Makros oder nil
function Class.FindMacro(name)
    local numAccount, numChar = GetNumMacros()
    for i = 1, numAccount do
        if GetMacroInfo(i) == name then
            return i
        end
    end
    for i = MAX_ACCOUNT + 1, MAX_ACCOUNT + numChar do
        if GetMacroInfo(i) == name then
            return i
        end
    end
    return nil
end

-- Legt ein Makro an oder aktualisiert das gleichnamige. Rueckgabe: "added", "updated" oder nil, Grund
function Class:CopyToBook(macro)
    if InCombatLockdown() then
        return nil, L.CLASS_IN_COMBAT
    end
    local existing = Class.FindMacro(macro.n)
    if existing then
        local ok = pcall(EditMacro, existing, macro.n, nil, macro.b)
        if ok then
            return "updated"
        end
        return nil, L.CLASS_FAILED
    end
    local numAccount, numChar = GetNumMacros()
    local perCharacter
    if numChar < MAX_CHAR then
        perCharacter = true
    elseif numAccount < MAX_ACCOUNT then
        perCharacter = false
    else
        return nil, L.CLASS_FULL
    end
    local ok, id = pcall(CreateMacro, macro.n, "INV_Misc_QuestionMark", macro.b, perCharacter)
    if ok and id then
        return "added"
    end
    return nil, L.CLASS_FAILED
end
