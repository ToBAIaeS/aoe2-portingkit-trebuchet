#!/bin/zsh
# Legt die Kopie und den Starter in den Papierkorb. Die Original-App bleibt unberuehrt.
Z="$HOME/Applications/AoE2 Trebuchet-Daten.app"; weg=(); [[ -e "$Z" ]] && weg+=("$Z")
# Nur Starter, die wirklich aus diesem Paket stammen
for s in "${AOE_PROGRAMME:-/Applications}/AoE2 mit Trebuchet.app" "$HOME/Applications/AoE2 mit Trebuchet.app"; do
  /usr/bin/grep -qF 'AoE2 Trebuchet-Daten.app' "$s/Contents/MacOS/start" 2>/dev/null && weg+=("$s")
done
(( $#weg )) || { print "Nichts installiert."; exit 0; }
/bin/ps axo command | /usr/bin/grep -F "$Z/" | /usr/bin/grep -v grep | /usr/bin/grep -q wineserver && { print "Spiel oder Steam läuft noch. Bitte erst beenden."; exit 1; }
print "Achtung: Aufnahmen, Spielstände und Einstellungen, die nur in der Kopie liegen, wandern mit in den Papierkorb."
print -l "Betroffen:" $weg
read "a?In den Papierkorb legen? JA eintippen: "; [[ "$a" == JA ]] || { print "Nichts verändert."; exit 0; }
t=$(date +%Y%m%d-%H%M%S); n=0
for x in $weg; do (( ++n )); /bin/mv "$x" "$HOME/.Trash/${x:t:r}-$t-$n.app" && print "Im Papierkorb: ${x:t}" || print "Fehlgeschlagen: $x"; done
