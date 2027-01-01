#!/bin/zsh
# Installiert die Trebuchet-Fixes in eine KOPIE der Porting-Kit-App von Age of Empires II DE.
# Die Original-App wird nicht veraendert. Test ohne Aenderungen: zsh installieren.sh --pruefen
set -u
H=${0:A:h}; D="$H/dateien"; NUR_PRUEFEN=0; [[ "${1:-}" == --pruefen ]] && NUR_PRUEFEN=1
ZIEL="$HOME/Applications/AoE2 Trebuchet-Daten.app"
# Der Starter kommt zu den normalen Programmen. Ohne Schreibrecht dort (kein Admin) in den Benutzerordner.
PROG=${AOE_PROGRAMME:-/Applications}; [[ -w "$PROG" ]] || PROG="$HOME/Applications"
START="$PROG/AoE2 mit Trebuchet.app"; ALT="$HOME/Applications/AoE2 mit Trebuchet.app"
ENGINE=WS12WineCX26.3_DXMT_AOEDE2
SO=45090ebfea05c740c4ef1bc217dcf16a8727f7542ce5afb57ee39a8d594615d9
DLL=b39e77fa2fbbd1e702f3ff8312ac01e637b2e2117cea7dad9ffe995a7d20accd
ende() { print -r -- ""; print -r -- "ABBRUCH: $1"; exit 1; }
sha() { /usr/bin/shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }
spiel="prefix/drive_c/Program Files (x86)/Steam/steamapps/common/AoE2DE/AoE2DE_s.exe"

print "== Prüfung =="
[[ "$(uname -s)" == Darwin && "$(/usr/sbin/sysctl -n hw.optional.arm64 2>/dev/null)" == 1 ]] || ende "Nur für Macs mit Apple-Chip (M1 oder neuer)."
(( $(/usr/bin/sw_vers -productVersion | cut -d. -f1) >= 26 )) || ende "Braucht macOS 26 oder neuer."
/usr/bin/arch -x86_64 /usr/bin/true 2>/dev/null || ende "Rosetta fehlt. Installieren mit: softwareupdate --install-rosetta"
(cd "$H" && /usr/bin/shasum -a 256 -c --quiet PRUEFSUMMEN.txt) || ende "Das Paket ist beschädigt oder verändert."
print "Mac, Rosetta und Paket: ok"
source "$D/python-suchen.sh"
python_suchen || ende "Kein brauchbares Python 3 (3.9 oder neuer) gefunden. Installieren mit: xcode-select --install
Gefunden wurde: xcode-select: $(/usr/bin/xcode-select -p 2>&1 | head -1) / python3: $(whence -ap python3 | tr '\n' ' ')"
print "Python: $PY"

apps=()
for a in "$HOME/Applications"/*.app(N) /Applications/*.app(N) "$HOME/Applications"/*/*.app(N); do
  [[ "$a" == "$ZIEL" || "$a" == "$START" || "$a" == "$ALT" ]] && continue
  s="$a/Contents/SharedSupport"
  [[ "$(cat "$s/wine/version" 2>/dev/null)" == ${ENGINE}* && -f "$s/$spiel" ]] || continue
  [[ "$(sha "$s/wine/lib/wine/x86_64-unix/ntdll.so")" == $SO && "$(sha "$s/wine/lib/wine/x86_64-windows/ntdll.dll")" == $DLL ]] || { print "Übersprungen (andere oder schon geänderte Engine): $a"; continue; }
  apps+=("$a")
done
(( $#apps )) || ende "Keine passende Porting-Kit-App gefunden. Nötig ist der AoE2-DE-Port aus Porting Kit (Engine $ENGINE) mit fertig installiertem Spiel."
Q=$apps[1]
if (( $#apps > 1 )); then
  for i in {1..$#apps}; do print "  $i) $apps[$i]"; done
  read "n?Welche App soll kopiert werden? Nummer: "; [[ "$n" == <-> ]] && (( n >= 1 && n <= $#apps )) || ende "Ungültige Auswahl."; Q=$apps[$n]
fi
print "Gefunden: $Q"
[[ -e "$ZIEL" || -e "$START" || -e "$ALT" ]] && ende "Es gibt schon eine Installation. Zum Aktualisieren 'zsh aktualisieren.sh' ausführen, für eine ganz neue Installation erst 'zsh entfernen.sh'."
/usr/bin/pgrep -f "^$HOME/.*\.app/Contents/SharedSupport/wine/.*wineserver|^/Applications/.*\.app/Contents/SharedSupport/wine/.*wineserver" >/dev/null && ende "Porting Kit / Steam läuft noch. Bitte Spiel und Steam dort beenden und noch einmal starten."
if (( NUR_PRUEFEN )); then print ""; print "Alles passt. Es wurde nichts verändert."; exit 0; fi

cat <<'T'

== Bitte lesen ==
- Die Fixes ändern, wie Wine und Rosetta die Ausnahmen des Kopierschutzes verarbeiten.
  Spieldateien werden nicht verändert, einen Spielvorteil gibt es nicht.
- ONLINE-SPIELEN AUF EIGENES RISIKO: World's Edge rät von solchen Tools ab.
  Im schlimmsten Fall wird dein Account gesperrt.
- Das Paket enthält selbst gebaute Programme ohne Apple-Beglaubigung. macOS markiert
  Dateien aus dem Internet und blockiert sie sonst. Der Installer entfernt diese
  Markierung nur bei den Dateien aus diesem Paket. Mach das nur, wenn du der Person
  vertraust, von der du das Paket hast.
T
read "a?Verstanden und einverstanden? Dann JA eintippen: "; [[ "$a" == JA ]] || ende "Nicht bestätigt. Es wurde nichts verändert."

print ""; print "== Installation =="
# Vor dem Kopieren testen: In der Kopie wuerde macOS erst die ganze App pruefen.
pt=$(/usr/bin/mktemp -d) && /bin/cp "$D/x87sidecar" "$pt/" && /bin/chmod 755 "$pt/x87sidecar" || ende "Schreiben fehlgeschlagen."
/usr/bin/xattr -d com.apple.quarantine "$pt/x87sidecar" 2>/dev/null
pr=$("$pt/x87sidecar" --probe 2>/dev/null | /usr/bin/tail -1); /bin/rm -f "$pt/x87sidecar"; /bin/rmdir "$pt"
[[ "$pr" == supported ]] || ende "Diese Rosetta-Version wird nicht unterstützt (macOS $(/usr/bin/sw_vers -productVersion))."
print "Rosetta-Version: ok"
fertig=0
aufraeumen() { (( fertig )) || { [[ -e "$ZIEL.teil" ]] && /bin/rm -rf "$ZIEL.teil"; }; }
trap aufraeumen EXIT
mkdir -p "$HOME/Applications"
[[ -e "$ZIEL.teil" ]] && ende "Reste einer alten Installation gefunden: $ZIEL.teil. Bitte in den Papierkorb legen."
print "Kopiere die App (auf derselben Festplatte kostet das kaum Platz) ..."
if ! /bin/cp -cRp "$Q" "$ZIEL.teil" 2>/dev/null; then
  [[ -e "$ZIEL.teil" ]] && /bin/rm -rf "$ZIEL.teil"
  g=$(/usr/bin/du -sk "$Q" | cut -f1); f=$(/bin/df -k "$HOME" | awk 'NR==2{print $4}')
  (( f > g + 5000000 )) || ende "Zu wenig Speicherplatz für die Kopie."
  /bin/cp -Rp "$Q" "$ZIEL.teil" || ende "Kopieren fehlgeschlagen."
fi
S="$ZIEL.teil/Contents/SharedSupport"; T="$S/trebuchet"; W="$S/wine/lib/wine"
mkdir -p "$T" || ende "Schreiben fehlgeschlagen."
/bin/cp "$D/x87sidecar" "$D/start.sh" "$D/python-suchen.sh" "$D/mk_reorder.py" "$D/mk_rules.py" "$D/kurzbefehl" "$T/" || ende "Schreiben fehlgeschlagen."
/bin/cp -R "$H/lizenzen" "$T/"
ein() { /bin/cp "$1" "$2.neu" && /bin/chmod 755 "$2.neu" && /bin/mv -f "$2.neu" "$2" && { /usr/bin/xattr -d com.apple.quarantine "$2" 2>/dev/null; true; } || ende "Schreiben fehlgeschlagen: $2"; }
ein "$D/ntdll.so" "$W/x86_64-unix/ntdll.so"; ein "$D/ntdll.dll" "$W/x86_64-windows/ntdll.dll"
# Clear Menu Text: zwei Befehle im Grafiktreiber der Kopie, nur bei der bekannten Version
if m=$("$PY" -I "$D/menuetext.py" "$W/x86_64-windows/d3d11.dll" "$T/d3d11.dll" 2>&1); then
  ein "$T/d3d11.dll" "$W/x86_64-windows/d3d11.dll"; menue="an"
else menue="aus ($m)"; fi
/bin/chmod 755 "$T/x87sidecar" "$T/start.sh" "$T/kurzbefehl"; /usr/bin/xattr -dr com.apple.quarantine "$T" 2>/dev/null
/bin/mv "$ZIEL.teil" "$ZIEL" || ende "Umbenennen fehlgeschlagen."; fertig=1
S="$ZIEL/Contents/SharedSupport"

print "Stelle klassische Lebensbalken ein (nur in der Kopie). macOS prüft die Kopie dabei, das kann einige Minuten dauern ..."
export WINEPREFIX="$S/prefix" WINEDEBUG=-all ROSETTA_ADVERTISE_AVX=1
if ! w=$("$S/wine/bin/wine" reg add 'HKCU\Software\Microsoft\Microsoft Games\Age of Empires II DE' /v OldHealthBars /t REG_DWORD /d 1 /f </dev/null 2>&1); then
  "$S/wine/bin/wineserver" -k 2>/dev/null; /bin/rm -rf "$ZIEL"
  ende "Wine startet mit den Fixes nicht (macOS $(/usr/bin/sw_vers -productVersion)). Die Kopie wurde wieder entfernt. Meldung:
$w"
fi
"$S/wine/bin/wineserver" -k 2>/dev/null

mkdir -p "$START/Contents/MacOS" "$START/Contents/Resources" || ende "Schreiben fehlgeschlagen: $START"
/bin/cp "$D/symbol.icns" "$START/Contents/Resources/symbol.icns"
/bin/cp "$D/starter.sh" "$START/Contents/MacOS/start"; /bin/chmod 755 "$START/Contents/MacOS/start"
cat > "$START/Contents/Info.plist" <<'X'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>AoE2 mit Trebuchet</string>
<key>CFBundleIdentifier</key><string>local.aoe2-trebuchet-starter</string>
<key>CFBundleExecutable</key><string>start</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleIconFile</key><string>symbol</string>
<key>LSUIElement</key><true/>
<key>LSArchitecturePriority</key><array><string>arm64</string></array>
</dict></plist>
X
/usr/bin/xattr -dr com.apple.quarantine "$START" 2>/dev/null; /usr/bin/codesign -f -s - "$START" 2>/dev/null
/usr/bin/touch "$START"  # Finder soll das Symbol neu einlesen
print ""; print "Aktive Fixes:"; DRYRUN=1 "$S/trebuchet/start.sh" soft; print "Clear Menu Text: $menue"
print ""; print "FERTIG. Starten mit: $START"
[[ -z "${AOE_PROGRAMME:-}" ]] && /usr/bin/open -R "$START"  # im Finder zeigen
print "Tipp: Zieh das Symbol ins Dock.
Danach im Spiel: Optionen > Grafik > Benchmark durchführen."
