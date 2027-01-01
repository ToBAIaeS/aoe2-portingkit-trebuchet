#!/bin/zsh
# Bringt eine vorhandene Installation auf den Stand dieses Pakets. Spiel, Steam-Anmeldung, Aufnahmen und
# Einstellungen bleiben. Klappt danach etwas nicht, wird der alte Stand automatisch wiederhergestellt.
set -u
H=${0:A:h}; D="$H/dateien"; ENGINE=WS12WineCX26.3_DXMT_AOEDE2
ende() { print -r -- ""; print -r -- "ABBRUCH: $1"; exit 1; }
(cd "$H" && /usr/bin/shasum -a 256 -c --quiet PRUEFSUMMEN.txt) || ende "Das Paket ist beschädigt oder verändert."

# Starter suchen; in ihm steht, zu welcher Spielkopie er gehoert
START=""; name=""
for s in "${AOE_PROGRAMME:-/Applications}/AoE2 mit Trebuchet.app" "$HOME/Applications/AoE2 mit Trebuchet.app"; do
  n=$(/usr/bin/sed -n 's#^S="$HOME/Applications/\(.*\)\.app/Contents/SharedSupport"$#\1#p' "$s/Contents/MacOS/start" 2>/dev/null | /usr/bin/head -1)
  [[ -n "$n" ]] && { START="$s"; name="$n"; break; }
done
[[ -n "$START" ]] || ende "Keine Installation gefunden. Bitte zuerst installieren."
ZIEL="$HOME/Applications/$name.app"; S="$ZIEL/Contents/SharedSupport"; T="$S/trebuchet"; W="$S/wine/lib/wine"
[[ -d "$T" && -x "$S/wine/bin/wine" ]] || ende "Die Spielkopie fehlt: $ZIEL. Bitte entfernen und neu installieren."
[[ "$(cat "$S/wine/version" 2>/dev/null)" == ${ENGINE}* ]] || ende "Die Kopie hat eine andere Wine-Engine als erwartet ($ENGINE)."
print "Installation: $ZIEL"
/bin/ps -U $UID -o command= | A="$ZIEL/" B="$START/" /usr/bin/awk 'index($0,ENVIRON["A"])==1 || index($0,ENVIRON["B"]) && /MacOS\/start$/ {g=1} END{exit !g}' && ende "Spiel, Steam oder Starter läuft noch. Bitte beenden, kurz warten und noch einmal versuchen."

neu=$(/usr/bin/mktemp -d) || ende "Kein temporärer Ordner."; alt="$T/vor-update"; offen=0
typeset -a was wohin
zurueck() {
  (( offen )) || return 0
  local i; for i in {1..$#wohin}; do
    if [[ -f "$alt/$i" ]]; then /bin/cp -p "$alt/$i" "$wohin[$i].neu" && /bin/mv -f "$wohin[$i].neu" "$wohin[$i]"; elif [[ -f "$alt/$i.fehlte" ]]; then /bin/rm -f "$wohin[$i]"; fi
  done
  /usr/bin/codesign -f -s - "$START" 2>/dev/null; offen=0; print "Der alte Stand ist wiederhergestellt."
}
trap 'zurueck; /bin/rm -rf "$neu" "$alt"' EXIT; trap 'exit 130' INT TERM
[[ -e "$alt" ]] && ende "Ein früheres Update wurde unterbrochen: $alt. Bitte entfernen und neu installieren."
dazu() { [[ -f "$1" ]] || return 0; /usr/bin/cmp -s "$1" "$2" || { was+=("$1"); wohin+=("$2"); }; }
for f in x87sidecar start.sh python-suchen.sh mk_reorder.py mk_rules.py kurzbefehl; do dazu "$D/$f" "$T/$f"; done
dazu "$D/ntdll.so" "$W/x86_64-unix/ntdll.so"; dazu "$D/ntdll.dll" "$W/x86_64-windows/ntdll.dll"
source "$D/python-suchen.sh"
python_suchen && "$PY" -I "$D/menuetext.py" "$W/x86_64-windows/d3d11.dll" "$neu/d3d11.dll" 2>/dev/null && dazu "$neu/d3d11.dll" "$W/x86_64-windows/d3d11.dll"
txt=$(<"$D/starter.sh"); print -r -- "${txt//AoE2 Trebuchet-Daten/$name}" > "$neu/start"
dazu "$neu/start" "$START/Contents/MacOS/start"
dazu "$D/symbol.icns" "$START/Contents/Resources/symbol.icns"
(( $#was )) || { print "Alles ist schon auf dem neuesten Stand."; exit 0; }

/bin/cp "$D/x87sidecar" "$neu/probe" && /bin/chmod 755 "$neu/probe"; /usr/bin/xattr -d com.apple.quarantine "$neu/probe" 2>/dev/null
[[ "$("$neu/probe" --probe 2>/dev/null | /usr/bin/tail -1)" == supported ]] || ende "Diese Rosetta-Version wird nicht unterstützt (macOS $(/usr/bin/sw_vers -productVersion)). Nichts geändert."
mkdir "$alt" && mkdir -p "$START/Contents/Resources" || ende "Schreiben fehlgeschlagen. Nichts geändert."
for i in {1..$#wohin}; do if [[ -f "$wohin[$i]" ]]; then /bin/cp -p "$wohin[$i]" "$alt/$i" || ende "Sichern fehlgeschlagen. Nichts geändert."; else : > "$alt/$i.fehlte"; fi; done
offen=1
for i in {1..$#was}; do
  z="$wohin[$i]"
  /bin/cp "$was[$i]" "$z.neu" && /bin/chmod 755 "$z.neu" && /bin/mv -f "$z.neu" "$z" || { /bin/rm -f "$z.neu"; ende "Schreiben fehlgeschlagen: $z"; }
  /usr/bin/xattr -d com.apple.quarantine "$z" 2>/dev/null; print "Aktualisiert: ${z:t}"
done
/usr/libexec/PlistBuddy -c 'Add :CFBundleIconFile string symbol' "$START/Contents/Info.plist" 2>/dev/null
/usr/bin/codesign -f -s - "$START" 2>/dev/null && /usr/bin/codesign --verify --strict "$START" 2>/dev/null || ende "Der Starter ließ sich nicht signieren."
print "Teste Wine. macOS prüft geänderte Dateien dabei, das kann etwas dauern ..."
export WINEPREFIX="$S/prefix" WINEDEBUG=-all WINEESYNC=1 WINEMSYNC=1 ROSETTA_ADVERTISE_AVX=1
m=$("$S/wine/bin/wine" reg query 'HKCU\Software' </dev/null 2>&1); rc=$?; "$S/wine/bin/wineserver" -k 2>/dev/null
(( rc )) && ende "Wine startet mit der neuen Version nicht. Meldung:
${m[1,600]}"
offen=0; /usr/bin/touch "$START"
print ""; DRYRUN=1 "$T/start.sh" soft; print "FERTIG. Starten wie gewohnt mit: $START"
