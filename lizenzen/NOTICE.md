# Herkunft und Lizenzen

Dieses Paket portiert Teile von **Trebuchet** (https://github.com/kyrios/TrebuchetApp, Stand 4c3b328) auf die AoE2-DE-Engine von Porting Kit. Es ist kein offizielles Trebuchet-Projekt.

- **ntdll.so, ntdll.dll**: Wine aus den CrossOver-26.3.0-Quellen von CodeWeavers, LGPL 2.1 oder neuer (`LGPL-2.1.txt`). Quellcode: https://media.codeweavers.com/pub/crossover/source/crossover-sources-26.3.0.tar.gz plus die beiden `crossover-26.3.0-*`-Patches in `quellen/`. `quellen/bauen.sh` baut die Dateien nach.
- **Soft-Fault-Verfahren**: Marc Ibrahim (GameToMac), LGPL, uebernommen aus https://github.com/NerRobDog/wine-aoe4.
- **x87sidecar**: https://github.com/NerRobDog/x87sidecar, Commit c407ddf, plus `quellen/x87sidecar-c407ddf-trebuchet.patch`, MIT (`x87sidecar-MIT.txt`).
- **menuetext.py**: überträgt den Textfix aus Trebuchet (`quellen/dxmt-v0.72-label-fix.patch`) auf den installierten DXMT-Treiber von Porting Kit. DXMT: Feifan He, https://github.com/3Shain/dxmt, MIT (`DXMT-MIT.txt`). Der Treiber selbst ist nicht enthalten.
- **kurzbefehl**: eigenes Hilfsprogramm für den Dodge-Kurzbefehl, Quelltext in `quellen/kurzbefehl.swift`, LGPL 2.1 oder neuer.
- **symbol.icns**: KI-generiertes Bild (`quellen/trebuchet.png`), zusammengesetzt mit `quellen/symbol.swift`. Kein Material aus dem Spiel.
- **mk_reorder.py, mk_rules.py**: unveraendert aus Trebuchet (`Trebuchet-LICENSE.txt`).

Nicht enthalten: Spiel, Steam, CrossOver, Porting Kit. Age of Empires ist eine Marke von Microsoft. Keine Verbindung zu Microsoft, World's Edge, CodeWeavers, Apple, Porting Kit oder Trebuchet.
