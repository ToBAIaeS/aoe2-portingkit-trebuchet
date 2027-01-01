#!/bin/zsh
# Laedt das Paket von GitHub in einen temporaeren Ordner und startet den Installer.
#   Installieren: zsh -c "$(curl -fsSL https://raw.githubusercontent.com/ToBAIaeS/aoe2-portingkit-trebuchet/main/web.sh)"
#   Nur pruefen:  ... web.sh)" -- pruefen        Entfernen: ... web.sh)" -- entfernen
#   Aktualisieren: ... web.sh)" -- aktualisieren
# Alles steht in einer Funktion, damit ein abgebrochener Download nie halb ausgefuehrt wird.
haupt() {
  local url="https://github.com/ToBAIaeS/aoe2-portingkit-trebuchet/archive/refs/heads/main.zip" t p rc
  local -a befehl
  case "${1:-installieren}" in
    installieren) befehl=(installieren.sh) ;;
    pruefen)      befehl=(installieren.sh --pruefen) ;;
    aktualisieren) befehl=(aktualisieren.sh) ;;
    entfernen)    befehl=(entfernen.sh) ;;
    *) print "Unbekannt: $1 (möglich: installieren, aktualisieren, pruefen, entfernen)"; return 2 ;;
  esac
  t=$(/usr/bin/mktemp -d) || return 1
  trap "/bin/rm -rf ${(q)t}" EXIT
  trap 'exit 130' INT TERM
  print "Lade das Paket von GitHub ..."
  /usr/bin/curl -fL --progress-bar -o "$t/paket.zip" "$url" && /usr/bin/unzip -q "$t/paket.zip" -d "$t" || { print "ABBRUCH: Download fehlgeschlagen. Internetverbindung prüfen und noch einmal versuchen."; return 1; }
  p="$t/aoe2-portingkit-trebuchet-main"
  [[ -f "$p/$befehl[1]" ]] || { print "ABBRUCH: Das Paket ist unvollständig."; return 1; }
  /bin/zsh "$p/$befehl[1]" ${befehl[2,-1]}
}
haupt "$@"
