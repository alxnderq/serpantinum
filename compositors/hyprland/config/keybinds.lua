local mainMod = _G.mainMod or "SUPER"
local terminal = _G.terminal or "kitty"

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Windows: Drag window" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Windows: Resize window with the mouse" })

hl.bind(mainMod .. " + SHIFT + Left", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true, description = "Windows: Shrink width" })
hl.bind(mainMod .. " + SHIFT + Right", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true, description = "Windows: Grow width" })
hl.bind(mainMod .. " + SHIFT + Up", hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true, description = "Windows: Shrink height" })
hl.bind(mainMod .. " + SHIFT + Down", hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true, description = "Windows: Grow height" })

hl.bind(mainMod .. " + CTRL + Left", hl.dsp.window.move({ direction = "l" }), { description = "Windows: Move left" })
hl.bind(mainMod .. " + CTRL + Right", hl.dsp.window.move({ direction = "r" }), { description = "Windows: Move right" })
hl.bind(mainMod .. " + CTRL + Up", hl.dsp.window.move({ direction = "u" }), { description = "Windows: Move up" })
hl.bind(mainMod .. " + CTRL + Down", hl.dsp.window.move({ direction = "d" }), { description = "Windows: Move down" })

hl.bind(mainMod .. " + Left", hl.dsp.focus({ direction = "left" }), { description = "Windows: Focus left" })
hl.bind(mainMod .. " + Right", hl.dsp.focus({ direction = "right" }), { description = "Windows: Focus right" })
hl.bind(mainMod .. " + Up", hl.dsp.focus({ direction = "up" }), { description = "Windows: Focus up" })
hl.bind(mainMod .. " + Down", hl.dsp.focus({ direction = "down" }), { description = "Windows: Focus down" })

hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "Windows: Close window" })
hl.bind(mainMod .. " + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }), { description = "Windows: Toggle maximized" })
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }), { description = "Windows: Toggle floating" })

hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("serpantinum brightness lower"), { locked = true, description = "System: Lower brightness" })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("serpantinum brightness raise"), { locked = true, description = "System: Raise brightness" })

hl.bind("Print", hl.dsp.exec_cmd("serpantinum screenshot"), { locked = true, description = "Capture: Screenshot an area" })
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("serpantinum screenshot --edit"), { locked = true, description = "Capture: Screenshot an area and edit" })
hl.bind("SUPER + Print", hl.dsp.exec_cmd("serpantinum screenshot --full"), { locked = true, description = "Capture: Screenshot the screen" })
hl.bind("SUPER + SHIFT + Print", hl.dsp.exec_cmd("serpantinum screenshot --full --edit"), { locked = true, description = "Capture: Edit a full screenshot" })

hl.bind("XF86PowerOff", hl.dsp.exec_cmd("serpantinum lock"), { locked = true, description = "System: Lock screen" })
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("serpantinum lock"), { repeating = true, locked = true, description = "System: Lock screen" })

hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Media: Play or pause" })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Media: Play or pause" })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Media: Play or pause" })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true, description = "Media: Previous track" })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true, description = "Media: Next track" })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("serpantinum volume mic-toggle"), { locked = true, description = "Media: Mute microphone" })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("serpantinum volume mute-toggle"), { locked = true, description = "Media: Mute audio" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("serpantinum volume lower"), { repeating = true, locked = true, description = "Media: Lower volume" })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("serpantinum volume raise"), { repeating = true, locked = true, description = "Media: Raise volume" })

hl.bind(mainMod .. " + F", hl.dsp.exec_cmd("firefox"), { description = "Apps: Browser" })
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("ski"), { description = "Apps: File manager" })
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal), { description = "Apps: Terminal" })

hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("serpantinum reload"), { description = "System: Reload shell" })
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("serpantinum msg toggle clipboard"), { description = "Shell: Clipboard history" })
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("serpantinum msg toggle launcher"), { description = "Shell: Launcher" })
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("serpantinum msg toggle music"), { description = "Shell: Music" })
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("serpantinum msg toggle system"), { description = "Shell: System panel" })
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("serpantinum msg toggle wallpaper"), { description = "Shell: Wallpapers" })
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("serpantinum msg toggle calendar"), { description = "Shell: Calendar" })
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("serpantinum msg toggle network"), { description = "Shell: Network" })
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("serpantinum msg toggle volume"), { description = "Shell: Volume" })
hl.bind(mainMod .. " + H", hl.dsp.exec_cmd("serpantinum msg toggle settings"), { description = "Shell: Settings" })
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("serpantinum msg bar autohide"), { description = "Shell: Toggle bar autohide" })

for i = 1, 10 do
  local ws = tostring(i)
  local key = tostring(i % 10)
  hl.bind(mainMod .. " + " .. key, hl.dsp.exec_cmd("serpantinum msg workspace " .. ws), { description = "Workspaces: Go to " .. ws })
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.exec_cmd("serpantinum msg workspace " .. ws .. " move"), { description = "Workspaces: Move window to " .. ws })
end
