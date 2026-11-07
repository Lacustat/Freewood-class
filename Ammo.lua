-- Freewood-Class: Munition fuer Jaeger (Pfeile und Kugeln).
--   * kauft beim Haendler automatisch Munition der passenden Stufe, bis Koecher/Beutel voll sind
--   * fragt vorher nach den Kosten, nach Ersatz (Loeschen) alter Munition und bei fehlender Munition der Stufe
--   * zeigt Koecher/Beutel mit der Munitionsmenge (verschiebbar, Groesse einstellbar)
--   * warnt bei wenig oder falscher Munition und legt Munition in den leeren Munitionsplatz
-- Der Teil bis "WoW-Schicht" ist reine Logik und im Test pruefbar. Einstellungen: Class.db.ammo
-- Pruefbericht: /fwammo probe  (Chat und SavedVariables, Class.db.ammoProbe)

local ADDON, NS = ...

local FW = _G.Freewood
local Class = NS.Class
if not FW or not Class then
    return
end

local L = FW.L

local Ammo = {}
NS.Ammo = Ammo
Class.Ammo = Ammo

local ARROW, BULLET = 2, 3          -- Unterklasse der Munition (Klasse 6) und der Koecher (Klasse 11)
local CLASS_WEAPON, CLASS_PROJECTILE, CLASS_QUIVER = 2, 6, 11
local WEAPON_SUB = { [2] = ARROW, [18] = ARROW, [3] = BULLET }   -- Bogen, Armbrust -> Pfeile; Gewehr -> Kugeln
local AMMO_SLOT, RANGED_SLOT = 0, 18

-- Munitionsstufen (ab dieser Stufe nutzbar); die passende Stufe ist die hoechste, die nicht ueber der Spielerstufe liegt
Ammo.TIERS = { 1, 10, 25, 40, 50, 60 }

Ammo.DEFAULTS = {
    autoBuy = true,        -- beim Haendler automatisch kaufen
    confirmCost = true,    -- Kosten anzeigen und fragen
    askReplace = true,     -- fragen, ob alte Munition geloescht werden soll
    autoEquip = true,      -- Munition in den leeren Munitionsplatz legen
    allowBags = false,     -- ohne Koecher in die normalen Taschen kaufen
    bagStacks = 2,         -- ... wie viele Stapel dann
    keepFree = 0,          -- Plaetze im Koecher freilassen
    reserveGold = 0,       -- dieses Gold nicht ausgeben
    warnLow = true,
    lowWarn = 100,
    warnWrong = true,
    show = true,
    locked = false,
    size = 48,
}

function Ammo.Cfg()
    local db = Class.db
    if not db then
        return {}
    end
    db.ammo = db.ammo or {}
    for k, v in pairs(Ammo.DEFAULTS) do
        if db.ammo[k] == nil then
            db.ammo[k] = v
        end
    end
    return db.ammo
end

------------------------------------------------------------------------
-- Reine Logik
------------------------------------------------------------------------

function Ammo.TierFor(level)
    local tier = Ammo.TIERS[1]
    for _, v in ipairs(Ammo.TIERS) do
        if (level or 1) >= v then
            tier = v
        end
    end
    return tier
end

-- offers: { { id, ml (Mindeststufe), ilvl, price, ... } } der richtigen Munitionsart.
-- Rueckgabe: bestes nutzbares Angebot, ideal (true, wenn es die Stufe des Spielers trifft)
function Ammo.PickBest(offers, level)
    local best
    for _, o in ipairs(offers or {}) do
        local ml = math.max(o.minLevel or 0, 1)
        o.ml = ml
        if ml <= (level or 1) then
            if not best
                or ml > best.ml
                or (ml == best.ml and (o.ilvl or 0) > (best.ilvl or 0))
                or (ml == best.ml and (o.ilvl or 0) == (best.ilvl or 0) and (o.price or 0) < (best.price or 0)) then
                best = o
            end
        end
    end
    if not best then
        return nil, false
    end
    return best, best.ml >= Ammo.TierFor(level)
end

-- slots: { { id = Item oder nil, count } } der Munitionsplaetze. Rueckgabe: Platz (Stueck), freie Plaetze, Teilplatz
function Ammo.Room(slots, targetId, stackSize, keepFree)
    local empty, partial = 0, 0
    for _, s in ipairs(slots) do
        if not s.id then
            empty = empty + 1
        elseif s.id == targetId then
            partial = partial + math.max(0, stackSize - (s.count or 0))
        end
    end
    local usable = math.max(0, empty - (keepFree or 0))
    return usable * stackSize + partial, empty, partial
end

-- Nur ganze Angebotsmengen: der Haendler verkauft z. B. nur 200er-Stapel. Rundet den Platz auf volle Angebote ab.
-- Beispiel: Platz fuer 142 bei Angebot 200 -> 0; Platz fuer 342 -> 200.
function Ammo.WholeUnits(room, unit)
    unit = math.max(unit or 1, 1)
    return math.floor(math.max(room or 0, 0) / unit) * unit
end

-- Menge, die gekauft werden soll, und Kosten. units: Stueck je Kauf (Angebotsmenge), price: je Kauf
function Ammo.Cost(need, unit, price)
    unit = math.max(unit or 1, 1)
    local buys = math.ceil(need / unit)
    return buys * (price or 0), buys
end

-- Menge, die das Gold hergibt: gibt (Stueck, Kosten) zurueck, nach Abzug der Reserve
function Ammo.Affordable(need, unit, price, money, reserve)
    unit = math.max(unit or 1, 1)
    local cost = Ammo.Cost(need, unit, price)
    local avail = (money or 0) - (reserve or 0)
    if avail <= 0 then
        return 0, 0
    end
    if cost <= avail then
        return need, cost
    end
    local per = math.max(price or 0, 1)
    local buys = math.floor(avail / per)
    return buys * unit, buys * per
end

-- Stapel, die schlechtere Munition derselben Art sind (alt): Liste von Stapeln
function Ammo.OldStacks(stacks, targetId, targetML)
    local out = {}
    for _, s in ipairs(stacks or {}) do
        if s.id ~= targetId and (s.ml or 0) < (targetML or 0) then
            out[#out + 1] = s
        end
    end
    return out
end

-- Menge, die der naechste Kaufaufruf anfordert
-- remaining: noch fehlende Stueck, factor: erhaltene Stueck je angeforderte, unit, maxStack, avail (-1 = unbegrenzt)
function Ammo.NextRequest(remaining, factor, unit, maxStack, avail)
    unit = math.max(unit or 1, 1)
    factor = (factor and factor > 0) and factor or 1
    local want = math.ceil(remaining / factor / unit) * unit
    want = math.min(want, math.max(maxStack or unit, unit))
    if avail and avail >= 0 then
        want = math.min(want, avail)
    end
    return math.max(want, 0)
end

local function Money(c)
    c = math.floor(tonumber(c) or 0)
    local g, s, k = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
    local out = {}
    if g > 0 then out[#out + 1] = g .. "g" end
    if s > 0 then out[#out + 1] = s .. "s" end
    if k > 0 or #out == 0 then out[#out + 1] = k .. "c" end
    return table.concat(out, " ")
end
Ammo.Money = Money

------------------------------------------------------------------------
-- WoW-Schicht: Taschen und Gegenstaende
------------------------------------------------------------------------

local function Say(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cffc89b3cFreewood Munition|r " .. tostring(text))
end

local function Later(t, fn)
    if C_Timer and C_Timer.After then
        C_Timer.After(t, fn)
    else
        fn()
    end
end

local function NumSlots(bag)
    local f = (C_Container and C_Container.GetContainerNumSlots) or _G.GetContainerNumSlots
    if not f then return 0 end
    local ok, n = pcall(f, bag)
    return (ok and tonumber(n)) or 0
end

-- id, count, locked
local function SlotItem(bag, slot)
    if C_Container and C_Container.GetContainerItemInfo then
        local ok, info = pcall(C_Container.GetContainerItemInfo, bag, slot)
        if ok and type(info) == "table" then
            return tonumber(info.itemID), tonumber(info.stackCount) or 1, info.isLocked and true or false
        end
        if ok and info == nil then
            return nil
        end
    end
    if _G.GetContainerItemInfo then
        local ok, _, count, locked, _, _, _, link, _, _, itemID = pcall(GetContainerItemInfo, bag, slot)
        if ok then
            local id = tonumber(itemID) or (type(link) == "string" and tonumber(link:match("item:(%d+)"))) or nil
            if not id and _G.GetContainerItemLink then
                local ok2, l2 = pcall(GetContainerItemLink, bag, slot)
                if ok2 and type(l2) == "string" then id = tonumber(l2:match("item:(%d+)")) end
            end
            if id then
                return id, tonumber(count) or 1, locked and true or false
            end
        end
    end
    return nil
end

local metaCache = {}

-- Gegenstandsdaten: { id, classID, subID, equipLoc, name, ilvl, minLevel, stack, icon }
local function Meta(ref)
    if not ref then return nil end
    local key = tostring(ref)
    local id = tonumber(ref) or (type(ref) == "string" and tonumber(ref:match("item:(%d+)")))
    if id and metaCache[id] and metaCache[id].name then return metaCache[id] end
    local m = { id = id }
    local inst = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant
    if inst then
        local ok, iid, _, _, equipLoc, icon, classID, subID = pcall(inst, ref)
        if ok and iid then
            m.id, m.equipLoc, m.icon, m.classID, m.subID = iid, equipLoc, icon, classID, subID
        end
    end
    local get = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
    if get then
        local ok, name, _, _, ilvl, minLevel, itype, _, stack, equipLoc, icon = pcall(get, ref)
        if ok and name then
            m.name, m.ilvl, m.minLevel, m.stack, m.itype = name, tonumber(ilvl), tonumber(minLevel), tonumber(stack), itype
            m.equipLoc = m.equipLoc or equipLoc
            m.icon = m.icon or icon
        end
    end
    if not m.classID and m.itype and _G.GetItemClassInfo then
        for c = 0, 20 do
            local ok, n = pcall(GetItemClassInfo, c)
            if ok and n == m.itype then m.classID = c break end
        end
    end
    if m.id and m.name then metaCache[m.id] = m end
    return m.id and m or nil
end
Ammo.Meta = Meta

local function ContainerInv(bag)
    local f = (C_Container and C_Container.ContainerIDToInventoryID) or _G.ContainerIDToInventoryID
    if f then
        local ok, v = pcall(f, bag)
        if ok and v then return v end
    end
    return 19 + bag
end

local function CursorHas()
    if _G.CursorHasItem and CursorHasItem() then return true end
    if _G.GetCursorInfo then
        local t = GetCursorInfo()
        return t == "item"
    end
    return false
end

local function CursorBusy()
    return CursorHas() or (GetCursorInfo and GetCursorInfo() ~= nil)
end

local function InCombat()
    return InCombatLockdown and InCombatLockdown()
end

local function SubName(sub)
    return sub == BULLET and L.AMMO_BULLETS or L.AMMO_ARROWS
end
Ammo.SubName = SubName

-- Fernkampfwaffe: gibt Munitionsart (2 Pfeile, 3 Kugeln) und Gegenstandsdaten, sonst nil
function Ammo.Weapon()
    local link = GetInventoryItemLink and GetInventoryItemLink("player", RANGED_SLOT)
    if not link then return nil end
    local m = Meta(link)
    if not m or m.classID ~= CLASS_WEAPON then return nil, m end
    return WEAPON_SUB[m.subID], m
end

-- Alles zur Munition in Taschen und Munitionsplatz
-- Rueckgabe: { needSub, weapon, containers = {{bag,n,sub}}, slots (Plaetze der Koecher/Beutel der Art), stacks (alle Munition der Art),
--              equipped = {id,count,meta,ml}, total, free, size }
function Ammo.Scan()
    local s = { containers = {}, slots = {}, stacks = {}, total = 0, free = 0, size = 0 }
    s.needSub, s.weapon = Ammo.Weapon()
    local nb = tonumber(_G.NUM_BAG_SLOTS) or 4
    for bag = 1, nb do
        local link = GetInventoryItemLink and GetInventoryItemLink("player", ContainerInv(bag))
        local m = link and Meta(link)
        if m and m.classID == CLASS_QUIVER and (not s.needSub or m.subID == s.needSub) then
            s.containers[#s.containers + 1] = { bag = bag, n = NumSlots(bag), sub = m.subID, name = m.name }
        end
    end
    local contBag = {}
    for _, c in ipairs(s.containers) do contBag[c.bag] = true end
    for bag = 0, nb do
        for slot = 1, NumSlots(bag) do
            local id, count = SlotItem(bag, slot)
            local m = id and Meta(id)
            local isAmmo = m and m.classID == CLASS_PROJECTILE and (not s.needSub or m.subID == s.needSub)
            if contBag[bag] then
                s.slots[#s.slots + 1] = { bag = bag, slot = slot, id = id, count = count }
                s.size = s.size + 1
                if not id then s.free = s.free + 1 end
            end
            if isAmmo then
                s.stacks[#s.stacks + 1] = { bag = bag, slot = slot, id = id, count = count, meta = m, ml = math.max(m.minLevel or 0, 1), name = m.name }
                s.total = s.total + count
            end
        end
    end
    local elink = GetInventoryItemLink and GetInventoryItemLink("player", AMMO_SLOT)
    if elink then
        local m = Meta(elink)
        local cnt = (GetInventoryItemCount and GetInventoryItemCount("player", AMMO_SLOT)) or 1
        if m then
            s.equipped = { id = m.id, count = cnt, meta = m, ml = math.max(m.minLevel or 0, 1), name = m.name, sub = m.subID }
            if m.classID == CLASS_PROJECTILE and (not s.needSub or m.subID == s.needSub) then
                s.total = s.total + cnt
            end
        end
    end
    return s
end

------------------------------------------------------------------------
-- Abfrage-Fenster (Ja/Nein)
------------------------------------------------------------------------

local dialog

local function BuildDialog()
    local UI = FW.UI
    dialog = UI.CreatePanel(UIParent, "bgDeep", "gold")
    dialog:SetFrameStrata("FULLSCREEN_DIALOG")
    dialog:SetSize(460, 170)
    dialog:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
    dialog:SetClampedToScreen(true)
    dialog:EnableMouse(true)
    dialog.title = UI.CreateLabel(dialog, "Freewood Munition", { font = "heading", size = 14, color = "goldLight" })
    dialog.title:SetPoint("TOPLEFT", dialog, "TOPLEFT", 14, -12)
    dialog.text = UI.CreateLabel(dialog, "", { size = 12, justifyV = "TOP" })
    dialog.text:SetWordWrap(true)
    dialog.text:SetPoint("TOPLEFT", dialog, "TOPLEFT", 14, -40)
    dialog.text:SetPoint("TOPRIGHT", dialog, "TOPRIGHT", -14, -40)
    dialog.text:SetHeight(86)
    dialog.yes = UI.CreateButton(dialog, "", 120, 28, function()
        local cb = dialog.cb
        dialog.cb = nil
        dialog:Hide()
        if cb then cb(true) end
    end, "primary")
    dialog.yes:SetPoint("BOTTOMRIGHT", dialog, "BOTTOMRIGHT", -14, 12)
    dialog.no = UI.CreateButton(dialog, "", 120, 28, function()
        local cb = dialog.cb
        dialog.cb = nil
        dialog:Hide()
        if cb then cb(false) end
    end, "default")
    dialog.no:SetPoint("RIGHT", dialog.yes, "LEFT", -8, 0)
    dialog:Hide()
end

function Ammo.Ask(text, yesLabel, noLabel, cb)
    if not dialog then BuildDialog() end
    dialog.cb = cb
    dialog.text:SetText(text)
    dialog.yes:SetLabel(yesLabel or L.AMMO_YES)
    dialog.no:SetLabel(noLabel or L.AMMO_NO)
    dialog:Show()
end

local function HideDialog()
    if dialog and dialog:IsShown() then
        dialog.cb = nil
        dialog:Hide()
    end
end

------------------------------------------------------------------------
-- Haendler
------------------------------------------------------------------------

local function MerchantOpen()
    return _G.MerchantFrame and MerchantFrame:IsShown() and true or false
end

local function MerchantInfo(i)
    if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
        local ok, t = pcall(C_MerchantFrame.GetItemInfo, i)
        if ok and type(t) == "table" then
            return { price = t.price, quantity = t.stackCount, avail = t.numAvailable }
        end
    end
    if _G.GetMerchantItemInfo then
        local ok, name, _, price, quantity, avail = pcall(GetMerchantItemInfo, i)
        if ok and name then
            return { price = price, quantity = quantity, avail = avail }
        end
    end
    return nil
end

local function MerchantLink(i)
    if _G.GetMerchantItemLink then
        local ok, l = pcall(GetMerchantItemLink, i)
        if ok then return l end
    end
end

local function MerchantMax(i, fallback)
    if _G.GetMerchantItemMaxStack then
        local ok, n = pcall(GetMerchantItemMaxStack, i)
        if ok and tonumber(n) and n > 0 then return n end
    end
    return fallback or 1
end

-- Angebote der Munitionsart: { index, id, minLevel, ilvl, price, unit, avail, stack, name, link }
function Ammo.Offers(sub)
    local out = {}
    local n = (_G.GetMerchantNumItems and GetMerchantNumItems()) or 0
    for i = 1, n do
        local link = MerchantLink(i)
        local m = link and Meta(link)
        if m and m.classID == CLASS_PROJECTILE and (not sub or m.subID == sub) then
            local info = MerchantInfo(i) or {}
            out[#out + 1] = {
                index = i, id = m.id, minLevel = m.minLevel, ilvl = m.ilvl, name = m.name or link, link = link,
                price = tonumber(info.price) or 0, unit = math.max(tonumber(info.quantity) or 1, 1),
                avail = (info.avail == nil) and -1 or tonumber(info.avail) or -1,
                stack = m.stack or 200, subID = m.subID,
            }
        end
    end
    return out
end

local function BuyApi()
    return _G.BuyMerchantItem or (C_MerchantFrame and C_MerchantFrame.BuyItem)
end

------------------------------------------------------------------------
-- Ablauf beim Haendler
------------------------------------------------------------------------

Ammo.run = nil

local function Finish(run, reason, detail)
    if Ammo.run ~= run then return end
    Ammo.run = nil
    HideDialog()
    if reason == "done" then
        if run.bought and run.bought > 0 then
            Say(string.format(L.AMMO_MSG_BOUGHT, run.bought, run.best.name or "?", Money(run.spent or 0)))
        end
    elseif reason == "closed" then
        if run.bought and run.bought > 0 then
            Say(string.format(L.AMMO_MSG_BOUGHT, run.bought, run.best and run.best.name or "?", Money(run.spent or 0)))
        end
        if run.started then Say(L.AMMO_MSG_CLOSED) end
    elseif reason == "stopped" then
        Say(string.format(L.AMMO_MSG_STOPPED, detail or "?"))
    elseif reason == "msg" then
        Say(detail)
    end
    Ammo.Log(string.format("Ende: %s %s (gekauft %s, Kosten %s)", tostring(reason), tostring(detail or ""), tostring(run.bought or 0), tostring(run.spent or 0)))
    Ammo.UpdateDisplay()
end

-- Loeschen: Stapel nacheinander aufnehmen und loeschen, Pausen dazwischen
local function DeleteNext(run, after)
    if Ammo.run ~= run then return end
    local e = table.remove(run.del, 1)
    if not e then return after() end
    local function tryOnce(tries)
        if Ammo.run ~= run then return end
        if not MerchantOpen() then return Finish(run, "closed") end
        -- Sicherheit: nur loeschen, wenn dort noch dieselbe Munition liegt
        if e.equipped then
            local link = GetInventoryItemLink("player", AMMO_SLOT)
            local m = link and Meta(link)
            if not m or m.id ~= e.id then return DeleteNext(run, after) end
            if CursorBusy() then pcall(ClearCursor) end
            pcall(PickupInventoryItem, AMMO_SLOT)
        else
            local id = SlotItem(e.bag, e.slot)
            if id ~= e.id then return DeleteNext(run, after) end
            if CursorBusy() then pcall(ClearCursor) end
            local pick = (C_Container and C_Container.PickupContainerItem) or _G.PickupContainerItem
            pcall(pick, e.bag, e.slot)
        end
        Later(0.35, function()
            if Ammo.run ~= run then return end
            if CursorHas() then
                local ok = pcall(DeleteCursorItem)
                Later(0.35, function()
                    if CursorBusy() then pcall(ClearCursor) end
                    if ok then
                        Say(string.format(L.AMMO_MSG_DELETED, e.count or 0, e.name or "?"))
                        Ammo.Log("geloescht: " .. tostring(e.name) .. " x" .. tostring(e.count))
                    else
                        Say(string.format(L.AMMO_MSG_DELETE_FAIL, e.name or "?"))
                    end
                    DeleteNext(run, after)
                end)
            elseif tries < 3 then
                tryOnce(tries + 1)
            else
                if CursorBusy() then pcall(ClearCursor) end
                Say(string.format(L.AMMO_MSG_DELETE_FAIL, e.name or "?"))
                DeleteNext(run, after)
            end
        end)
    end
    tryOnce(1)
end

local function CountOf(id)
    local f = (C_Item and C_Item.GetItemCount) or _G.GetItemCount
    local ok, n = pcall(f, id)
    return (ok and tonumber(n)) or 0
end

local function BuyLoop(run)
    local function step()
        if Ammo.run ~= run then return end
        if not MerchantOpen() then return Finish(run, "closed") end
        local best = run.best
        local have = CountOf(best.id)
        local remaining = run.target - have
        if remaining <= 0 then return Finish(run, "done") end
        if run.calls >= 40 then return Finish(run, "stopped", "zu viele Aufrufe") end
        local money = (GetMoney and GetMoney()) or 0
        local reserve = (Ammo.Cfg().reserveGold or 0) * 10000
        local off = Ammo.Offers(run.sub)
        local cur
        for _, o in ipairs(off) do if o.id == best.id then cur = o break end end
        cur = cur or best
        local want = Ammo.NextRequest(remaining, run.factor, cur.unit, MerchantMax(cur.index, cur.stack), cur.avail)
        if want <= 0 then return Finish(run, "stopped", "Händler hat nichts mehr") end
        -- erster Aufruf nur mit einer Angebotsmenge: so zeigt sich, wie der Client die Menge zaehlt (Stueck oder Angebote),
        -- bevor groessere Mengen gekauft werden
        if not run.factor then want = math.min(want, cur.unit) end
        local fits = Ammo.Affordable(want, cur.unit, cur.price, money, reserve)
        if fits < cur.unit then return Finish(run, "stopped", "Gold reicht nicht") end
        want = math.min(want, fits)
        local api = BuyApi()
        if not api then return Finish(run, "stopped", "BuyMerchantItem fehlt") end
        run.calls = run.calls + 1
        run.lastHave = have
        run.lastWant = want
        run.lastMoney = money
        local ok, err = pcall(api, cur.index, want)
        if not ok then return Finish(run, "stopped", tostring(err)) end
        local function check(tries)
            if Ammo.run ~= run then return end
            local got = CountOf(best.id) - run.lastHave
            if got > 0 then
                run.zero = 0
                run.bought = (run.bought or 0) + got
                local spentNow = math.max(run.lastMoney - ((GetMoney and GetMoney()) or run.lastMoney), 0)
                run.spent = (run.spent or 0) + (spentNow > 0 and spentNow or Ammo.Cost(got, cur.unit, cur.price))
                if not run.factor then run.factor = got / run.lastWant end
                Ammo.Log(string.format("Kauf %d: angefordert %d, erhalten %d, Faktor %.2f", run.calls, run.lastWant, got, run.factor))
                Later(0.1, step)
            elseif tries < 3 then
                Later(0.4, function() check(tries + 1) end)
            else
                run.zero = (run.zero or 0) + 1
                if run.zero >= 2 then
                    return Finish(run, "stopped", run.err or "nichts erhalten (Platz oder Gold?)")
                end
                Later(0.2, step)
            end
        end
        Later(0.5, function() check(1) end)
    end
    step()
end

local function PlanAndBuy(run)
    if Ammo.run ~= run then return end
    local cfg = Ammo.Cfg()
    local scan = Ammo.Scan()
    local best = run.best
    local stackSize = best.stack or 200
    local need
    if #scan.containers > 0 then
        need = Ammo.Room(scan.slots, best.id, stackSize, cfg.keepFree)
    elseif cfg.allowBags then
        -- ohne Koecher: begrenzt auf einige Stapel, nur wenn Platz in den Taschen ist
        local cap = (cfg.bagStacks or 2) * stackSize
        local have = CountOf(best.id)
        local freeSlots = 0
        for bag = 0, (tonumber(_G.NUM_BAG_SLOTS) or 4) do
            for slot = 1, NumSlots(bag) do
                if not SlotItem(bag, slot) then freeSlots = freeSlots + 1 end
            end
        end
        need = math.max(0, math.min(cap - have, freeSlots * stackSize))
    else
        return Finish(run, "msg", L.AMMO_MSG_NO_BAG)
    end
    if need <= 0 then
        return Finish(run, "msg", L.AMMO_MSG_FULL)
    end
    -- nur ganze Angebotsmengen (z. B. 200er-Stapel) kaufen, nie mehr als hineinpasst
    local whole = Ammo.WholeUnits(need, best.unit)
    if whole <= 0 then
        return Finish(run, "msg", string.format(L.AMMO_MSG_NO_STACK, best.unit or 1))
    end
    need = whole
    local money = (GetMoney and GetMoney()) or 0
    local reserve = (cfg.reserveGold or 0) * 10000
    local fits, cost = Ammo.Affordable(need, best.unit, best.price, money, reserve)
    if fits < best.unit then
        return Finish(run, "msg", string.format(L.AMMO_MSG_NO_GOLD, Money(reserve)))
    end
    local function go(amount)
        run.started = true
        run.target = CountOf(best.id) + amount
        run.bought, run.spent, run.calls = 0, 0, 0
        BuyLoop(run)
    end
    if cfg.confirmCost then
        local text = (fits < need)
            and string.format(L.AMMO_ASK_COST_LIMIT, fits, best.name or "?", Money(cost), need)
            or string.format(L.AMMO_ASK_COST, fits, best.name or "?", Money(cost))
        Ammo.Ask(text, L.AMMO_BUY_GO, L.AMMO_CANCEL, function(yes)
            if yes then go(fits) else Finish(run, "msg", L.AMMO_CANCEL) end
        end)
    else
        go(fits)
    end
end

local function AskDeleteThenPlan(run)
    local cfg = Ammo.Cfg()
    local old = {}
    local scan = Ammo.Scan()
    for _, s in ipairs(Ammo.OldStacks(scan.stacks, run.best.id, run.best.ml)) do
        old[#old + 1] = { bag = s.bag, slot = s.slot, id = s.id, count = s.count, name = s.name }
    end
    if scan.equipped and scan.equipped.meta and scan.equipped.meta.classID == CLASS_PROJECTILE
        and (not scan.needSub or scan.equipped.sub == scan.needSub)
        and scan.equipped.id ~= run.best.id and scan.equipped.ml < run.best.ml then
        old[#old + 1] = { equipped = true, id = scan.equipped.id, count = scan.equipped.count, name = scan.equipped.name }
    end
    if #old == 0 or not cfg.askReplace then
        return PlanAndBuy(run)
    end
    local total, names, seen = 0, {}, {}
    for _, e in ipairs(old) do
        total = total + (e.count or 0)
        if not seen[e.name or "?"] then
            seen[e.name or "?"] = true
            names[#names + 1] = e.name or "?"
        end
    end
    local label = total .. " x " .. table.concat(names, ", ")
    Ammo.Ask(string.format(L.AMMO_ASK_DELETE, run.best.name or "?", label), L.AMMO_YES, L.AMMO_NO, function(yes)
        if Ammo.run ~= run then return end
        if yes then
            run.del = old
            DeleteNext(run, function()
                Later(0.4, function() PlanAndBuy(run) end)
            end)
        else
            PlanAndBuy(run)
        end
    end)
end

-- Einstieg beim Oeffnen eines Haendlers (oder /fwammo buy)
function Ammo.OnMerchant(manual)
    local cfg = Ammo.Cfg()
    if Ammo.run then
        if manual then Say(L.AMMO_MSG_BUSY) end
        return
    end
    if not manual and not cfg.autoBuy then return end
    if select(2, UnitClass("player")) ~= "HUNTER" then return end
    if not MerchantOpen() then
        if manual then Say(L.AMMO_MSG_NO_MERCHANT) end
        return
    end
    if InCombat() then
        if manual then Say(L.AMMO_MSG_COMBAT) end
        return
    end
    local scan = Ammo.Scan()
    if not scan.needSub then return end
    local offers = Ammo.Offers(scan.needSub)
    if #offers == 0 then return end        -- kein Munitionshaendler: still bleiben
    local level = UnitLevel("player") or 1
    local best, ideal = Ammo.PickBest(offers, level)
    local run = { sub = scan.needSub }
    Ammo.run = run
    if not best then
        return Finish(run, "msg", L.AMMO_MSG_NO_AMMO)
    end
    run.best = best
    -- vorhandene beste Munition
    local existingML = 0
    local carried = false
    for _, s in ipairs(scan.stacks) do
        existingML = math.max(existingML, s.ml or 0)
        if s.id == best.id then carried = true end
    end
    if scan.equipped and scan.equipped.sub == scan.needSub then
        existingML = math.max(existingML, scan.equipped.ml or 0)
        if scan.equipped.id == best.id then carried = true end
    end
    if existingML > best.ml then
        return Finish(run, "msg", L.AMMO_MSG_WORSE)
    end
    Ammo.Log(string.format("Haendler: bester %s (ab Stufe %d, ideal %s), vorhanden bis Stufe %d", tostring(best.name), best.ml, tostring(ideal), existingML))
    if not ideal and not carried then
        Ammo.Ask(string.format(L.AMMO_ASK_TIER, Ammo.TierFor(level), best.name or "?", best.ml), L.AMMO_YES, L.AMMO_NO, function(yes)
            if Ammo.run ~= run then return end
            if yes then AskDeleteThenPlan(run) else Finish(run, "msg", L.AMMO_CANCEL) end
        end)
    else
        AskDeleteThenPlan(run)
    end
end

function Ammo.OnMerchantClosed()
    if Ammo.run then
        Finish(Ammo.run, "closed")
    end
    HideDialog()
    Later(0.5, Ammo.TryEquip)
end

------------------------------------------------------------------------
-- Munition in den leeren Munitionsplatz legen
------------------------------------------------------------------------

local lastEquip = 0
local equipTried = {}      -- Item-ID -> true: je Munitionsart nur ein Versuch pro Sitzung

-- Liegt schon Munition im Munitionsplatz? Mehrere Wege, weil der Client den Platz unterschiedlich meldet.
local function SlotHasAmmo()
    if GetInventoryItemLink and GetInventoryItemLink("player", AMMO_SLOT) then return true end
    if GetInventoryItemID and GetInventoryItemID("player", AMMO_SLOT) then return true end
    if GetInventoryItemCount and (tonumber(GetInventoryItemCount("player", AMMO_SLOT)) or 0) > 0 then return true end
    return false
end

function Ammo.TryEquip()
    local cfg = Ammo.Cfg()
    if not cfg.autoEquip or InCombat() or MerchantOpen() or CursorBusy() then return end
    if select(2, UnitClass("player")) ~= "HUNTER" then return end
    if Ammo.noEquip then return end
    local now = GetTime and GetTime() or 0
    if now - lastEquip < 2 then return end
    local scan = Ammo.Scan()
    if not scan.needSub or scan.equipped or SlotHasAmmo() then return end
    local best
    for _, s in ipairs(scan.stacks) do
        if not best or s.ml > best.ml or (s.ml == best.ml and s.count > best.count) then best = s end
    end
    if not best or equipTried[best.id] then return end
    equipTried[best.id] = true
    lastEquip = now
    local use = (C_Container and C_Container.UseContainerItem) or _G.UseContainerItem
    local id, count = best.id, best.count
    local ok = pcall(use, best.bag, best.slot)
    if not ok then return end
    -- pruefen, ob es gewirkt hat; sonst gibt es auf diesem Client keinen Munitionsplatz zum Fuellen
    Later(1, function()
        local gone = SlotItem(best.bag, best.slot)
        if SlotHasAmmo() or gone ~= id then
            Say(string.format(L.AMMO_MSG_EQUIPPED, best.name or "?"))
            Ammo.Log("angelegt: " .. tostring(best.name))
        else
            Ammo.noEquip = true
            Ammo.Log("Anlegen wirkungslos, Munitionsplatz wird nicht mehr befuellt")
        end
    end)
end

------------------------------------------------------------------------
-- Anzeige neben dem Portraet
------------------------------------------------------------------------

local display
local lowShown, wrongShown = false, nil

local function Place()
    local cfg = Ammo.Cfg()
    display:ClearAllPoints()
    local pos = cfg.pos
    if pos and pos.x and pos.y then
        display:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", pos.x, pos.y)
    elseif _G.PlayerFrame and PlayerFrame.IsShown and PlayerFrame:IsShown() and PlayerFrame:GetLeft() then
        display:SetPoint("RIGHT", PlayerFrame, "LEFT", -6, 0)
    else
        display:SetPoint("CENTER", UIParent, "CENTER", -300, -120)
    end
end

local function BuildDisplay()
    if display then return end
    local f = CreateFrame("Frame", "FreewoodAmmoDisplay", UIParent)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetAllPoints()
    f.count = f:CreateFontString(nil, "OVERLAY")
    f.count:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 2, 0)
    f:SetScript("OnDragStart", function(self)
        if not Ammo.Cfg().locked and not InCombat() then
            self:StartMoving()
            self.moving = true
        end
    end)
    f:SetScript("OnDragStop", function(self)
        if not self.moving then return end
        self:StopMovingOrSizing()
        self.moving = false
        local x, y = self:GetLeft(), self:GetBottom()
        if x and y then
            Ammo.Cfg().pos = { x = x, y = y }
            self:ClearAllPoints()
            self:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, y)
        end
    end)
    f:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        Ammo.FillTooltip(GameTooltip)
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    display = f
    Ammo.display = f
    Place()
end

function Ammo.FillTooltip(tip)
    local scan = Ammo.Scan()
    tip:AddLine(scan.needSub == BULLET and (L.AMMO_BULLETS) or L.AMMO_ARROWS, 1, 0.82, 0)
    tip:AddLine(string.format(L.AMMO_TT_TOTAL, scan.total), 1, 1, 1)
    if scan.size > 0 then
        tip:AddLine(string.format(L.AMMO_TT_SLOTS, scan.size - scan.free, scan.size), 0.8, 0.8, 0.8)
    end
    if scan.equipped then
        tip:AddLine(string.format(L.AMMO_TT_EQUIPPED, scan.equipped.name or "?", scan.equipped.count or 0), 0.8, 0.8, 0.8)
    end
    local by = {}
    for _, s in ipairs(scan.stacks) do by[s.name or "?"] = (by[s.name or "?"] or 0) + s.count end
    for name, n in pairs(by) do
        tip:AddLine(name .. " x" .. n, 0.6, 0.8, 1)
    end
    if not Ammo.Cfg().locked then
        tip:AddLine(L.AMMO_DRAG_HINT, 0.6, 0.6, 0.6)
    end
end

function Ammo.UpdateDisplay()
    local cfg = Ammo.Cfg()
    if not display then return end
    if select(2, UnitClass("player")) ~= "HUNTER" or not cfg.show then
        display:Hide()
        return
    end
    local scan = Ammo.Scan()
    if not scan.needSub and scan.total == 0 then
        display:Hide()
        return
    end
    local size = math.max(24, math.min(128, cfg.size or 48))
    display:SetSize(size, size)
    display.count:SetFont("Fonts\\FRIZQT__.TTF", math.max(10, math.floor(size * 0.28)), "OUTLINE")
    local sub = scan.needSub or (scan.stacks[1] and scan.stacks[1].meta.subID) or ARROW
    display.icon:SetTexture(sub == BULLET and "Interface\\AddOns\\Freewood-Class\\Media\\AmmoPouch" or "Interface\\AddOns\\Freewood-Class\\Media\\Quiver")
    display.count:SetText(tostring(scan.total))
    local r, g, b = 0.4, 1, 0.4
    if scan.total <= 0 then r, g, b = 1, 0.2, 0.2
    elseif scan.total <= (cfg.lowWarn or 100) then r, g, b = 1, 0.82, 0.1 end
    display.count:SetTextColor(r, g, b)
    display:Show()

    -- Warnungen
    if cfg.warnLow and scan.needSub then
        if scan.total <= (cfg.lowWarn or 100) then
            if not lowShown then
                lowShown = true
                Say(string.format(L.AMMO_MSG_LOW, scan.total, SubName(scan.needSub)))
            end
        else
            lowShown = false
        end
    end
    if cfg.warnWrong and scan.needSub and scan.equipped and scan.equipped.sub and scan.equipped.sub ~= scan.needSub then
        if wrongShown ~= scan.equipped.id then
            wrongShown = scan.equipped.id
            Say(string.format(L.AMMO_MSG_WRONG, scan.equipped.name or "?"))
        end
    else
        wrongShown = nil
    end
end

function Ammo.ResetPosition()
    Ammo.Cfg().pos = nil
    if display then Place() end
    Say(L.AMMO_MSG_POS_RESET)
end

function Ammo.ApplyDisplay()
    BuildDisplay()
    Ammo.UpdateDisplay()
end

------------------------------------------------------------------------
-- Protokoll und Pruefbericht
------------------------------------------------------------------------

function Ammo.Log(line)
    local db = Class.db
    if not db then return end
    db.ammoLog = db.ammoLog or {}
    local log = db.ammoLog
    log[#log + 1] = date("%H:%M:%S ") .. tostring(line)
    while #log > 60 do table.remove(log, 1) end
end

function Ammo.Probe()
    local lines = {}
    local function P(fmt, ...)
        local ok, text = pcall(string.format, fmt, ...)
        text = ok and text or tostring(fmt)
        lines[#lines + 1] = text
        DEFAULT_CHAT_FRAME:AddMessage("|cffc89b3cMunition-Test|r " .. text)
    end
    local function Api(name)
        return _G[name] and "ja" or "NEIN"
    end
    P("Klasse %s, Stufe %s, Build %s", tostring(select(2, UnitClass("player"))), tostring(UnitLevel("player")), tostring(select(4, GetBuildInfo())))
    P("Funktionen: GetItemInfoInstant %s, C_Item.GetItemInfoInstant %s, GetItemClassInfo %s, CursorHasItem %s, DeleteCursorItem %s, BuyMerchantItem %s",
        Api("GetItemInfoInstant"), (C_Item and C_Item.GetItemInfoInstant) and "ja" or "NEIN", Api("GetItemClassInfo"), Api("CursorHasItem"), Api("DeleteCursorItem"), Api("BuyMerchantItem"))
    P("Funktionen: C_Container %s, GetMerchantItemMaxStack %s, GetInventoryItemCount %s", _G.C_Container and "ja" or "NEIN", Api("GetMerchantItemMaxStack"), Api("GetInventoryItemCount"))
    local sub, wm = Ammo.Weapon()
    if wm then
        P("Fernkampf (Platz 18): %s, Klasse %s, Unterklasse %s, equipLoc %s -> Munitionsart %s", tostring(wm.name), tostring(wm.classID), tostring(wm.subID), tostring(wm.equipLoc), tostring(sub))
    else
        P("Fernkampf (Platz 18): keine Waffe")
    end
    local elink = GetInventoryItemLink("player", AMMO_SLOT)
    if elink then
        local m = Meta(elink)
        P("Munitionsplatz (0): %s x%s, Klasse %s, Unterklasse %s, Stufe %s, Stapel %s", tostring(m and m.name), tostring(GetInventoryItemCount and GetInventoryItemCount("player", AMMO_SLOT)), tostring(m and m.classID), tostring(m and m.subID), tostring(m and m.minLevel), tostring(m and m.stack))
    else
        P("Munitionsplatz (0): leer oder nicht vorhanden")
    end
    local nb = tonumber(_G.NUM_BAG_SLOTS) or 4
    for bag = 1, nb do
        local link = GetInventoryItemLink("player", ContainerInv(bag))
        local m = link and Meta(link)
        P("Tasche %d: %s, Klasse %s, Unterklasse %s, Plaetze %d", bag, tostring(m and m.name or "leer"), tostring(m and m.classID), tostring(m and m.subID), NumSlots(bag))
    end
    local scan = Ammo.Scan()
    P("Koecher/Beutel dieser Art: %d, Plaetze %d, frei %d, Munition gesamt %d", #scan.containers, scan.size, scan.free, scan.total)
    for _, s in ipairs(scan.stacks) do
        P("  Stapel Tasche %d/%d: %s x%d (ab Stufe %d)", s.bag, s.slot, tostring(s.name), s.count, s.ml)
    end
    if MerchantOpen() then
        local n = (GetMerchantNumItems and GetMerchantNumItems()) or 0
        P("Haendler offen, %d Angebote; Munition:", n)
        for _, o in ipairs(Ammo.Offers(nil)) do
            P("  [%d] %s: Art %s, ab Stufe %s, Itemstufe %s, Preis %s je %d, Vorrat %s, max. Menge %s, Stapel %s",
                o.index, tostring(o.name), tostring(o.subID), tostring(o.minLevel), tostring(o.ilvl), Money(o.price), o.unit, tostring(o.avail), tostring(MerchantMax(o.index, 0)), tostring(o.stack))
        end
        local best, ideal = Ammo.PickBest(Ammo.Offers(sub), UnitLevel("player"))
        P("Wahl: %s, ideal %s, Stufe laut Tabelle %d", tostring(best and best.name), tostring(ideal), Ammo.TierFor(UnitLevel("player")))
    else
        P("Kein Haendlerfenster offen: Haendlerdaten fehlen (am Haendler nochmal /fwammo probe).")
    end
    local db = Class.db
    if db then db.ammoProbe = lines end
    Say(string.format(L.AMMO_MSG_PROBE_DONE, #lines))
end

------------------------------------------------------------------------
-- Anschluss an das Modul
------------------------------------------------------------------------

local pending = false
local function Schedule()
    if pending then return end
    pending = true
    Later(0.2, function()
        pending = false
        Ammo.UpdateDisplay()
        Ammo.TryEquip()
    end)
end

function Class:OnEnable()
    if select(2, UnitClass("player")) ~= "HUNTER" then
        return
    end
    Ammo.Cfg()
    Ammo.ApplyDisplay()
    FW:RegisterEvent("BAG_UPDATE_DELAYED", Schedule, Ammo)
    FW:RegisterEvent("UNIT_INVENTORY_CHANGED", Schedule, Ammo)
    FW:RegisterEvent("PLAYER_EQUIPMENT_CHANGED", Schedule, Ammo)
    FW:RegisterEvent("PLAYER_ENTERING_WORLD", Schedule, Ammo)
    FW:RegisterEvent("PLAYER_REGEN_ENABLED", Schedule, Ammo)
    FW:RegisterEvent("PLAYER_LEVEL_UP", Schedule, Ammo)
    FW:RegisterEvent("MERCHANT_SHOW", function()
        Later(0.5, function() Ammo.OnMerchant(false) end)
    end, Ammo)
    FW:RegisterEvent("MERCHANT_CLOSED", Ammo.OnMerchantClosed, Ammo)
    FW:RegisterEvent("UI_ERROR_MESSAGE", function(_, a, b)
        if Ammo.run then Ammo.run.err = tostring(b or a) end
    end, Ammo)
    Later(1, Ammo.UpdateDisplay)
end

SLASH_FWAMMO1 = "/fwammo"
SlashCmdList["FWAMMO"] = function(msg)
    msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "probe" then
        Ammo.Probe()
    elseif msg == "buy" then
        Ammo.OnMerchant(true)
    elseif msg == "reset" then
        Ammo.ResetPosition()
    else
        Say("/fwammo probe | buy | reset")
    end
end
