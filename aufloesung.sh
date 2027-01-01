#!/bin/zsh
# Volle Retina-Aufloesung fuer die AoE2-Kopie ein- oder ausschalten.   scharf (Standard) | normal | zeigen
emulate -L zsh
S="$HOME/Applications/AoE2 Trebuchet-Daten.app/Contents/SharedSupport"
case "${1:-scharf}" in scharf) wert=Y;; normal) wert=N;; zeigen) wert=;; *) print "Aufruf: [scharf | normal | zeigen]"; exit 2;; esac
[[ -x "$S/wine/bin/wine" && -f "$S/prefix/user.reg" ]] || { print "AoE2 Trebuchet-Daten nicht gefunden. Bitte zuerst das Paket installieren."; exit 1; }
stand() { /usr/bin/awk '/^\[/{d=($0 ~ /^\[Software\\\\Wine\\\\Mac Driver\]/)} d && /^"RetinaMode"="[YyTt1]/{j=1} END{print j ? "scharf (volle Retina-Auflösung)" : "normal (halbe Auflösung)"}' "$S/prefix/user.reg"; }
[[ -n "$wert" ]] || { print "Eingestellt: $(stand)"; exit 0; }
/bin/ps -U $UID -o command= | S="$S/" /usr/bin/awk 'index($0,ENVIRON["S"])==1 {g=1} END{exit !g}' && { print "AoE2 oder Steam läuft noch. Bitte das Spiel beenden, kurz warten und noch einmal versuchen."; exit 1; }
export WINEPREFIX="$S/prefix" WINEDEBUG=-all WINEESYNC=1 WINEMSYNC=1
"$S/wine/bin/wine" reg add 'HKCU\Software\Wine\Mac Driver' /v RetinaMode /t REG_SZ /d $wert /f </dev/null >/dev/null 2>&1; code=$?
"$S/wine/bin/wineserver" -k >/dev/null 2>&1; "$S/wine/bin/wineserver" -w >/dev/null 2>&1
ist=$(stand)
if (( code )) || [[ $wert == Y && "$ist" != scharf* ]] || [[ $wert == N && "$ist" != normal* ]]; then print "Das hat nicht geklappt (Code $code). Eingestellt ist weiter: $ist"; exit 1; fi
print "Fertig. Eingestellt: $ist"
[[ $wert == Y ]] && print "Tipp: Im Spiel die UHD-Grafik ausschalten und den Benchmark neu machen. Menüs zu klein? UI-Skalierung erhöhen. Ruckelt es, Render-Skalierung auf 50 bis 75 %."
exit 0
