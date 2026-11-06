# Freewood-Class

**Deutsch & English · German & English.** Autor · Author: Lacustat. Version 0.2.1 · Interface 16001 (World of Warcraft: Forever).

## Inhalt · Contents
- [Deutsch](#deutsch)
- [English](#english)
- [Tastenbelegung · Key bindings](#tastenbelegung--key-bindings)

## Deutsch

### Was ist das?
Der Reiter **Klassen** im Freewood-Fenster (`/fw`). Links stehen die neun Klassen, rechts die Unterreiter **Makros** und (für Jäger und Hexenmeister) **Pet-Regler**. Die Makros sind aus Classic-Era-Anleitungen gesammelt (Quellen in `docs/Makros-Sammlung.md`) und auf Forever noch nicht getestet.

### Funktionen
- 59 fertige Makros für alle Klassen, jeweils mit Erklärung und Makrotext.
- **Ins Makrobuch**: legt das Makro an (zuerst bei den Charaktermakros, sonst bei den Allgemeinen). Ein gleichnamiges Makro wird aktualisiert statt doppelt angelegt. Nur für die Klasse, die du spielst, und nicht im Kampf.
- **Text zeigen**: öffnet den Makrotext zum Kopieren (Strg+C), auch für andere Klassen.
- **Neues Makro**: eigene Makros je Klasse (Name höchstens 16 Zeichen, Text höchstens 255), mit Bearbeiten und Löschen. Gespeichert im Account.
- **Bearbeiten** an jedem fertigen Makro: deine Fassung ersetzt die fertige, **Zurücksetzen** holt das Original.
- **Zaubernamen: Deutsch / Englisch** (Schalter oben rechts, Standard: Deutsch auf einem deutschen Client). Die deutschen Namen stehen in `Translate.lua`, sind aus dem Gedächtnis zusammengestellt und nicht alle im Spiel geprüft; unsichere Namen (z. B. Rake, Drain Life) bleiben englisch.
- Der Pet-Regler folgt nach den Tests im Spiel (`Probe/FreewoodClassProbe`).

### Abhängigkeiten
- Benötigt: `Freewood-Core`

### Befehle
Keine eigenen Befehle; der Reiter erscheint im Freewood-Fenster.

### Installation
Den Ordner `Freewood-Class` nach `World of Warcraft\_forever_\Interface\AddOns\` kopieren. Neue Dateien lädt das Spiel erst nach einem kompletten Neustart. Fehler sichtbar machen: `/console scriptErrors 1`, danach `/reload`.

### Hinweise
- Die Makros sind englisch geschrieben; der Schalter „Zaubernamen: Deutsch“ ersetzt die bekannten Namen. Was fehlt, ändert man mit Bearbeiten (zum Beispiel `Rake` zu dem Namen in deinem Zauberbuch).
- Ein Makro darf höchstens 255 Zeichen haben; die Sammlung hält das ein.
- Makrobuch ändern geht nur außerhalb des Kampfes.
- `Probe/FreewoodClassProbe` ist ein Wegwerf-Testaddon für Pet-Fähigkeiten (nicht Teil des Moduls).

### Lizenz
GPL-3.0, siehe `LICENSE`.

---

## English

### What is it?
The **Classes** tab in the Freewood window (`/fw`). The nine classes are on the left; on the right are the sub-tabs **Macros** and (for hunters and warlocks) **Pet controller**. The macros are collected from Classic Era guides (sources in `docs/Makros-Sammlung.md`) and not tested on Forever yet.

### Features
- 59 ready-made macros for all classes, each with an explanation and the macro text.
- **Add to macro book**: creates the macro (character macros first, then general). A macro with the same name is updated instead of duplicated. Only for the class you play and not in combat.
- **Show text**: opens the macro text for copying (Ctrl+C), also for other classes.
- **New macro**: your own macros per class (name max. 16 characters, text max. 255), with Edit and Delete. Saved per account.
- **Edit** on every ready-made macro: your version replaces it, **Reset** restores the original.
- **Spell names: German / English** (switch at the top right, default German on a German client). German names are in `Translate.lua`, compiled from memory and not all checked in the game; uncertain names (e.g. Rake, Drain Life) stay English.
- The pet controller follows after the in-game tests (`Probe/FreewoodClassProbe`).

### Dependencies
- Required: `Freewood-Core`

### Commands
None of its own; the tab appears in the Freewood window.

### Installation
Copy the folder `Freewood-Class` to `World of Warcraft\_forever_\Interface\AddOns\`. New files are only loaded after a full game restart. Show errors: `/console scriptErrors 1`, then `/reload`.

### Notes
- The macros are written in English; the switch “Spell names: German” replaces the known names. Anything missing can be changed with Edit.
- A macro is at most 255 characters; the collection respects that.
- Changing the macro book only works outside combat.
- `Probe/FreewoodClassProbe` is a throwaway test addon for pet abilities (not part of the module).

### License
GPL-3.0, see `LICENSE`.

## Tastenbelegung · Key bindings
**DE:** Unter Optionen > Tastaturbelegung gibt es einen eigenen Abschnitt für dieses Modul. Dort lässt sich eine Taste zum Öffnen und Schließen des Reiters belegen (zum Beispiel J für die Gilde). Ist der Reiter schon offen, schließt dieselbe Taste das Fenster. Nach der Installation einmal das Spiel neu starten, damit die neue Datei Bindings.xml gelesen wird.
**EN:** Options > Key Bindings has its own section for this module. Bind a key to open and close the tab (for example J for the guild). If the tab is already open, the same key closes the window. Restart the game once after installing so the new Bindings.xml file is read.
