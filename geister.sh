#!/bin/zsh
# Beendet haengengebliebene Wine-Prozesse ("Geister"): Windows-Programme, deren wineserver weg oder verklemmt ist.
# Laufende Spiele bleiben unberuehrt.   zeigen = nur anzeigen   alles = wirklich alles von Wine beenden
emulate -L zsh
modus=${1:-}; [[ "$modus" == (zeigen|alles) ]] && modus=--$modus; [[ -z "$modus" || "$modus" == --zeigen || "$modus" == --alles ]] || { print "Aufruf: [zeigen | alles]"; exit 2; }

# Zu welcher Wine-Installation gehoert ein Prozess? (Ordner vor /lib/wine/.../ntdll.so)
typeset -A wurzel gesund
win=($(/bin/ps -U $UID -o pid=,command= | /usr/bin/awk '$2 ~ /^[A-Za-z]:\\/ || /^ *[0-9]+ \/.*\.app\/.*\/drive_c\/.*\.exe/ {print $1}'))
server=($(/bin/ps -U $UID -o pid=,comm= | /usr/bin/awk '/\/wineserver$/ {print $1}'))
wurzeln() {
  (( $# )) || return 0
  /usr/sbin/lsof -nP -a -p ${(j:,:)@} -Fpn 2>/dev/null | /usr/bin/awk '/^p/{p=substr($0,2)} /^n\/.*\/lib\/wine\/.*ntdll\.so$/ && !(p in g){g[p]=1; s=substr($0,2); sub(/\/lib\/wine\/.*/,"",s); print p "\t" s}'
}
while IFS=$'\t' read -r p w; do wurzel[$p]=$w; done < <(wurzeln $win)
# Hilfsprogramm der Trebuchet-Fixes: gehoert zum Wine daneben
for p in $win; do
  c=$(/bin/ps -p $p -o comm=); [[ "$c" == */trebuchet/x87sidecar ]] && wurzel[$p]="${c%/trebuchet/x87sidecar}/wine"
done
for p in $server; do
  w=$(/bin/ps -p $p -o comm=); w=${w%/wineserver}; w=${w:a}; w=${w%/bin}
  wurzel[$p]=$w
  # Gesund = der Ordner mit der Verbindungsdatei existiert noch
  d=$(/usr/sbin/lsof -nP -a -p $p -d cwd -Fn 2>/dev/null | /usr/bin/sed -n 's/^n//p')
  [[ -S "$d/socket" ]] && gesund[$w]=1
done
weg=(); bleibt=0; unklar=0
for p in $win $server; do
  w=${wurzel[$p]:-}
  if [[ "$modus" == --alles ]]; then weg+=$p
  elif [[ -z "$w" ]]; then (( ++unklar ))
  elif [[ -n "${gesund[$w]:-}" ]]; then (( ++bleibt ))
  else weg+=$p; fi
done
(( bleibt )) && print "$bleibt Prozesse gehören zu laufendem Wine und bleiben."
(( unklar )) && print "$unklar Prozesse nicht zuzuordnen, bleiben. Mit \"alles\" werden auch sie beendet."
(( $#weg )) || { print "Keine Geister gefunden."; exit 0; }
print "Gefunden: $#weg"
/bin/ps -p ${(j:,:)weg} -o pid=,pcpu=,command= | /usr/bin/cut -c1-110
[[ "$modus" == --zeigen ]] && exit 0
lebt() { /bin/ps -p ${(j:,:)weg} -o pid= 2>/dev/null | /usr/bin/tr -d ' '; }
kill -TERM $weg 2>/dev/null
for i in {1..5}; do sleep 1; weg=($(lebt)); (( $#weg )) || break; done
(( $#weg )) && { kill -KILL $weg 2>/dev/null; sleep 1; weg=($(lebt)); }
(( $#weg )) && { print "Nicht beendet: $weg"; exit 1; }
print "Alles weg."
