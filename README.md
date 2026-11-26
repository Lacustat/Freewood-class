# Freewood-Class

**Deutsch & English · German & English.** Autor · Author: Lacustat. Version 0.5.0 · Interface 16001 (World of Warcraft: Forever).

## Inhalt · Contents
- [Deutsch](#deutsch)
- [English](#english)
- [Munition/Pfeile (Jäger) · Ammo/Arrows (Hunter)](#munitionpfeile-jäger--ammoarrows-hunter)
- [Seelensplitter (Hexenmeister) · Soul Shards (Warlock)](#seelensplitter-hexenmeister--soul-shards-warlock)
- [Tastenbelegung · Key bindings](#tastenbelegung--key-bindings)

## Deutsch

### Was ist das?
Der Reiter **Klassen** im Freewood-Fenster (`/fw`). Links stehen die neun Klassen, rechts die Unterreiter **Makros** und (für Jäger und Hexenmeister) **Pet-Regler**. Die Makros sind aus Classic-Era-Anleitungen gesammelt (Quellen in `docs/Makros-Sammlung.md`) und auf Forever noch nicht getestet.

### Funktionen
- Ab 0.5.0: Jäger, Unterreiter **Pet-Regler**: Einstellungen des Begleiter-Erfahrungsbalkens aus dem Core (an/aus, im Kampf sichtbar, Breite, Höhe, zurück in die Mitte). Braucht Core 0.68.1.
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
- Since 0.5.0: Hunter, sub-tab **Pet controller**: settings of the pet experience bar from the Core (on/off, visible in combat, width, height, back to the centre). Needs Core 0.68.1.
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

## Munition/Pfeile (Jäger) · Ammo/Arrows (Hunter)
**DE:** Unter **Klassen > Jäger > Munition/Pfeile** (der Unterreiter erscheint nur auf der Jäger-Seite).
- **Automatisch kaufen:** Öffnest du einen Händler, der Munition für deine Fernkampfwaffe verkauft (Bogen und Armbrust: Pfeile, Gewehr: Kugeln), füllt Freewood den Köcher oder Munitionsbeutel komplett. Gekauft wird die beste Munition, die zu deiner Stufe passt (Stufen 1, 10, 25, 40, 50, 60).
- **Hat der Händler nichts für deine Stufe**, fragt Freewood, ob die beste angebotene Munition gekauft werden soll (Ja/Nein).
- **Alte Munition:** Gibt es bessere Munition, fragt Freewood, ob die alte gelöscht werden soll. Munition lässt sich nicht verkaufen, Löschen ist endgültig. Es wird nur schwächere Munition derselben Art gelöscht, und nur nach deinem Ja.
- **Kosten:** Vor dem Kauf zeigt ein Fenster die ungefähren Kosten (abschaltbar, standardmäßig an). Es wird nie mehr Gold ausgegeben, als du hast, abzüglich der einstellbaren Reserve.
- **Anzeige:** Köcher oder Munitionsbeutel mit der Munitionsmenge, standardmäßig links neben dem Spielerporträt. Mit der Maus ziehen verschiebt sie (sperrbar), die Größe stellst du per Regler ein. Die Zahl wird gelb bei wenig und rot ohne Munition.
- **Weitere Einstellungen:** Plätze im Köcher freilassen, Warnung bei wenig oder falscher Munition, Munition automatisch in den leeren Munitionsplatz legen (außerhalb des Kampfes), Kauf in die normalen Taschen erlauben, wenn kein Köcher da ist.
- **Testbericht:** `/fwammo probe` schreibt, was der Client über Waffe, Köcher, Munition und (am Händler) die Angebote meldet, in den Chat und nach `/reload` in die SavedVariables. Weitere Befehle: `/fwammo buy` (Kauf von Hand anstoßen), `/fwammo reset` (Anzeige zurücksetzen).
- **Noch nicht im Spiel geprüft:** Alles hier ist bisher nur mit gespielter Umgebung getestet (`tests/`). Bitte zuerst am Händler `/fwammo probe` ausführen.

**EN:** Under **Classes > Hunter > Ammo/Arrows** (the sub-tab appears on the Hunter page only).
- **Automatic buying:** When you open a vendor that sells ammo for your ranged weapon (bow and crossbow: arrows, gun: bullets), Freewood fills the quiver or ammo pouch completely, buying the best ammo that fits your level (tiers 1, 10, 25, 40, 50, 60).
- **If the vendor has nothing for your level**, Freewood asks whether to buy the best ammo offered (Yes/No).
- **Old ammo:** When better ammo can be bought, Freewood asks whether to delete the old ammo. Ammo cannot be sold, deleting is permanent. Only weaker ammo of the same kind is deleted, and only after your yes.
- **Cost:** A window shows the approximate cost before buying (can be turned off, on by default). Freewood never spends more gold than you have, minus the reserve you set.
- **Display:** Quiver or ammo pouch with the ammo count, by default left of the player portrait. Drag with the mouse to move it (lockable), set the size with the slider. The number turns yellow when low and red with no ammo.
- **More settings:** slots to keep free in the quiver, warnings for low or wrong ammo, put ammo into the empty ammo slot automatically (out of combat), allow buying into the normal bags when there is no quiver.
- **Test report:** `/fwammo probe` writes what the client reports about weapon, quiver, ammo and (at a vendor) the offers to the chat and, after `/reload`, to the SavedVariables. More commands: `/fwammo buy` (start a purchase by hand), `/fwammo reset` (reset the display).
- **Not verified in game yet:** everything here is only tested against a simulated environment (`tests/`). Please run `/fwammo probe` at a vendor first.

## Seelensplitter (Hexenmeister) · Soul Shards (Warlock)
**DE:** Unter **Klassen > Hexenmeister > Seelensplitter** (der Unterreiter erscheint nur auf der Hexenmeister-Seite).
- **Anzeige:** Seelenbeutel-Symbol mit der Anzahl deiner Seelensplitter, standardmäßig links neben dem Spielerporträt. Mit der Maus ziehen verschiebt es (sperrbar), die Größe stellst du per Regler ein. Die Zahl wird gelb bei wenig und rot ohne Splitter.
- **Automatisch löschen (standardmäßig aus):** Schaltest du es ein, löscht Freewood Splitter über der eingestellten Menge (Standard 20) ohne Rückfrage und meldet es im Chat. Gelöscht wird nur außerhalb des Kampfes, zuerst aus den normalen Taschen, danach aus dem Seelenbeutel. Gelöschtes ist endgültig weg.
- **Warnung:** Im Chat, wenn die Splitter knapp werden (einstellbar).
- **Testbericht:** `/fwshard probe` schreibt Taschen, Beutelklassen und Splitter-Stapel in den Chat und nach `/reload` in die SavedVariables. Weitere Befehle: `/fwshard clean` (Aufräumen anstoßen), `/fwshard reset` (Anzeige zurücksetzen).
- **Noch nicht im Spiel geprüft:** Item-ID des Splitters, Seelenbeutel-Erkennung und Löschen sind bisher nur mit gespielter Umgebung getestet. Bitte zuerst `/fwshard probe` ausführen.

**EN:** Under **Classes > Warlock > Soul Shards** (the sub-tab appears on the Warlock page only).
- **Display:** a soul bag icon with your soul shard count, by default left of the player portrait. Drag to move (lockable), size via slider. The number turns yellow when low and red with none.
- **Delete automatically (off by default):** when on, Freewood deletes shards above the set amount (default 20) without asking and reports it in chat. Only out of combat, normal bags first, then the soul bag. Deleted items are gone for good.
- **Warning:** chat warning when shards run low (adjustable).
- **Test report:** `/fwshard probe` writes bags, bag classes and shard stacks to the chat and, after `/reload`, to the SavedVariables. Other commands: `/fwshard clean`, `/fwshard reset`.
- **Not yet verified in game:** shard item ID, soul bag detection and deletion are only tested with a simulated environment so far. Please run `/fwshard probe` first.
