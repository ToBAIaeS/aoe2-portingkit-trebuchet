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
[[ -n "$AOE_NEUSTART" ]] || : > "$L/starter.log"; log "Start, macOS $(/usr/bin/sw_vers -productVersion)"
prozess() { /bin/ps axo command | /usr/bin/grep -F "$S/" | /usr/bin/grep -v grep | /usr/bin/grep -q "$1"; }
prozess 'AoE2DE_s\.exe' && { say "Das Spiel läuft schon."; exit 0; }
# Steam heisst in der Prozessliste nur C:\...\Steam.exe, deshalb ueber die geoeffneten Dateien zuordnen
steam_da() { local p; for p in $(/usr/bin/pgrep -f '^C:.*[Ss]team\.exe'); do /usr/sbin/lsof -nP -p $p 2>/dev/null | /usr/bin/grep -qF "$S/" && return 0; done; return 1; }
# Alle Windows-Prozesse dieser Kopie. Andere Wine-Programme (auch das Original in Porting Kit) bleiben unberuehrt.
eigene() {
  local k; k=$(/bin/ps -U $UID -o pid=,command= | /usr/bin/awk '$2 ~ /^[A-Za-z]:\\/ || /AoE2DE_s\.exe/ {printf "%s%s",t,$1; t=","}')
  [[ -n "$k" ]] || return 0
  /usr/sbin/lsof -nP -a -p "$k" -Fpn 2>/dev/null | S="$S/" /usr/bin/awk '/^p/{p=substr($0,2)} /^n/ && index($0,ENVIRON["S"]) && !(p in g){g[p]=1; print p}'
}
spiel_da() { local p; for p in $(eigene); do [[ "$(/bin/ps -p $p -o command= 2>/dev/null)" == *AoE2DE_s.exe* ]] && return 0; done; return 1; }
# Wine-Programme finden ihren wineserver ueber diese Datei. Porting Kits Startprogramm loescht sie beim Beenden,
# auch wenn hier schon eine neue Sitzung laeuft. Dann stuerzt Steams Fenster dauernd ab.
verklemmt() { prozess wineserver && [[ ! -S "/tmp/.wine-$UID/server-$(/usr/bin/stat -L -f '%Xd-%Xi' "$WINEPREFIX")/socket" ]]; }
server_pids() { /bin/ps -U $UID -o pid=,command= | S="$S/" /usr/bin/awk 'index($0,ENVIRON["S"]) && /wineserver/ && !/awk/ {print $1}'; }
# Haengengebliebene Prozesse beenden: erst freundlich, dann hart
reste_weg() {
  local p i; local -a r; r=($(eigene) $(server_pids)); (( $#r )) || return 0
  for p in $r; do log "Rest beendet: $p $(/bin/ps -p $p -o command= 2>/dev/null | cut -c1-80)"; done
  kill -TERM $r 2>/dev/null
  for i in {1..5}; do /bin/sleep 1; r=($(eigene) $(server_pids)); (( $#r )) || return 0; done
  kill -KILL $r 2>/dev/null; /bin/sleep 1
}
# Nach dem Spiel: Steam regulaer beenden (mit Zeit fuer den Cloud-Abgleich), dann Wine, dann Reste
aufraeumen() {
  local i
  if prozess wineserver; then
    if steam_da; then
      log "Steam wird beendet"
      "$S/wine/bin/wine" 'C:\Program Files (x86)\Steam\Steam.exe' -shutdown </dev/null >/dev/null 2>&1 &!
      for i in {1..30}; do /bin/sleep 2; steam_da || break; done
      steam_da && log "Steam reagiert nicht"
    fi
    spiel_da && { log "Spiel läuft wieder, kein Aufräumen"; return 0; }
    "$S/wine/bin/wineserver" -k >/dev/null 2>&1; /bin/sleep 2
  fi
  reste_weg; log "Aufgeräumt"
}
user() { "$S/wine/bin/wine" reg query 'HKCU\Software\Valve\Steam\ActiveProcess' /v ActiveUser </dev/null 2>/dev/null | /usr/bin/tr -d '\r' | /usr/bin/awk '/ActiveUser/{print $NF}'; }
# Ohne wineserver sind uebrige Prozesse Reste der letzten Sitzung. Sie fressen CPU und stoeren den Start.
prozess wineserver || reste_weg
# Nur echte Programme zaehlen, nicht Befehle, in denen der Name bloss vorkommt
porting_kit_da() { /bin/ps -U $UID -o comm= | /usr/bin/grep -qE '/MacOS/wineskinlauncher(\.real)?$'; }
# Porting Kits Startprogramm erst fertig beenden lassen (siehe verklemmt)
for i in {1..30}; do porting_kit_da || break; (( i == 1 )) && log "Warte auf Porting Kits Startprogramm"; /bin/sleep 2; done
porting_kit_da && fehler "Ein Spiel ist noch direkt über Porting Kit geöffnet. Bitte dort beenden und danach nur diesen Starter öffnen."
verklemmt && { /bin/sleep 3; verklemmt && { log "Wine-Sitzung verklemmt, wird neu gestartet"; reste_weg; }; }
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
  if verklemmt; then
    [[ -n "$AOE_NEUSTART" ]] && fehler "Wine verliert immer wieder die Verbindung. Bitte Mac neu starten."
    log "Verbindung zu Wine verloren, neuer Versuch"; reste_weg; AOE_NEUSTART=1 exec "$0"
  fi
  u=$(user); if [[ -n "$u" && "$u" != 0x0 ]]; then ok=1; break; fi
  # Beim Selbst-Update beendet sich Steam kurz, deshalb erst nach laengerer Zeit aufgeben
  if steam_da; then weg=0; (( gesehen++ )) || log "Steam-Prozess gefunden"; else (( ++weg )); fi
  (( weg >= 40 )) && fehler "Steam startet nicht oder hat sich wieder beendet."
  /bin/sleep 3
done
(( ok )) || fehler "Steam läuft, ist aber nicht angemeldet. Bitte in Steam anmelden und den Starter noch einmal öffnen."
log "Steam angemeldet"; /bin/sleep 8; log "Spiel startet"
# Dodge: Ctrl+Option+Cmd+D schliesst das Spiel und startet es neu, Steam bleibt offen
N="$L/neustart"; /bin/rm -f "$N"
spiel_pids() { local p; for p in $(eigene); do [[ "$(/bin/ps -p $p -o command= 2>/dev/null)" == *(AoE2DE_s|BattleServer).exe* ]] && print $p; done; }
dodge() {
  local i; local -a r; r=($(spiel_pids)); (( $#r )) || return 0
  : > "$N"; log "Dodge: Spiel wird neu gestartet"; kill -TERM $r 2>/dev/null
  for i in {1..6}; do /bin/sleep 0.5; r=($(spiel_pids)); (( $#r )) || return 0; done
  kill -KILL $r 2>/dev/null
}
if [[ -x "$S/trebuchet/kurzbefehl" ]]; then
  { "$S/trebuchet/kurzbefehl" $$ 2>> "$L/starter.log" </dev/null | while read -r z; do dodge; done } &!
fi
while :; do
  AOE2_ARGS="SKIPINTRO" "$S/trebuchet/start.sh" soft > "$L/spiel.log" 2>&1
  log "Spiel beendet (Code $?)"
  # Falls sich das Spiel selbst neu startet: erst aufraeumen, wenn es laenger weg ist
  weg=0; while (( weg < 5 )) && [[ ! -f "$N" ]]; do /bin/sleep 2; if spiel_da; then weg=0; else (( ++weg )); fi; done
  [[ -f "$N" ]] || break
  for i in {1..20}; do spiel_da || break; /bin/sleep 0.5; done
  /bin/sleep 2; /bin/rm -f "$N"; say "Spiel startet neu."; log "Spiel startet (Dodge)"
done
[[ -n "$STEAM_OFFEN" ]] || aufraeumen
