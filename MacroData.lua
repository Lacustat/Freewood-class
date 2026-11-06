-- Freewood-Class: Makro-Sammlung (aus Classic-Era-Anleitungen, siehe docs/Makros-Sammlung.md)
-- Felder: n Name im Makrobuch (hoechstens 16 Zeichen, nur ASCII), t Titel, d Erklaerung, b Makrotext.

FreewoodClassMacros = {
    HUNTER = {
        { n = "Autoschuss", t = "Auto Shot ohne Abbrechen", d = "Dauerklicken stoppt den Schuss nicht, sucht ein Ziel, wenn keines da ist", b = [==[
#showtooltip Auto Shot
/targetenemy [noexists][dead][help]
/cast !Auto Shot
]==] },
        { n = "Nahkampf", t = "Nahkampf-Wechsel", d = "bricht den Fernkampf ab und greift im Nahkampf an", b = [==[
#showtooltip
/stopcasting
/cast Raptor Strike
/startattack
/cast Mongoose Bite
]==] },
        { n = "Jaegermal+Pet", t = "Mal des Jägers + Pet greift an", d = "", b = [==[
#showtooltip Hunter's Mark
/petattack
/cast Hunter's Mark
]==] },
        { n = "Eisfalle+TotSt", t = "Eisfalle + Totstellen + Pet still", d = "Pet soll die Falle nicht brechen", b = [==[
#showtooltip Freezing Trap
/stopattack
/cast Freezing Trap
/cast [combat] Feign Death
/petstay [@pettarget, harm]
/petpassive [@pettarget, harm]
]==] },
        { n = "Streuschuss", t = "Streuschuss + Pet passiv", d = "", b = [==[
#showtooltip Scatter Shot
/petpassive
/cast Scatter Shot
]==] },
        { n = "Pet Rueckruf", t = "Pet zurückrufen", d = "Dash als Sprint zum Spieler; mit Fledermaus Dive", b = [==[
#showtooltip
/petfollow
/petpassive
/cast Dash
]==] },
        { n = "Pet Maus-Angriff", t = "Pet greift das Ziel unter der Maus an", d = "", b = [==[
/petattack [@mouseover,harm,nodead][]
]==] },
        { n = "Pet fuettern", t = "Pet füttern in einem Klick", d = "Futter eintragen", b = [==[
/cast Feed Pet
/use Roasted Quail
]==] },
        { n = "Totstellen", t = "Totstellen mit Pet passiv", d = "", b = [==[
/cast Feign Death
/stopattack
/stopcasting
/petpassive
]==] },
        { n = "Pet-Verwaltung", t = "Alles-in-einem Pet-Verwaltung", d = "Shift: rufen/entlassen; sonst wiederbeleben; füttert außerhalb des Kampfes)", b = [==[
/cast [@pet,noexists,mod:shift] Call Pet
/cast [@pet,dead] Revive Pet
/cast [@pet,noexists,nomod] Revive Pet
/cast [@pet,nodead,mod:shift] Dismiss Pet
]==] },
        { n = "Pet-Automatik", t = "Automatik der Pet-Fähigkeiten schalten", d = "Befehle `/petautocaston`, `/petautocastoff`, `/petautocasttoggle`; die Rangangabe ist bei manchen Clients nötig", b = [==[
/petautocastoff Growl
/petautocaston Claw
/petautocaston Bite
]==] },
    },
    WARRIOR = {
        { n = "Rend", t = "Rend + Angriff starten", d = "", b = [==[
#showtooltip Rend
/cast Rend
/startattack
]==] },
        { n = "Charge/Rend", t = "Sturmangriff, sonst Rend", d = "Charge geht nur außerhalb des Kampfes, dann kommt Rend", b = [==[
#showtooltip Charge
/cast Charge
/cast Rend
/startattack
]==] },
        { n = "Schildwall", t = "Haltungswechsel + Schildwall", d = "", b = [==[
#showtooltip Shield Wall
/startattack
/cast Defensive Stance
/cast Shield Wall
]==] },
        { n = "Spott Maus", t = "Spott auf das Ziel unter der Maus, sonst aufs Ziel", d = "", b = [==[
#showtooltip Taunt
/cast [@mouseover,harm,nodead] Taunt; Taunt
]==] },
        { n = "Ruf+Verband", t = "Einschüchternder Ruf, dann Verband", d = "beim ersten Druck Ruf, beim zweiten Verband", b = [==[
#showtooltip Intimidating Shout
/cast Intimidating Shout
/cast Heavy Runecloth Bandage
]==] },
    },
    MAGE = {
        { n = "Gegenzauber", t = "Gegenzauber ohne Wartezeit", d = "bricht den laufenden Zauber ab", b = [==[
#showtooltip
/stopcasting
/cast Counterspell
]==] },
        { n = "Buffs", t = "Buff: Links Arkane Intelligenz, Rechtsklick Eisrüstung", d = "", b = [==[
#showtooltip
/cast [btn:2] Arcane Intellect, Ice Armor
]==] },
        { n = "Wasser/Essen", t = "Wasser links, Essen rechts", d = "", b = [==[
#showtooltip
/cast [btn:2] Conjure Food; Conjure Water
]==] },
        { n = "Frostblitz Alt", t = "Frostblitz: Alt = Rang 1, sonst höchster Rang", d = "", b = [==[
#showtooltip
/cast [mod:alt] Frostbolt(Rank 1); Frostbolt
]==] },
        { n = "Arkane Expl.", t = "Arkane Explosion: im Kampf hoher Rang, sonst Rang 1", d = "zum Beispiel gegen Schurken in Tarnung", b = [==[
#showtooltip
/cast [combat] Arcane Explosion; Arcane Explosion(Rank 1)
]==] },
        { n = "Eisblock", t = "Eisblock mit Abbrechen", d = "", b = [==[
#showtooltip Ice Block
/stopcasting
/cancelaura Ice Block
/cast Ice Block
]==] },
        { n = "Polymorph Maus", t = "Verwandlung aufs Ziel unter der Maus", d = "", b = [==[
#showtooltip Polymorph
/cast [target=mouseover] Polymorph
]==] },
        { n = "Fluch Maus", t = "Fluch entfernen auf das Ziel unter der Maus", d = "", b = [==[
#showtooltip Remove Curse
/cast [target=mouseover] Remove Curse
]==] },
        { n = "Arkane Gesch.", t = "Arkane Geschosse nicht abbrechen", d = "auch für Drain Life usw.", b = [==[
#showtooltip Arcane Missiles
/cast [nochanneling:Arcane Missiles] Arcane Missiles
]==] },
        { n = "Poly+Verband", t = "Verwandlung, dann Verband", d = "erst Verwandlung, dann Selbstverband", b = [==[
#showtooltip
/castsequence Polymorph, Heavy Runecloth Bandage
]==] },
        { n = "Alles zuenden", t = "Alles-Zünden", d = "Schmuckstücke, Cooldowns, dann Pyroblast", b = [==[
#showtooltip Arcane Power
/use 13
/use 10
/cast Arcane Power
/cast Presence of Mind
/cast Pyroblast
]==] },
    },
    ROGUE = {
        { n = "Riposte", t = "Riposte, sonst Finsterer Stoß", d = "", b = [==[
#showtooltip
/cast Riposte
/cast Sinister Strike
]==] },
        { n = "Blenden Maus", t = "Blenden auf das Ziel unter der Maus", d = "sonst aufs Ziel", b = [==[
#showtooltip
/cast [@mouseover] [ ] Blind
]==] },
        { n = "SdS abbrechen", t = "Segen des Schutzes abbrechen", d = "die Quellenfassung fängt nur bei einem feindlichen Ziel an; deshalb als eigenes Makro", b = [==[
/cancelaura Blessing of Protection
]==] },
    },
    PRIEST = {
        { n = "Heilen Maus", t = "Heilung (Alt = auf sich selbst, sonst Maus, Ziel, Ziel des Ziels)", d = "", b = [==[
#showtooltip
/cast [mod:alt,@player] [@mouseover,help,nodead] [help] [@targettarget,help,nodead] [] SPELL
]==] },
        { n = "Schaden Maus", t = "Schaden auf das Ziel unter der Maus", d = "auch Untote fesseln, Gedankenkontrolle", b = [==[
#showtooltip
/cast [@mouseover,harm,nodead] [] SPELL
]==] },
        { n = "Zauberstab", t = "Zauberstab ohne Abbrechen", d = "", b = [==[
#showtooltip
/cast !Shoot
]==] },
        { n = "Schatten>Heilen", t = "Heilen aus der Schattengestalt", d = "erst Gestalt abbrechen", b = [==[
#showtooltip
/cancelaura Shadowform
/cast [mod:alt,@player] [@mouseover,help,nodead] [help] [@targettarget,help,nodead] [] SPELL
]==] },
    },
    PALADIN = {
        { n = "Weihe", t = "Weihe: Rang 2, mit Shift Rang 1", d = "", b = [==[
#showtooltip Consecration
/cast Consecration(rank 2)
/cast [mod:shift] Consecration(rank 1)
]==] },
        { n = "Hammer", t = "Hammer der Gerechtigkeit ohne Wartezeit", d = "", b = [==[
#showtooltip Hammer of Justice
/stopcasting
/cast Hammer of Justice
]==] },
        { n = "Heil.Licht Maus", t = "Heiliges Licht auf Maus, sonst selbst", d = "", b = [==[
#showtooltip Holy Light
/cast [@mouseover,exists,help][@player] Holy Light(Rank 4)
]==] },
        { n = "Freiheit Maus", t = "Segen der Freiheit auf Maus, sonst selbst", d = "", b = [==[
#showtooltip Blessing of Freedom
/cast [@mouseover,exists,help][@player] Blessing of Freedom
]==] },
        { n = "Blase abbr.", t = "Blase abbrechen", d = "", b = [==[
/cancelaura Divine Shield
/cancelaura Blessing of Protection
]==] },
    },
    DRUID = {
        { n = "Powershift", t = "Katzengestalt neu starten (Power-Shifting)", d = "", b = [==[
#showtooltip
/cancelform [noform:3]
/cast Cat Form
/startattack [form:3,harm,nodead]
]==] },
        { n = "Reisen", t = "Eine Taste für Reisen", d = "Wasser: Wasser, draußen: Reisegestalt, sonst Katze", b = [==[
#showtooltip
/cancelform [swimming,noform:2][outdoors,noform:2/4]
/cast [swimming] Aquatic Form;[outdoors] Travel Form; Cat Form
]==] },
        { n = "Zauber in Form", t = "Zauber aus der Gestalt wirken", d = "SpellNameHere ersetzen; für Bär `Bear Form` einsetzen", b = [==[
#showtooltip SpellNameHere
/cancelaura Cat Form
/cast SpellNameHere
]==] },
        { n = "Nachwachs Maus", t = "Nachwachsen auf Maus, sonst selbst", d = "", b = [==[
#showtooltip Regrowth
/cast [@mouseover,exists,help][@player] Regrowth(Rank 5)
]==] },
        { n = "Gestalt weg", t = "Gestalt verlassen und absteigen", d = "", b = [==[
/cancelform
/dismount
]==] },
        { n = "Rake/Pounce", t = "Krallenhieb oder Anspringen", d = "Rake ohne Tarnung, Pounce in Tarnung", b = [==[
/cast [nostealth] Rake; [stealth] Pounce
]==] },
        { n = "Tarnen", t = "Tarnen aus jeder Gestalt", d = "", b = [==[
#showtooltip Prowl
/cancelform [noform:3]
/cast [noform:3] Cat Form
/cast !Prowl
]==] },
        { n = "Sprint", t = "Sprint aus jeder Gestalt", d = "", b = [==[
#showtooltip Dash
/cancelform [noform:3]
/cast [noform:3] Cat Form
/cast !Dash
]==] },
    },
    SHAMAN = {
        { n = "Sturmschlag", t = "Sturmschlag + Angriff", d = "", b = [==[
#showtooltip Stormstrike
/cast Stormstrike
/startattack
]==] },
        { n = "Erdschock", t = "Erdschock ohne Wartezeit", d = "Unterbrechen", b = [==[
#showtooltip Earth Shock
/stopcasting
/cast Earth Shock
]==] },
        { n = "Kettenheil Maus", t = "Kettenheilung auf die Maus", d = "", b = [==[
#showtooltip Chain Heal
/cast [@mouseover] Chain Heal
]==] },
        { n = "Buffs Schamane", t = "Eine Taste für Buffs", d = "Blitzschlagschild, Windzorn-Waffe im Wechsel", b = [==[
#showtooltip
/castsequence reset=2 Lightning Shield, Windfury Weapon
]==] },
        { n = "Heilen/Schaden", t = "Heilen oder Schaden mit einer Taste", d = "Maus freundlich: Heilung, Feind: Blitzschlag", b = [==[
#showtooltip
/cast [@mouseover, help, nodead] Lesser Healing Wave; [harm, nodead] Lightning Bolt
]==] },
        { n = "Alles zuenden", t = "Alles-Zünden", d = "Schmuckstücke, Cooldowns, Sequenz", b = [==[
#showtooltip Elemental Mastery
/use 13
/use 10
/cast Berserking
/cast Elemental Mastery
/castsequence reset=4 Chain Lightning, Earth Shock
]==] },
    },
    WARLOCK = {
        { n = "Pet Rueckruf", t = "Pet zurückrufen", d = "", b = [==[
/petfollow
/petpassive
]==] },
        { n = "Pet+Feuerbrand", t = "Pet greift an + Feuerbrand", d = "", b = [==[
#showtooltip Immolate
/petattack
/cast Immolate
]==] },
        { n = "Felh./Sukkubus", t = "Eine Taste für Felhunter/Sukkubus", d = "Zauberblock oder Verführung", b = [==[
#showtooltip
/cast [@mouseover,exists,pet:felhunter][@target,pet:felhunter]Spell Lock; [@mouseover,exists,pet:succubus][@target,pet:succubus]Seduction
]==] },
        { n = "Alle Daemonen", t = "Eine Taste für alle Dämonen", d = "", b = [==[
#showtooltip
/cast [pet:Voidwalker] Sacrifice; [pet:imp] Fire Shield; [pet:succubus,@target] Seduction; [pet:felhunter,@target] Devour Magic
]==] },
        { n = "Zauberstab", t = "Zauberstab ohne Abbrechen", d = "", b = [==[
/cast !Shoot
]==] },
        { n = "Aussaugen", t = "Aussaugen nicht abbrechen", d = "auch Seele aussaugen", b = [==[
#showtooltip Drain Life
/cast [nochanneling:Drain Life] Drain Life
]==] },
    },
}
