# Copy screenshots without saving
Branch: feat/screenshot-copy-only
Scope: screenshot overlay, independent of the active desktop.

## Specs
S1. “Botón **Copiar al portapapeles**.”
S2. “Atajo `Ctrl + C`.”
S3. “Soporte para capturas con anotaciones.”
S4. “Mantener `Enter` con su comportamiento original.”
S5. “copiar sin guardar”

## Tasks
T1 | S1-S5 | Copy selection from overlay, test and document | worker | done | 061b5ac5

## Log
L1. en el screen capture, si quiero agregar una funcionalidad para copiar sin guardar, que tan complicado seria?
L2. si, dale
L3. Accepted scope: “una rama independiente, `feat/screenshot-copy-only`, sin afectar al escritorio que actualmente está probando Bing Wallpaper.”
L4. Risk: item 3, shared capture path. Four isolated shell cases, syntax, JSON, QML parsing and diff checks passed. Independent S1-S5 verification after correcting a mistyped baseline. ShellCheck unavailable; no live desktop, clipboard or UI test.
L5. Native review review-860daa52192ad1ff approved and acknowledged; advisory R1-001, R2-001, R4-001 on cleanup and source ownership for separate follow-up.
