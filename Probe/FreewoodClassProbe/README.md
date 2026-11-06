# Freewood Class Probe

**Deutsch & English · German & English.** Autor · Author: Lacustat. Version 0.1.0 · Interface 16001 (World of Warcraft: Forever).

## Inhalt · Contents
- [Deutsch](#deutsch)
- [English](#english)

## Deutsch

### Was ist das?
Wegwerf-Testaddon für das spätere Modul „Klassen“ (Pet-Regler für Jäger und Hexer). Es prüft nur, was der Client bei Pet-Fähigkeiten erlaubt. Danach löschen.

### Ablauf
1. Ordner nach `World of Warcraft\_forever_\Interface\AddOns\` kopieren, Spiel starten, Pet rufen.
2. `/fwcp funcs` (einmal) und `/fwcp info` (Pet-Leiste, Fokus).
3. `/fwcp auto 1` draußen: schaltet die Automatik von Slot 1 um (zweimal aufrufen, um zurückzustellen).
4. `/fwcp drag 1`: prüft, ob sich die Pet-Aktion aufnehmen lässt (also umsortierbar wäre).
5. Kampftest: `/fwcp kampf 1`, dann gegen eine Puppe oder einen Gegner kämpfen. Nach 3 s schaltet es die Automatik aus, nach 6 s wieder ein; dazu jede Sekunde Fokus und Abklingzeiten.
6. Knöpfe: unten in der Mitte erscheint eine kleine Leiste (verschiebbar). Makro im Kampf testen: `/click FWCPBtn1` und `/click FWCPBtn2` in ein Makro schreiben und drücken.
7. `/reload`, dann liegt das Ergebnis in `WTF\Account\<KONTO>\SavedVariables\FreewoodClassProbe.lua`.

### Befehle
`/fwcp info` · `/fwcp funcs` · `/fwcp auto <Slot>` · `/fwcp kampf <Slot>` · `/fwcp drag <Slot>` · `/fwcp reset`

### Lizenz
GPL-3.0-or-later.

---

## English

### What is it?
Throwaway test addon for the planned “Classes” module (pet controller for hunters and warlocks). It only checks what the client allows for pet abilities. Delete afterwards.

### Steps
1. Copy the folder to `World of Warcraft\_forever_\Interface\AddOns\`, start the game, summon the pet.
2. `/fwcp funcs` (once) and `/fwcp info` (pet bar, focus).
3. `/fwcp auto 1` outside combat: toggles autocast of slot 1 (call twice to restore).
4. `/fwcp drag 1`: checks whether the pet action can be picked up (so it could be reordered).
5. Combat test: `/fwcp kampf 1`, then fight a dummy or mob. After 3 s it turns autocast off, after 6 s on again; focus and cooldowns are logged every second.
6. Buttons: a small bar appears at the bottom centre (movable). Test the macro in combat: write `/click FWCPBtn1` and `/click FWCPBtn2` into a macro and press it.
7. `/reload`; the result is in `WTF\Account\<ACCOUNT>\SavedVariables\FreewoodClassProbe.lua`.

### License
GPL-3.0-or-later.
