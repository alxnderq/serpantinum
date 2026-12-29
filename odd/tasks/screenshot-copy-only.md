# Copy screenshots without saving
Branch: feat/screenshot-copy-only
Scope: screenshot overlay, independent of the active desktop.

## Specs
S1. “Botón **Copiar al portapapeles**.”
S2. “Atajo `Ctrl + C`.”
S3. “Soporte para capturas con anotaciones.”
S4. “Mantener `Enter` con su comportamiento original.”
S5. “copiar sin guardar”
S6. “cuando se de click al boton de copiar sin guardar, que aparezca una notificacion indicando que la imagen se copio al portapapeles”
S7. A user image passed with `--source` is kept in normal and copy-only mode; shell temporaries are still removed.

## Tasks
T1 | S1-S5 | Copy selection from overlay, test and document | worker | done | 061b5ac5
T2 | S6 | Notify after a successful copy | inline | done | RED then GREEN
T3 | S7 | Keep user images passed as --source | inline | done | RED then GREEN

## Log
L1. en el screen capture, si quiero agregar una funcionalidad para copiar sin guardar, que tan complicado seria?
L2. si, dale
L3. Accepted scope: “una rama independiente, `feat/screenshot-copy-only`, sin afectar al escritorio que actualmente está probando Bing Wallpaper.”
L4. Risk: item 3, shared capture path. Four isolated shell cases, syntax, JSON, QML parsing and diff checks passed. Independent S1-S5 verification after correcting a mistyped baseline. ShellCheck unavailable; no live desktop, clipboard or UI test.
L5. Native review review-860daa52192ad1ff approved and acknowledged; advisory R1-001, R2-001, R4-001 on cleanup and source ownership for separate follow-up.
L6. 2026-12-29: “cuando se de click al boton de copiar sin guardar, que aparezca una notificacion indicando que la imagen se copio al portapapeles”. Applies to the shared copy path (button and Ctrl+C). Isolated shell test: RED, then four cases passed. Risk: none. No live desktop test.
L7. 2026-12-29: “confirma el riesgo”, then “Arreglar ambos modos”. Deletion of a user --source image reproduced in isolation; normal-save deletion also exists upstream. Fixed; five isolated cases passed. Risk: item 1 (file deletion), item 3 (documented CLI behavior). OCR and QR paths share the helper but have no case. No independent verifier or live desktop test.
