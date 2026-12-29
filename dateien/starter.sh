#!/bin/zsh
# Startet Steam und AoE2 DE in der Kopie mit den Trebuchet-Fixes (online).
S="$HOME/Applications/AoE2 Trebuchet-Daten.app/Contents/SharedSupport"
L="$HOME/Library/Logs/AoE2-Trebuchet"; mkdir -p "$L"
say() { /usr/bin/osascript -e 'on run a' -e 'display notification (item 1 of a) with title "AoE2 mit Trebuchet"' -e 'end run' "$1" >/dev/null 2>&1; }
export WINEPREFIX="$S/prefix" WINEDEBUG=-all WINEESYNC=1 WINEMSYNC=1 ROSETTA_ADVERTISE_AVX=1
if /usr/bin/pgrep -f '^/Users/.*AoE2 Trebuchet-Daten.app/.*AoE2DE_s.exe' >/dev/null; then say "Das Spiel läuft schon."; exit 0; fi
user() { "$S/wine/bin/wine" reg query 'HKCU\Software\Valve\Steam\ActiveProcess' /v ActiveUser </dev/null 2>/dev/null | /usr/bin/tr -d '\r' | /usr/bin/awk '/ActiveUser/{print $NF}'; }
if ! /usr/bin/pgrep -f '^/Users/.*AoE2 Trebuchet-Daten.app/.*wineserver' >/dev/null; then
  say "Steam startet, danach das Spiel. Beim ersten Mal kann das einige Minuten dauern."
  # Alten Anmeldewert der letzten Sitzung loeschen, sonst startet das Spiel vor der Anmeldung und haengt
  "$S/wine/bin/wine" reg add 'HKCU\Software\Valve\Steam\ActiveProcess' /v ActiveUser /t REG_DWORD /d 0 /f </dev/null >/dev/null 2>&1
  "$S/trebuchet/start.sh" steam > "$L/steam.log" 2>&1 &!
fi
ok=0
for i in {1..120}; do u=$(user); if [[ -n "$u" && "$u" != 0x0 ]]; then ok=1; break; fi; /bin/sleep 3; done
if (( ! ok )); then say "Steam ist nicht angemeldet. Bitte in Steam anmelden und den Starter noch einmal öffnen."; exit 1; fi
/bin/sleep 8
AOE2_ARGS="SKIPINTRO" exec "$S/trebuchet/start.sh" soft > "$L/spiel.log" 2>&1
