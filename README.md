# Freewood-Class

**Deutsch & English · German & English.** Autor · Author: Lacustat. Version 0.1.0 · Interface 16001 (World of Warcraft: Forever).

## Inhalt · Contents
- [Deutsch](#deutsch)
- [English](#english)

## Deutsch

### Was ist das?
Der Reiter **Klassen** im Freewood-Fenster (`/fw`). Links stehen die neun Klassen, rechts die Unterreiter **Makros** und (für Jäger und Hexenmeister) **Pet-Regler**. Die Makros sind aus Classic-Era-Anleitungen gesammelt (Quellen in `docs/Makros-Sammlung.md`) und auf Forever noch nicht getestet.

### Funktionen
- 59 fertige Makros für alle Klassen, jeweils mit Erklärung und Makrotext.
- **Ins Makrobuch**: legt das Makro an (zuerst bei den Charaktermakros, sonst bei den Allgemeinen). Ein gleichnamiges Makro wird aktualisiert statt doppelt angelegt. Nur für die Klasse, die du spielst, und nicht im Kampf.
- **Text zeigen**: öffnet den Makrotext zum Kopieren (Strg+C), auch für andere Klassen.
- Der Pet-Regler folgt nach den Tests im Spiel (`Probe/FreewoodClassProbe`).

### Abhängigkeiten
- Benötigt: `Freewood-Core`

### Befehle
Keine eigenen Befehle; der Reiter erscheint im Freewood-Fenster.

### Installation
Den Ordner `Freewood-Class` nach `World of Warcraft\_forever_\Interface\AddOns\` kopieren. Neue Dateien lädt das Spiel erst nach einem kompletten Neustart. Fehler sichtbar machen: `/console scriptErrors 1`, danach `/reload`.

### Hinweise
- Zaubernamen in den Makros sind englisch. Auf einem deutschen Client müssen sie im Makrobuch angepasst werden (zum Beispiel `Swipe` zu `Prankenhieb`).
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
- The pet controller follows after the in-game tests (`Probe/FreewoodClassProbe`).

### Dependencies
- Required: `Freewood-Core`

### Commands
None of its own; the tab appears in the Freewood window.

### Installation
Copy the folder `Freewood-Class` to `World of Warcraft\_forever_\Interface\AddOns\`. New files are only loaded after a full game restart. Show errors: `/console scriptErrors 1`, then `/reload`.

### Notes
- Spell names in the macros are English. On a German client they must be adjusted in the macro book (for example `Swipe` to `Prankenhieb`).
- A macro is at most 255 characters; the collection respects that.
- Changing the macro book only works outside combat.
- `Probe/FreewoodClassProbe` is a throwaway test addon for pet abilities (not part of the module).

### License
GPL-3.0, see `LICENSE`.
