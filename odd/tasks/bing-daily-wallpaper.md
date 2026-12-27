# Bing daily wallpaper
Branch: feat/bing-daily-wallpaper
Native carousel integration.

## Specs
S1. “Agregar Bing como fuente diaria en el carrusel, con región, resolución automática y conservación del fondo si falla la descarga.”
S2. “Persistencia entre reinicios.” “Compatibilidad con las transiciones existentes.”

## Tasks
T1 | S1-S2 | Native daily source, settings and verification | worker | done | 7008591a

## Log
L1. Actualmente como funcionan los fondos de escritorio en serpantinum? es uno fijo? o se puede cambiar automaticamente uno por dia? quiero evaluar si se puede usar bing wallpaper para cambiar automaticamente un nuevo wallpaper al dia (tal como se hace en gnome mediante su extension)
L2. ok, empecemos
L3. Integración nativa (recomendada)
L4. Single slice f6030a4c..7008591a (409 changed lines including tests and documentation). Native review review-1734d5fa3d6c3dfb approved and acknowledged. Risk: item 3, shared local scheduling.
L5. Three Python tests, JSON and diff checks passed. Isolated Bing es-ES fetch produced 1920x1080 JPEG. Six region/resolution assertions and four pending-result checks passed. Verifier retracted disable finding. No live desktop restart or transition test; qmllint lacked --syntax-only and Node cannot parse QML .pragma directly. Hourly retry and unbounded image cache remain limitations.
