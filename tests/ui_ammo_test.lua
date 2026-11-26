-- Baut den Reiter mit gespielten UI-Bausteinen und schaltet auf "Munition/Pfeile" (texlua tests/ui_ammo_test.lua)
local function Proxy()
    local o = {}
    return setmetatable(o, { __index = function(t, k)
        if k == "height" then return 0 end
        if k == "label" or k == "child" then return Proxy() end
        return function(self, ...)
            if k == "GetWidth" or k == "GetHeight" or k == "GetStringWidth" then return 100 end
            if k == "IsVisible" or k == "IsShown" then return true end
            if k == "GetValue" then return 0 end
            return Proxy()
        end
    end })
end
local tabs = {}
local clicks = {}
local UI = setmetatable({
    RegisterTab = function(_, id, def) tabs[id] = def end,
    CreateButton = function(parent, text, w, h, cb) local b = Proxy(); clicks[text] = cb; return b end,
}, { __index = function(t, k) return function() return Proxy() end end })
_G.CreateFrame = function() return Proxy() end
_G.UIParent = Proxy()
_G.GameTooltip = Proxy()
_G.UnitClass = function() return "Jaeger", "HUNTER" end
_G.UnitLevel = function() return 18 end
_G.GetLocale = function() return "deDE" end
_G.InCombatLockdown = function() return false end
_G.GetMerchantNumItems = function() return 0 end
_G.GetInventoryItemLink = function() return nil end
_G.GetContainerNumSlots = function() return 0 end
_G.DEFAULT_CHAT_FRAME = { AddMessage = function() end }
_G.SlashCmdList = {}
_G.date = os.date
_G.NUM_BAG_SLOTS = 4
_G.GetBuildInfo = function() return "1.60.1", "16001", "x", 16001 end
_G.LOCALIZED_CLASS_NAMES_MALE = { HUNTER = "Jäger" }
_G.RAID_CLASS_COLORS = {}
_G.GetTime = function() return 0 end
local L = setmetatable({}, { __index = function(_, k) return k end })
_G.Freewood = { RequireAPI = function() return true end, UI = UI, L = L, RegisterEvent = function() end,
    NewModule = function(self, name, opts) opts.db = { settings = {}, custom = {}, edits = {} }; return opts end,
    AddLocale = function() end }
-- 0.5.0: Begleiter-Erfahrungsbalken aus dem Core auf der Seite Pet-Regler (nur Jäger)
local built = 0
_G.Freewood.PetXP = { BuildPanel = function() built = built + 1
    local p = Proxy(); rawset(p, "fwHeight", 200); return p end }
local NS = {}
for _, f in ipairs({ "Class.lua", "Ammo.lua", "Shards.lua", "ClassUI.lua" }) do
    local chunk = assert(loadfile(f))
    chunk("Freewood-Class", NS)
end
local def = tabs["class"]
assert(def and def.build, "Reiter nicht registriert")
local frame = def.build(Proxy())
-- Unterreiter Munition: der Knopf wurde mit dem Text AMMO_SUB angelegt
assert(clicks["AMMO_SUB"], "Unterreiter fehlt")
clicks["AMMO_SUB"]()
-- Knoepfe des Reiters
clicks["AMMO_PROBE"]()
clicks["AMMO_RESET_POS"]()
assert(clicks["CLASS_SUB_PET"], "Unterreiter Pet-Regler fehlt")
clicks["CLASS_SUB_PET"]()
assert(built == 1, "Jäger: Einstellungen des Erfahrungsbalkens eingebaut")
clicks["CLASS_SUB_PET"]()
assert(built == 1, "nur einmal gebaut")
_G.UnitClass = function() return "Hexenmeister", "WARLOCK" end
assert(clicks["SHARD_SUB"], "Unterreiter Seelensplitter fehlt")
clicks["SHARD_SUB"]()
print("OK")
