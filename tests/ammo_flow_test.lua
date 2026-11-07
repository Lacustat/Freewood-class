-- Ablauftest fuer Ammo.lua: Haendler, Loeschen, Kaufen, mit gespielter WoW-Umgebung (texlua tests/ammo_flow_test.lua)
local clock, timers = 0, {}
_G.C_Timer = { After = function(t, fn) timers[#timers + 1] = { at = clock + t, fn = fn } end }
_G.GetTime = function() return clock end
local function Advance(sec)
    local stop = clock + sec
    while true do
        table.sort(timers, function(a, b) return a.at < b.at end)
        local t = timers[1]
        if not t or t.at > stop then break end
        table.remove(timers, 1)
        clock = math.max(clock, t.at)
        t.fn()
    end
    clock = stop
end

-- Proxy fuer UI-Elemente
local function Proxy()
    local o = {}
    return setmetatable(o, { __index = function(t, k)
        return function(self, ...)
            if k == "IsShown" then return rawget(t, "_shown") end
            if k == "Show" then rawset(t, "_shown", true) end
            if k == "Hide" then rawset(t, "_shown", false) end
            if k == "SetText" then rawset(t, "_text", ...) end
            return t
        end
    end })
end
_G.CreateFrame = function() return Proxy() end
_G.UIParent = Proxy()
_G.GameTooltip = Proxy()

-- Dialoge automatisch beantworten
local answers = {}
local prompts = {}
local buttonCb = {}
local UI = {
    CreatePanel = function() return Proxy() end,
    CreateLabel = function() return Proxy() end,
    CreateButton = function(parent, text, w, h, cb) local b = Proxy(); b._cb = cb; return b end,
}
_G.Freewood = { RequireAPI = function() return true end, UI = UI,
    L = setmetatable({}, { __index = function(_, k) return k end }),
    RegisterEvent = function() end }
_G.SlashCmdList = {}
_G.date = os.date
_G.DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) print("  chat: " .. m) end }

-- Spielwelt
local items = {
    [2512] = { name = "Rough Arrow", classID = 6, subID = 2, minLevel = 1, ilvl = 5, stack = 200 },
    [2515] = { name = "Sharp Arrow", classID = 6, subID = 2, minLevel = 10, ilvl = 15, stack = 200 },
    [2101] = { name = "Light Quiver", classID = 11, subID = 2 },
    [2504] = { name = "Shortbow", classID = 2, subID = 2, equipLoc = "INVTYPE_RANGED" },
}
local bags = { [0] = {}, [1] = {}, [2] = nil, [3] = nil, [4] = nil }
for i = 1, 16 do bags[1][i] = nil end
local function PutOld() -- 2 Stapel alte Pfeile im Koecher
    bags[1][1] = { id = 2512, count = 200 }
    bags[1][2] = { id = 2512, count = 120 }
end
PutOld()
local money = 1000000
local equipment = { [18] = 2504, [20] = 2101 }
local ammoSlot = nil
local cursor
local merchantItems = { { id = 2515, price = 40, qty = 1, max = 200 } }
local merchantOpen = true
local bought = 0
local deleted = 0

_G.NUM_BAG_SLOTS = 4
_G.UnitClass = function() return "Jaeger", "HUNTER" end
_G.UnitLevel = function() return 18 end
_G.InCombatLockdown = function() return false end
_G.GetMoney = function() return money end
_G.GetBuildInfo = function() return "1.60.1", "16001", "x", 16001 end
_G.MerchantFrame = { IsShown = function() return merchantOpen end }
_G.NUM_BAG_SLOTS = 4
_G.GetInventoryItemLink = function(unit, slot)
    if slot == 0 then return ammoSlot and ("item:" .. ammoSlot) or nil end
    local id = equipment[slot]
    return id and ("item:" .. id) or nil
end
_G.GetInventoryItemCount = function() return 0 end
_G.ContainerIDToInventoryID = function(bag) return 19 + bag end
_G.GetItemInfoInstant = function(ref)
    local id = tonumber(ref) or tonumber(tostring(ref):match("item:(%d+)"))
    local it = items[id]
    if not it then return nil end
    return id, "t", "s", it.equipLoc, 1, it.classID, it.subID
end
_G.GetItemInfo = function(ref)
    local id = tonumber(ref) or tonumber(tostring(ref):match("item:(%d+)"))
    local it = items[id]
    if not it then return nil end
    return it.name, "link", 1, it.ilvl, it.minLevel, "type", "sub", it.stack, it.equipLoc, 1
end
_G.GetContainerNumSlots = function(bag)
    if bag == 0 then return 16 end
    if bag == 1 then return 16 end
    return 0
end
_G.GetContainerItemInfo = function(bag, slot)
    local s = bags[bag] and bags[bag][slot]
    if not s then return nil end
    return nil, s.count, false, nil, nil, nil, "item:" .. s.id, nil, nil, s.id
end
_G.GetItemCount = function(id)
    local n = 0
    for _, b in pairs(bags) do for _, s in pairs(b) do if s.id == id then n = n + s.count end end end
    return n
end
_G.PickupContainerItem = function(bag, slot)
    local s = bags[bag] and bags[bag][slot]
    if s then cursor = { bag = bag, slot = slot, item = s } end
end
_G.CursorHasItem = function() return cursor ~= nil end
_G.GetCursorInfo = function() return cursor and "item" or nil end
_G.ClearCursor = function() cursor = nil end
_G.DeleteCursorItem = function()
    if cursor then deleted = deleted + cursor.item.count; bags[cursor.bag][cursor.slot] = nil; cursor = nil end
end
_G.GetMerchantNumItems = function() return #merchantItems end
_G.GetMerchantItemLink = function(i) return "item:" .. merchantItems[i].id end
_G.GetMerchantItemInfo = function(i)
    local m = merchantItems[i]
    return items[m.id].name, 1, m.price, m.qty, -1, true
end
_G.GetMerchantItemMaxStack = function(i) return merchantItems[i].max end
_G.BuyMerchantItem = function(i, n)
    local m = merchantItems[i]
    local units = math.ceil(n / m.qty)
    local total = n
    -- in Stapel legen
    local left = total
    for slot = 1, 16 do
        local s = bags[1][slot]
        if left > 0 and s and s.id == m.id and s.count < 200 then
            local add = math.min(200 - s.count, left); s.count = s.count + add; left = left - add
        end
    end
    for slot = 1, 16 do
        if left > 0 and not bags[1][slot] then
            local add = math.min(200, left); bags[1][slot] = { id = m.id, count = add }; left = left - add
        end
    end
    money = money - units * m.price
    bought = bought + (total - left)
end

local NS = { Class = { db = {} } }
assert(loadfile("Ammo.lua"))("Freewood-Class", NS)
local A = NS.Ammo
A.Cfg()

-- Dialog-Antworten: Ask durch Eingabe ersetzen
local origAsk = A.Ask
A.Ask = function(text, yes, no, cb)
    prompts[#prompts + 1] = text
    local a = table.remove(answers, 1)
    if a == nil then a = true end
    cb(a)
end

local function Run(label)
    print("== " .. label)
    prompts = {}
    A.OnMerchant(false)
    Advance(60)
end

local function Eq(a, b, msg)
    if a ~= b then print("FAIL: " .. msg .. " (erwartet " .. tostring(b) .. ", erhalten " .. tostring(a) .. ")"); os.exit(1) end
end

-- Fall 1: alte Pfeile loeschen (Ja), Kosten bestaetigen (Ja), Koecher fuellen
answers = { true, true }
Run("Loeschen und Fuellen")
Eq(deleted, 320, "alte Pfeile geloescht")
Eq(GetItemCount(2512), 0, "keine alten Pfeile mehr")
Eq(GetItemCount(2515), 3200, "Koecher voll (16 Plaetze x 200)")
Eq(#prompts, 2, "zwei Abfragen (Loeschen, Kosten)")
Eq(money, 1000000 - 3200 * 40, "Gold abgezogen")
Eq(A.run, nil, "Ablauf beendet")

-- Fall 2: nochmal: Koecher voll -> keine Abfrage, nichts gekauft
bought = 0
Run("schon voll")
Eq(bought, 0, "nichts gekauft, weil voll")
Eq(#prompts, 0, "keine Abfrage bei vollem Koecher")

-- Fall 3: teilweise leer, Reserve und Freilassen
for i = 1, 6 do bags[1][i] = nil end
A.Cfg().keepFree = 2
A.Cfg().reserveGold = 0
answers = { true }
Run("2 Plaetze frei lassen")
Eq(GetItemCount(2515), 3200 - 2 * 200, "zwei Plaetze bleiben frei")
-- Fall 4: Kosten abgelehnt
for i = 1, 16 do bags[1][i] = nil end
A.Cfg().keepFree = 0
bought = 0
answers = { false }
Run("Kosten abgelehnt")
Eq(bought, 0, "nichts gekauft nach Nein")
Eq(#prompts, 1, "nur eine Abfrage (keine alte Munition)")

-- Fall 5: wenig Gold
for i = 1, 16 do bags[1][i] = nil end
money = 100 * 40 + 5
answers = { true }
Run("wenig Gold")
Eq(GetItemCount(2515), 100, "nur so viel, wie das Gold hergibt")

-- Fall 6: keine Abfrage, wenn confirmCost aus; Haendler ohne Stufe-10-Pfeile fragt nach
for i = 1, 16 do bags[1][i] = nil end
money = 1000000
A.Cfg().confirmCost = false
merchantItems = { { id = 2512, price = 10, qty = 1, max = 200 } }
answers = { false }
Run("Haendler nur mit Stufe-1-Pfeilen, Nein")
Eq(GetItemCount(2512), 0, "nichts gekauft nach Nein")
Eq(#prompts, 1, "Stufenabfrage")
answers = { true }
Run("Haendler nur mit Stufe-1-Pfeilen, Ja")
Eq(GetItemCount(2512), 3200, "beste vorhandene gekauft")

-- Fall 7: schlechtere Munition als vorhanden
for i = 1, 16 do bags[1][i] = nil end
bags[1][1] = { id = 2515, count = 50 }
bought = 0
Run("Haendler schlechter als vorhandene")
Eq(bought, 0, "nichts gekauft")

-- Fall 8: Haendler schliesst waehrend des Kaufs
for i = 1, 16 do bags[1][i] = nil end
merchantItems = { { id = 2515, price = 40, qty = 1, max = 200 } }
A.Cfg().confirmCost = false
bought = 0
A.OnMerchant(false)
Advance(0.6)
merchantOpen = false
Advance(60)
Eq(A.run, nil, "Ablauf nach Schliessen beendet")
print("OK")
