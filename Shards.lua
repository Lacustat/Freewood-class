-- Freewood-Class: Seelensplitter fuer Hexenmeister.
--   * zeigt den Seelenbeutel mit der Anzahl der Seelensplitter (verschiebbar, Groesse einstellbar)
--   * loescht auf Wunsch automatisch Splitter ueber einer einstellbaren Menge (nur ausserhalb des Kampfes)
--   * Splitter in normalen Taschen werden vor denen im Seelenbeutel geloescht
-- Der Teil bis "WoW-Schicht" ist reine Logik und im Test pruefbar. Einstellungen: Class.db.shards
-- Pruefbericht: /fwshard probe  (Chat und SavedVariables, Class.db.shardProbe)

local ADDON, NS = ...

local FW = _G.Freewood
local Class = NS.Class
if not FW or not Class then
    return
end

local L = FW.L

local Shards = {}
NS.Shards = Shards
Class.Shards = Shards

local SHARD_IDS = { [6265] = true }                 -- Seelensplitter (Vanilla-Item-ID)
local CLASS_CONTAINER, SUB_SOULBAG = 1, 1           -- Seelenbeutel: Behaelter, Unterklasse 1 (noch nicht auf Forever geprueft)

Shards.DEFAULTS = {
    autoDelete = false,    -- ueberzaehlige Splitter automatisch loeschen
    keep = 20,             -- so viele Splitter behalten
    warnLow = true,
    lowAt = 3,
    show = true,
    locked = false,
    size = 48,
}

function Shards.Cfg()
    local db = Class.db
    if not db then
        return {}
    end
    db.shards = db.shards or {}
    for k, v in pairs(Shards.DEFAULTS) do
        if db.shards[k] == nil then
            db.shards[k] = v
        end
    end
    return db.shards
end

------------------------------------------------------------------------
-- Reine Logik
------------------------------------------------------------------------

-- Ist das ein Seelensplitter? id und Name genuegen; die Namen stehen fuer andere ID-Belegungen
function Shards.IsShard(id, name)
    if id and SHARD_IDS[id] then return true end
    if type(name) == "string" then
        local n = name:lower()
        if n == "soul shard" or n == "seelensplitter" then return true end
    end
    return false
end

-- stacks: { { bag, slot, count, inSoul } }; keep: so viele behalten.
-- Rueckgabe: Liste { bag, slot, n, whole } der Loeschungen. Normale Taschen zuerst, dann kleine Stapel zuerst.
function Shards.PlanDelete(stacks, keep)
    local total = 0
    for _, s in ipairs(stacks or {}) do total = total + (s.count or 0) end
    local excess = total - math.max(0, keep or 0)
    local out = {}
    if excess <= 0 then
        return out, total
    end
    local order = {}
    for _, s in ipairs(stacks) do order[#order + 1] = s end
    table.sort(order, function(a, b)
        if (a.inSoul and 1 or 0) ~= (b.inSoul and 1 or 0) then
            return not a.inSoul
        end
        if (a.count or 0) ~= (b.count or 0) then
            return (a.count or 0) < (b.count or 0)
        end
        if a.bag ~= b.bag then return a.bag < b.bag end
        return a.slot < b.slot
    end)
    for _, s in ipairs(order) do
        if excess <= 0 then break end
        local n = math.min(s.count or 0, excess)
        if n > 0 then
            out[#out + 1] = { bag = s.bag, slot = s.slot, n = n, whole = (n == s.count) }
            excess = excess - n
        end
    end
    return out, total
end

------------------------------------------------------------------------
-- WoW-Schicht
------------------------------------------------------------------------

local function Say(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cff9482c9Freewood Seelensplitter|r " .. tostring(text))
end

local function Later(t, fn)
    if C_Timer and C_Timer.After then
        C_Timer.After(t, fn)
    else
        fn()
    end
end

local function InCombat()
    return InCombatLockdown and InCombatLockdown()
end

local function NumSlots(bag)
    local f = (C_Container and C_Container.GetContainerNumSlots) or _G.GetContainerNumSlots
    if not f then return 0 end
    local ok, n = pcall(f, bag)
    return (ok and tonumber(n)) or 0
end

local function CursorBusy()
    if _G.CursorHasItem and CursorHasItem() then return true end
    return GetCursorInfo ~= nil and GetCursorInfo() ~= nil
end

local function ContainerInv(bag)
    local f = (C_Container and C_Container.ContainerIDToInventoryID) or _G.ContainerIDToInventoryID
    if f then
        local ok, v = pcall(f, bag)
        if ok and v then return v end
    end
    return 19 + bag
end

local function Meta(ref)
    if not ref then return nil end
    local m = {}
    local inst = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant
    if inst then
        local ok, iid, _, _, equipLoc, icon, classID, subID = pcall(inst, ref)
        if ok and iid then m.id, m.icon, m.classID, m.subID = iid, icon, classID, subID end
    end
    local get = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
    if get then
        local ok, name, _, _, _, _, _, _, stack = pcall(get, ref)
        if ok and name then m.name, m.stack = name, tonumber(stack) end
    end
    m.id = m.id or tonumber(ref) or (type(ref) == "string" and tonumber(ref:match("item:(%d+)")))
    return m.id and m or nil
end

-- id, count
local function SlotItem(bag, slot)
    if C_Container and C_Container.GetContainerItemInfo then
        local ok, info = pcall(C_Container.GetContainerItemInfo, bag, slot)
        if ok and type(info) == "table" then
            return tonumber(info.itemID), tonumber(info.stackCount) or 1, info.isLocked and true or false
        end
        if ok and info == nil then return nil end
    end
    if _G.GetContainerItemInfo then
        local ok, _, count, locked, _, _, _, link, _, _, itemID = pcall(GetContainerItemInfo, bag, slot)
        if ok then
            local id = tonumber(itemID) or (type(link) == "string" and tonumber(link:match("item:(%d+)"))) or nil
            if not id and _G.GetContainerItemLink then
                local ok2, l2 = pcall(GetContainerItemLink, bag, slot)
                if ok2 and type(l2) == "string" then id = tonumber(l2:match("item:(%d+)")) end
            end
            if id then return id, tonumber(count) or 1, locked and true or false end
        end
    end
    return nil
end

local function IsSoulBag(m)
    if not m then return false end
    if m.classID == CLASS_CONTAINER and m.subID == SUB_SOULBAG then return true end
    if type(m.name) == "string" then
        local n = m.name:lower()
        if n:find("soul bag", 1, true) or n:find("seelenbeutel", 1, true) then return true end
    end
    return false
end

-- Rueckgabe: { stacks = {{bag,slot,count,inSoul,id}}, total, soulBags = {{bag,n,name}}, soulSlots, soulFree }
function Shards.Scan()
    local s = { stacks = {}, total = 0, soulBags = {}, soulSlots = 0, soulFree = 0 }
    local nb = tonumber(_G.NUM_BAG_SLOTS) or 4
    local soul = {}
    for bag = 1, nb do
        local link = GetInventoryItemLink and GetInventoryItemLink("player", ContainerInv(bag))
        local m = link and Meta(link)
        if IsSoulBag(m) then
            soul[bag] = true
            s.soulBags[#s.soulBags + 1] = { bag = bag, n = NumSlots(bag), name = m.name }
        end
    end
    for bag = 0, nb do
        for slot = 1, NumSlots(bag) do
            local id, count = SlotItem(bag, slot)
            if soul[bag] then
                s.soulSlots = s.soulSlots + 1
                if not id then s.soulFree = s.soulFree + 1 end
            end
            if id then
                local name
                if not SHARD_IDS[id] then
                    local m = Meta(id)
                    name = m and m.name
                end
                if Shards.IsShard(id, name) then
                    s.stacks[#s.stacks + 1] = { bag = bag, slot = slot, count = count, inSoul = soul[bag] and true or false, id = id }
                    s.total = s.total + count
                end
            end
        end
    end
    return s
end

-- Loeschen: je Durchgang eine Loeschung, dann erneut pruefen
local running = false

local function Cleanup(fails)
    fails = fails or 0
    local cfg = Shards.Cfg()
    if not cfg.autoDelete or InCombat() or CursorBusy() then
        running = false
        return
    end
    local scan = Shards.Scan()
    local plan = Shards.PlanDelete(scan.stacks, cfg.keep)
    local e = plan[1]
    if not e then
        running = false
        return
    end
    running = true
    if SlotItem(e.bag, e.slot) == nil then
        return Later(0.5, function() Cleanup(fails) end)
    end
    local pick = (C_Container and C_Container.PickupContainerItem) or _G.PickupContainerItem
    local split = (C_Container and C_Container.SplitContainerItem) or _G.SplitContainerItem
    if e.whole then
        pcall(pick, e.bag, e.slot)
    else
        pcall(split, e.bag, e.slot, e.n)
    end
    Later(0.35, function()
        if CursorBusy() then
            local ok = pcall(DeleteCursorItem)
            Later(0.35, function()
                if CursorBusy() then pcall(ClearCursor) end
                if ok then
                    Say(string.format(L.SHARD_MSG_DELETED, e.n))
                    Shards.Log("geloescht: " .. e.n)
                    Cleanup(0)
                else
                    Say(L.SHARD_MSG_DELETE_FAIL)
                    running = false
                end
            end)
        else
            if fails >= 2 then
                Say(L.SHARD_MSG_DELETE_FAIL)
                running = false
            else
                Later(0.5, function() Cleanup(fails + 1) end)
            end
        end
    end)
end
Shards.Cleanup = function() if not running then Cleanup(0) end end

------------------------------------------------------------------------
-- Anzeige
------------------------------------------------------------------------

local display
local lowShown = false

local function Place()
    local cfg = Shards.Cfg()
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

function Shards.FillTooltip(tip)
    local scan = Shards.Scan()
    tip:AddLine(L.SHARD_NAME, 0.58, 0.51, 0.79)
    tip:AddLine(string.format(L.SHARD_TT_TOTAL, scan.total), 1, 1, 1)
    if #scan.soulBags > 0 then
        tip:AddLine(string.format(L.SHARD_TT_BAG, scan.soulSlots - scan.soulFree, scan.soulSlots), 0.8, 0.8, 0.8)
    end
    local cfg = Shards.Cfg()
    if cfg.autoDelete then
        tip:AddLine(string.format(L.SHARD_TT_KEEP, cfg.keep), 0.6, 0.8, 1)
    end
    if not cfg.locked then
        tip:AddLine(L.AMMO_DRAG_HINT, 0.6, 0.6, 0.6)
    end
end

local function BuildDisplay()
    if display then return end
    local f = CreateFrame("Frame", "FreewoodShardDisplay", UIParent)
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
        if not Shards.Cfg().locked and not InCombat() then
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
            Shards.Cfg().pos = { x = x, y = y }
            self:ClearAllPoints()
            self:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, y)
        end
    end)
    f:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        Shards.FillTooltip(GameTooltip)
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    display = f
    Shards.display = f
    Place()
end

function Shards.UpdateDisplay()
    local cfg = Shards.Cfg()
    if not display then return end
    if select(2, UnitClass("player")) ~= "WARLOCK" or not cfg.show then
        display:Hide()
        return
    end
    local scan = Shards.Scan()
    local size = math.max(24, math.min(128, cfg.size or 48))
    display:SetSize(size, size)
    display.count:SetFont("Fonts\\FRIZQT__.TTF", math.max(10, math.floor(size * 0.28)), "OUTLINE")
    display.icon:SetTexture("Interface\\AddOns\\Freewood-Class\\Media\\SoulBag")
    display.count:SetText(tostring(scan.total))
    local r, g, b = 0.75, 0.6, 1
    if scan.total <= 0 then r, g, b = 1, 0.2, 0.2
    elseif scan.total <= (cfg.lowAt or 3) then r, g, b = 1, 0.82, 0.1 end
    display.count:SetTextColor(r, g, b)
    display:Show()
    if cfg.warnLow then
        if scan.total <= (cfg.lowAt or 3) then
            if not lowShown then
                lowShown = true
                Say(string.format(L.SHARD_MSG_LOW, scan.total))
            end
        else
            lowShown = false
        end
    end
end

function Shards.ResetPosition()
    Shards.Cfg().pos = nil
    if display then Place() end
    Say(L.AMMO_MSG_POS_RESET)
end

function Shards.ApplyDisplay()
    BuildDisplay()
    Shards.UpdateDisplay()
end

------------------------------------------------------------------------
-- Protokoll und Pruefbericht
------------------------------------------------------------------------

function Shards.Log(line)
    local db = Class.db
    if not db then return end
    db.shardLog = db.shardLog or {}
    local log = db.shardLog
    log[#log + 1] = date("%H:%M:%S ") .. tostring(line)
    while #log > 60 do table.remove(log, 1) end
end

function Shards.Probe()
    local lines = {}
    local function P(fmt, ...)
        local ok, text = pcall(string.format, fmt, ...)
        text = ok and text or tostring(fmt)
        lines[#lines + 1] = text
        DEFAULT_CHAT_FRAME:AddMessage("|cff9482c9Splitter-Test|r " .. text)
    end
    local function Api(name) return _G[name] and "ja" or "NEIN" end
    P("Klasse %s, Stufe %s, Build %s", tostring(select(2, UnitClass("player"))), tostring(UnitLevel("player")), tostring(select(4, GetBuildInfo())))
    P("Funktionen: GetItemInfoInstant %s, CursorHasItem %s, DeleteCursorItem %s, SplitContainerItem %s, C_Container %s, C_Container.SplitContainerItem %s",
        Api("GetItemInfoInstant"), Api("CursorHasItem"), Api("DeleteCursorItem"), Api("SplitContainerItem"),
        _G.C_Container and "ja" or "NEIN", (C_Container and C_Container.SplitContainerItem) and "ja" or "NEIN")
    local nb = tonumber(_G.NUM_BAG_SLOTS) or 4
    for bag = 1, nb do
        local link = GetInventoryItemLink("player", ContainerInv(bag))
        local m = link and Meta(link)
        P("Tasche %d: %s, Klasse %s, Unterklasse %s, Plaetze %d, Seelenbeutel %s", bag, tostring(m and m.name or "leer"),
            tostring(m and m.classID), tostring(m and m.subID), NumSlots(bag), IsSoulBag(m) and "ja" or "nein")
    end
    local scan = Shards.Scan()
    P("Seelenbeutel: %d, Plaetze %d, frei %d; Splitter gesamt %d in %d Stapeln", #scan.soulBags, scan.soulSlots, scan.soulFree, scan.total, #scan.stacks)
    for _, s in ipairs(scan.stacks) do
        local m = Meta(s.id)
        P("  Tasche %d/%d: ID %d %s x%d, Klasse %s, Unterklasse %s, Stapelgroesse %s, im Seelenbeutel %s", s.bag, s.slot, s.id,
            tostring(m and m.name), s.count, tostring(m and m.classID), tostring(m and m.subID), tostring(m and m.stack), s.inSoul and "ja" or "nein")
    end
    local cfg = Shards.Cfg()
    local plan = Shards.PlanDelete(scan.stacks, cfg.keep)
    P("Behalten %d, automatisches Loeschen %s, geplant: %d Loeschung(en)", cfg.keep, cfg.autoDelete and "an" or "aus", #plan)
    local db = Class.db
    if db then db.shardProbe = lines end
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
        Shards.UpdateDisplay()
        Shards.Cleanup()
    end)
end

local prevEnable = Class.OnEnable
function Class:OnEnable()
    if prevEnable then prevEnable(self) end
    if select(2, UnitClass("player")) ~= "WARLOCK" then
        return
    end
    Shards.Cfg()
    Shards.ApplyDisplay()
    FW:RegisterEvent("BAG_UPDATE_DELAYED", Schedule, Shards)
    FW:RegisterEvent("PLAYER_ENTERING_WORLD", Schedule, Shards)
    FW:RegisterEvent("PLAYER_REGEN_ENABLED", Schedule, Shards)
    FW:RegisterEvent("PLAYER_EQUIPMENT_CHANGED", Schedule, Shards)
    Later(1, Shards.UpdateDisplay)
end

SLASH_FWSHARD1 = "/fwshard"
SlashCmdList["FWSHARD"] = function(msg)
    msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "probe" then
        Shards.Probe()
    elseif msg == "clean" then
        Shards.Cleanup()
    elseif msg == "reset" then
        Shards.ResetPosition()
    else
        Say("/fwshard probe | clean | reset")
    end
end
