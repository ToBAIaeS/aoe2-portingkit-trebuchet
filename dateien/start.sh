#!/bin/zsh
# AoE2 DE in der Porting-Kit-Kopie. start.sh steam | soft | stock
# soft  = mit Quick Traps (gepatchtes ntdll + x87sidecar), stock = gleiche Kopie ohne Quick Traps
S=${0:A:h:h}; W="$S/wine"; T="$S/trebuchet"
G="$S/prefix/drive_c/Program Files (x86)/Steam/steamapps/common/AoE2DE"
export WINEPREFIX="$S/prefix" WINEDEBUG=${WINEDEBUG:--all} WINEESYNC=1 WINEMSYNC=1
# Rosetta meldet AVX nur auf Anfrage; der Quick-Traps-Patch braucht es fuer die ganze Wine-Sitzung.
export ROSETTA_ADVERTISE_AVX=1
if [[ "$1" == steam ]]; then exec "$W/bin/wine" 'C:\Program Files (x86)\Steam\Steam.exe'; fi
export WINEDLLOVERRIDES='gameoverlayrenderer64=d;gameoverlayrenderer=d'
export DXMT_CONFIG='dxmt.shaderMetalVersion=310;d3d11.preferredMaxFrameRate=0;'
export SteamAppId=813780 SteamGameId=813780
if [[ "$1" == soft ]]; then
  source "$T/python-suchen.sh"; python_suchen || { echo "Kein Python 3 gefunden"; exit 1; }
  range=$("$PY" -I - "$G/AoE2DE_s.exe" <<'P'
import struct,sys
d=open(sys.argv[1],'rb').read(4096); pe=struct.unpack_from('<I',d,0x3c)[0]
n=struct.unpack_from('<H',d,pe+6)[0]; o=struct.unpack_from('<H',d,pe+20)[0]; b=struct.unpack_from('<Q',d,pe+48)[0]
for i in range(n):
    name,vs,va=struct.unpack_from('<8sII',d,pe+24+o+40*i)
    if name.rstrip(b'\0')==b'.text': print('0x%x 0x%x'%(b+va,b+va+vs))
P
)
  [[ -n "$range" ]] || { echo "Codebereich nicht lesbar"; exit 1; }
  export AOE_SOFTFAULT_PC=${range% *} AOE_SOFTFAULT_END=${range#* }
  export AOE2_SOFTFAULT=1 AOELAB_SIDECAR_PATH="$T/x87sidecar" WINELOADER="$W/lib/wine/x86_64-unix/wine"
  on="Quick Traps"
  # Swift Health Bars: gleiche Pruefung, guenstige Abfrage zuerst (nur wenn die Stelle eindeutig gefunden wird)
  if [[ -z "$NO_HEALTHBARS" ]] && o=$("$PY" -I "$T/mk_reorder.py" exe "$G/AoE2DE_s.exe" 2>/dev/null) && [[ "$o" == *AOE_SUBST_NEW=* ]]; then eval "$o"; on+=", Swift Health Bars"; fi
  # Lean Stack Check
  if [[ -z "$NO_STACKCHECK" ]]; then o=$("$PY" -I "$T/mk_rules.py" "$G/AoE2DE_s.exe" T13 2>/dev/null | sed -n 's/^AOE_SUBST_LIST=//p' | head -1); [[ -n "$o" ]] && { export AOE_SUBST_LIST="$o"; on+=", Lean Stack Check"; }; fi
  # Fast Clock
  [[ -z "$NO_FASTCLOCK" ]] && { export AOE2_FASTQPC=1; on+=", Fast Clock"; }
  # Hitch Guard: nur bei exakt passender Rosetta-Pruefsumme. 27.2 und 26.7.3: vom Entwickler getestet.
  # 27.3.1 (80a9783f): hier getestet, alle Patchstellen gleich wie 27.2, Benchmark lief durch
  rt=$(/usr/bin/shasum -a 256 /usr/libexec/rosetta/runtime 2>/dev/null | cut -d' ' -f1)
  case "$rt" in
    80a9783fe3fcde932f25559195406b2dcc4fe50255b1743f29cd44c302b11b3d|5d0e8f9a10093a8af1fbae31b59917be2ad1b248c4a71bf570982ba5966c41c4|7bb4701e424cc0a3d8c78da03572ea6d61dc4fa38c0ca99fc4db1d837af5ce4a)
      [[ -z "$NO_HITCHGUARD" ]] && { export AOE_RECLAIM_BUDGET_US=2000; on+=", Hitch Guard"; } ;;
    *) echo "Hitch Guard aus: Rosetta-Version nicht freigegeben (macOS $(/usr/bin/sw_vers -productVersion))" ;;
  esac
  echo "An: $on (.text $range)"
fi
[[ -n "$DRYRUN" ]] && exit 0
cd "$G" && exec "$W/bin/wine" "$G/AoE2DE_s.exe" ${=AOE2_ARGS:-NOMODS SKIPINTRO}
