# Freewood-Class – Makro-Sammlung (Entwurf)

**Deutsch.** Autor: Lacustat. Stand 6. November 2026. Interface 16001 (World of Warcraft: Forever).

## Inhalt
- [Wichtig vorab](#wichtig-vorab)
- [Jäger](#jäger) · [Krieger](#krieger) · [Magier](#magier) · [Schurke](#schurke) · [Priester](#priester)
- [Paladin](#paladin) · [Druide](#druide) · [Schamane](#schamane) · [Hexenmeister](#hexenmeister)
- [Quellen](#quellen)

## Wichtig vorab
- **Alle Makros sind aus Classic-Era-Quellen gesammelt und im Forever-Client noch nicht getestet.** Die Seite von Classic WoW Forever sagt selbst, dass ihre Makros dort noch nicht getestet sind, und die Beta endete bei Stufe 30. Fähigkeiten über Stufe 30 sind also erst später nutzbar.
- **Zaubernamen:** Die Makros müssen den Namen so enthalten, wie ihn dein Client anzeigt. Auf einem deutschen Client heißt es zum Beispiel `Prankenhieb` statt `Swipe` und `/wirken` statt `/cast`. Die englischen Befehle (`/cast`) funktionieren trotzdem.
- **Länge:** Ein Makro darf höchstens 255 Zeichen haben. Längere Makros sind unten mit „gekürzt" markiert.
- **Ränge:** `Fähigkeit(Rang 2)` benutzt einen festen Rang, ohne Angabe gilt der höchste.
- Makros ändern geht nur außerhalb des Kampfes. Das Addon legt sie bei Knopfdruck neu an.
- Ganz unten stehen die Quellen. Alle Makros sind Funktionstext aus frei zugänglichen Anleitungen.

## Jäger
Auch das Pet im Blick: `/petattack`, `/petfollow`, `/petstay`, `/petpassive`, `/petdefensive`, `/petaggressive`.

**Auto Shot ohne Abbrechen** (Dauerklicken stoppt den Schuss nicht, sucht ein Ziel, wenn keines da ist)
```
#showtooltip Auto Shot
/targetenemy [noexists][dead][help]
/cast !Auto Shot
```

**Nahkampf-Wechsel** (bricht den Fernkampf ab und greift im Nahkampf an)
```
#showtooltip
/stopcasting
/cast Raptor Strike
/startattack
/cast Mongoose Bite
```

**Mal des Jägers + Pet greift an**
```
#showtooltip Hunter's Mark
/petattack
/cast Hunter's Mark
```

**Eisfalle + Totstellen + Pet still** (Pet soll die Falle nicht brechen)
```
#showtooltip Freezing Trap
/stopattack
/cast Freezing Trap
/cast [combat] Feign Death
/petstay [@pettarget, harm]
/petpassive [@pettarget, harm]
```

**Streuschuss + Pet passiv**
```
#showtooltip Scatter Shot
/petpassive
/cast Scatter Shot
```

**Pet zurückrufen** (Dash als Sprint zum Spieler; mit Fledermaus Dive)
```
#showtooltip
/petfollow
/petpassive
/cast Dash
```

**Pet greift das Ziel unter der Maus an**
```
/petattack [@mouseover,harm,nodead][]
```

**Pet füttern in einem Klick** (Futter eintragen)
```
/cast Feed Pet
/use Roasted Quail
```

**Totstellen mit Pet passiv**
```
/cast Feign Death
/stopattack
/stopcasting
/petpassive
```

**Alles-in-einem Pet-Verwaltung** (Shift: rufen/entlassen; sonst wiederbeleben; füttert außerhalb des Kampfes) – gekürzt, sonst über 255 Zeichen
```
/cast [@pet,noexists,mod:shift] Call Pet
/cast [@pet,dead] Revive Pet
/cast [@pet,noexists,nomod] Revive Pet
/cast [@pet,nodead,mod:shift] Dismiss Pet
```

**Automatik der Pet-Fähigkeiten schalten** (Befehle `/petautocaston`, `/petautocastoff`, `/petautocasttoggle`; die Rangangabe ist bei manchen Clients nötig)
```
/petautocastoff Growl
/petautocaston Claw
/petautocaston Bite
```
> Wir haben im Test im Spiel gesehen, dass das Addon selbst die Automatik im Kampf nicht umschalten darf. Ob dieses Makro im Kampf geht (Makrobefehle laufen in der geschützten Umgebung des Spiels), ist **offen und zu testen**.

## Krieger
**Rend + Angriff starten**
```
#showtooltip Rend
/cast Rend
/startattack
```

**Sturmangriff, sonst Rend** (Charge geht nur außerhalb des Kampfes, dann kommt Rend)
```
#showtooltip Charge
/cast Charge
/cast Rend
/startattack
```

**Haltungswechsel + Schildwall**
```
#showtooltip Shield Wall
/startattack
/cast Defensive Stance
/cast Shield Wall
```

**Spott auf das Ziel unter der Maus, sonst aufs Ziel**
```
#showtooltip Taunt
/cast [@mouseover,harm,nodead] Taunt; Taunt
```

**Einschüchternder Ruf, dann Verband** (beim ersten Druck Ruf, beim zweiten Verband)
```
#showtooltip Intimidating Shout
/cast Intimidating Shout
/cast Heavy Runecloth Bandage
```

## Magier
**Gegenzauber ohne Wartezeit** (bricht den laufenden Zauber ab)
```
#showtooltip
/stopcasting
/cast Counterspell
```

**Buff: Links Arkane Intelligenz, Rechtsklick Eisrüstung**
```
#showtooltip
/cast [btn:2] Arcane Intellect, Ice Armor
```

**Wasser links, Essen rechts**
```
#showtooltip
/cast [btn:2] Conjure Food; Conjure Water
```

**Frostblitz: Alt = Rang 1, sonst höchster Rang**
```
#showtooltip
/cast [mod:alt] Frostbolt(Rank 1); Frostbolt
```

**Arkane Explosion: im Kampf hoher Rang, sonst Rang 1** (zum Beispiel gegen Schurken in Tarnung)
```
#showtooltip
/cast [combat] Arcane Explosion; Arcane Explosion(Rank 1)
```

**Eisblock mit Abbrechen**
```
#showtooltip Ice Block
/stopcasting
/cancelaura Ice Block
/cast Ice Block
```

**Verwandlung aufs Ziel unter der Maus**
```
#showtooltip Polymorph
/cast [target=mouseover] Polymorph
```

**Fluch entfernen auf das Ziel unter der Maus**
```
#showtooltip Remove Curse
/cast [target=mouseover] Remove Curse
```

**Arkane Geschosse nicht abbrechen** (auch für Drain Life usw.)
```
#showtooltip Arcane Missiles
/cast [nochanneling:Arcane Missiles] Arcane Missiles
```

**Verwandlung, dann Verband** (erst Verwandlung, dann Selbstverband)
```
#showtooltip
/castsequence Polymorph, Heavy Runecloth Bandage
```

**Alles-Zünden** (Schmuckstücke, Cooldowns, dann Pyroblast)
```
#showtooltip Arcane Power
/use 13
/use 10
/cast Arcane Power
/cast Presence of Mind
/cast Pyroblast
```

## Schurke
Hier hatte die Quelle nur wenige. Eine zweite Suche lohnt sich später.

**Riposte, sonst Finsterer Stoß**
```
#showtooltip
/cast Riposte
/cast Sinister Strike
```

**Blenden auf das Ziel unter der Maus** (sonst aufs Ziel)
```
#showtooltip
/cast [@mouseover] [ ] Blind
```

**Segen des Schutzes abbrechen** (die Quellenfassung fängt nur bei einem feindlichen Ziel an; deshalb als eigenes Makro)
```
/cancelaura Blessing of Protection
```

## Priester
Vorlage: `SPELL` durch den Zaubernamen ersetzen.

**Heilung (Alt = auf sich selbst, sonst Maus, Ziel, Ziel des Ziels)**
```
#showtooltip
/cast [mod:alt,@player] [@mouseover,help,nodead] [help] [@targettarget,help,nodead] [] SPELL
```

**Schaden auf das Ziel unter der Maus** (auch Untote fesseln, Gedankenkontrolle)
```
#showtooltip
/cast [@mouseover,harm,nodead] [] SPELL
```

**Zauberstab ohne Abbrechen**
```
#showtooltip
/cast !Shoot
```

**Heilen aus der Schattengestalt** (erst Gestalt abbrechen)
```
#showtooltip
/cancelaura Shadowform
/cast [mod:alt,@player] [@mouseover,help,nodead] [help] [@targettarget,help,nodead] [] SPELL
```

## Paladin
**Weihe: Rang 2, mit Shift Rang 1**
```
#showtooltip Consecration
/cast Consecration(rank 2)
/cast [mod:shift] Consecration(rank 1)
```

**Hammer der Gerechtigkeit ohne Wartezeit**
```
#showtooltip Hammer of Justice
/stopcasting
/cast Hammer of Justice
```

**Heiliges Licht auf Maus, sonst selbst**
```
#showtooltip Holy Light
/cast [@mouseover,exists,help][@player] Holy Light(Rank 4)
```

**Segen der Freiheit auf Maus, sonst selbst**
```
#showtooltip Blessing of Freedom
/cast [@mouseover,exists,help][@player] Blessing of Freedom
```

**Blase abbrechen**
```
/cancelaura Divine Shield
/cancelaura Blessing of Protection
```

## Druide
**Katzengestalt neu starten (Power-Shifting)**
```
#showtooltip
/cancelform [noform:3]
/cast Cat Form
/startattack [form:3,harm,nodead]
```

**Eine Taste für Reisen** (Wasser: Wasser, draußen: Reisegestalt, sonst Katze)
```
#showtooltip
/cancelform [swimming,noform:2][outdoors,noform:2/4]
/cast [swimming] Aquatic Form;[outdoors] Travel Form; Cat Form
```

**Zauber aus der Gestalt wirken** (SpellNameHere ersetzen; für Bär `Bear Form` einsetzen)
```
#showtooltip SpellNameHere
/cancelaura Cat Form
/cast SpellNameHere
```

**Nachwachsen auf Maus, sonst selbst**
```
#showtooltip Regrowth
/cast [@mouseover,exists,help][@player] Regrowth(Rank 5)
```

**Gestalt verlassen und absteigen**
```
/cancelform
/dismount
```

**Krallenhieb oder Anspringen** (Rake ohne Tarnung, Pounce in Tarnung)
```
/cast [nostealth] Rake; [stealth] Pounce
```

**Tarnen aus jeder Gestalt**
```
#showtooltip Prowl
/cancelform [noform:3]
/cast [noform:3] Cat Form
/cast !Prowl
```

**Sprint aus jeder Gestalt**
```
#showtooltip Dash
/cancelform [noform:3]
/cast [noform:3] Cat Form
/cast !Dash
```

## Schamane
**Sturmschlag + Angriff**
```
#showtooltip Stormstrike
/cast Stormstrike
/startattack
```

**Erdschock ohne Wartezeit** (Unterbrechen)
```
#showtooltip Earth Shock
/stopcasting
/cast Earth Shock
```

**Kettenheilung auf die Maus**
```
#showtooltip Chain Heal
/cast [@mouseover] Chain Heal
```

**Eine Taste für Buffs** (Blitzschlagschild, Windzorn-Waffe im Wechsel)
```
#showtooltip
/castsequence reset=2 Lightning Shield, Windfury Weapon
```

**Heilen oder Schaden mit einer Taste** (Maus freundlich: Heilung, Feind: Blitzschlag)
```
#showtooltip
/cast [@mouseover, help, nodead] Lesser Healing Wave; [harm, nodead] Lightning Bolt
```

**Alles-Zünden** (Schmuckstücke, Cooldowns, Sequenz)
```
#showtooltip Elemental Mastery
/use 13
/use 10
/cast Berserking
/cast Elemental Mastery
/castsequence reset=4 Chain Lightning, Earth Shock
```

## Hexenmeister
**Pet zurückrufen**
```
/petfollow
/petpassive
```

**Pet greift an + Feuerbrand**
```
#showtooltip Immolate
/petattack
/cast Immolate
```

**Eine Taste für Felhunter/Sukkubus** (Zauberblock oder Verführung)
```
#showtooltip
/cast [@mouseover,exists,pet:felhunter][@target,pet:felhunter]Spell Lock; [@mouseover,exists,pet:succubus][@target,pet:succubus]Seduction
```

**Eine Taste für alle Dämonen** – gekürzt, weil das Original über 255 Zeichen hat (Wichtel Feuerschild, Leerwandler Opfern, Sukkubus Verführung, Teufelsjäger Magie verschlingen)
```
#showtooltip
/cast [pet:Voidwalker] Sacrifice; [pet:imp] Fire Shield; [pet:succubus,@target] Seduction; [pet:felhunter,@target] Devour Magic
```

**Zauberstab ohne Abbrechen**
```
/cast !Shoot
```

**Aussaugen nicht abbrechen** (auch Seele aussaugen)
```
#showtooltip Drain Life
/cast [nochanneling:Drain Life] Drain Life
```

## Quellen
- [Icy Veins: Hunters' Best Macros](https://icy-veins.com/wow-classic/classic-guide-to-hunters-best-macros), [Warriors'](https://www.icy-veins.com/wow-classic/classic-guide-to-warriors-best-macros), [Mages'](https://www.icy-veins.com/wow-classic/classic-guide-to-mages-best-macros), [Rogues'](https://icy-veins.com/wow-classic/classic-guide-to-rogues-best-macros), [Priests'](https://icy-veins.com/wow-classic/classic-guide-to-priests-best-addons-and-macros), [Paladins'](https://icy-veins.com/wow-classic/classic-guide-to-paladins-best-macros), [Druids'](https://icy-veins.com/wow-classic/classic-guide-to-druids-best-macros), [Shamans'](https://icy-veins.com/wow-classic/classic-guide-to-shamans-best-macros), [Warlocks'](https://icy-veins.com/wow-classic/classic-guide-to-warlocks-best-macros)
- [Warcraft Tavern: Hunter Pet Macros](https://www.warcrafttavern.com/wow-classic/guides/hunter-pet-macros/)
- [Classic WoW Forever: Macros](https://classicwowforever.com/macros/) (Übersicht, ohne Makrotext abrufbar)
