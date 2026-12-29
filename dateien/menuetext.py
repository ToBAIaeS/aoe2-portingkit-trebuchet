#!/usr/bin/env python3
"""Clear Menu Text fuer den DXMT-Treiber von Porting Kit (v0.80-17-g79f6279).

Entspricht dem Fix aus Trebuchet (quellen/dxmt-v0.72-label-fix.patch): Beim Hochladen
von Texturen wird die ganze Bildzeile kopiert, statt sie auf SysMemPitch zu kuerzen.
Geaendert werden zwei Befehle in ResourceInitializer::initWithData, und nur dann,
wenn die Datei exakt die bekannte Version ist.
Aufruf: menuetext.py <original d3d11.dll> <ausgabe>
"""
import hashlib, sys

VORHER = "7f9e88ce419049558dc52909d8e09286ccde8b97996722c7984d21a7c9af9c46"
STELLEN = (
    (0x11393A, "4d0f42e6", "4d89f490"),  # cmovb r12,r14  -> mov r12,r14 ; nop  (Zeile)
    (0x11397E, "480f45c8", "4889c190"),  # cmovne rcx,rax -> mov rcx,rax ; nop  (Ebene)
)
d = bytearray(open(sys.argv[1], "rb").read())
if hashlib.sha256(d).hexdigest() != VORHER:
    sys.exit("unbekannte Treiberversion")
for pos, alt, neu in STELLEN:
    if d[pos:pos + 4] != bytes.fromhex(alt):
        sys.exit("unerwarteter Inhalt")
    d[pos:pos + 4] = bytes.fromhex(neu)
open(sys.argv[2], "wb").write(d)
