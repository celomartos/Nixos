local terminal = "kitty"
local screenshot = "hyprshot --freeze -m region -o ~/Pictures/Screenshots"
local quickshell = "dms systemd restart"
local filemanager = "thunar"
local navegador = "brave-origin"
local navegador_anonimo = "brave-origin --incognito"
local discord = "flatpak run com.discordapp.Discord"
local screenshot_menu = os.getenv("HOME") .. "/.config/rofi/scripts/screenshotmenu.sh"
local wallpaper_engine =
	"pkill -x linux-wallpaper || linux-wallpaperengine --screen-root HDMI-A-1 --bg 3207947548 --scaling fill --layer background --fullscreen-pause-only-active --silent --fps 30"

local menu = "dms ipc call spotlight open"
local clipboard = "dms ipc call clipboard open"
local powermenu = "dms ipc call powermenu toggle"

local mainMod = "SUPER"
local configHome = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")

------------------------
---- WINDOW CONTROL ----
------------------------

hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SPACE", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + O", hl.dsp.window.float({ action = "toggle" }))

hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }))

------------------------
---- WORKSPACES ----
------------------------

hl.bind("ALT + 1", hl.dsp.focus({ workspace = 1 }))
hl.bind("ALT + 2", hl.dsp.focus({ workspace = 2 }))
hl.bind("ALT + 3", hl.dsp.focus({ workspace = 3 }))
hl.bind("ALT + 4", hl.dsp.focus({ workspace = 4 }))
hl.bind("ALT + 5", hl.dsp.focus({ workspace = 5 }))

hl.bind(mainMod .. " + 1", hl.dsp.window.move({ workspace = 1 }))
hl.bind(mainMod .. " + 2", hl.dsp.window.move({ workspace = 2 }))
hl.bind(mainMod .. " + 3", hl.dsp.window.move({ workspace = 3 }))
hl.bind(mainMod .. " + 4", hl.dsp.window.move({ workspace = 4 }))
hl.bind(mainMod .. " + 5", hl.dsp.window.move({ workspace = 5 }))

------------------------
---- EXECUTABLES ----
------------------------

hl.bind(mainMod .. " + F", hl.dsp.exec_cmd(screenshot))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.exec_cmd("bash " .. screenshot_menu))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(quickshell))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(filemanager))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(navegador))
hl.bind("CTRL + SHIFT + N", hl.dsp.exec_cmd(navegador_anonimo))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(discord))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("hyprpicker -a"))
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd("kitty -e btop"))
hl.bind("ALT + Escape", hl.dsp.exec_cmd(menu))
hl.bind("SUPER + V", hl.dsp.exec_cmd(clipboard))
hl.bind(mainMod .. "+ ALT + G", hl.dsp.exec_cmd(powermenu))

--hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(wallpaper_engine))

------------------------
---- MOUSE ----
------------------------

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })

hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

------------------------
---- MULTIMEDIA ----
------------------------

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })

hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })

hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), {
	locked = true,
	repeating = true,
})

hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), {
	locked = true,
	repeating = true,
})
