# Wird von installieren.sh und start.sh eingelesen. Setzt PY auf ein brauchbares Python (3.9 oder neuer).
# /usr/bin/python3 ist ohne Apples Befehlszeilen-Tools nur ein Platzhalter, der ein Fenster oeffnet.
python_suchen() {
  emulate -L zsh; setopt nullglob
  local -a k; local p
  /usr/bin/xcode-select -p >/dev/null 2>&1 && k+=(/usr/bin/python3)
  k+=(/Library/Developer/CommandLineTools/usr/bin/python3 /opt/homebrew/bin/python3 /usr/local/bin/python3
      /Library/Frameworks/Python.framework/Versions/3*/bin/python3(On) "$HOME"/.pyenv/shims/python3)
  p=$(whence -p python3); [[ -n "$p" && "$p" != /usr/bin/python3 ]] && k+=("$p")
  PY=""
  for p in $k; do
    [[ -x "$p" ]] || continue
    "$p" -I -c 'import sys,hashlib,struct; sys.exit(sys.version_info < (3,9))' </dev/null >/dev/null 2>&1 && { PY="$p"; return 0; }
  done
  return 1
}
