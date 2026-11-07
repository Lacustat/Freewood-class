-- Test fuer Shards.lua: reine Logik und Loeschablauf (texlua tests/shards_test.lua)
local clock, timers = 0, {}
_G.C_Timer = { After = function(t, fn) timers[#timers + 1] = { at = clock + t, fn = fn } end }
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
local function Proxy()
    local o = {}
    return setmetatable(o, { __index = function(t, k) return function() return t end end })
end
_G.CreateFrame = function() return Proxy() end
_G.UIParent = Proxy()
_G.GameTooltip = Proxy()
local chat = {}
_G.DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) chat[#chat + 1] = m end }
_G.SlashCmdList = {}
_G.date = os.date
_G.NUM_BAG_SLOTS = 4
_G.UnitClass = function() return "Hexenmeister", "WARLOCK" end
_G.UnitLevel = function() return 40 end
_G.InCombatLockdown = function() return false end
_G.GetBuildInfo = function() return "1.60.1", "16001", "x", 16001 end
local L = setmetatable({}, { __index = function(_, k) return k end })
local registered = {}
_G.Freewood = { L = L, RegisterEvent = function(_, ev, fn, owner) registered[ev] = { fn, owner } end }
local NS = { Class = { db = {} } }
assert(loadfile("Shards.lua"))("Freewood-Class", NS)
local S = NS.Shards

-- IsShard
assert(S.IsShard(6265, nil))
assert(S.IsShard(nil, "Seelensplitter"))
assert(S.IsShard(nil, "Soul Shard"))
assert(not S.IsShard(1234, "Healing Potion"))

-- PlanDelete
local p, total = S.PlanDelete({ { bag = 0, slot = 1, count = 1, inSoul = false } }, 20)
assert(#p == 0 and total == 1)
local stacks = {}
for i = 1, 24 do stacks[#stacks + 1] = { bag = 1, slot = i, count = 1, inSoul = true } end
for i = 1, 3 do stacks[#stacks + 1] = { bag = 0, slot = i, count = 1, inSoul = false } end
p, total = S.PlanDelete(stacks, 20)
assert(total == 27 and #p == 7)
for i = 1, 3 do assert(p[i].bag == 0 and p[i].whole, "normale Taschen zuerst") end
assert(p[4].bag == 1)
-- Teilstapel
p = S.PlanDelete({ { bag = 0, slot = 1, count = 10, inSoul = false } }, 6)
assert(#p == 1 and p[1].n == 4 and not p[1].whole)
-- keep 0 loescht alles
p = S.PlanDelete({ { bag = 0, slot = 1, count = 3 }, { bag = 0, slot = 2, count = 2 } }, 0)
assert(#p == 2)

-- Ablauf mit gespielter Welt
local items = { [6265] = { name = "Soul Shard", classID = 7, subID = 0, stack = 1 }, [21340] = { name = "Soul Pouch", classID = 1, subID = 1 } }
local bags = { [0] = {}, [1] = {} }
local equipment = { [20] = 21340 }
local cursor
local deleted = 0
for i = 1, 14 do bags[1][i] = { id = 6265, count = 1 } end
for i = 1, 9 do bags[0][i] = { id = 6265, count = 1 } end
_G.GetInventoryItemLink = function(_, slot) local id = equipment[slot]; return id and ("item:" .. id) end
_G.ContainerIDToInventoryID = function(bag) return 19 + bag end
_G.GetItemInfoInstant = function(ref)
    local id = tonumber(ref) or tonumber(tostring(ref):match("item:(%d+)"))
    local it = items[id]
    if not it then return nil end
    return id, "t", "s", nil, 1, it.classID, it.subID
end
_G.GetItemInfo = function(ref)
    local id = tonumber(ref) or tonumber(tostring(ref):match("item:(%d+)"))
    local it = items[id]
    if not it then return nil end
    return it.name, "link", 1, 1, 1, "type", "sub", it.stack
end
_G.GetContainerNumSlots = function(bag) return (bag == 0 and 16) or (bag == 1 and 16) or 0 end
_G.GetContainerItemInfo = function(bag, slot)
    local s = bags[bag] and bags[bag][slot]
    if not s then return nil end
    return nil, s.count, false, nil, nil, nil, "item:" .. s.id, nil, nil, s.id
end
_G.PickupContainerItem = function(bag, slot)
    local s = bags[bag] and bags[bag][slot]
    if s and not cursor then cursor = { bag = bag, slot = slot } end
end
_G.CursorHasItem = function() return cursor ~= nil end
_G.GetCursorInfo = function() return cursor and "item" or nil end
_G.ClearCursor = function() cursor = nil end
_G.DeleteCursorItem = function()
    if cursor then bags[cursor.bag][cursor.slot] = nil; cursor = nil; deleted = deleted + 1 end
end

local scan = S.Scan()
assert(scan.total == 23, "gesamt " .. scan.total)
assert(#scan.soulBags == 1 and scan.soulSlots == 16 and scan.soulFree == 2)

-- aus: nichts loeschen
S.Cleanup(); Advance(30)
assert(deleted == 0)
-- an: 3 ueberzaehlige, zuerst die 9 aus Tasche 0
S.Cfg().autoDelete = true
S.Cleanup(); Advance(30)
assert(deleted == 3, "geloescht " .. deleted)
assert(S.Scan().total == 20)
local inBag0 = 0
for i = 1, 9 do if bags[0][i] then inBag0 = inBag0 + 1 end end
assert(inBag0 == 6, "Tasche 0 zuerst")
-- Kampf: nichts
bags[0][10] = { id = 6265, count = 1 }
_G.InCombatLockdown = function() return true end
S.Cleanup(); Advance(30)
assert(deleted == 3)
_G.InCombatLockdown = function() return false end
S.Cleanup(); Advance(30)
assert(deleted == 4)
-- Probe und Anzeige laufen ohne Fehler
S.Probe()
S.ApplyDisplay()
assert(NS.Class.db.shardProbe and #NS.Class.db.shardProbe > 3)
print("OK")
