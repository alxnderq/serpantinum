# Workspace Overview for Hyprland

Enable **Workspace Overview** in **Settings → Plugins**, allow **Windows and workspaces**, and add **Workspace Overview: Grid** under **Settings → Bar**. This fork bundles the plugin. To try it from a checkout on an older shell, run `serpantinum plugin link "$PWD/src/plugins/local.overview"` instead.

The button opens one panel on the focused monitor. The default grid shows workspaces 1–10 across outputs, including empty ones. Click a tile or use arrows and Enter. Keys 1–9 and 0 select the first ten slots. Escape or a click outside dismisses the panel.

Change grid dimensions, tile scale, spacing, corners, dimming, labels, icons and live updates in the plugin settings. A smaller grid shows the group containing the active workspace. Disabling live updates still allows a static capture.

## Hyprland Lua

Add these lines once, after your key bindings. The blur setting selects the namespace matched by this rule.

```lua
hl.bind("SUPER + G", hl.dsp.exec_cmd("serpantinum plugin window local.overview overview toggle"))
hl.layer_rule({ match = { namespace = "^serpantinum-overview-blur$" }, blur = true })
```

The shortcut and button share the shell's window controller. The CLI must target the running shell's `SERPANTINUM_DIR`. No extra Quickshell instance is required.

The plugin uses Quickshell's native Hyprland geometry and Wayland screencopy while open. Thumbnails can include private windows on other monitors or inactive workspaces. It does not store captures or run external commands. Disable the plugin or revoke its compositor permission to prevent preview access.
