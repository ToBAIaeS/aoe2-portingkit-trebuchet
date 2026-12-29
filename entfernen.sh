#!/bin/zsh
# Legt die Kopie und den Starter in den Papierkorb. Die Original-App bleibt unberuehrt.
Z="$HOME/Applications/AoE2 Trebuchet-Daten.app"; S="$HOME/Applications/AoE2 mit Trebuchet.app"
[[ -e "$Z" || -e "$S" ]] || { print "Nichts installiert."; exit 0; }
/usr/bin/pgrep -f '^/Users/.*AoE2 Trebuchet-Daten.app/.*wineserver' >/dev/null && { print "Spiel oder Steam läuft noch. Bitte erst beenden."; exit 1; }
print "Achtung: Aufnahmen, Spielstände und Einstellungen, die nur in der Kopie liegen, wandern mit in den Papierkorb."
read "a?In den Papierkorb legen? JA eintippen: "; [[ "$a" == JA ]] || { print "Nichts verändert."; exit 0; }
t=$(date +%Y%m%d-%H%M%S)
for x in "$Z" "$S"; do [[ -e "$x" ]] && /bin/mv "$x" "$HOME/.Trash/${x:t:r}-$t.app" && print "Im Papierkorb: ${x:t}"; done
