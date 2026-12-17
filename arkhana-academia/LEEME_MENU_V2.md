# ARKHANA: menú principal V2 — kit de integración

## Instalación
Extrae este ZIP en la raíz de tu proyecto Godot (donde está `project.godot`), por ejemplo `D:\WORKSPACES\wkArkhana\arkhana-academia\`. No sobreescribas archivos que ya existan sin comprobarlos. Se crean únicamente los subdirectorios `assets/ui/main_menu/` y `docs/integration/main_menu_v2/` (más este LEEME).

Abre VS Code en la raíz del proyecto y pide a Copilot: **Lee `docs/integration/main_menu_v2/COPILOT_MENU_V2.md` y ejecuta exclusivamente el hito UI0, conservando P0.**

## Editar textos (sin tocar scripts)
- `assets/ui/main_menu/data/menu_strings.csv`: cambia las columnas `es` y `en`. La primera columna es una clave estable que utiliza el código: no la renombres. Títulos, año, botones, avisos, opciones, y encabezados de créditos se editan aquí. Deja `MENU_FOOTER` vacío si no quieres pie.
- `assets/ui/main_menu/data/credits.json`: añade personas dentro de `entries` de cada sección. Ejemplo: `{"name":"Nombre Apellido"}`. Una sección sin entradas debe ocultarse. Puedes añadir secciones con nuevos IDs y claves de encabezado registradas en el CSV. Conserva los créditos legales de terceros. Los nombres de personas no se traducen. El autor edita los archivos en VS Code; no estamos creando un editor de créditos para jugadores.
- `assets/ui/main_menu/data/menu_style.json`: paleta, referencias de recursos y preferencias visuales de diseño; no todas las propiedades son obligatoriamente configurables durante la partida. Copilot aplica/verifica su integración.

## Comparación visual
Abre `docs/integration/main_menu_v2/REFERENCIA_MENU_V2.html` en Chrome o Edge para ver la versión aprobada. Es una referencia de diseño, no la escena final; el HTML de referencia mantiene los textos de demostración y **los archivos CSV y JSON son las fuentes de verdad de la implementación Godot**.

## Contenido
La pintura se generó a partir de las ilustraciones y el mapa originales de la Academia de Kizo; la composición y el logotipo dorado V2 fueron aprobados para el menú. El logo utiliza el dibujo original, renderizado sobre transparencia; la tipografía libre Cormorant Garamond incluye OFL 1.1. El arranque del proyecto, el código Godot y los archivos preexistentes no se han modificado en este kit.
