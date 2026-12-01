hl.on("hyprland.start", function()
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("systemctl --user start hyprpolkitagent")
	hl.exec_cmd("kbuildsycoca6")
	--"linux-wallpaperengine --screen-root HDMI-A-1 --bg 3207947548 --scaling fill --layer background --fullscreen-pause-only-active --silent  --fps 30"
	--)
end)
