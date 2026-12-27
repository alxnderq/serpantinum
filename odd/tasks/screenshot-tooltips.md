# Screenshot tooltips
Branch: feat/screenshot-copy-only
Target: development checkout and active desktop/bing, screenshot UI only.

## Specs
S1. “crear un tooltip reutilizable con la estética de Serpantinum y aplicarlo inicialmente solo al Screen Capture”, “incluyendo el botón de copiar que ya agregamos.”
S2. “Agregar tooltips a todos los controles del capturador, incluyendo sus atajos cuando corresponda.” “Maximizar / Restaurar” “Capturar / Grabar”.
S3. “Colores del tema activo de Serpantinum.” “Tipografía y bordes redondeados existentes.” “Atajos de teclado visualmente diferenciados.” “Una pequeña demora antes de aparecer.” “Traducciones mediante el sistema de internacionalización existente.”

## Tasks
T1 | S1-S3 | Implement and verify capture help; apply to desktop | worker + parent | done | 479bfb2e + ec508ae1 + 6ca06ef2; desktop/bing 5416fb38

## Log
L1. veo que al poner el mouse encima del icon sale un tooltip, pero este no se aplica para los demas icons. se puede agregar esa informacion a los demas? hay alguna parte de serpantinum en donde se utilicen tooltips, para mantener consistencia en el diseño?
L2. si, hazlo
L3. Both checkouts already have the approved uncommitted close button at the end. Preserve it.
L4. Review slices: component 479bfb2e, integration ec508ae1, reload fix 6ca06ef2. Quickshell rejected the inline CaptureButton and CaptureTip types. Direct ActionToolTip bindings loaded successfully across the 25 targets. Desktop 5416fb38 matches the merged source and tests.
L5. Passed 3 Python tooltip tests including 5 offscreen Qt cases, 4 simulated capture cases and 3 Bing tests. Latest reload logged Configuration Loaded; screenshotOverlay IPC and both Bing monitor paths verified. Real hover remains a manual check; no live capture or clipboard access.
