# Optional launcher categories and favorites
Branch: feat/launcher-categories from f6030a4c; local development only. Verify with offscreen Qt 6 tests and JSON checks.
Adapt ilyamiro/serpantinum #486 at 6edbe47e08c2a3f8a13f9080555e68d3438604e7, preserving the fork's launcher.

## Specs
S1. “categorizar la vista applicaciones del launcher.” Approved: “Clasificación automática”, “Barra de categorías”, “Activación opcional”. PR defaults: launcher.showCategories false; All always available, hide empty categories; use desktop categories, Other when unmatched.
S2. “Favoritos” — “Recomiendo guardar cada modificación inmediatamente.” Use exact desktop IDs for apps only. Remove the last favorite without leaving an empty filter.
S3. “Lista.” “Cuadrícula.” “Navegación por teclado” — “Hay que hacer compatibles ambos comportamientos.” Preserve grid and emoji arrows, list/grid actions, plugins and existing search. “cuando escribís en el buscador, la búsqueda vuelve a ser global”.
S4. “Editor de categorías” — “Personalización del orden y visibilidad de las categorías.” Use the existing launcher settings; retain unrelated settings and favorites on reset.
S5. “Podemos añadir las traducciones en español siguiendo el sistema existente.” “Mantener el tema de Serpantinum”. Keep PR English/Russian plus Spanish.
S6. “Sin modificar inicialmente el escritorio activo, hasta comprobar que la búsqueda, los plugins, los favoritos y ambas vistas funcionan correctamente.”

S7. “Sí, corregir el guardado antes de integrar” — “Trabajar en un commit separado y verificar el cierre inmediato y la conservación de otros ajustes, sin tocar el escritorio activo.”

S8. “integralo” — desktop/bing only, require successful live reload.

## Tasks
T1 | S1,S2,S4,S5 | Shared category definitions, classification and localized labels | worker | done | 37b95adf
T2 | S1-S3,S5,S6 | Launcher integration and regression checks | worker | done | 82b9799e
T3 | S4-S6 | Settings editor, configuration docs and checks | worker | done | f6dba6e2
T4 | S1-S6 | Verify combined feature and record evidence | parent | done | verified through 8e6c3bd9
T5 | S7 | Persist favorites before immediate shutdown and preserve existing settings | parent | done | 8e6c3bd9

T6 | S8 | Integrate, resolve runtime loading and verify desktop | parent | done | f49602b2, 919da463, bd3a8413

## Log
L1. recuerdo que encontraste un PR que decia para categorizar la vista applicaciones del launcher.
L2. ok, analizalo y verifica si es factible integrarlo aqui
L3. si, inicia la implementacion
L4. PR #486 does not apply cleanly. Use the existing launcher model (kind=app, payload=e.id), existing qmldir and leaf settings. Do not change the desktop worktree or docs/fork-exploration.md.
L5. 37b95adf: 5 Qt behavior tests passed offscreen; EN/ES/RU JSON validated. Independent launcher and guide work can now consume Categories.js.
L6. Guide slice f6dba6e2: four settings tests plus setup passed inside isolated Quickshell, including on-disk preservation of favorites. Kept tests with editor (432 changed lines).
L7. Launcher slice 82b9799e (562 changed lines including 301 lines of interaction fixtures): isolated verification 7+6+5 passed. Native review review-d889783a6add2c2d approved and acknowledged. R3-001 noted Ctrl+Left with empty search. Separate Wayland compilation of Launcher, LauncherTab and LauncherCategories returned Ready; offscreen alone lacks PanelWindow.
L8. Combined suites passed. Real I18n verified 14 labels and both favorite actions in EN/ES/RU. A separate immediate process-exit probe lost the new favorite in all three locales despite flushWrite and the normal flushOnExit hook. Config.qml:175-216,271-283 starts a managed writer and treats dispatched content as written. A coordinated fix affects shared persistence; no shared writer change authorized yet. No active desktop changes.
L9. Sí, corregir el guardado antes de integrar
L10. 8e6c3bd9: reproduced lost favorite and missing first file. Atomic FileView dispatch with explicit flush waits passed three restart cases. Prior and new editor suite results match and malformed recovery preserved exact .broken bytes. Native review review-b8b2083ffe8571fd approved and acknowledged; R3-001 and R4-001 flag no retry on failed storage as separate later work.
L11. Independent verification confirmed S7: three restart tests and five guide checks passed on an isolated copy.
L12. Combined checks: 7 model, 6 view, 5 settings (including lifecycle checks), 3 restart results passed. git diff --check clean. View tests use stubbed services. No live visual, provider or desktop integration test; desktop/bing remains at f49b2f00 with existing AI Usage work.
L13. integralo
L14. Merge f49602b2 matched merge-tree and all isolated checks passed. Runtime RED: @launcher/Launcher.qml[339:5]: AppFavoriteButton is not a type. Use registered FavoriteButton directly.
L15. Registered FavoriteButton directly in both delegates, guarded by regression test. All 6 view checks passed in both worktrees. Final desktop/bing reload at bd3a8413 reported Configuration Loaded; wallpaper and screenshot IPC targets available, both screens retained the Bing image. User activation and visual check pending.
