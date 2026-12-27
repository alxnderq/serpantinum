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

## Tasks
T1 | S1,S2,S4,S5 | Shared category definitions, classification and localized labels | worker | in_progress | pending
T2 | S1-S3,S5,S6 | Launcher integration and regression checks | worker | pending | pending
T3 | S4-S6 | Settings editor, configuration docs and checks | worker | pending | pending
T4 | S1-S6 | Verify combined feature and record evidence | parent | pending | pending

## Log
L1. recuerdo que encontraste un PR que decia para categorizar la vista applicaciones del launcher.
L2. ok, analizalo y verifica si es factible integrarlo aqui
L3. si, inicia la implementacion
L4. PR #486 does not apply cleanly. Use the existing launcher model (kind=app, payload=e.id), existing qmldir and leaf settings. Do not change the desktop worktree or docs/fork-exploration.md.
