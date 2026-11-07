-- Test der reinen Logik in Ammo.lua (texlua tests/ammo_test.lua). Keine WoW-Umgebung noetig, nur Stubs.
local FW = { RequireAPI = function() return true end, L = setmetatable({}, { __index = function(_, k) return k end }) }
_G.Freewood = FW
_G.SlashCmdList = {}
_G.date = os.date
local Class = { db = {} }
local NS = { Class = Class }
local chunk = assert(loadfile("Ammo.lua"))
chunk("Freewood-Class", NS)
local A = NS.Ammo

local fails, n = 0, 0
local function eq(a, b, msg)
    n = n + 1
    if a ~= b then
        fails = fails + 1
        print("FAIL: " .. msg .. " (erwartet " .. tostring(b) .. ", erhalten " .. tostring(a) .. ")")
    end
end

-- Stufen
eq(A.TierFor(1), 1, "Stufe 1")
eq(A.TierFor(9), 1, "Stufe 9")
eq(A.TierFor(10), 10, "Stufe 10")
eq(A.TierFor(18), 10, "Stufe 18")
eq(A.TierFor(25), 25, "Stufe 25")
eq(A.TierFor(60), 60, "Stufe 60")

-- Auswahl: hoechste nutzbare
local offers = {
    { id = 1, minLevel = 1, ilvl = 5, price = 10 },
    { id = 2, minLevel = 10, ilvl = 15, price = 40 },
    { id = 3, minLevel = 25, ilvl = 30, price = 90 },
}
local best, ideal = A.PickBest(offers, 18)
eq(best.id, 2, "Stufe 18 waehlt Stufe-10-Munition")
eq(ideal, true, "Stufe 18: ideal")
best, ideal = A.PickBest(offers, 30)
eq(best.id, 3, "Stufe 30 waehlt Stufe-25-Munition")
eq(ideal, true, "Stufe 30: ideal (Tier 25)")
best, ideal = A.PickBest({ { id = 1, minLevel = 1 }, { id = 2, minLevel = 10 } }, 28)
eq(best.id, 2, "Haendler ohne Stufe 25: beste vorhandene")
eq(ideal, false, "Haendler ohne Stufe 25: nicht ideal")
best = A.PickBest({ { id = 9, minLevel = 40 } }, 20)
eq(best, nil, "nichts nutzbar")
best = A.PickBest({ { id = 1, minLevel = 0 } }, 5)
eq(best.id, 1, "Mindeststufe 0 zaehlt als 1")
best = A.PickBest({ { id = 1, minLevel = 10, ilvl = 12, price = 50 }, { id = 2, minLevel = 10, ilvl = 14, price = 60 } }, 12)
eq(best.id, 2, "gleiche Stufe: hoehere Gegenstandsstufe")
best = A.PickBest({ { id = 1, minLevel = 10, ilvl = 12, price = 50 }, { id = 2, minLevel = 10, ilvl = 12, price = 40 } }, 12)
eq(best.id, 2, "gleiche Stufe und Gegenstandsstufe: billiger")

-- Platz im Koecher
local slots = { { id = 5, count = 200 }, { id = 5, count = 150 }, {}, {}, { id = 7, count = 30 } }
local room, empty, partial = A.Room(slots, 5, 200, 0)
eq(empty, 2, "zwei freie Plaetze")
eq(partial, 50, "50 Stueck Teilplatz")
eq(room, 450, "Platz 2*200+50")
room = A.Room(slots, 5, 200, 1)
eq(room, 250, "ein Platz frei lassen")
room = A.Room(slots, 5, 200, 5)
eq(room, 50, "mehr freilassen als frei: nur Teilplatz")
room = A.Room({ {}, {} }, 5, 200, 0)
eq(room, 400, "leerer Koecher")

-- Kosten und Gold
local cost, buys = A.Cost(450, 200, 100)
eq(buys, 3, "450 Stueck = 3 Kaeufe zu 200")
eq(cost, 300, "Kosten")
cost, buys = A.Cost(450, 1, 2)
eq(cost, 900, "Einzelpreis je Stueck")
local fits, c = A.Affordable(450, 200, 100, 1000, 0)
eq(fits, 450, "genug Gold")
fits, c = A.Affordable(450, 200, 100, 250, 0)
eq(fits, 400, "Gold reicht fuer 2 Kaeufe")
eq(c, 200, "Kosten der 2 Kaeufe")
fits = A.Affordable(450, 200, 100, 250, 100)
eq(fits, 200, "Reserve abgezogen")
fits = A.Affordable(450, 200, 100, 50, 0)
eq(fits, 0, "kein Gold")

-- alte Munition
local old = A.OldStacks({ { id = 1, ml = 1 }, { id = 2, ml = 10 }, { id = 3, ml = 25 } }, 2, 10)
eq(#old, 1, "nur schlechtere Munition ist alt")
eq(old[1].id, 1, "alt ist Stufe 1")
old = A.OldStacks({ { id = 2, ml = 10 } }, 2, 10)
eq(#old, 0, "gleiche Munition ist nicht alt")
old = A.OldStacks({ { id = 8, ml = 10 } }, 2, 10)
eq(#old, 0, "gleiche Stufe, andere Munition: nicht loeschen")

-- Kaufmenge je Aufruf
eq(A.NextRequest(450, nil, 1, 200, -1), 200, "begrenzt durch Hoechstmenge")
eq(A.NextRequest(150, nil, 1, 200, -1), 150, "Rest")
eq(A.NextRequest(450, nil, 200, 200, -1), 200, "Angebot in 200ern")
eq(A.NextRequest(450, 200, 1, 200, -1), 3, "Faktor 200: ein Aufruf liefert 200 Stueck")
eq(A.NextRequest(150, nil, 200, 400, -1), 200, "auf Vielfaches der Angebotsmenge aufgerundet")
eq(A.NextRequest(450, nil, 1, 200, 80), 80, "Vorrat des Haendlers begrenzt")
eq(A.NextRequest(450, nil, 1, 200, 0), 0, "Haendler leer")

-- Nur ganze Angebotsmengen (Haendler verkauft 200er-Stapel)
eq(A.WholeUnits(142, 200), 0, "142 Platz, 200er Angebot: nichts")
eq(A.WholeUnits(342, 200), 200, "342 Platz: ein Stapel")
eq(A.WholeUnits(400, 200), 400, "400 Platz: zwei Stapel")
eq(A.WholeUnits(399, 200), 200, "399 Platz: ein Stapel")
eq(A.WholeUnits(37, 1), 37, "Einzelstueckangebot unveraendert")
-- Koecher wie im Spiel: 7 x 200 + 58, 8 Plaetze, keiner frei
local slots = {}
for i = 1, 7 do slots[#slots + 1] = { id = 2515, count = 200 } end
slots[#slots + 1] = { id = 2515, count = 58 }
local room = A.Room(slots, 2515, 200, 0)
eq(room, 142, "Platz im Koecher")
eq(A.WholeUnits(room, 200), 0, "voller Koecher: kein Kauf")

-- Geld
eq(A.Money(12345), "1g 23s 45c", "Geldtext")
eq(A.Money(0), "0c", "Geldtext null")

-- Einstellungen: Standardwerte werden ergaenzt, bestehende bleiben
Class.db = { ammo = { keepFree = 3 } }
local cfg = A.Cfg()
eq(cfg.keepFree, 3, "eigene Einstellung bleibt")
eq(cfg.autoBuy, true, "Standard: automatisch kaufen")
eq(cfg.confirmCost, true, "Standard: Kosten fragen")
eq(cfg.locked, false, "Standard: nicht gesperrt")

print(string.format("%d Pruefungen, %d Fehler", n, fails))
os.exit(fails == 0 and 0 or 1)
