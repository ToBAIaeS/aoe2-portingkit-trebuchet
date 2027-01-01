<img src="quellen/trebuchet.png" width="160" alt="Trebuchet">

# AoE2 DE auf dem Mac beschleunigen (Porting Kit + Trebuchet-Fixes)

Seit dem Update vom 2. Juni 2026 läuft die Windows-Version von Age of Empires II: DE auf Apple-Chips sehr langsam, weil der Kopierschutz unter Rosetta ausbremst. Dieses Paket baut Fixes aus [Trebuchet](https://github.com/kyrios/TrebuchetApp) in eine **Kopie** deiner Porting-Kit-App ein. Trebuchet selbst braucht CrossOver, dieses Paket nicht.

**Gemessen auf einem MacBook Pro M4 Pro (Ranglisten-Benchmark im Spiel, Grafik „Gering“, je ein Lauf):**

| Stand | Punkte |
|---|---|
| Porting Kit mit 60-FPS-Limit | 955 |
| Ohne Limit, klassische Lebensbalken | 986 |
| Mit Quick Traps | 1049 |
| Dazu Swift Health Bars, Lean Stack Check, Fast Clock | **1365** |

Auf einem **M2 Pro** (macOS 26.0.1) waren es mit den Fixes rund **1300** Punkte (vom Nutzer berichtet, Grafikeinstellungen und Wert ohne Fixes nicht bekannt). Auf anderen Macs können die Werte abweichen.

## ⚠️ Vorher lesen

- **Online-Spielen auf eigenes Risiko.** World's Edge rät von solchen Tools ab. Im schlimmsten Fall wird dein Account gesperrt.
- Die Fixes ändern, wie Wine und Rosetta die Ausnahmen des Kopierschutzes verarbeiten. Spieldateien werden nicht verändert, der Kopierschutz wird nicht entfernt, und einen Spielvorteil gibt es nicht.
- Die Programme sind selbst gebaut und nicht von Apple beglaubigt. Der Installer fragt nach, bevor er bei den Dateien dieses Pakets die Download-Markierung (Quarantäne) entfernt. Wer das nicht möchte, baut sie mit `quellen/bauen.sh` selbst (das Skript fasst die Bauschritte zusammen, ist als Ganzes aber noch nicht getestet).
- Inoffizielles Hobbyprojekt, keine Garantie. Willst du einfach nur auf dem Mac spielen: Es gibt eine native Mac-Version auf Steam, allerdings nur gegen andere Mac-Spieler.

## Voraussetzungen

- Mac mit Apple-Chip (M1 oder neuer), macOS 26 oder neuer. Getestet auf M4 Pro (macOS 27.0.1) und M2 Pro (macOS 26.0.1).
- Rosetta und Python 3.9 oder neuer (kommt mit `xcode-select --install`, Versionen von python.org oder Homebrew gehen auch)
- AoE2-DE-Port aus [Porting Kit](https://www.portingkit.com) mit der Engine `WS12WineCX26.3_DXMT_AOEDE2`, das Spiel darin installiert und einmal gestartet

## Installation

1. Spiel, Steam und Porting Kit beenden.
2. **Terminal** öffnen (⌘Leertaste, „Terminal“ tippen, Enter).
3. Diese Zeile kopieren, einfügen und Enter drücken:

   ```
   zsh -c "$(curl -fsSL https://raw.githubusercontent.com/ToBAIaeS/aoe2-portingkit-trebuchet/main/web.sh)"
   ```

4. Hinweise lesen und mit `JA` bestätigen.
5. Spielen: `AoE2 mit Trebuchet` öffnen. Der Starter liegt mit eigenem Symbol bei deinen Programmen (`/Applications`) und wird nach der Installation im Finder gezeigt. Am besten ins Dock ziehen.
6. Im Spiel **Optionen → Grafik → Benchmark durchführen**.

Nur prüfen, ohne etwas zu ändern:

```
zsh -c "$(curl -fsSL https://raw.githubusercontent.com/ToBAIaeS/aoe2-portingkit-trebuchet/main/web.sh)" -- pruefen
```

Schon installiert? So kommst du auf den neuesten Stand, ohne neu zu installieren:

```
zsh -c "$(curl -fsSL https://raw.githubusercontent.com/ToBAIaeS/aoe2-portingkit-trebuchet/main/web.sh)" -- aktualisieren
```

Vorher Spiel und Steam beenden. Es werden nur geänderte Dateien der Fixes und der Starter getauscht, Spiel, Steam-Anmeldung, Aufnahmen und Einstellungen bleiben. Startet Wine danach nicht, wird der alte Stand automatisch wiederhergestellt.

Der Befehl führt ein Skript aus dem Internet aus. Wer es vorher lesen will: [`web.sh`](web.sh) lädt nur dieses Paket und startet [`installieren.sh`](installieren.sh). Ohne Einzeiler geht es auch: **Code → Download ZIP**, entpacken und `zsh installieren.sh` ausführen.

Der erste Start kann einige Minuten dauern, weil macOS die Kopie prüft. `AoE2 Trebuchet-Daten` in `~/Applications` enthält das eigentliche Spiel: nicht löschen und nicht direkt öffnen.

## Dodge: Spiel schnell neu starten

**Ctrl + Option + Cmd + D** schließt das Spiel sofort und startet es neu, Steam bleibt offen. Das geht nur, solange das Spiel über den Starter läuft, und braucht keine Freigabe in den Systemeinstellungen. Es gibt keine Rückfrage: Eine laufende Partie ist damit verlassen, mit allen Folgen, die das in der Rangliste hat.

## Was ist drin?

| Fix | Status |
|---|---|
| Quick Traps | an |
| Swift Health Bars | an, schaltet sich bei unbekannter Spielversion ab |
| Lean Stack Check | an, schaltet sich bei unbekannter Spielversion ab |
| Fast Clock | an |
| Hitch Guard (gegen kurze Standbilder) | automatisch, nur bei exakt passender Rosetta-Version: macOS 27.3.1 (Benchmark auf einem M4 Pro lief durch, lange Partien noch nicht getestet), 27.2 und 26.7.3 (vom Trebuchet-Entwickler getestet, in diesem Paket nicht). Sonst bleibt er aus |
| Clear Menu Text (kaputte Menüschrift) | an, nur bei der bekannten Version des Grafiktreibers |
| Klassische Lebensbalken, kein 60-FPS-Limit | an |

Für Clear Menu Text ändert der Installer zwei Befehle im Grafiktreiber der Kopie (`dateien/menuetext.py`). Die Benchmark-Werte oben sind noch ohne diesen Fix gemessen. Nicht dabei ist der Trebuchet-Patch, der die eigenen Schalter vor dem Spiel verbirgt.

## Probleme?

- **Nach einem Spiel-Update langsamer:** Dann haben sich vermutlich Fixes abgeschaltet. Welche aktiv sind, steht oben in `~/Library/Logs/AoE2-Trebuchet/spiel.log`.
- **Steam nicht angemeldet:** In Steam anmelden und den Starter noch einmal öffnen.
- **Steam schließt sich nach dem Spiel:** Das ist Absicht. Der Starter beendet Steam in der Kopie und räumt hängengebliebene Prozesse weg, die sonst im Hintergrund CPU fressen. Das passiert auch vor dem nächsten Start. Andere Wine-Programme bleiben unberührt.
- **Immer nur den Starter öffnen:** Nicht die App `AoE2 Trebuchet-Daten` direkt starten. Dann laufen die Fixes nicht, und Porting Kits Startprogramm kann beim Beenden eine neue Sitzung stören. Der Starter wartet darauf und startet Wine bei Bedarf neu.
- **Bild unscharf?** Ohne Umstellung sieht das Spiel nur die halbe Auflösung eines Retina-Displays. Spiel beenden, dann:
  ```
  zsh -c "$(curl -fsSL https://raw.githubusercontent.com/ToBAIaeS/aoe2-portingkit-trebuchet/main/aufloesung.sh)"
  ```
  Zurück mit ` -- normal` am Ende, ` -- zeigen` zeigt die Einstellung. Auf einem M4 Pro: 1319 Punkte mit voller Auflösung, aber nur 971 mit zusätzlich eingeschalteter UHD-Grafik. Also UHD auslassen und danach den Benchmark neu machen.
- **Hängengebliebene Wine-Prozesse beenden** (z. B. `Steam.exe` mit hoher CPU-Last, obwohl alles zu ist). Geht auch ohne dieses Paket, für Porting Kit und andere Wine-Programme:
  ```
  zsh -c "$(curl -fsSL https://raw.githubusercontent.com/ToBAIaeS/aoe2-portingkit-trebuchet/main/geister.sh)"
  ```
  Beendet nur Prozesse, deren Wine-Server weg oder verklemmt ist, laufende Spiele bleiben. Mit ` -- zeigen` am Ende wird nur angezeigt. Mit ` -- alles` wird alles von Wine beendet, auch ein laufendes Spiel.
- **Steam geht nicht auf oder eine Fehlermeldung kommt:** Mac neu starten und den Starter einmal öffnen. Hilft das nicht, liegt unter `~/Library/Logs/AoE2-Trebuchet/diagnose.txt` ein Bericht zum Weiterschicken.
- **Aktualisieren:** Mit dem Update-Befehl aus dem Abschnitt Installation.
- **Entfernen:** Legt Kopie und Starter in den Papierkorb, deine Original-App bleibt, wie sie ist. Aufnahmen, die nur in der Kopie liegen, vorher sichern.

  ```
  zsh -c "$(curl -fsSL https://raw.githubusercontent.com/ToBAIaeS/aoe2-portingkit-trebuchet/main/web.sh)" -- entfernen
  ```

## English

Unofficial port of the [Trebuchet](https://github.com/kyrios/TrebuchetApp) performance fixes for AoE2 DE to Porting Kit's `WS12WineCX26.3_DXMT_AOEDE2` engine. It installs into a copy of your Porting Kit app: run the one-line command from the Installation section, read the notes, type `JA` ("yes"). Tested on two Macs (M4 Pro, macOS 27.0.1 and M2 Pro, macOS 26.0.1). **Online play is at your own risk: World's Edge advises against such tools, and your account could be banned.**

## Dank und Lizenzen

Die eigentliche Arbeit stammt von kyrios (Trebuchet), Marc Ibrahim (GameToMac), NerRobDog und athei (x87sidecar), dem Wine-Projekt, CodeWeavers und Paul the Tall (Porting Kit). Details in [`lizenzen/NOTICE.md`](lizenzen/NOTICE.md). Eigene Skripte in diesem Repository: LGPL 2.1 oder neuer.
