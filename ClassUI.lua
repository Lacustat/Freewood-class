-- Freewood-Class: Reiter "Klassen"
-- Links die Klassen, oben Unterreiter (Makros, Pet-Regler), darunter die Makrokarten mit "Ins Makrobuch" und "Text zeigen".

local ADDON, NS = ...

local FW = _G.Freewood
local Class = NS.Class
if not FW or not Class then
    return
end

local UI = FW.UI

local LIST_W = 150
local BTN_H = 28
local CARD_GAP = 8
local CHARS_PER_LINE = 80

local function Say(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cffc89b3cFreewood Klassen|r " .. tostring(text))
end

------------------------------------------------------------------------
-- Fenster mit dem Makrotext zum Kopieren (Strg+C)
------------------------------------------------------------------------

local popup

local function ShowText(macro)
    if not popup then
        popup = UI.CreatePanel(UIParent, "bgDeep", "gold")
        popup:SetFrameStrata("FULLSCREEN_DIALOG")
        popup:SetSize(560, 260)
        popup:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
        popup:SetClampedToScreen(true)
        popup:EnableMouse(true)

        popup.title = UI.CreateLabel(popup, "", { font = "heading", size = 14, color = "goldLight" })
        popup.title:SetPoint("TOPLEFT", popup, "TOPLEFT", 12, -10)
        popup.hint = UI.CreateLabel(popup, "", { size = 11, color = "textDim" })
        popup.hint:SetPoint("TOPLEFT", popup.title, "BOTTOMLEFT", 0, -4)

        local box = UI.CreatePanel(popup, "card", "bronze")
        box:SetPoint("TOPLEFT", popup, "TOPLEFT", 12, -52)
        box:SetPoint("BOTTOMRIGHT", popup, "BOTTOMRIGHT", -12, 48)
        local edit = CreateFrame("EditBox", nil, box)
        edit:SetMultiLine(true)
        edit:SetAutoFocus(false)
        edit:SetPoint("TOPLEFT", box, "TOPLEFT", 8, -8)
        edit:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -8, 8)
        edit:SetMaxLetters(300)
        if not edit:SetFont(UI.GetFontPath("body"), 12, "") then
            edit:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
        end
        edit:SetTextColor(UI.Color("text"))
        edit:SetScript("OnEscapePressed", function()
            popup:Hide()
        end)
        edit:SetScript("OnTextChanged", function(self, user)
            if user and popup.text and self:GetText() ~= popup.text then
                self:SetText(popup.text)
                self:HighlightText()
            end
        end)
        popup.edit = edit

        popup.close = UI.CreateButton(popup, FW.L.CLASS_CLOSE, 110, BTN_H, function()
            popup:Hide()
        end, "default")
        popup.close:SetPoint("BOTTOMRIGHT", popup, "BOTTOMRIGHT", -12, 12)
        popup:Hide()
    end
    popup.text = macro.b
    popup.title:SetText(macro.t)
    popup.hint:SetText(FW.L.CLASS_POPUP_HINT)
    popup.edit:SetText(macro.b)
    popup:Show()
    popup.edit:SetFocus()
    popup.edit:HighlightText()
end

------------------------------------------------------------------------
-- Makrokarte
------------------------------------------------------------------------

local function CountLines(text)
    local n = 0
    for line in string.gmatch(text .. "\n", "(.-)\n") do
        n = n + math.max(1, math.ceil(#line / CHARS_PER_LINE))
    end
    return n
end

local function CreateCard(parent)
    local card = CreateFrame("Frame", nil, parent)
    card.bg = card:CreateTexture(nil, "BACKGROUND")
    card.bg:SetAllPoints()
    card.bg:SetColorTexture(UI.Color("card"))
    UI.AddBorder(card, "bronze", 0.6)

    card.title = UI.CreateLabel(card, "", { font = "heading", size = 13, color = "goldLight" })
    card.title:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -8)
    card.title:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, -8)
    card.title:SetHeight(18)
    card.title:SetWordWrap(false)

    card.desc = UI.CreateLabel(card, "", { size = 11, color = "textDim", justifyV = "TOP" })
    card.desc:SetWordWrap(true)

    card.bodyBg = card:CreateTexture(nil, "ARTWORK")
    card.bodyBg:SetColorTexture(UI.Color("bgDeep"))
    card.body = UI.CreateLabel(card, "", { size = 12, color = "text", justifyV = "TOP" })
    card.body:SetWordWrap(true)

    card.nameLabel = UI.CreateLabel(card, "", { size = 11, color = "textDim" })

    card.copy = UI.CreateButton(card, "", 190, BTN_H, nil, "primary")
    card.show = UI.CreateButton(card, FW.L.CLASS_SHOW_TEXT, 110, BTN_H, nil, "default")
    return card
end

local function FillCard(card, macro, y, canCopy, onChanged)
    local L = FW.L
    card:ClearAllPoints()
    card:SetPoint("TOPLEFT", card:GetParent(), "TOPLEFT", 0, -y)
    card:SetPoint("TOPRIGHT", card:GetParent(), "TOPRIGHT", 0, -y)
    card.title:SetText(macro.t)

    local h = 8 + 20
    if macro.d and macro.d ~= "" then
        local lines = math.max(1, math.ceil(#macro.d / 95))
        card.desc:ClearAllPoints()
        card.desc:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -h)
        card.desc:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, -h)
        card.desc:SetHeight(lines * 14)
        card.desc:SetText(macro.d)
        card.desc:Show()
        h = h + lines * 14 + 4
    else
        card.desc:Hide()
    end

    local lines = CountLines(macro.b)
    local bodyH = lines * 15 + 10
    card.bodyBg:ClearAllPoints()
    card.bodyBg:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -h)
    card.bodyBg:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, -h)
    card.bodyBg:SetHeight(bodyH)
    card.body:ClearAllPoints()
    card.body:SetPoint("TOPLEFT", card, "TOPLEFT", 16, -(h + 5))
    card.body:SetPoint("TOPRIGHT", card, "TOPRIGHT", -16, -(h + 5))
    card.body:SetHeight(lines * 15)
    card.body:SetText(macro.b)
    h = h + bodyH + 8

    card.nameLabel:ClearAllPoints()
    card.nameLabel:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -(h + 7))
    card.nameLabel:SetText(string.format(L.CLASS_MACRO_NAME, macro.n))

    card.show:ClearAllPoints()
    card.show:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, -h)
    card.show:SetScript("OnClick", function()
        ShowText(macro)
    end)
    card.copy:ClearAllPoints()
    card.copy:SetPoint("RIGHT", card.show, "LEFT", -6, 0)

    local exists = Class.FindMacro(macro.n) ~= nil
    card.copy:SetLabel(exists and L.CLASS_UPDATE_BOOK or L.CLASS_COPY_BOOK)
    card.copy:SetButtonEnabled(canCopy)
    card.copy:SetScript("OnClick", function()
        local result, reason = Class:CopyToBook(macro)
        if result == "added" then
            Say(string.format(L.CLASS_ADDED, macro.n))
        elseif result == "updated" then
            Say(string.format(L.CLASS_UPDATED, macro.n))
        else
            Say(reason or L.CLASS_FAILED)
        end
        onChanged()
    end)

    h = h + BTN_H + 10
    card:SetHeight(h)
    card:Show()
    return h
end

------------------------------------------------------------------------
-- Reiter
------------------------------------------------------------------------

local function Build(content)
    local L = FW.L
    local f = CreateFrame("Frame", nil, content)

    local selected = Class.PlayerClass() or Class.ORDER[1]
    local sub = "macros"

    ---------------- linke Spalte: Klassen ----------------
    local title = UI.CreateLabel(f, L.CLASS_TITLE, { font = "heading", size = 14, color = "goldLight" })
    title:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)

    local classButtons = {}
    for i, token in ipairs(Class.ORDER) do
        local b = UI.CreateButton(f, Class.ClassName(token), LIST_W, BTN_H, function()
            selected = token
            sub = "macros"
            f.Refresh()
        end, "ghost")
        b:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -(24 + (i - 1) * (BTN_H + 4)))
        b.token = token
        classButtons[i] = b
    end

    ---------------- rechts: Unterreiter + Inhalt ----------------
    local rightX = LIST_W + 14
    local subButtons = {}
    local function MakeSub(key, textKey, x, w)
        local b = UI.CreateButton(f, L[textKey], w, BTN_H, function()
            sub = key
            f.Refresh()
        end, "ghost")
        b:SetPoint("TOPLEFT", f, "TOPLEFT", rightX + x, 0)
        b.key = key
        subButtons[#subButtons + 1] = b
        return b
    end
    MakeSub("macros", "CLASS_SUB_MACROS", 0, 110)
    local petSub = MakeSub("pet", "CLASS_SUB_PET", 116, 130)

    local classTitle = UI.CreateLabel(f, "", { font = "heading", size = 14 })
    classTitle:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -6)

    local note = UI.CreateLabel(f, L.CLASS_NOTE, { size = 11, color = "textDim", justifyV = "TOP" })
    note:SetWordWrap(true)
    note:SetPoint("TOPLEFT", f, "TOPLEFT", rightX, -(BTN_H + 8))
    note:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -(BTN_H + 8))
    note:SetHeight(30)

    local scroll = UI.CreateScrollFrame(f)
    scroll:SetPoint("TOPLEFT", f, "TOPLEFT", rightX, -(BTN_H + 46))
    scroll:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)

    local petLabel = UI.CreateLabel(f, L.CLASS_PET_SOON, { size = 12, color = "textDim", justifyV = "TOP" })
    petLabel:SetWordWrap(true)
    petLabel:SetPoint("TOPLEFT", f, "TOPLEFT", rightX, -(BTN_H + 52))
    petLabel:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -(BTN_H + 52))
    petLabel:SetHeight(40)
    petLabel:Hide()

    local cards = {}
    local Relabel

    function f.Refresh()
        local own = (Class.PlayerClass() == selected)
        for _, b in ipairs(classButtons) do
            b:SetStyle(b.token == selected and "primary" or "ghost")
            b.label:SetTextColor(Class.ClassColor(b.token))
        end
        local hasPet = Class.HAS_PET[selected] and true or false
        if hasPet then
            petSub:Show()
        else
            petSub:Hide()
            if sub == "pet" then
                sub = "macros"
            end
        end
        for _, b in ipairs(subButtons) do
            b:SetStyle(b.key == sub and "primary" or "ghost")
        end
        classTitle:SetText(Class.ClassName(selected) .. (own and ("  |  " .. L.CLASS_YOURS) or ""))
        classTitle:SetTextColor(Class.ClassColor(selected))

        if sub == "pet" then
            scroll:Hide()
            note:Hide()
            petLabel:Show()
            for _, c in ipairs(cards) do
                c:Hide()
            end
            return
        end
        petLabel:Hide()
        note:Show()
        scroll:Show()

        local macros = Class:Macros(selected)
        local y = 0
        for i, macro in ipairs(macros) do
            local card = cards[i]
            if not card then
                card = CreateCard(scroll.child)
                cards[i] = card
            end
            y = y + FillCard(card, macro, y, own, Relabel) + CARD_GAP
        end
        for i = #macros + 1, #cards do
            cards[i]:Hide()
        end
        scroll:SetContentHeight(math.max(y, 100))
        scroll:ScrollToTop()
    end

    -- Beschriftungen ("Ins Makrobuch" / "Aktualisieren") neu setzen, ohne nach oben zu springen
    function Relabel()
        local own = (Class.PlayerClass() == selected)
        local y = 0
        for i, macro in ipairs(Class:Macros(selected)) do
            if cards[i] and cards[i]:IsShown() and sub == "macros" then
                y = y + FillCard(cards[i], macro, y, own, Relabel) + CARD_GAP
            end
        end
    end

    f:RegisterEvent("UPDATE_MACROS")
    f:SetScript("OnEvent", function(self)
        if self:IsVisible() and not InCombatLockdown() then
            Relabel()
        end
    end)

    f.Refresh()
    return f
end

UI:RegisterTab("class", {
    label = function()
        return FW.L.CLASS_TAB
    end,
    order = 90,
    build = Build,
    onShow = function(f)
        f.Refresh()
    end,
})
