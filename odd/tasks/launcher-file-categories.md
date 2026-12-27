# Launcher: categories for Files
Branch feat/launcher-file-categories, based on a56b7a31. Local commits only; isolated Python and Qt 6 checks.
## Specs
S1. “Implementar en una rama separada” — “Conservar el buscador original en «Todos» y filtrar por tipo antes del límite en las demás categorías, sin tocar el escritorio activo.” Disabled and All must use unchanged serpantinum-core launcher files QUERY. For typed categories match before counting 40, including path completion.
S2. “ahora, tambien se puede aplicar esas categorias para Files” — “Mismo diseño visual que Applications.” “Categorías configurables desde Ajustes.” “Ocultar categorías vacías.” Do not infer absence from truncated All; hide empty Favorites, keep types available when their contents are unknown. “mantener el filtro activo mientras escribís.” “Navegación con Ctrl + ←/→.”
S3. “Favoritos independientes de las aplicaciones.” Use exact absolute paths; preserve applications settings and favorites.

Implementation contract: launcher.showFileCategories=false, fileCategoryOrder=[], hiddenFileCategories=[], fileFavorites=[]. IDs All, Favorites, Folders, Documents, Images, Videos, Audio, Code, Archives, Other. All always available. FileCategories.js exposes defaultOrder(), normalizeOrder(order), normalizeHidden(hidden), get(id) with icon, label(id,I18n), visible(order,hidden,favoritePaths) returning [{id}], effective(id,visible) with All fallback. Same EN/ES/RU support as Apps. No new packages.
Typed provider: python3 src/scripts/launcher/files_by_type.py ID QUERY, stdout JSON [{name,path,isDir}]. IDs other than All. For Favorites only, stdin is a JSON list of favorite paths (not argv); match existing paths by basename or path completion. Traverse temporary HOME like core 0.13.1 for types: HOME then Desktop/Documents/Downloads/Pictures/Videos/Music, roots plus two subdirectory levels, skip hidden and do not descend into node_modules, target or build, deduplicate. Query case-insensitive basename substring. Leading / or ~ completes one directory, sorted, hidden only for explicit dot prefix. Tests must not touch personal files.
## Tasks
T1 | S1,S3 | Typed provider, matching and fixture tests | worker | done | c110e2ed
T2 | S2,S3 | File category model, independent settings editor and translations | worker | done | e28d232e
T3 | S1-S3 | Launcher integration, interaction and async checks | worker | done | 5e3c1244
T4 | S1-S3 | Combined verification and usage notes | parent | done | docs(launcher): document Files categories and isolated checks
## Log
L1. si funciona bien. ahora, tambien se puede aplicar esas categorias para Files
L2. verificalo
L3. ok, esta bien
L4. Implementar en una rama separada — Conservar el buscador original en «Todos» y filtrar por tipo antes del límite en las demás categorías, sin tocar el escritorio activo.
L5. Installed serpantinum-core 0.13.1 returned 40 results before QML. Filtering that list would hide valid matches. No desktop integration, no changes to core or docs/fork-exploration.md.
L6. Provider c110e2ed passed five subprocess tests, including the red/green fix for Folders with an empty search. Settings e28d232e: 6 guide and 5 model checks passed, review-36261a0494a3f3f8 approved. First verifier prep mistyped base; corrected by resolving e28d232e^.
L7. Independent T2 verification setup exhausted: after baseline correction the helper prepared c110e2ed, not e28d232e. Zero independent probes. Further attempt requires explicit authorization. T3 proceeds separately.
L8. Sí, verificar el editor una vez más — Ejecutar solo las pruebas pendientes del editor y el modelo en una copia aislada de e28d232e, sin tocar el escritorio.
L9. Independent pinned verification passed: 5 model checks and 6 settings checks, both exit 0. T2 complete.
L10. T3 slice 5e3c1244 kept request ownership, opt-in editor handling and tests together (559 changed lines, 360 in tests). Typed Ctrl+Right failed until intercepted at TextInput. Independent views and native checks passed; prior Apps test results and stderr unchanged. Review review-4227d3711e5db261 approved. Follow-ups: provider failure may appear empty (R3-001), potential pending query on reopen (R4-001).
L11. Verified models (7 Apps, 5 Files), views (9), settings (6), restart (3), native dispatch (1 covering 4 routes) and provider (5). EN/ES/RU JSON and git diff --check passed. Temporary theme state absent as expected. Core argv tested with a stand-in; no live desktop activation. desktop/bing still bd3a8413, unrelated AI Usage and exploration notes left alone.
