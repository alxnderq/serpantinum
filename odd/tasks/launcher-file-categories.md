# Launcher: categories for Files
Branch feat/launcher-file-categories, based on a56b7a31. Local commits only; isolated Python and Qt 6 checks.
## Specs
S1. “Implementar en una rama separada” — “Conservar el buscador original en «Todos» y filtrar por tipo antes del límite en las demás categorías, sin tocar el escritorio activo.” Disabled and All must use unchanged serpantinum-core launcher files QUERY. For typed categories match before counting 40, including path completion.
S2. “ahora, tambien se puede aplicar esas categorias para Files” — “Mismo diseño visual que Applications.” “Categorías configurables desde Ajustes.” “Ocultar categorías vacías.” Do not infer absence from truncated All; hide empty Favorites, keep types available when their contents are unknown. “mantener el filtro activo mientras escribís.” “Navegación con Ctrl + ←/→.”
S3. “Favoritos independientes de las aplicaciones.” Use exact absolute paths; preserve applications settings and favorites.

Implementation contract: launcher.showFileCategories=false, fileCategoryOrder=[], hiddenFileCategories=[], fileFavorites=[]. IDs All, Favorites, Folders, Documents, Images, Videos, Audio, Code, Archives, Other. All always available. FileCategories.js exposes defaultOrder(), normalizeOrder(order), normalizeHidden(hidden), get(id) with icon, label(id,I18n), visible(order,hidden,favoritePaths) returning [{id}], effective(id,visible) with All fallback. Same EN/ES/RU support as Apps. No new packages.
Typed provider: python3 src/scripts/launcher/files_by_type.py ID QUERY, stdout JSON [{name,path,isDir}]. IDs other than All. For Favorites only, stdin is a JSON list of favorite paths (not argv); match existing paths by basename or path completion. Traverse temporary HOME like core 0.13.1 for types: HOME then Desktop/Documents/Downloads/Pictures/Videos/Music, roots plus two subdirectory levels, skip hidden and do not descend into node_modules, target or build, deduplicate. Query case-insensitive basename substring. Leading / or ~ completes one directory, sorted, hidden only for explicit dot prefix. Tests must not touch personal files.
## Tasks
T1 | S1,S3 | Typed provider, matching and fixture tests | worker | in_progress | pending
T2 | S2,S3 | File category model, independent settings editor and translations | worker | in_progress | pending
T3 | S1-S3 | Launcher integration, interaction and async checks | worker | pending | pending
T4 | S1-S3 | Combined verification and usage notes | parent | pending | pending
## Log
L1. si funciona bien. ahora, tambien se puede aplicar esas categorias para Files
L2. verificalo
L3. ok, esta bien
L4. Implementar en una rama separada — Conservar el buscador original en «Todos» y filtrar por tipo antes del límite en las demás categorías, sin tocar el escritorio activo.
L5. Installed serpantinum-core 0.13.1 returned 40 results before QML. Filtering that list would hide valid matches. No desktop integration, no changes to core or docs/fork-exploration.md.
