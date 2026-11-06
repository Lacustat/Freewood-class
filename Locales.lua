-- Freewood-Class: Texte (de/en)
local FW = _G.Freewood
if not FW then
    return
end

FW:AddLocale("enUS", {
    CLASS_TITLE = "Classes",
    CLASS_DESC = "One page per class with ready-made macros.",
    CLASS_TAB = "Classes",
    CLASS_SUB_MACROS = "Macros",
    CLASS_SUB_PET = "Pet controller",
    CLASS_PET_SOON = "The pet controller follows after the in-game test (autocast and button order).",
    CLASS_YOURS = "Your class",
    CLASS_NOTE = "These macros come from Classic Era guides and are not tested on Forever yet. Spell names must match your client language; edit the macro in the macro book if needed.",
    CLASS_COPY_BOOK = "Add to macro book",
    CLASS_UPDATE_BOOK = "Update in macro book",
    CLASS_SHOW_TEXT = "Show text",
    CLASS_CLOSE = "Close",
    CLASS_POPUP_HINT = "Ctrl+C to copy, then paste into a new macro.",
    CLASS_ONLY_OWN = "Only for the class you play",
    CLASS_IN_COMBAT = "Not possible in combat.",
    CLASS_ADDED = "Macro \"%s\" added to the macro book.",
    CLASS_UPDATED = "Macro \"%s\" updated.",
    CLASS_FULL = "No free macro slot left. Delete a macro first.",
    CLASS_FAILED = "Macro could not be created.",
    CLASS_COUNT = "%d macros",
    CLASS_MACRO_NAME = "Macro book name: %s",
})

FW:AddLocale("deDE", {
    CLASS_TITLE = "Klassen",
    CLASS_DESC = "Eine Seite je Klasse mit fertigen Makros.",
    CLASS_TAB = "Klassen",
    CLASS_SUB_MACROS = "Makros",
    CLASS_SUB_PET = "Pet-Regler",
    CLASS_PET_SOON = "Der Pet-Regler folgt nach dem Test im Spiel (Automatik und Tastenreihenfolge).",
    CLASS_YOURS = "Deine Klasse",
    CLASS_NOTE = "Die Makros stammen aus Classic-Era-Anleitungen und sind auf Forever noch nicht getestet. Die Zaubernamen müssen zur Sprache deines Clients passen; im Makrobuch lässt sich das Makro anpassen.",
    CLASS_COPY_BOOK = "Ins Makrobuch",
    CLASS_UPDATE_BOOK = "Im Makrobuch aktualisieren",
    CLASS_SHOW_TEXT = "Text zeigen",
    CLASS_CLOSE = "Schließen",
    CLASS_POPUP_HINT = "Strg+C zum Kopieren, dann in ein neues Makro einfügen.",
    CLASS_ONLY_OWN = "Nur für die Klasse, die du spielst",
    CLASS_IN_COMBAT = "Im Kampf nicht möglich.",
    CLASS_ADDED = "Makro \"%s\" ins Makrobuch gelegt.",
    CLASS_UPDATED = "Makro \"%s\" aktualisiert.",
    CLASS_FULL = "Kein freier Makroplatz mehr. Lösche zuerst ein Makro.",
    CLASS_FAILED = "Das Makro konnte nicht angelegt werden.",
    CLASS_COUNT = "%d Makros",
    CLASS_MACRO_NAME = "Name im Makrobuch: %s",
})
