-- Freewood Class Probe: Wegwerf-Test fuer Pet-Fahigkeiten (Jaeger/Hexer).
-- Prueft, was der Client erlaubt: Pet-Leiste lesen, Automatik schalten (auch im Kampf), Fokus und Abklingzeiten lesen,
-- sichere Pet-Knoepfe mit /click, Pet-Leiste umsortieren. Alles landet in FreewoodClassProbeDB.log (SavedVariables).
-- Lizenz: GPL-3.0-or-later. Autor: Lacustat.

local ADDON = ...

BINDING_HEADER_FWCLASSPROBE = "Freewood Klassen-Probe"
_G["BINDING_NAME_CLICK FWCPSeq:LeftButton"] = "Schritt-Knopf (Pet-Fähigkeiten der Reihe nach)"
local MAXLOG = 1500
local db
local t0 = GetTime()

local function P(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffc89b3cFWClassProbe|r " .. tostring(msg))
end

local function Log(msg, quiet)
    if not db then
        return
    end
    local line = string.format("[%7.2f]%s %s", GetTime() - t0, InCombatLockdown() and "[K]" or "[ ]", tostring(msg))
    db.log[#db.log + 1] = line
    if #db.log > MAXLOG then
        table.remove(db.log, 1)
    end
    if not quiet then
        P(msg)
    end
end

local function Secret(v)
    return issecretvalue and issecretvalue(v) or false
end

local function S(v)
    if v == nil then
        return "nil"
    end
    if Secret(v) then
        return "VERSTECKT"
    end
    return tostring(v)
end

-- Restzeit einer Abklingzeit als Text; versteckte Werte werden benannt statt gerechnet
local function CdText(b)
    if not b.cdDur then
        return ""
    end
    if Secret(b.cdDur) or Secret(b.cdStart) then
        return " CD VERSTECKT"
    end
    if b.cdDur > 0 then
        return string.format(" CD %.1fs von %.1f", math.max(0, b.cdStart + b.cdDur - GetTime()), b.cdDur)
    end
    return ""
end

local function Try(fn, ...)
    local r = { pcall(fn, ...) }
    if not r[1] then
        return false, tostring(r[2])
    end
    return true, unpack(r, 2)
end

------------------------------------------------------------------------
-- Pet-Leiste lesen
------------------------------------------------------------------------

local function BarInfo(i)
    if not GetPetActionInfo then
        return nil
    end
    local name, texture, isToken, isActive, autoAllowed, autoEnabled = GetPetActionInfo(i)
    if not name then
        return nil
    end
    local start, duration, enable = 0, 0, nil
    if GetPetActionCooldown then
        start, duration, enable = GetPetActionCooldown(i)
    end
    local usable
    if GetPetActionSlotUsable then
        usable = GetPetActionSlotUsable(i)
    end
    return { i = i, name = name, token = isToken, active = isActive, auto = autoAllowed, autoOn = autoEnabled,
        cdStart = start, cdDur = duration, usable = usable, texture = texture }
end

local function Focus()
    local cur, max, ptype
    if UnitPower then
        local ok, v = Try(UnitPower, "pet")
        if ok then
            cur = v
        end
        ok, v = Try(UnitPowerMax, "pet")
        if ok then
            max = v
        end
        ok, v = Try(UnitPowerType, "pet")
        if ok then
            ptype = v
        end
    end
    if cur == nil and UnitMana then
        cur = UnitMana("pet")
        max = UnitManaMax and UnitManaMax("pet")
    end
    return cur, max, ptype
end

local function DumpBar(tag)
    local cur, max, ptype = Focus()
    Log(string.format("%s: Pet=%s  Kraftart=%s  Fokus/Energie %s/%s", tag or "Leiste", S(UnitName("pet")), S(ptype), S(cur), S(max)))
    local n = 0
    for i = 1, 12 do
        local b = BarInfo(i)
        if b then
            n = n + 1
            local rest = CdText(b)
            Log(string.format("  [%d] %s  Token=%s Aktiv=%s AutoErlaubt=%s AutoAn=%s Nutzbar=%s%s", i, b.name, S(b.token), S(b.active), S(b.auto), S(b.autoOn), S(b.usable), rest))
        end
    end
    if n == 0 then
        Log("  keine Pet-Aktionen gefunden (Pet gerufen?)")
    end
end

------------------------------------------------------------------------
-- Funktionen und Befehle, die es gibt
------------------------------------------------------------------------

local function Exists()
    Log("== Funktionen ==")
    local names = { "GetPetActionInfo", "GetPetActionCooldown", "GetPetActionSlotUsable", "TogglePetAutocast", "CastPetAction",
        "PickupPetAction", "PetAttack", "PetStopAttack", "PetFollow", "PetWait", "PetPassiveMode", "PetDefensiveMode", "PetAggressiveMode",
        "UnitPower", "UnitPowerType", "UnitMana", "GetSpellCooldown", "EditMacro", "CreateMacro", "GetNumMacros", "SetBindingClick",
        "InCombatLockdown", "issecurevariable", "IsPetActive", "HasPetUI", "GetPetActionsUsable", "GetPetHappiness", "PlaceAction", "PickupMacro" }
    for _, n in ipairs(names) do
        Log(string.format("  %s: %s", n, type(_G[n])), true)
    end
    Log("== Slash-Befehle (Makro) ==")
    local cmds = { "PETAUTOCASTON", "PETAUTOCASTOFF", "PETAUTOCASTTOGGLE", "PETATTACK", "PETFOLLOW", "PETSTAY", "PETPASSIVE", "PETDEFENSIVE",
        "PETAGGRESSIVE", "CAST", "CASTSEQUENCE", "CASTRANDOM", "USE", "CLICK", "SCRIPT", "STOPMACRO", "CASTSEQUENCE" }
    for _, c in ipairs(cmds) do
        Log(string.format("  /%s: %s", string.lower(c), S(_G["SLASH_" .. c .. "1"])), true)
    end
    P("Funktionen und Befehle ins Protokoll geschrieben.")
end

------------------------------------------------------------------------
-- Sichere Pet-Knoepfe (Typ "pet") fuer /click
------------------------------------------------------------------------

local buttons = {}
local NBTN = 6

local function MakeButtons()
    local bar = CreateFrame("Frame", "FWCPBar", UIParent)
    bar:SetSize(NBTN * 36 + 8, 44)
    bar:SetPoint("CENTER", UIParent, "CENTER", 0, -200)
    bar:SetMovable(true)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart", function(self) self:StartMoving() end)
    bar:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0, 0, 0.5)
    for i = 1, NBTN do
        local ok, b = Try(CreateFrame, "Button", "FWCPBtn" .. i, bar, "SecureActionButtonTemplate")
        if not ok then
            Log("Sicherer Knopf nicht erstellbar: " .. S(b))
            return
        end
        b:SetSize(32, 32)
        b:SetPoint("LEFT", bar, "LEFT", 4 + (i - 1) * 36, 0)
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetAllPoints()
        b.num = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        b.num:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 2)
        b.num:SetText(i)
        b:RegisterForClicks("AnyUp", "AnyDown")
        b:SetAttribute("type", "pet")
        b:SetAttribute("action", i)
        b:HookScript("OnClick", function(self, button, down)
            Log(string.format("Klick auf Knopf %d (Taste %s, unten=%s)", i, S(button), S(down)), true)
        end)
        buttons[i] = b
    end
    bar.hint = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    bar.hint:SetPoint("BOTTOM", bar, "TOP", 0, 2)
    bar.hint:SetText("FWClassProbe: Knoepfe 1-" .. NBTN .. " = Pet-Aktion (ziehen zum Verschieben)")
end


------------------------------------------------------------------------
-- Schritt-Knopf (wie GSE): jeder Klick/Tastendruck loest den naechsten Schritt aus.
-- Der Zaehler laeuft in einer geschuetzten Umgebung (SecureHandler), darf also im Kampf weiterzaehlen.
------------------------------------------------------------------------

local seqBtn
local seqSlots = {}

local SEQ_SNIPPET = [[
    local n = self:GetAttribute("n") or 0
    if n < 1 then return end
    local i = self:GetAttribute("i") or 1
    if i > n then i = 1 end
    self:SetAttribute("macrotext", self:GetAttribute("step" .. i))
    i = i + 1
    if i > n then i = 1 end
    self:SetAttribute("i", i)
]]

local function MakeSeq()
    local ok, b = Try(CreateFrame, "Button", "FWCPSeq", UIParent, "SecureActionButtonTemplate,SecureHandlerBaseTemplate")
    if not ok then
        Log("Schritt-Knopf nicht erstellbar: " .. S(b))
        return
    end
    b:SetAttribute("type", "macro")
    b:RegisterForClicks("AnyUp")
    local ok2, err = Try(SecureHandlerWrapScript, b, "PreClick", b, SEQ_SNIPPET)
    Log("SecureHandlerWrapScript: " .. (ok2 and "ok" or ("FEHLER " .. S(err))), true)
    b:HookScript("PostClick", function(self, button, down)
        local i = self:GetAttribute("i")
        Log(string.format("Schritt-Knopf geklickt (unten=%s): naechster Schritt=%s  Makrotext=%s", S(down), S(i), S(self:GetAttribute("macrotext"))), true)
    end)
    seqBtn = b
end

local function SetSeq(slots)
    if InCombatLockdown() then
        Log("Schritte koennen nur ausserhalb des Kampfes gesetzt werden.")
        return
    end
    if not seqBtn then
        Log("Schritt-Knopf fehlt.")
        return
    end
    seqSlots = slots
    for i, slot in ipairs(slots) do
        seqBtn:SetAttribute("step" .. i, "/click FWCPBtn" .. slot)
    end
    seqBtn:SetAttribute("n", #slots)
    seqBtn:SetAttribute("i", 1)
    seqBtn:SetAttribute("macrotext", nil)
    Log("Schritte gesetzt: " .. table.concat(slots, ", ") .. "  (Taste: FWCPSeq, siehe Tastenbelegung)")
end

local function RefreshButtons()
    for i, b in ipairs(buttons) do
        local info = BarInfo(i)
        if info and info.texture then
            b.icon:SetTexture(info.texture)
            b.icon:SetDesaturated(false)
        else
            b.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
            b.icon:SetDesaturated(true)
        end
    end
end

------------------------------------------------------------------------
-- Automatik schalten
------------------------------------------------------------------------

local function ToggleAuto(i, why)
    local before = BarInfo(i)
    if not before then
        Log("Automatik: Slot " .. i .. " leer")
        return
    end
    local ok, err = Try(TogglePetAutocast, i)
    local after = BarInfo(i)
    Log(string.format("Automatik %s [%d] %s: Aufruf=%s%s  vorher=%s nachher=%s", why or "", i, before.name, ok and "ok" or "FEHLER",
        ok and "" or (" (" .. S(err) .. ")"), S(before.autoOn), S(after and after.autoOn)))
end

------------------------------------------------------------------------
-- Kampftest: alle 1 s Fokus und Abklingzeiten, Automatik umschalten, Blockmeldungen
------------------------------------------------------------------------

local combat = { on = false, t = 0, step = 0, slot = nil, acc = 0 }

local function CombatSample()
    local cur, max = Focus()
    local parts = {}
    for i = 1, 12 do
        local b = BarInfo(i)
        if b then
            parts[#parts + 1] = string.format("%d:%s auto=%s%s", i, string.sub(b.name, 1, 8), S(b.autoOn), CdText(b))
        end
    end
    Log(string.format("Probe Fokus %s/%s  %s", S(cur), S(max), table.concat(parts, " | ")), true)
end

local driver = CreateFrame("Frame")
driver:SetScript("OnUpdate", function(_, dt)
    if not combat.on then
        return
    end
    combat.acc = combat.acc + dt
    combat.t = combat.t + dt
    if combat.acc >= 1 then
        combat.acc = 0
        CombatSample()
    end
    -- Automatik im Kampf nach 3 s aus, nach 6 s wieder an (nur wenn ein Slot gewaehlt wurde)
    if combat.slot then
        if combat.step == 0 and combat.t >= 3 then
            combat.step = 1
            ToggleAuto(combat.slot, "im Kampf (1)")
        elseif combat.step == 1 and combat.t >= 6 then
            combat.step = 2
            ToggleAuto(combat.slot, "im Kampf (2)")
        end
    end
end)

------------------------------------------------------------------------
-- Ereignisse
------------------------------------------------------------------------

local ev = CreateFrame("Frame")
for _, e in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PET_BAR_UPDATE", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
    "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_PET" }) do
    pcall(ev.RegisterEvent, ev, e)
end

ev:SetScript("OnEvent", function(_, event, a1, a2, a3, a4)
    if event == "ADDON_LOADED" then
        if a1 ~= ADDON then
            return
        end
        FreewoodClassProbeDB = FreewoodClassProbeDB or { log = {} }
        db = FreewoodClassProbeDB
        db.log = db.log or {}
        Log("== Start " .. date("%d.%m.%Y %H:%M:%S") .. " ==", true)
    elseif event == "PLAYER_LOGIN" then
        MakeButtons()
        MakeSeq()
        RefreshButtons()
        local _, _, _, build = GetBuildInfo()
        Log("Client: " .. S(select(1, GetBuildInfo())) .. " (" .. S(build) .. ")  Interface-Test, /fwcp hilfe", true)
    elseif event == "PET_BAR_UPDATE" or event == "UNIT_PET" then
        if not InCombatLockdown() then
            RefreshButtons()
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        combat.on, combat.t, combat.step, combat.acc = true, 0, 0, 0
        Log("== Kampf beginnt ==")
        DumpBar("Leiste bei Kampfbeginn")
    elseif event == "PLAYER_REGEN_ENABLED" then
        combat.on = false
        Log("== Kampf endet ==")
        if seqBtn and #seqSlots > 0 then
            seqBtn:SetAttribute("i", 1)
        end
    elseif event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then
        Log(string.format("!! %s: Addon=%s Funktion=%s", event, S(a1), S(a2)))
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if a1 == "pet" then
            local spell = a2
            if type(a2) == "number" then
                spell = (GetSpellInfo and GetSpellInfo(a2)) or a2
            elseif type(a3) == "number" then
                spell = (GetSpellInfo and GetSpellInfo(a3)) or a3
            end
            Log("Pet wirkt: " .. S(spell), true)
        end
    end
end)

------------------------------------------------------------------------
-- Befehle
------------------------------------------------------------------------

local function Help()
    P("Befehle:")
    P("/fwcp info  - Pet-Leiste, Fokus, Abklingzeiten")
    P("/fwcp funcs - welche Funktionen/Befehle es gibt")
    P("/fwcp auto <slot> - Automatik umschalten (draussen oder im Kampf)")
    P("/fwcp kampf <slot> - im naechsten Kampf nach 3 s aus, nach 6 s an")
    P("/fwcp auto aus|an - Automatik aller Faehigkeiten draussen schalten")
    P("/fwcp seq [slots] - Schritte des Knopfs FWCPSeq setzen, z. B. /fwcp seq 4 6 6 (ohne Zahlen: alle Faehigkeiten)")
    P("/fwcp bind <Taste> - Taste auf FWCPSeq legen, z. B. /fwcp bind F  (auch unter Optionen > Tastaturbelegung)")
    P("/fwcp tausch <von> <nach> - testet, ob die Pet-Leiste umsortierbar ist")
    P("/fwcp drag <slot> - testet, ob die Pet-Aktion aufnehmbar ist")
    P("/fwcp reset - Protokoll leeren; danach /reload zum Speichern")
    P("Knoepfe: /click FWCPBtn1, Rotation als Makro: /click FWCPBtn1 + /click FWCPBtn2")
end

SLASH_FWCP1 = "/fwcp"
SlashCmdList["FWCP"] = function(msg)
    local cmd, arg = string.match(msg or "", "^%s*(%S*)%s*(%S*)")
    cmd = string.lower(cmd or "")
    local slot = tonumber(arg)
    if cmd == "info" then
        DumpBar("Leiste")
    elseif cmd == "funcs" then
        Exists()
    elseif cmd == "auto" and slot then
        ToggleAuto(slot, "manuell")
    elseif cmd == "auto" and (arg == "aus" or arg == "an") then
        if InCombatLockdown() then
            Log("Im Kampf nicht moeglich.")
        else
            local want = (arg == "an")
            for i = 1, 12 do
                local b = BarInfo(i)
                if b and b.auto and (b.autoOn and true or false) ~= want then
                    ToggleAuto(i, "alle " .. arg)
                end
            end
            DumpBar("Leiste nach Automatik " .. arg)
        end
    elseif cmd == "seq" then
        local slots = {}
        for n in string.gmatch(msg or "", "%d+") do
            slots[#slots + 1] = tonumber(n)
        end
        if #slots == 0 then
            for i = 1, 12 do
                local b = BarInfo(i)
                if b and b.auto then
                    slots[#slots + 1] = i
                end
            end
        end
        SetSeq(slots)
    elseif cmd == "tausch" then
        local a, b2 = string.match(msg or "", "(%d+)%s+(%d+)")
        a, b2 = tonumber(a), tonumber(b2)
        if InCombatLockdown() or not a or not b2 then
            Log("Nutzung: /fwcp tausch <von> <nach>, nur ausserhalb des Kampfes.")
        else
            DumpBar("vor Tausch")
            local function step(n)
                local ok, err = Try(PickupPetAction, n)
                Log(string.format("  PickupPetAction(%d): %s%s Cursor=%s", n, ok and "ok" or "FEHLER", ok and "" or (" " .. S(err)), S(GetCursorInfo and (GetCursorInfo()))))
            end
            step(a)
            step(b2)
            step(a)
            ClearCursor()
            DumpBar("nach Tausch")
        end
    elseif cmd == "bind" and arg ~= "" then
        if InCombatLockdown() then
            Log("Im Kampf nicht moeglich.")
        else
            local ok, err = Try(SetBindingClick, string.upper(arg), "FWCPSeq", "LeftButton")
            Log("Taste " .. string.upper(arg) .. " -> FWCPSeq: " .. (ok and "ok" or ("FEHLER " .. S(err))))
            if SaveBindings and GetCurrentBindingSet then
                Try(SaveBindings, GetCurrentBindingSet())
            end
        end
    elseif cmd == "kampf" and slot then
        combat.slot = slot
        P("Im naechsten Kampf: Automatik von Slot " .. slot .. " nach 3 s aus, nach 6 s wieder an.")
    elseif cmd == "drag" and slot then
        local ok, err = Try(PickupPetAction, slot)
        local cursor = { GetCursorInfo and GetCursorInfo() }
        Log(string.format("Pet-Aktion aufnehmen [%d]: Aufruf=%s%s Cursor=%s", slot, ok and "ok" or "FEHLER", ok and "" or (" " .. S(err)), S(cursor[1])))
        ClearCursor()
    elseif cmd == "reset" then
        db.log = {}
        P("Protokoll geleert.")
    else
        Help()
    end
end
