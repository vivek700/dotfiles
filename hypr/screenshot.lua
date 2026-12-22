local mainMod = "SUPER"

-- Screenshot a region
hl.bind(mainMod .. " + PRINT", hl.dsp.exec_cmd("hyprscreenshot --notify"))
-- Screenshot a monitor
hl.bind("PRINT", hl.dsp.exec_cmd('hyprscreenshot -n -m "HDMI-A-1"'))
