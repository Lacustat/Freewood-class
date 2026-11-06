-- Freewood-Class: Klassen-Seiten mit fertigen Makros.
-- Fertige Makros: MacroData.lua (FreewoodClassMacros[KLASSE]); deutsche Namen: Translate.lua (FreewoodClassDE).
-- Eigene Makros und Aenderungen liegen im Account (Class.db):
--   settings.lang  "de" oder "en" (Standard: de, wenn der Client deutsch ist)
--   custom[KLASSE] = { { n, t, d, b } }          eigene Makros
--   edits["KLASSE:Name"] = { b }                  geaenderter Text eines fertigen Makros (ersetzt auch die Uebersetzung)
-- Ins Makrobuch legen geht nur ausserhalb des Kampfes. Der Name (n) gilt als Kennung: ein gleichnamiges Makro wird aktualisiert.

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
    defaults = { settings = {}, custom = {}, edits = {} },
})
NS.Class = Class
FW.Class = Class

local MAX_ACCOUNT = _G.MAX_ACCOUNT_MACROS or 120
local MAX_CHAR = _G.MAX_CHARACTER_MACROS or 18
Class.MAX_BODY = 255
Class.MAX_NAME = 16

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

------------------------------------------------------------------------
-- Sprache der Zaubernamen
------------------------------------------------------------------------

function Class:Lang()
    local lang = self.db and self.db.settings.lang
    if lang == "de" or lang == "en" then
        return lang
    end
    return (GetLocale and GetLocale() == "deDE") and "de" or "en"
end

function Class:SetLang(lang)
    self.db.settings.lang = (lang == "de") and "de" or "en"
end

local trans

local function IsWord(ch)
    return ch ~= "" and (ch:match("%w") ~= nil or ch:byte() > 127)
end

-- Ersetzt englische Namen durch deutsche (ganze Woerter, laengste zuerst); "(Rank 2)" wird zu "(Rang 2)"
function Class.Translate(text)
    if not trans then
        trans = {}
        for _, e in ipairs(_G.FreewoodClassDE or {}) do
            trans[#trans + 1] = e
        end
        table.sort(trans, function(a, b)
            return #a[1] > #b[1]
        end)
    end
    text = text:gsub("%(%s*[Rr]ank%s*(%d)", "(Rang %1")
    local out, i, n = {}, 1, #text
    while i <= n do
        local hit
        local prev = (i > 1) and text:sub(i - 1, i - 1) or ""
        if not IsWord(prev) then
            for _, e in ipairs(trans) do
                local en = e[1]
                local piece = text:sub(i, i + #en - 1)
                local same = (piece == en) or (e[3] and piece:lower() == en:lower())
                if same and not IsWord(text:sub(i + #en, i + #en)) then
                    hit = e
                    break
                end
            end
        end
        if hit then
            out[#out + 1] = hit[2]
            i = i + #hit[1]
        else
            out[#out + 1] = text:sub(i, i)
            i = i + 1
        end
    end
    return table.concat(out)
end

------------------------------------------------------------------------
-- Liste der Makros einer Klasse (fertige + eigene), mit wirksamem Text
------------------------------------------------------------------------

function Class:Builtin(token)
    local all = _G.FreewoodClassMacros
    return (all and all[token]) or {}
end

-- Eintrag: { n, t, d, b (wirksamer Text), orig (Originaltext), kind "builtin"/"custom", key, edited, index }
function Class:List(token)
    local out = {}
    local de = (self:Lang() == "de")
    for _, m in ipairs(self:Builtin(token)) do
        local key = token .. ":" .. m.n
        local e = self.db.edits[key]
        local body = e and e.b or (de and Class.Translate(m.b) or m.b)
        out[#out + 1] = { n = m.n, t = m.t, d = m.d, b = body, orig = m.b, kind = "builtin", key = key, edited = (e ~= nil) }
    end
    for i, m in ipairs(self.db.custom[token] or {}) do
        out[#out + 1] = { n = m.n, t = m.t, d = m.d or "", b = m.b, orig = m.b, kind = "custom", key = token .. ":" .. m.n, index = i }
    end
    return out
end

local function NameTaken(self, token, name, exceptIndex)
    for _, m in ipairs(self:Builtin(token)) do
        if string.lower(m.n) == string.lower(name) then
            return true
        end
    end
    for i, m in ipairs(self.db.custom[token] or {}) do
        if i ~= exceptIndex and string.lower(m.n) == string.lower(name) then
            return true
        end
    end
    return false
end

-- Pruefung der Eingaben: gibt nil oder einen Fehlertext zurueck
function Class:Validate(token, name, body, exceptIndex, checkName)
    if checkName then
        if not name or name == "" or #name > Class.MAX_NAME then
            return L.CLASS_ERR_NAME
        end
        if NameTaken(self, token, name, exceptIndex) then
            return L.CLASS_ERR_DUP
        end
    end
    if not body or body:match("^%s*$") then
        return L.CLASS_ERR_BODY
    end
    if #body > Class.MAX_BODY then
        return string.format(L.CLASS_ERR_LONG, #body, Class.MAX_BODY)
    end
    return nil
end

function Class:SaveEdit(entry, body)
    self.db.edits[entry.key] = { b = body }
end

function Class:ResetEdit(entry)
    self.db.edits[entry.key] = nil
end

function Class:AddCustom(token, name, title, body)
    local list = self.db.custom[token]
    if not list then
        list = {}
        self.db.custom[token] = list
    end
    list[#list + 1] = { n = name, t = (title ~= "" and title) or name, d = "", b = body }
end

function Class:UpdateCustom(token, index, title, body)
    local m = self.db.custom[token] and self.db.custom[token][index]
    if m then
        m.t = (title ~= "" and title) or m.n
        m.b = body
    end
end

function Class:DeleteCustom(token, index)
    local list = self.db.custom[token]
    if list then
        table.remove(list, index)
    end
end

------------------------------------------------------------------------
-- Makrobuch
------------------------------------------------------------------------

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
    if #macro.b > Class.MAX_BODY then
        return nil, string.format(L.CLASS_ERR_LONG, #macro.b, Class.MAX_BODY)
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
