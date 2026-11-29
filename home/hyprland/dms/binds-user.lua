-- Your keybinds. dms setup never overwrites this file.
-- Loaded after binds.lua: binding a stock key here replaces it, hl.unbind("SUPER + X") frees it.
-- Saving in the DMS keybind editor rewrites this file and keeps only hl.bind/hl.unbind lines.

hl.unbind("ALT + Escape")
hl.bind("ALT + Escape", hl.dsp.exec_cmd("dms ipc call spotlight open"), { description = "Default Launcher: Open" })
hl.unbind("SUPER + V")
hl.bind("SUPER + V", hl.dsp.exec_cmd("dms ipc call clipboard open"), { description = "Clipboard: Open" })
hl.unbind("CTRL + SHIFT + Escape")
