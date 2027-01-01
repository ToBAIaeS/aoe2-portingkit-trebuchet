// Meldet systemweit Ctrl+Option+Cmd+D: eine Zeile auf stdout je Druck. Braucht keine Bedienungshilfen-Freigabe.
// Aufruf: kurzbefehl <pid des Starters>. Beendet sich, wenn der Starter weg ist.
import Carbon
import AppKit
setbuf(stdout, nil)
let eltern = pid_t(CommandLine.arguments.dropFirst().first ?? "") ?? 0
guard eltern > 0 else { fputs("Aufruf: kurzbefehl <pid>\n", stderr); exit(2) }
NSApplication.shared.setActivationPolicy(.prohibited)
var art = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
var letzter = Date.distantPast
InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
    if Date().timeIntervalSince(letzter) > 5 { letzter = Date(); print("dodge") }   // Doppeldruck ignorieren
    return noErr
}, 1, &art, nil, nil)
var ref: EventHotKeyRef?
let st = RegisterEventHotKey(UInt32(kVK_ANSI_D), UInt32(controlKey | optionKey | cmdKey),
                             EventHotKeyID(signature: OSType(0x414F4532), id: 1), GetApplicationEventTarget(), 0, &ref)
guard st == noErr else { fputs("Kurzbefehl nicht verfuegbar (\(st))\n", stderr); exit(1) }
fputs("bereit\n", stderr)
Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in if kill(eltern, 0) != 0 { exit(0) } }
NSApplication.shared.run()
