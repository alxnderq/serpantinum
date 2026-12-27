# Workspace Overview — bundled Serpantinum plugin
Branch: feat/workspace-overview from desktop/bing. Validate with Serpantinum CLI, Qt tests and live Hyprland.
Keep the active desktop worktree and AI Usage changes untouched.
## Specs
S1. “dale, integremoslo como plugin” — replace the temporary launcher with a self-contained plugin, bar module, panel and Settings preferences.
S2. “Los 10 juntos en el monitor del cursor” — preserve the centered 5×2 trial, live previews, empty slots, numbers, counts, smaller icons, lavender focus, backdrop and blur.
S3. “Sí, integrarlo y dejarlo activo (recomendado)” — use a stable installation and retain Super + G and the current module placement.
S4. “Autorizar esas rutas” — only the approved user locations; no sudo, AI Usage edits or ending the desktop session.
## Tasks
T1 S1–S2 inline done — plugin and functional checks; commit 95c1c1c0
T2 S3–S4 inline done — desktop activation of 95c1c1c0 (user settings outside Git)
## Log
L1 dale, integremoslo como plugin
L2 2026-12-27 “Sí, integrarlo y dejarlo activo (recomendado)” and “Autorizar esas rutas”. Stable copy under ~/.local/share/serpantinum-overview, link local.overview, Serpantinum state/settings and ~/.config/hypr/hyprland.lua. No merge or push.
L3 Implement original QML using the host SDK, not a copy of external code with uncertain provenance. The live trial uses a separate qs process in /tmp and exec; remove this dependency. Preserve p:local.overview/overview.
L4 Slice 354ae7e7..95c1c1c0 only (398 lines from desktop/bing). Six Qt checks passed. Validation OK except marketplace preview warning. Live DP-2 showed 1, 6, 7, 8 previews. Permission revoke closed the layer; denied opening originally left a blank layer, fixed by binding visibility and deferring host close. Revoke/deny/grant/toggle verified via socket. Independent verifier and native review approved; full mouse route not automated. Each tile clips its own previews.
L5 Verified stable link matches the source, sole Super + G binding, no Hyprland errors, and real open/close events from the bound command in Hyprland. Stopped only the temporary instance. Both monitors retained their workspaces and AI Usage remained running. No physical keypress or session restart simulated.
