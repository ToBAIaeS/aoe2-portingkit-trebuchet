#!/bin/zsh
# Startet Steam und AoE2 DE in der Kopie mit den Trebuchet-Fixes (online).
S="$HOME/Applications/AoE2 Trebuchet-Daten.app/Contents/SharedSupport"
L="$HOME/Library/Logs/AoE2-Trebuchet"; mkdir -p "$L"
say() { /usr/bin/osascript -e 'on run a' -e 'display notification (item 1 of a) with title "AoE2 mit Trebuchet"' -e 'end run' "$1" >/dev/null 2>&1; }
log() { print -r -- "$(/bin/date +%T) $1" >> "$L/starter.log"; }
fehler() {
  log "FEHLER: $1"
  { print -r -- "== $1"; /usr/bin/sw_vers; /usr/bin/uname -m; /usr/sbin/sysctl -n machdep.cpu.brand_string
    print -r -- "-- Prozesse"; /bin/ps axo pid,lstart,pcpu,command | /usr/bin/grep -E '[S]team.exe|[A]oE2DE_s|[w]ineserver' | cut -c1-160
    print -r -- "-- starter.log"; /usr/bin/tail -20 "$L/starter.log"; print -r -- "-- steam.log"; /usr/bin/tail -30 "$L/steam.log"
  } 2>&1 | /usr/bin/sed "s#$HOME#~#g" > "$L/diagnose.txt"
  /usr/bin/osascript -e 'on run a' -e 'display dialog (item 1 of a) with title "AoE2 mit Trebuchet" buttons {"OK"} default button 1 with icon caution' -e 'end run' "$1

Details zum Weiterschicken: ~/Library/Logs/AoE2-Trebuchet/diagnose.txt" >/dev/null 2>&1
  exit 1
}
export WINEPREFIX="$S/prefix" WINEDEBUG=-all WINEESYNC=1 WINEMSYNC=1 ROSETTA_ADVERTISE_AVX=1
[[ -x "$S/wine/bin/wine" ]] || fehler "Die App AoE2 Trebuchet-Daten fehlt. Bitte neu installieren."
# Nur ein Starter gleichzeitig, sonst kommen sich zwei Versuche in die Quere
if [[ -f "$L/starter.pid" ]] && p=$(<"$L/starter.pid") && [[ "$p" == <-> && "$p" != $$ ]] && [[ "$(/bin/ps -p $p -o command= 2>/dev/null)" == *"AoE2 mit Trebuchet.app"* ]]; then
  say "Der Start läuft schon, bitte warten."; exit 0
fi
print $$ > "$L/starter.pid"
: > "$L/starter.log"; log "Start, macOS $(/usr/bin/sw_vers -productVersion)"
prozess() { /bin/ps axo command | /usr/bin/grep -F "$S/" | /usr/bin/grep -v grep | /usr/bin/grep -q "$1"; }
prozess 'AoE2DE_s\.exe' && { say "Das Spiel läuft schon."; exit 0; }
# Steam heisst in der Prozessliste nur C:\...\Steam.exe, deshalb ueber die geoeffneten Dateien zuordnen
steam_da() { local p; for p in $(/usr/bin/pgrep -f '^C:.*[Ss]team\.exe'); do /usr/sbin/lsof -nP -p $p 2>/dev/null | /usr/bin/grep -qF "$S/" && return 0; done; return 1; }
user() { "$S/wine/bin/wine" reg query 'HKCU\Software\Valve\Steam\ActiveProcess' /v ActiveUser </dev/null 2>/dev/null | /usr/bin/tr -d '\r' | /usr/bin/awk '/ActiveUser/{print $NF}'; }
if prozess wineserver && steam_da; then log "Steam läuft schon"
else
  say "Steam startet, danach das Spiel. Beim ersten Mal kann das einige Minuten dauern."
  # Alten Anmeldewert der letzten Sitzung loeschen, sonst startet das Spiel vor der Anmeldung und haengt
  "$S/wine/bin/wine" reg add 'HKCU\Software\Valve\Steam\ActiveProcess' /v ActiveUser /t REG_DWORD /d 0 /f </dev/null >/dev/null 2>&1; log "Wine bereit (Code $?)"
  "$S/trebuchet/start.sh" steam > "$L/steam.log" 2>&1 &!
  log "Steam gestartet"
fi
ok=0; weg=0; gesehen=0
for i in {1..120}; do
  u=$(user); if [[ -n "$u" && "$u" != 0x0 ]]; then ok=1; break; fi
  # Beim Selbst-Update beendet sich Steam kurz, deshalb erst nach laengerer Zeit aufgeben
  if steam_da; then weg=0; (( gesehen++ )) || log "Steam-Prozess gefunden"; else (( ++weg )); fi
  (( weg >= 40 )) && fehler "Steam startet nicht oder hat sich wieder beendet."
  /bin/sleep 3
done
(( ok )) || fehler "Steam läuft, ist aber nicht angemeldet. Bitte in Steam anmelden und den Starter noch einmal öffnen."
log "Steam angemeldet"; /bin/sleep 8; log "Spiel startet"
AOE2_ARGS="SKIPINTRO" exec "$S/trebuchet/start.sh" soft > "$L/spiel.log" 2>&1
