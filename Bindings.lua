-- Freewood: Namen der Tastenbelegungen (Optionen > Tastaturbelegung). Die Belegungen selbst stehen in Bindings.xml.
local de = (GetLocale and GetLocale() == "deDE")
BINDING_CATEGORY_FREEWOOD = "Freewood"   -- eigener Bereich in Optionen > Tastaturbelegung (statt "AddOns")

BINDING_HEADER_FREEWOOD_CLASS = de and "Freewood Klassen" or "Freewood Class"
BINDING_NAME_FREEWOOD_CLASS_TAB = de and "Klassen auf/zu" or "Toggle Class"
