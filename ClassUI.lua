-- Freewood-Class: Reiter "Klassen"
-- Links die Klassen, oben Unterreiter (Makros, Pet-Regler), rechts Neues Makro und Sprache der Zaubernamen,
-- darunter die Makrokarten mit "Ins Makrobuch", "Text zeigen", "Bearbeiten" (und Zuruecksetzen / Loeschen).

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

local function SetupEdit(edit, multiline)
    edit:SetAutoFocus(false)
    if multiline then
        edit:SetMultiLine(true)
    end
    if not edit:SetFont(UI.GetFontPath("body"), 12, "") then
        edit:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
    end
    edit:SetTextColor(UI.Color("text"))
    edit:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)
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
        SetupEdit(edit, true)
        edit:SetPoint("TOPLEFT", box, "TOPLEFT", 8, -8)
        edit:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -8, 8)
        edit:SetMaxLetters(400)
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
-- Editor: neues Makro oder Text eines vorhandenen aendern
------------------------------------------------------------------------

local editor

local function UpdateCounter()
    local n = #(editor.body:GetText() or "")
    editor.counter:SetText(string.format(FW.L.CLASS_COUNTER, n))
    editor.counter:SetTextColor(UI.Color(n > Class.MAX_BODY and "danger" or "textDim"))
end

local function Labeled(parent, text, anchorTo, gap)
    local label = UI.CreateLabel(parent, text, { size = 11, color = "textDim" })
    label:SetPoint("TOPLEFT", anchorTo, "BOTTOMLEFT", 0, -gap)
    return label
end

local function CreateEditor()
    local L = FW.L
    editor = UI.CreatePanel(UIParent, "bgDeep", "gold")
    editor:SetFrameStrata("FULLSCREEN_DIALOG")
    editor:SetSize(580, 370)
    editor:SetPoint("CENTER", UIParent, "CENTER", 0, 30)
    editor:SetClampedToScreen(true)
    editor:EnableMouse(true)

    editor.title = UI.CreateLabel(editor, "", { font = "heading", size = 14, color = "goldLight" })
    editor.title:SetPoint("TOPLEFT", editor, "TOPLEFT", 12, -10)

    editor.nameLabel = UI.CreateLabel(editor, L.CLASS_FIELD_NAME, { size = 11, color = "textDim" })
    editor.nameLabel:SetPoint("TOPLEFT", editor.title, "BOTTOMLEFT", 0, -10)
    local nameBox = UI.CreatePanel(editor, "card", "bronze")
    nameBox:SetPoint("TOPLEFT", editor.nameLabel, "BOTTOMLEFT", 0, -3)
    nameBox:SetSize(260, 26)
    editor.name = CreateFrame("EditBox", nil, nameBox)
    SetupEdit(editor.name, false)
    editor.name:SetPoint("TOPLEFT", nameBox, "TOPLEFT", 8, -2)
    editor.name:SetPoint("BOTTOMRIGHT", nameBox, "BOTTOMRIGHT", -8, 2)
    editor.name:SetMaxLetters(Class.MAX_NAME)
    editor.nameBox = nameBox

    editor.titleLabel = UI.CreateLabel(editor, L.CLASS_FIELD_TITLE, { size = 11, color = "textDim" })
    editor.titleLabel:SetPoint("TOPLEFT", nameBox, "BOTTOMLEFT", 0, -8)
    local titleBox = UI.CreatePanel(editor, "card", "bronze")
    titleBox:SetPoint("TOPLEFT", editor.titleLabel, "BOTTOMLEFT", 0, -3)
    titleBox:SetPoint("TOPRIGHT", editor, "TOPRIGHT", -12, 0)
    titleBox:SetHeight(26)
    editor.titleEdit = CreateFrame("EditBox", nil, titleBox)
    SetupEdit(editor.titleEdit, false)
    editor.titleEdit:SetPoint("TOPLEFT", titleBox, "TOPLEFT", 8, -2)
    editor.titleEdit:SetPoint("BOTTOMRIGHT", titleBox, "BOTTOMRIGHT", -8, 2)
    editor.titleEdit:SetMaxLetters(80)
    editor.titleBox = titleBox

    editor.bodyLabel = UI.CreateLabel(editor, L.CLASS_FIELD_BODY, { size = 11, color = "textDim" })
    editor.bodyLabel:SetPoint("TOPLEFT", titleBox, "BOTTOMLEFT", 0, -8)
    local bodyBox = UI.CreatePanel(editor, "card", "bronze")
    bodyBox:SetPoint("TOPLEFT", editor.bodyLabel, "BOTTOMLEFT", 0, -3)
    bodyBox:SetPoint("BOTTOMRIGHT", editor, "BOTTOMRIGHT", -12, 50)
    editor.body = CreateFrame("EditBox", nil, bodyBox)
    SetupEdit(editor.body, true)
    editor.body:SetPoint("TOPLEFT", bodyBox, "TOPLEFT", 8, -8)
    editor.body:SetPoint("BOTTOMRIGHT", bodyBox, "BOTTOMRIGHT", -8, 8)
    editor.body:SetMaxLetters(400)
    editor.body:SetScript("OnTextChanged", UpdateCounter)

    editor.counter = UI.CreateLabel(editor, "", { size = 11, color = "textDim" })
    editor.counter:SetPoint("BOTTOMLEFT", editor, "BOTTOMLEFT", 14, 22)
    editor.error = UI.CreateLabel(editor, "", { size = 11, color = "danger" })
    editor.error:SetPoint("BOTTOMLEFT", editor, "BOTTOMLEFT", 90, 22)

    editor.save = UI.CreateButton(editor, L.CLASS_SAVE, 110, BTN_H, function()
        editor.onSave()
    end, "primary")
    editor.save:SetPoint("BOTTOMRIGHT", editor, "BOTTOMRIGHT", -12, 12)
    editor.cancel = UI.CreateButton(editor, L.CLASS_CANCEL, 110, BTN_H, function()
        editor:Hide()
    end, "default")
    editor.cancel:SetPoint("RIGHT", editor.save, "LEFT", -6, 0)
    editor:Hide()
end

-- mode "new": neues Makro fuer token; mode "edit": entry (fertig oder eigen) aendern
local function OpenEditor(mode, token, entry, onDone)
    if not editor then
        CreateEditor()
    end
    local L = FW.L
    editor.error:SetText("")
    if mode == "new" then
        editor.title:SetText(L.CLASS_EDIT_NEW .. "  |  " .. Class.ClassName(token))
        editor.name:SetText("")
        editor.titleEdit:SetText("")
        editor.body:SetText("#showtooltip\n")
        editor.nameLabel:Show()
        editor.nameBox:Show()
        editor.titleLabel:Show()
        editor.titleBox:Show()
    else
        editor.title:SetText(L.CLASS_EDIT_OLD .. "  |  " .. entry.t)
        editor.name:SetText(entry.n)
        editor.titleEdit:SetText(entry.t)
        editor.body:SetText(entry.b)
        editor.nameLabel:Hide()
        editor.nameBox:Hide()
        if entry.kind == "custom" then
            editor.titleLabel:Show()
            editor.titleBox:Show()
        else
            editor.titleLabel:Hide()
            editor.titleBox:Hide()
        end
    end
    editor.onSave = function()
        local body = editor.body:GetText() or ""
        local err
        if mode == "new" then
            local name = strtrim(editor.name:GetText() or "")
            err = Class:Validate(token, name, body, nil, true)
            if not err then
                Class:AddCustom(token, name, strtrim(editor.titleEdit:GetText() or ""), body)
            end
        elseif entry.kind == "custom" then
            err = Class:Validate(token, entry.n, body, entry.index, false)
            if not err then
                Class:UpdateCustom(token, entry.index, strtrim(editor.titleEdit:GetText() or ""), body)
            end
        else
            err = Class:Validate(token, entry.n, body, nil, false)
            if not err then
                Class:SaveEdit(entry, body)
            end
        end
        if err then
            editor.error:SetText(err)
            return
        end
        editor:Hide()
        Say(L.CLASS_SAVED)
        onDone()
    end
    UpdateCounter()
    editor:Show()
    editor.body:SetFocus()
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
    card.title:SetHeight(18)
    card.title:SetWordWrap(false)
    card.tag = UI.CreateLabel(card, "", { size = 11, color = "textDim", justify = "RIGHT" })
    card.tag:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, -8)
    card.tag:SetHeight(18)
    card.title:SetPoint("RIGHT", card.tag, "LEFT", -8, 0)

    card.desc = UI.CreateLabel(card, "", { size = 11, color = "textDim", justifyV = "TOP" })
    card.desc:SetWordWrap(true)

    card.bodyBg = card:CreateTexture(nil, "ARTWORK")
    card.bodyBg:SetColorTexture(UI.Color("bgDeep"))
    card.body = UI.CreateLabel(card, "", { size = 12, color = "text", justifyV = "TOP" })
    card.body:SetWordWrap(true)

    card.nameLabel = UI.CreateLabel(card, "", { size = 11, color = "textDim" })

    card.copy = UI.CreateButton(card, "", 190, BTN_H, nil, "primary")
    card.show = UI.CreateButton(card, FW.L.CLASS_SHOW_TEXT, 100, BTN_H, nil, "default")
    card.edit = UI.CreateButton(card, FW.L.CLASS_EDIT, 100, BTN_H, nil, "default")
    card.extra = UI.CreateButton(card, "", 110, BTN_H, nil, "ghost")
    return card
end

-- Fuellt eine Karte; gibt ihre Hoehe zurueck. ctx: { token, canCopy, refresh, relabel }
local function FillCard(card, macro, y, ctx)
    local L = FW.L
    card:ClearAllPoints()
    card:SetPoint("TOPLEFT", card:GetParent(), "TOPLEFT", 0, -y)
    card:SetPoint("TOPRIGHT", card:GetParent(), "TOPRIGHT", 0, -y)
    card.title:SetText(macro.t)
    if macro.kind == "custom" then
        card.tag:SetText(L.CLASS_TAG_OWN)
        card.tag:SetTextColor(UI.Color("goldLight"))
    elseif macro.edited then
        card.tag:SetText(L.CLASS_TAG_EDITED)
        card.tag:SetTextColor(UI.Color("goldLight"))
    else
        card.tag:SetText("")
    end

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
    local nameText = string.format(L.CLASS_MACRO_NAME, macro.n)
    if #macro.b > Class.MAX_BODY then
        nameText = nameText .. "  |  " .. string.format(L.CLASS_ERR_LONG, #macro.b, Class.MAX_BODY)
    end
    card.nameLabel:SetText(nameText)

    -- Knoepfe von rechts: Text zeigen, Bearbeiten, Zuruecksetzen/Loeschen, Ins Makrobuch
    card.show:ClearAllPoints()
    card.show:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, -h)
    card.show:SetScript("OnClick", function()
        ShowText(macro)
    end)
    card.edit:ClearAllPoints()
    card.edit:SetPoint("RIGHT", card.show, "LEFT", -6, 0)
    card.edit:SetScript("OnClick", function()
        OpenEditor("edit", ctx.token, macro, ctx.refresh)
    end)
    card.extra:ClearAllPoints()
    card.extra:SetPoint("RIGHT", card.edit, "LEFT", -6, 0)
    local prev = card.extra
    if macro.kind == "custom" then
        card.extra:SetLabel(L.CLASS_DELETE)
        card.extra:SetScript("OnClick", function()
            Class:DeleteCustom(ctx.token, macro.index)
            Say(L.CLASS_DELETED)
            ctx.refresh()
        end)
        card.extra:Show()
    elseif macro.edited then
        card.extra:SetLabel(L.CLASS_RESET)
        card.extra:SetScript("OnClick", function()
            Class:ResetEdit(macro)
            Say(L.CLASS_RESET_DONE)
            ctx.refresh()
        end)
        card.extra:Show()
    else
        card.extra:Hide()
        prev = card.edit
    end
    card.copy:ClearAllPoints()
    card.copy:SetPoint("RIGHT", prev, "LEFT", -6, 0)

    local exists = Class.FindMacro(macro.n) ~= nil
    card.copy:SetLabel(exists and L.CLASS_UPDATE_BOOK or L.CLASS_COPY_BOOK)
    card.copy:SetButtonEnabled(ctx.canCopy)
    card.copy:SetScript("OnClick", function()
        local result, reason = Class:CopyToBook(macro)
        if result == "added" then
            Say(string.format(L.CLASS_ADDED, macro.n))
        elseif result == "updated" then
            Say(string.format(L.CLASS_UPDATED, macro.n))
        else
            Say(reason or L.CLASS_FAILED)
        end
        ctx.relabel()
    end)

    h = h + BTN_H + 10
    card:SetHeight(h)
    card:Show()
    return h
end

------------------------------------------------------------------------
-- Reiter
------------------------------------------------------------------------

------------------------------------------------------------------------
-- Unterreiter "Munition/Pfeile" (Jaeger)
------------------------------------------------------------------------

local function BuildAmmoPanel(parent, rightX)
    local Ammo = NS.Ammo
    local L = FW.L
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetPoint("TOPLEFT", parent, "TOPLEFT", rightX, -(BTN_H + 10))
    panel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    panel:Hide()
    if not Ammo then
        return panel
    end

    local scroll = UI.CreateScrollFrame(panel)
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
    local child = scroll.child
    local stack = UI.CreateStack(child, { gap = 8 })
    local widgets = {}

    local function Heading(text)
        local h = UI.CreateLabel(child, text, { font = "heading", size = 14, color = "goldLight" })
        stack:Add(h, { gap = 12, fit = true })
        return h
    end

    Heading(L.AMMO_STATUS)
    local status = UI.CreateLabel(child, "", { size = 12, justifyV = "TOP" })
    status:SetWordWrap(true)
    stack:Add(status, { fit = true })

    Heading(L.AMMO_SETTINGS)

    local function Check(key, textKey, after)
        local c = UI.CreateCheckbox(child, L[textKey], function()
            return Ammo.Cfg()[key] and true or false
        end, function(v)
            Ammo.Cfg()[key] = v and true or false
            if after then after() end
        end)
        stack:Add(c, { fit = true })
        widgets[#widgets + 1] = c
    end

    -- Beschriftung und Regler sind getrennte Bausteine des Stapels (ein Zeilenrahmen ohne Breite blieb unsichtbar)
    local function Slider(key, textKey, lo, hi, step, after)
        local lab = UI.CreateLabel(child, "", { size = 12 })
        stack:Add(lab, { height = 16, gap = 10 })
        local sl = UI.CreateSlider(child, 280, {
            min = lo, max = hi, step = step,
            get = function() return Ammo.Cfg()[key] end,
            set = function(v)
                Ammo.Cfg()[key] = v
                if after then after() end
            end,
        })
        sl.onText = function(v) lab:SetText(string.format(L[textKey], v)) end
        sl:Refresh()
        stack:Add(sl, { height = 20, gap = 4 })
        widgets[#widgets + 1] = sl
    end

    local function Redraw() Ammo.ApplyDisplay() end

    Check("autoBuy", "AMMO_AUTO_BUY")
    Check("confirmCost", "AMMO_CONFIRM")
    Check("askReplace", "AMMO_ASK_REPLACE")
    Check("autoEquip", "AMMO_AUTO_EQUIP")
    Check("allowBags", "AMMO_ALLOW_BAGS")
    Slider("bagStacks", "AMMO_BAG_STACKS", 1, 5, 1)
    Slider("keepFree", "AMMO_KEEP_FREE", 0, 6, 1)
    Slider("reserveGold", "AMMO_RESERVE", 0, 100, 1)
    Check("warnLow", "AMMO_WARN_LOW", Redraw)
    Slider("lowWarn", "AMMO_LOW_AT", 20, 600, 20, Redraw)
    Check("warnWrong", "AMMO_WARN_WRONG", Redraw)
    Check("show", "AMMO_SHOW", Redraw)
    Check("locked", "AMMO_LOCK")
    Slider("size", "AMMO_SIZE", 24, 128, 2, Redraw)

    local reset = UI.CreateButton(child, L.AMMO_RESET_POS, 200, BTN_H, function()
        Ammo.ResetPosition()
    end, "default")
    stack:Add(reset, { gap = 12, height = BTN_H })
    local probe = UI.CreateButton(child, L.AMMO_PROBE, 200, BTN_H, function()
        Ammo.Probe()
    end, "default")
    stack:Add(probe, { gap = 6, height = BTN_H })
    local hint = UI.CreateLabel(child, L.AMMO_PROBE_HINT, { size = 11, color = "textDim" })
    stack:Add(hint, { fit = true })

    local function Layout()
        stack:Layout()
        scroll:SetContentHeight(math.max((stack.height or 0) + 20, 100))
    end
    stack.onHeight = function()
        scroll:SetContentHeight(math.max((stack.height or 0) + 20, 100))
    end

    function panel.Refresh(isYours)
        local lines = {}
        if not isYours then
            lines[#lines + 1] = L.AMMO_NOT_YOURS
        else
            local scan = Ammo.Scan()
            if scan.needSub then
                lines[#lines + 1] = string.format(L.AMMO_WEAPON, (scan.weapon and scan.weapon.name) or "?", Ammo.SubName(scan.needSub))
            else
                lines[#lines + 1] = L.AMMO_NO_WEAPON
            end
            if #scan.containers > 0 then
                lines[#lines + 1] = string.format(L.AMMO_BAGS, scan.size, scan.free)
            else
                lines[#lines + 1] = L.AMMO_NO_BAG
            end
            lines[#lines + 1] = string.format(L.AMMO_TOTAL, scan.total)
            local lvl = UnitLevel("player") or 1
            lines[#lines + 1] = string.format(L.AMMO_BEST_FOR, lvl, Ammo.TierFor(lvl))
        end
        status:SetText(table.concat(lines, "\n"))
        for _, w in ipairs(widgets) do
            w:Refresh()
        end
        Layout()
    end

    panel:SetScript("OnSizeChanged", function()
        Layout()
    end)
    return panel
end

------------------------------------------------------------------------
-- Unterreiter "Seelensplitter" (Hexenmeister)
------------------------------------------------------------------------

local function BuildShardPanel(parent, rightX)
    local Shards = NS.Shards
    local L = FW.L
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetPoint("TOPLEFT", parent, "TOPLEFT", rightX, -(BTN_H + 10))
    panel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    panel:Hide()
    if not Shards then
        return panel
    end

    local scroll = UI.CreateScrollFrame(panel)
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
    local child = scroll.child
    local stack = UI.CreateStack(child, { gap = 8 })
    local widgets = {}

    local function Heading(text)
        local h = UI.CreateLabel(child, text, { font = "heading", size = 14, color = "goldLight" })
        stack:Add(h, { gap = 12, fit = true })
        return h
    end

    Heading(L.AMMO_STATUS)
    local status = UI.CreateLabel(child, "", { size = 12, justifyV = "TOP" })
    status:SetWordWrap(true)
    stack:Add(status, { fit = true })

    Heading(L.AMMO_SETTINGS)

    local function Check(key, textKey, after)
        local c = UI.CreateCheckbox(child, L[textKey], function()
            return Shards.Cfg()[key] and true or false
        end, function(v)
            Shards.Cfg()[key] = v and true or false
            if after then after() end
        end)
        stack:Add(c, { fit = true })
        widgets[#widgets + 1] = c
    end

    -- Beschriftung und Regler sind getrennte Bausteine des Stapels (ein Zeilenrahmen ohne Breite blieb unsichtbar)
    local function Slider(key, textKey, lo, hi, step, after)
        local lab = UI.CreateLabel(child, "", { size = 12 })
        stack:Add(lab, { height = 16, gap = 10 })
        local sl = UI.CreateSlider(child, 280, {
            min = lo, max = hi, step = step,
            get = function() return Shards.Cfg()[key] end,
            set = function(v)
                Shards.Cfg()[key] = v
                if after then after() end
            end,
        })
        sl.onText = function(v) lab:SetText(string.format(L[textKey], v)) end
        sl:Refresh()
        stack:Add(sl, { height = 20, gap = 4 })
        widgets[#widgets + 1] = sl
    end

    local function Redraw() Shards.ApplyDisplay() end
    local function Clean() Shards.Cleanup() end

    Check("autoDelete", "SHARD_AUTO_DELETE", Clean)
    Slider("keep", "SHARD_KEEP", 0, 40, 1, Clean)
    Check("warnLow", "SHARD_WARN_LOW", Redraw)
    Slider("lowAt", "SHARD_LOW_AT", 0, 10, 1, Redraw)
    Check("show", "SHARD_SHOW", Redraw)
    Check("locked", "SHARD_LOCK")
    Slider("size", "SHARD_SIZE", 24, 128, 2, Redraw)

    local reset = UI.CreateButton(child, L.AMMO_RESET_POS, 200, BTN_H, function()
        Shards.ResetPosition()
    end, "default")
    stack:Add(reset, { gap = 12, height = BTN_H })
    local probe = UI.CreateButton(child, L.AMMO_PROBE, 200, BTN_H, function()
        Shards.Probe()
    end, "default")
    stack:Add(probe, { gap = 6, height = BTN_H })
    local hint = UI.CreateLabel(child, L.AMMO_PROBE_HINT, { size = 11, color = "textDim" })
    stack:Add(hint, { fit = true })

    local function Layout()
        stack:Layout()
        scroll:SetContentHeight(math.max((stack.height or 0) + 20, 100))
    end
    stack.onHeight = function()
        scroll:SetContentHeight(math.max((stack.height or 0) + 20, 100))
    end

    function panel.Refresh(isYours)
        local lines = {}
        if not isYours then
            lines[#lines + 1] = L.SHARD_NOT_YOURS
        else
            local scan = Shards.Scan()
            lines[#lines + 1] = string.format(L.SHARD_TOTAL, scan.total)
            if #scan.soulBags > 0 then
                lines[#lines + 1] = string.format(L.SHARD_BAGS, scan.soulSlots, scan.soulFree)
            else
                lines[#lines + 1] = L.SHARD_NO_BAG
            end
        end
        status:SetText(table.concat(lines, "\n"))
        for _, w in ipairs(widgets) do
            w:Refresh()
        end
        Layout()
    end

    panel:SetScript("OnSizeChanged", function()
        Layout()
    end)
    return panel
end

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

    ---------------- rechts: Unterreiter + Knoepfe + Inhalt ----------------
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
    MakeSub("macros", "CLASS_SUB_MACROS", 0, 100)
    local petSub = MakeSub("pet", "CLASS_SUB_PET", 106, 120)
    local ammoSub = MakeSub("ammo", "AMMO_SUB", 232, 150)
    local ammoPanel = BuildAmmoPanel(f, rightX)
    local shardSub = MakeSub("shards", "SHARD_SUB", 232, 150)
    local shardPanel = BuildShardPanel(f, rightX)

    local langButton, newButton
    langButton = UI.CreateButton(f, "", 170, BTN_H, function()
        Class:SetLang(Class:Lang() == "de" and "en" or "de")
        f.Refresh()
    end, "default")
    langButton:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
    newButton = UI.CreateButton(f, L.CLASS_NEW, 130, BTN_H, function()
        OpenEditor("new", selected, nil, function()
            f.Refresh()
        end)
    end, "primary")
    newButton:SetPoint("RIGHT", langButton, "LEFT", -6, 0)

    local classTitle = UI.CreateLabel(f, "", { font = "heading", size = 14 })
    classTitle:SetPoint("TOPLEFT", f, "TOPLEFT", rightX, -(BTN_H + 10))

    local note = UI.CreateLabel(f, L.CLASS_NOTE, { size = 11, color = "textDim", justifyV = "TOP" })
    note:SetWordWrap(true)
    note:SetPoint("TOPLEFT", f, "TOPLEFT", rightX, -(BTN_H + 34))
    note:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -(BTN_H + 34))
    note:SetHeight(44)

    local scroll = UI.CreateScrollFrame(f)
    scroll:SetPoint("TOPLEFT", f, "TOPLEFT", rightX, -(BTN_H + 84))
    scroll:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)

    local petLabel = UI.CreateLabel(f, L.CLASS_PET_SOON, { size = 12, color = "textDim", justifyV = "TOP" })
    petLabel:SetWordWrap(true)
    petLabel:SetPoint("TOPLEFT", f, "TOPLEFT", rightX, -(BTN_H + 40))
    petLabel:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -(BTN_H + 40))
    petLabel:SetHeight(40)
    petLabel:Hide()

    local petXP                       -- Einstellungen des Begleiter-Erfahrungsbalkens (Core), erst bei Bedarf gebaut
    local cards = {}
    local ctx = { token = selected, canCopy = false }
    local Relabel

    -- baut alle Karten neu auf (nach Aenderungen am Inhalt)
    function f.Refresh()
        local own = (Class.PlayerClass() == selected)
        for _, b in ipairs(classButtons) do
            b:SetStyle(b.token == selected and "primary" or "ghost")
            b.label:SetTextColor(Class.ClassColor(b.token))
        end
        if Class.HAS_PET[selected] then
            petSub:Show()
        else
            petSub:Hide()
            if sub == "pet" then
                sub = "macros"
            end
        end
        if selected == "HUNTER" then
            ammoSub:Show()
        else
            ammoSub:Hide()
            if sub == "ammo" then
                sub = "macros"
            end
        end
        if selected == "WARLOCK" then
            shardSub:Show()
        else
            shardSub:Hide()
            if sub == "shards" then
                sub = "macros"
            end
        end
        for _, b in ipairs(subButtons) do
            b:SetStyle(b.key == sub and "primary" or "ghost")
        end
        ammoPanel:Hide()
        shardPanel:Hide()
        if petXP then petXP:Hide() end
        local de = (Class:Lang() == "de")
        langButton:SetLabel(de and L.CLASS_LANG_DE or L.CLASS_LANG_EN)
        note:SetText(L.CLASS_NOTE .. (de and ("  " .. L.CLASS_DE_HINT) or ""))
        classTitle:SetText(Class.ClassName(selected) .. (own and ("  |  " .. L.CLASS_YOURS) or ""))
        classTitle:SetTextColor(Class.ClassColor(selected))

        ctx.token, ctx.canCopy, ctx.refresh, ctx.relabel = selected, own, f.Refresh, function()
            Relabel()
        end

        if sub == "ammo" then
            scroll:Hide()
            note:Hide()
            newButton:Hide()
            langButton:Hide()
            petLabel:Hide()
            for _, c in ipairs(cards) do
                c:Hide()
            end
            ammoPanel:Show()
            ammoPanel.Refresh(own)
            return
        end
        if sub == "shards" then
            scroll:Hide()
            note:Hide()
            newButton:Hide()
            langButton:Hide()
            petLabel:Hide()
            for _, c in ipairs(cards) do
                c:Hide()
            end
            shardPanel:Show()
            shardPanel.Refresh(own)
            return
        end
        if sub == "pet" then
            scroll:Hide()
            note:Hide()
            newButton:Hide()
            langButton:Hide()
            for _, c in ipairs(cards) do
                c:Hide()
            end
            -- 0.5.0: Jäger: Einstellungen des Begleiter-Erfahrungsbalkens aus dem Core (FW.PetXP, ab Core 0.68.1)
            local px = FW.PetXP
            if selected == "HUNTER" and px and px.BuildPanel then
                if not petXP then petXP = px.BuildPanel(f, 360) end
                petXP:ClearAllPoints()
                petXP:SetPoint("TOPLEFT", f, "TOPLEFT", rightX, -(BTN_H + 40))
                petXP:Refresh()
                petXP:Show()
                petLabel:ClearAllPoints()
                petLabel:SetPoint("TOPLEFT", f, "TOPLEFT", rightX, -(BTN_H + 60 + petXP.fwHeight))
                petLabel:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -(BTN_H + 60 + petXP.fwHeight))
            else
                if petXP then petXP:Hide() end
                petLabel:ClearAllPoints()
                petLabel:SetPoint("TOPLEFT", f, "TOPLEFT", rightX, -(BTN_H + 40))
                petLabel:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -(BTN_H + 40))
            end
            petLabel:Show()
            return
        end
        if petXP then petXP:Hide() end
        petLabel:Hide()
        note:Show()
        scroll:Show()
        newButton:Show()
        langButton:Show()

        local list = Class:List(selected)
        f.list = list
        local y = 0
        for i, macro in ipairs(list) do
            local card = cards[i]
            if not card then
                card = CreateCard(scroll.child)
                cards[i] = card
            end
            y = y + FillCard(card, macro, y, ctx) + CARD_GAP
        end
        for i = #list + 1, #cards do
            cards[i]:Hide()
        end
        scroll:SetContentHeight(math.max(y, 100))
        scroll:ScrollToTop()
    end

    -- nur die Beschriftung "Ins Makrobuch" / "Aktualisieren" neu setzen, ohne nach oben zu springen
    function Relabel()
        if not f.list or sub ~= "macros" then
            return
        end
        local y = 0
        for i, macro in ipairs(f.list) do
            if cards[i] and cards[i]:IsShown() then
                y = y + FillCard(cards[i], macro, y, ctx) + CARD_GAP
            end
        end
    end

    f:RegisterEvent("UPDATE_MACROS")
    f:SetScript("OnEvent", function(self)
        if self:IsVisible() and not InCombatLockdown() then
            Relabel()
        end
    end)
    f:SetScript("OnHide", function()
        if editor then
            editor:Hide()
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
